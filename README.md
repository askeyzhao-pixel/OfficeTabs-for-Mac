# OfficeTabs

**给 Mac 版 Microsoft Excel、Word 和 PowerPoint 加一排像浏览器 / WPS 一样的文件标签栏。**

A lightweight, native macOS tab bar for Microsoft Excel, Word, and PowerPoint — 100% local, offline, no telemetry.

---

## 中文说明

### 为什么做这个

Mac 版 Microsoft Office 不支持像浏览器或 WPS 那样，把多个打开的文件以标签页形式放在同一个窗口里。同时打开多个 Excel 工作簿时，只能通过「窗口」菜单、Mission Control 或 `⌘ + ~` 来回切换，效率不高。

OfficeTabs 是一个极简的原生 Swift 小工具：当 Excel / Word / PowerPoint 在前台时，它会在当前窗口正上方显示一排标签，每个标签对应一个已打开的文件，鼠标点一下即可切换。

### 主要功能

- **支持三大 Office 应用**：Excel（绿色高亮）、Word（蓝色高亮）、PowerPoint（橙色高亮），各自维护自己的标签顺序。
- **自动让位、不遮挡原顶栏**：非全屏状态下，如果 Office 窗口顶到菜单栏下方、上方没有足够空间，OfficeTabs 会自动把窗口向下挪 34pt（必要时微调高度，不挤掉底部状态栏），让红黄绿按钮、自动保存和快速访问工具栏完整露在标签栏下面。关闭或退出 OfficeTabs 时会尽量还原被移动过的窗口。
- **稳定的标签顺序**：标签按文件首次出现的顺序排列，切换文件时不会跳来跳去。
- **安全关闭**：每个标签右侧有 `×`，点击后相当于按下该窗口自己的关闭按钮，因此有未保存内容时会弹出 Office 自带的「是否保存」提示，不会直接丢数据。
- **跟随窗口、自动隐藏**：拖动或缩放 Office 窗口时标签栏跟随对齐；切换到其他应用时自动隐藏，切回 Office 自动出现。
- **菜单栏控制**：菜单栏小图标可查看当前状态、启用 / 停用标签栏、设置开机自动启动、打开辅助功能设置、刷新标签栏或退出。没有 Dock 图标。
- **本地离线、零遥测**：不联网、不上传任何数据，不修改任何 Office 文件。仅在 `~/Library/Logs/OfficeTabs.log` 写入少量本地运行日志（启动、权限状态、窗口让位记录，其中包含窗口标题即文件名）。

### 系统要求

- macOS 13 Ventura 或更高版本
- Apple Silicon 或 Intel Mac（编译脚本会按本机架构编译）
- 已安装 Microsoft Office for Mac（Excel / Word / PowerPoint）
- Xcode 命令行工具（提供 `swiftc`）：在终端运行 `xcode-select --install`

### 快速安装

```bash
git clone https://github.com/askeyzhao-pixel/OfficeTabs.git
cd OfficeTabs
bash build.sh
```

`build.sh` 会编译程序，安装到 `/Applications/OfficeTabs.app` 并启动。
如果只想编译、不安装，可以运行 `bash build.sh --compile-only`，产物在 `build/OfficeTabs`。

> 本程序使用本地临时签名（ad-hoc），没有经过 Apple 公证。从源码自行编译不受影响；如果直接分发编译好的 `.app`，首次打开可能需要在「系统设置 → 隐私与安全性」中允许。

### 首次授权（辅助功能）

OfficeTabs 通过 macOS 辅助功能（Accessibility）接口读取 Office 已打开的窗口、切换窗口和调整窗口位置，因此必须授权：

1. 首次启动时，macOS 会提示需要辅助功能权限；也可以从菜单栏 OfficeTabs 图标选择「打开辅助功能设置…」。
2. 打开 **系统设置 → 隐私与安全性 → 辅助功能**。
3. 如果列表里没有 OfficeTabs，点左下角 **「+」**，选择 `/Applications/OfficeTabs.app` 并打开开关。
4. **重新编译之后**：临时签名会变化，旧的授权可能失效。如果标签栏不出现，在列表中选中 OfficeTabs，点 **「-」** 删除，再点 **「+」** 重新添加 `/Applications/OfficeTabs.app` 并打开开关，然后退出并重新打开 OfficeTabs。

菜单栏图标被 MacBook 刘海挡住时，也可以从终端重新打开：`open -a OfficeTabs`。

### 使用方法

- 打开 Excel / Word / PowerPoint 并切到前台，窗口顶部会出现标签栏。
- 点击标签切换文件；点击标签上的 `×` 关闭该文件。
- 菜单栏 OfficeTabs 图标：
  - **启用标签栏**：开关标签栏；停用时会尽量还原被下移的窗口。
  - **开机自动启动**：登录 macOS 后自动运行。
  - **刷新标签栏**：重新检测并刷新。
  - **退出 OfficeTabs**。

