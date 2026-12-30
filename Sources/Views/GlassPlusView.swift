// SPDX-License-Identifier: GPL-3.0-only
// 玻璃增强版新增：实验键扫描与诊断（基于 WCLab 修改，GPL-3.0）
import SwiftUI
import UIKit

/// 扫描时用来筛候选键的关键词：找可能和主题 / 背景 / 透明度有关的隐藏实验。
enum GlassScanKeywords {
    static let all: [String] = [
        "theme", "background", "wallpaper", "skin", "alpha", "opacity",
        "transparent", "blur", "glass", "dark", "color", "redesign", "ui",
        "背景", "主题", "透明", "壁纸"
    ]

    static func matchedKeywords(for record: ExptKeyRecord) -> [String] {
        let key = record.key.lowercased()
        let value = record.value.lowercased()
        return all.filter { keyword in
            key.contains(keyword) || value.contains(keyword)
        }
    }
}

struct GlassKeyScanView: View {
    @EnvironmentObject private var store: WCLabStore
    @State private var editingDraft: KeyDraft?
    @State private var copied = false

    private var candidates: [ExptKeyRecord] {
        store.allEntries.filter { !GlassScanKeywords.matchedKeywords(for: $0).isEmpty }
    }

    private var reportText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        var lines: [String] = []
        lines.append("玻璃增强版 · 实验键扫描报告")
        lines.append("时间：\(formatter.string(from: Date()))")
        lines.append("实验键总数：\(store.allEntries.count)")
        lines.append("候选键数：\(candidates.count)")
        lines.append("")
        for record in candidates {
            let matched = GlassScanKeywords.matchedKeywords(for: record).joined(separator: ",")
            lines.append("\(record.key) = \(record.value)  [\(matched)]")
        }
        return lines.joined(separator: "\n")
    }

    var body: some View {
        List {
            Section {
                LabeledContent("实验键总数", value: String(store.allEntries.count))
                LabeledContent("候选键数", value: String(candidates.count))
                LabeledContent("当前账号", value: store.accountSelectionLabel)
                Button {
                    store.reloadActiveSnapshot()
                } label: {
                    Label(store.isBusy ? "读取中…" : "重新读取并扫描", systemImage: "arrow.clockwise")
                }
                .disabled(store.isBusy)
            } header: {
                Text("扫描结果")
            } footer: {
                Text("只读扫描，不会修改任何键。候选键是按 theme / background / alpha / 透明 / 背景等关键词筛出来的，可能和界面外观有关，也可能只是名字碰巧带这些词。点某个候选键可以进编辑页，但改未知键有风险：写入前请彻底退出微信，改之前会自动留备份，改错了在备份页还原。")
            }

            if store.allEntries.isEmpty {
                Section {
                    Text("还没有读到实验键。先回首页点「检测并读取缓存」，确认状态是已连接，再回来扫描。")
                        .foregroundStyle(.secondary)
                }
            } else if candidates.isEmpty {
                Section {
                    Text("没筛到候选键。说明当前账号的实验缓存里，没有名字带主题 / 背景 / 透明等关键词的键。")
                        .foregroundStyle(.secondary)
                }
            } else {
                Section("候选键（点按可查看 / 编辑）") {
                    ForEach(candidates) { record in
                        Button {
                            editingDraft = KeyDraft(originalKey: record.key, key: record.key, value: record.value)
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(record.key)
                                    .font(.system(.subheadline, design: .monospaced))
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)
                                HStack(spacing: 6) {
                                    Text("当前值：\(record.value)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                    ForEach(GlassScanKeywords.matchedKeywords(for: record), id: \.self) { keyword in
                                        Text(keyword)
                                            .font(.caption2)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.orange.opacity(0.18), in: Capsule())
                                            .foregroundStyle(.orange)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .navigationTitle("实验键扫描")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    UIPasteboard.general.string = reportText
                    copied = true
                    Task {
                        try? await Task.sleep(nanoseconds: 1_200_000_000)
                        copied = false
                    }
                } label: {
                    Image(systemName: copied ? "checkmark" : "doc.on.doc")
                }
                .disabled(store.allEntries.isEmpty)
            }
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: reportText) {
                    Image(systemName: "square.and.arrow.up")
                }
                .disabled(store.allEntries.isEmpty)
            }
        }
        .sheet(item: $editingDraft) { draft in
            KeyEditorView(draft: draft)
                .environmentObject(store)
        }
    }
}

struct GlassDiagnosticsView: View {
    @EnvironmentObject private var store: WCLabStore
    @State private var copied = false

    private var systemVersion: String {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        return "iOS \(v.majorVersion).\(v.minorVersion).\(v.patchVersion)"
    }

    private var wechatText: String {
        if store.wechatApps.isEmpty {
            return store.containerPath == nil ? "没找到" : "找到容器（未枚举到 App 信息）"
        }
        let ids = store.wechatApps.map { $0.bundleID.isEmpty ? "未知" : $0.bundleID }
        return "找到 \(store.wechatApps.count) 个（\(ids.joined(separator: "、"))）"
    }

    private var reportText: String {
        [
            "玻璃增强版 · 诊断报告",
            "App 版本：\(store.appVersion)",
            "系统版本：\(systemVersion)",
            "微信：\(wechatText)",
            "账号目录数：\(store.accounts.count)",
            "实验目录 mmexpt：\(store.displayDirectory == nil ? "未定位" : "已定位")",
            "实验键总数：\(store.allEntries.count)",
            "沙盒通道：\(store.escaperMethodTitle)",
            "沙盒状态：\(store.sandboxStatusText)",
            "缓存锁定：\(store.cacheLocked ? "已锁定" : "未锁定")",
            "写入后锁定：\(store.lockAfterWrite ? "开" : "关")",
            "App Group：\(store.appGroupName)"
        ].joined(separator: "\n")
    }

    var body: some View {
        List {
            Section("诊断") {
                LabeledContent("App 版本", value: store.appVersion)
                LabeledContent("系统版本", value: systemVersion)
                LabeledContent("微信", value: wechatText)
                LabeledContent("账号目录数", value: String(store.accounts.count))
                LabeledContent("实验目录 mmexpt", value: store.displayDirectory == nil ? "未定位" : "已定位")
                LabeledContent("实验键总数", value: String(store.allEntries.count))
                LabeledContent("沙盒通道", value: store.escaperMethodTitle)
                LabeledContent("沙盒状态", value: store.sandboxStatusText)
                LabeledContent("缓存锁定", value: store.cacheLocked ? "已锁定" : "未锁定")
                LabeledContent("写入后锁定", value: store.lockAfterWrite ? "开" : "关")
                LabeledContent("App Group", value: store.appGroupName)
            }

            Section {
                Button {
                    store.bootstrapEnvironment(showError: true)
                } label: {
                    Label(store.isBusy ? "检测中…" : "重新检测", systemImage: "stethoscope")
                }
                .disabled(store.isBusy)
            } footer: {
                Text("沙盒状态显示「已连接」、实验目录显示「已定位」、实验键总数大于 0，就说明能正常读写微信的实验缓存。出问题时把这一页截图发回来排查。")
            }
        }
        .navigationTitle("诊断")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    UIPasteboard.general.string = reportText
                    copied = true
                    Task {
                        try? await Task.sleep(nanoseconds: 1_200_000_000)
                        copied = false
                    }
                } label: {
                    Image(systemName: copied ? "checkmark" : "doc.on.doc")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: reportText) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
    }
}
