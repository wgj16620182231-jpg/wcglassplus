# 玻璃增强版（GlassPlus）改版说明

基于开源项目 [WCLab](https://github.com/huami1314/WCLab)（作者 huami1314，提交 f4ca825 / v2.0.5）修改，
遵循 GPL-3.0 协议，完整许可文本见 `LICENSE` 与 App 内「鸣谢与许可」。

## 改动

- 显示名改为「玻璃增强版」，Bundle ID 改为 `com.wgj.glassplus`，版本 1.0.0，新玻璃风格图标。
- App Group 改为 `group.com.wgj.glassplus`（worse_query 兜底通道需要；hotd0g 默认通道不需要）。
  签名时若提示描述文件不允许该 Group，可在签名工具里去掉 App Groups entitlement 再签，
  hotd0g 仍可工作，只是 worse_query 兜底不可用。
- 砍掉启动联网拉取功能清单（原 `WCABTestConfig` 远程 JSON），精选实验只用内置
  `WCLabFeatures.json`，纯本地运行；同时去掉上游的求 Star 弹窗。
- 首页新增一键「玻璃全家桶」预设：整组开关
  `clicfg_ios26_redesign_enabled=1`、`clicfg_video_msg_new_interaction=1`、
  `clicfg_dark_bubble_style=1`，复用原有整组写入 / 还原 / 自动备份 / 锁定缓存机制。
- 新增「实验键扫描」页：只读扫描当前账号全部实验键，按
  theme/background/wallpaper/skin/alpha/opacity/transparent/blur/glass/dark/color/redesign/ui
  及中文「背景/主题/透明/壁纸」筛选候选键，可复制/分享报告（只含键名与值）。
  未知键不自动修改，编辑走原有流程并带备份。
- 新增「诊断」页：系统版本、微信容器、账号数、mmexpt 定位、沙盒通道与状态、
  缓存锁定状态，可复制/分享诊断报告（不含完整路径）。
- 保留原有精选实验开关、备份还原、启动图 / 通知铃声 / 聊天彩蛋、热更新管理等功能。

## 说明

本工具只改微信本地实验缓存以开启微信内置的灰度功能，不注入、不重签微信。
它不能实现任意的全局透明或自定义全局背景；本地修改也不等于官方检测不到，
使用风险自担。写入前请备份微信数据并彻底退出微信。