### 常见问题与设计说明

**为什么标签栏在窗口最上方，而不是工具栏（Ribbon）和公式栏之间？**
工具栏和公式栏是 Office 窗口内部的固定界面。Mac 版 Office 没有开放把外部界面嵌入窗口内部的接口，外部程序只能控制整个 Office 窗口的位置和大小。如果把悬浮标签栏放在 Ribbon 和公式栏之间，就会盖住公式栏或表格内容。因此放在窗口正上方（让窗口下移留出空间）是不遮挡 Office 界面的位置。

**全屏模式下会怎样？**
全屏窗口不能被移动，标签栏会贴在屏幕顶部的可用区域内显示，可能会覆盖全屏窗口顶部的一部分。

**窗口最大化时会怎样？**
最大化窗口顶到菜单栏下方时，OfficeTabs 会把它向下挪 34pt，为标签栏腾出空间，原顶栏不会被遮挡。

**会修改我的文件吗？**
不会。OfficeTabs 只读取窗口信息、切换窗口和调整窗口位置，不打开、不写入任何 Office 文档。

**隐私**
完全本地运行，没有任何网络请求、统计或遥测。

**已知限制**
- 标签栏是紧贴在 Office 窗口上方的悬浮条，不是嵌入 Office 窗口内部的原生标签。
- 依赖 macOS 辅助功能接口；Office 版本更新后界面行为如有变化，可能需要调整。
- 程序使用了一个未公开的辅助功能符号（`_AXUIElementGetWindow`）来获取稳定的窗口标识，这在一些同类开源窗口管理工具中也有使用。

### 项目结构

```
OfficeTabs/
├── Sources/OfficeTabs.swift   # 全部源码
├── Info.plist                 # 应用信息
├── build.sh                   # 编译并安装脚本
├── README.md
└── LICENSE
```

### 许可证

[MIT License](LICENSE)

---

## English

### About

Microsoft Office for Mac does not offer browser-style tabs for multiple open documents in one window. **OfficeTabs** is a small native Swift utility that shows a row of tabs just above the active Excel, Word, or PowerPoint window. Click a tab to switch to that workbook, document, or presentation.

### Features

- Supports **Excel** (green accent), **Word** (blue accent), and **PowerPoint** (orange accent), each with its own stable tab order.
- **No overlap with the title bar**: when a non-full-screen Office window is flush against the menu bar, OfficeTabs moves it down by 34 pt (shrinking it slightly if needed) so the traffic-light buttons, AutoSave, and the Quick Access Toolbar stay visible. Moved windows are restored on a best-effort basis when the tab bar is disabled or OfficeTabs quits.
- Stable tab order that does not jump around when switching files.
- The `×` on a tab presses the window's own close button, so Office shows its normal "Save changes?" prompt for unsaved files.
- Follows window moves and resizes; hides automatically when you switch to another app.
- Menu bar icon to toggle the tab bar, enable Launch at Login, open Accessibility settings, refresh, or quit. No Dock icon.
- 100% local and offline: no network access, no telemetry, no changes to Office files. A small local log is written to `~/Library/Logs/OfficeTabs.log` (it includes window titles, i.e. file names).

### Requirements

- macOS 13 Ventura or later
- Apple Silicon or Intel Mac
- Microsoft Office for Mac
- Xcode Command Line Tools (`xcode-select --install`)

### Quick install

```bash
git clone https://github.com/askeyzhao-pixel/OfficeTabs.git
cd OfficeTabs
bash build.sh
```

This builds, installs to `/Applications/OfficeTabs.app`, and launches it. Use `bash build.sh --compile-only` to build only (output: `build/OfficeTabs`).

The app is ad-hoc signed and not notarized.

### Accessibility permission

OfficeTabs uses the macOS Accessibility API to list, raise, and reposition Office windows.

1. Open **System Settings → Privacy & Security → Accessibility**.
2. If OfficeTabs is not listed, click **+**, choose `/Applications/OfficeTabs.app`, and turn it on.
3. After rebuilding, the ad-hoc signature changes and the old grant may stop working. Select OfficeTabs, click **−** to remove it, then click **+** to add `/Applications/OfficeTabs.app` again, enable it, and relaunch OfficeTabs.

### Design notes

- **Why above the window?** The Ribbon and Formula Bar are internal UI of the Office window, and Office for Mac provides no way to embed external UI inside it. An overlay placed between them would cover the Formula Bar or sheet content, so the bar sits above the window instead.
- **Full screen:** full-screen windows cannot be moved, so the bar is kept within the top of the screen and may overlap part of the window's top edge.
- **Privacy:** no network requests, analytics, or telemetry.

### License

[MIT](LICENSE)
