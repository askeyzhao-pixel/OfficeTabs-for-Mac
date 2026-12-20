<div align="center">

<img src="assets/hero-banner.svg" alt="OfficeTabs for Mac — free native tab bar for Microsoft Excel, Word and PowerPoint on macOS" width="100%" />

# OfficeTabs for Mac

**Browser-style / WPS-style file tabs for Microsoft Excel, Word &amp; PowerPoint on macOS**
**像浏览器 / WPS 一样，给 Mac 版 Excel、Word、PowerPoint 加上一排文件标签页**

<p>
  <a href="#english">English</a> · <a href="#简体中文">简体中文</a>
</p>

<p>
  <img src="https://img.shields.io/badge/macOS-13%2B-000000?style=for-the-badge&logo=apple&logoColor=white" alt="macOS 13+" />
  <img src="https://img.shields.io/badge/Swift-Native-F05138?style=for-the-badge&logo=swift&logoColor=white" alt="Native Swift" />
  <img src="https://img.shields.io/badge/Excel-Supported-1D6F42?style=for-the-badge&logo=microsoftexcel&logoColor=white" alt="Excel" />
  <img src="https://img.shields.io/badge/Word-Supported-185ABD?style=for-the-badge&logo=microsoftword&logoColor=white" alt="Word" />
  <img src="https://img.shields.io/badge/PowerPoint-Supported-D24726?style=for-the-badge&logo=microsoftpowerpoint&logoColor=white" alt="PowerPoint" />
</p>
<p>
  <img src="https://img.shields.io/badge/License-MIT-22C55E?style=for-the-badge" alt="MIT License" />
  <img src="https://img.shields.io/badge/Zero%20Network-Local%20Only-0EA5E9?style=for-the-badge&logo=icloud&logoColor=white" alt="Zero network, local only" />
  <img src="https://img.shields.io/github/stars/askeyzhao-pixel/OfficeTabs-for-Mac?style=for-the-badge&color=F59E0B" alt="GitHub stars" />
</p>

</div>

---

<a id="english"></a>

## English

**OfficeTabs for Mac** is a free, open-source **Office Tab for Mac alternative** written in native Swift. Microsoft Office for Mac has no built-in way to show several open workbooks, documents, or presentations as tabs in one window. OfficeTabs adds **Excel tabs on macOS** (and the same for Word and PowerPoint): when Excel, Word, or PowerPoint is in front, a floating tab bar appears directly above the active window, and one click on a tab switches to that file.

It is an external helper app. It does not inject code into Office, does not modify Office files, and makes no network requests.

### How it sits on screen

<div align="center">
  <img src="assets/window-layout.svg" alt="Layout: macOS menu bar, 34pt OfficeTabs bar, and the Office window nudged down so traffic lights, Quick Access Toolbar, Ribbon and Formula Bar stay visible" width="100%" />
</div>

The tab bar is a separate, borderless floating panel, 34 pt tall, aligned with the Office window. If a non-full-screen Office window sits too close to the menu bar, OfficeTabs moves it down by 34 pt (and shortens it if its bottom would go off-screen), so the traffic-light buttons, AutoSave, and the Quick Access Toolbar remain visible. When you disable the tab bar or quit OfficeTabs, it restores the windows it moved, on a best-effort basis.

> [!NOTE]
> **Why is the bar above the window instead of between the Ribbon and the Formula Bar?**
> The Ribbon and Formula Bar are drawn inside the Office window. Office for Mac does not provide a way for another app to embed UI there, and an overlay placed in that gap would cover the Formula Bar or the sheet. Placing the bar above the window, with the window moved down to make room, keeps every Office control visible and clickable.

### Supported apps

| App | Badge | Bundle ID | Tab behavior |
| --- | :---: | --- | --- |
| Microsoft Excel | ![Excel](https://img.shields.io/badge/Excel-1D6F42?style=flat-square&logo=microsoftexcel&logoColor=white) | `com.microsoft.Excel` | One tab per open workbook; active tab marked with a green accent line |
| Microsoft Word | ![Word](https://img.shields.io/badge/Word-185ABD?style=flat-square&logo=microsoftword&logoColor=white) | `com.microsoft.Word` | One tab per open document; active tab marked with a blue accent line |
| Microsoft PowerPoint | ![PowerPoint](https://img.shields.io/badge/PowerPoint-D24726?style=flat-square&logo=microsoftpowerpoint&logoColor=white) | `com.microsoft.Powerpoint` | One tab per open presentation; active tab marked with an orange accent line |

Each app keeps its own tab order. The bar shows the tabs of whichever of the three is currently in front.

### Features

| | Feature | Details |
| :---: | --- | --- |
| 🗂️ | **Click to switch** | Click a tab to bring that window to the front. A minimized window is un-minimized first. |
| ✕ | **Safe close** | The `×` on a tab presses that window's own close button, so Office shows its normal "Save changes?" prompt for unsaved files. |
| ↔️ | **Stable order** | Tabs stay in the order the files first appeared and do not reshuffle when you switch. |
| 📐 | **Follows the window** | The bar tracks window moves and resizes, and scrolls horizontally when there are many tabs. |
| ⬇️ | **Makes room automatically** | Moves a window that is flush with the menu bar down by 34 pt so the title bar is not covered. |
| 👻 | **Auto-hide** | Hides when you switch to another app and comes back when Office is in front again. |
| 🧭 | **Menu bar controls** | Status line, enable/disable the tab bar, Launch at Login, open Accessibility settings, refresh, and quit. No Dock icon. |
| 🌗 | **Light &amp; dark mode** | Uses the native macOS header material and follows the system appearance. |
| 🔒 | **Local only** | No network access, no analytics, no telemetry, no changes to Office documents. |

### Comparison

| | Native Office for Mac | Typical paid / closed-source tab utilities | **OfficeTabs for Mac** |
| --- | :---: | :---: | :---: |
| Browser-style tabs for open files | ❌ | ✅ | ✅ |
| Free | — | Usually paid | ✅ |
| Open source | ❌ | Usually ❌ | ✅ MIT |
| Native Swift / AppKit | — | Varies | ✅ |
| Runs as a separate app, no code injected into Office | — | Varies | ✅ |
| No network calls | — | Varies | ✅ |
| Excel, Word and PowerPoint | — | Varies | ✅ |

"Varies" means it depends on the specific product; check that product's own documentation.

### How it works

```mermaid
flowchart LR
    A["Excel / Word / PowerPoint<br/>windows"] -->|"macOS Accessibility API<br/>(AXUIElement)"| B["OfficeTabs<br/>reads titles, position,<br/>size, main / minimized state"]
    B --> C["Stable tab order<br/>per Office app"]
    B --> D{"Window too close<br/>to menu bar?"}
    D -->|"yes, not full screen"| E["Move window down 34 pt<br/>via Accessibility API"]
    D -->|"no"| F
    C --> F["Native NSPanel tab bar<br/>34 pt, floating"]
    E --> F
    F -->|"click tab"| G["Raise that window"]
    F -->|"click ×"| H["Press window's<br/>close button"]
    F -.->|"no network requests"| I["🔒 Local only"]
```

While an Office app is in front, OfficeTabs re-checks its windows about every 0.3 seconds and also refreshes when the frontmost app, Space, or screen layout changes.

### Quick start

**Requirements:** macOS 13 Ventura or later (Apple Silicon or Intel), Microsoft Office for Mac, and the Xcode Command Line Tools (`xcode-select --install`).

**1. Clone**

```bash
git clone https://github.com/askeyzhao-pixel/OfficeTabs-for-Mac.git
cd OfficeTabs-for-Mac
```

**2. Build and install**

```bash
bash build.sh
```

`build.sh` compiles for your Mac's architecture, installs to `/Applications/OfficeTabs.app`, signs it ad hoc, and launches it. To compile only, run `bash build.sh --compile-only` (output: `build/OfficeTabs`).

**3. Grant Accessibility permission**

> [!IMPORTANT]
> OfficeTabs needs **Accessibility** permission to list, raise, close, and reposition Office windows. Without it, the tab bar does not appear.

1. Open **System Settings → Privacy &amp; Security → Accessibility**. You can also choose **打开辅助功能设置…** (Open Accessibility Settings…) from the OfficeTabs menu bar icon.
2. If OfficeTabs is not listed, click **+**, choose `/Applications/OfficeTabs.app`, and turn it on.
3. Switch to Excel, Word, or PowerPoint. The tab bar appears above the window.

> [!TIP]
> After rebuilding from source, the ad-hoc signature changes and macOS may no longer honor the old permission. If the tab bar stops appearing, select OfficeTabs in the Accessibility list, click **−** to remove it, click **+** to add `/Applications/OfficeTabs.app` again, turn it on, and relaunch OfficeTabs.

The build is ad-hoc signed and not notarized by Apple. Building it yourself from source is unaffected.

### Usage

- Open Excel, Word, or PowerPoint and bring it to the front. The tab bar appears above the active window.
- Click a tab to switch files. Click the `×` on a tab to close that file.
- Menu bar icon (its menu items are in Chinese):

| Menu item | Meaning |
| --- | --- |
| Status line | Shows whether Accessibility is granted and how many files are open |
| **启用标签栏** | Enable or disable the tab bar; disabling restores windows that were moved down |
| **开机自动启动** | Launch at Login |
| **打开辅助功能设置…** | Open Accessibility settings |
| **刷新标签栏** | Refresh the tab bar |
| **退出 OfficeTabs** | Quit OfficeTabs (`⌘Q` while the menu is open) |

<details>
<summary><b>FAQ</b></summary>

**Does it modify my files?**
No. It only reads window information and moves, raises, or closes windows through the Accessibility API. It never opens or writes Office documents.

**What happens in full screen?**
Full-screen windows cannot be moved, so the bar stays within the top of the screen and may overlap part of the window's top edge.

**What happens when a window is maximized?**
If the window is flush with the menu bar, OfficeTabs moves it down by 34 pt so the title bar stays visible.

**Is there a "+" button to create a new file?**
No. The bar only lists, switches, and closes windows that are already open.

**Are there keyboard shortcuts?**
OfficeTabs does not add its own shortcuts. Use the mouse to click tabs.

**I can't see the menu bar icon.**
On MacBooks with a notch, menu bar icons can be hidden behind the notch when the menu bar is crowded. Run `open -a OfficeTabs` to relaunch it.

</details>

<details>
<summary><b>Troubleshooting</b></summary>

- **Log file:** OfficeTabs writes a small local log to `~/Library/Logs/OfficeTabs.log` (launch, permission state `trusted=true/false`, and window-move records). The log includes window titles, which are file names.
  ```bash
  tail -n 50 ~/Library/Logs/OfficeTabs.log
  ```
- **Tab bar does not appear:** check that the log shows `trusted=true`. If it shows `trusted=false`, re-grant Accessibility as described above (remove with **−**, add again with **+**), then relaunch.
- **After a rebuild:** the ad-hoc signature changes, so re-grant Accessibility the same way.
- **Refresh:** choose **刷新标签栏** from the menu bar icon.

</details>

<details>
<summary><b>Architecture &amp; privacy</b></summary>

- One Swift source file, `Sources/OfficeTabs.swift`, using Cocoa (AppKit), ApplicationServices (Accessibility), and ServiceManagement (Launch at Login).
- The tab bar is an `NSPanel` with a visual-effect background, floating above other windows.
- The app is a menu bar agent (`LSUIElement`), bundle identifier `com.askey.OfficeTabs`, version 1.0.0.
- To identify windows consistently, it uses the private symbol `_AXUIElementGetWindow`, which several open-source window managers also use. If that fails, it falls back to matching Accessibility elements.
- No networking code, analytics, or telemetry. The only data written is the local log file.
- Office updates may change window behavior; adjustments may be needed.

</details>

### Project structure

```
OfficeTabs-for-Mac/
├── Sources/OfficeTabs.swift   # all source code
├── Info.plist                 # app metadata
├── build.sh                   # build & install script
├── assets/                    # README graphics (SVG)
├── README.md
└── LICENSE
```

---

<a id="简体中文"></a>

## 简体中文

**OfficeTabs for Mac** 是一个免费、开源的 **Mac 版 Excel / Word / PowerPoint 多标签页工具**，使用原生 Swift 编写，可作为 Mac 上 Office Tab 类工具的开源替代。Mac 版 Microsoft Office 不能像浏览器或 WPS 那样，把多个打开的文件以标签页形式放在一起。OfficeTabs 会在 Excel、Word 或 PowerPoint 处于前台时，在当前窗口正上方显示一排标签，每个标签对应一个已打开的文件，鼠标点一下即可切换。

它是独立运行的辅助程序：不向 Office 注入代码，不修改任何 Office 文件，也不发起任何网络请求。

### 屏幕布局

<div align="center">
  <img src="assets/window-layout.svg" alt="布局示意：系统菜单栏、34pt OfficeTabs 标签栏，以及下移 34pt 后完整露出红黄绿按钮、快速访问工具栏、工具栏和公式栏的 Office 窗口" width="100%" />
</div>

标签栏是一个独立的无边框悬浮窗口，高 34pt，与 Office 窗口左右对齐。如果非全屏的 Office 窗口顶得太靠近菜单栏，OfficeTabs 会把它向下挪 34pt（底部会超出屏幕时同时缩短高度），让红黄绿按钮、自动保存和快速访问工具栏完整露出来。停用标签栏或退出 OfficeTabs 时，会尽量把移动过的窗口还原。

> [!NOTE]
> **为什么标签栏在窗口最上方，而不是工具栏（Ribbon）和公式栏之间？**
> 工具栏和公式栏属于 Office 窗口内部界面，Mac 版 Office 没有提供让其他程序嵌入界面的方式；如果把悬浮标签栏放在两者之间，会盖住公式栏或表格内容。放在窗口正上方、并让窗口下移留出空间，可以保证 Office 的所有控件都可见、可点击。

### 支持的应用

| 应用 | 标识 | Bundle ID | 标签行为 |
| --- | :---: | --- | --- |
| Microsoft Excel | ![Excel](https://img.shields.io/badge/Excel-1D6F42?style=flat-square&logo=microsoftexcel&logoColor=white) | `com.microsoft.Excel` | 每个打开的工作簿一个标签，当前标签底部有绿色强调线 |
| Microsoft Word | ![Word](https://img.shields.io/badge/Word-185ABD?style=flat-square&logo=microsoftword&logoColor=white) | `com.microsoft.Word` | 每个打开的文档一个标签，当前标签底部有蓝色强调线 |
| Microsoft PowerPoint | ![PowerPoint](https://img.shields.io/badge/PowerPoint-D24726?style=flat-square&logo=microsoftpowerpoint&logoColor=white) | `com.microsoft.Powerpoint` | 每个打开的演示文稿一个标签，当前标签底部有橙色强调线 |

三个应用各自维护自己的标签顺序，标签栏显示当前在前台的那个应用的文件。

### 功能亮点

| | 功能 | 说明 |
| :---: | --- | --- |
| 🗂️ | **点击切换** | 点击标签把对应窗口切到最前；如果窗口已最小化，会先取消最小化。 |
| ✕ | **安全关闭** | 标签上的 `×` 相当于按下该窗口自己的关闭按钮，有未保存内容时 Office 会弹出原生的「是否保存」提示。 |
| ↔️ | **顺序稳定** | 标签按文件首次出现的顺序排列，切换文件时不会重新排序。 |
| 📐 | **跟随窗口** | 拖动或缩放窗口时标签栏跟随对齐；标签很多时可以横向滚动。 |
| ⬇️ | **自动让位** | 窗口顶到菜单栏下方时，自动下移 34pt，不遮挡标题栏。 |
| 👻 | **自动隐藏** | 切换到其他应用时隐藏，回到 Office 时重新出现。 |
| 🧭 | **菜单栏控制** | 状态行、启用/停用标签栏、开机自动启动、打开辅助功能设置、刷新和退出。没有 Dock 图标。 |
| 🌗 | **浅色 / 深色模式** | 使用 macOS 原生材质，跟随系统外观。 |
| 🔒 | **仅本地运行** | 不联网、无统计、无遥测，不修改 Office 文档。 |

### 对比

| | Mac 版 Office 原生 | 常见付费 / 闭源标签工具 | **OfficeTabs for Mac** |
| --- | :---: | :---: | :---: |
| 浏览器式文件标签 | ❌ | ✅ | ✅ |
| 免费 | — | 通常收费 | ✅ |
| 开源 | ❌ | 通常 ❌ | ✅ MIT |
| 原生 Swift / AppKit | — | 视产品而定 | ✅ |
| 独立程序运行，不向 Office 注入代码 | — | 视产品而定 | ✅ |
| 无网络请求 | — | 视产品而定 | ✅ |
| 支持 Excel、Word、PowerPoint | — | 视产品而定 | ✅ |

「视产品而定」表示取决于具体产品，请以该产品自己的说明为准。

### 工作原理

```mermaid
flowchart LR
    A["Excel / Word / PowerPoint<br/>窗口"] -->|"macOS 辅助功能接口<br/>(AXUIElement)"| B["OfficeTabs<br/>读取标题、位置、大小、<br/>主窗口 / 最小化状态"]
    B --> C["每个 Office 应用<br/>稳定的标签顺序"]
    B --> D{"窗口是否太靠近<br/>菜单栏？"}
    D -->|"是，且非全屏"| E["通过辅助功能接口<br/>把窗口下移 34pt"]
    D -->|"否"| F
    C --> F["原生 NSPanel 标签栏<br/>34pt 悬浮"]
    E --> F
    F -->|"点击标签"| G["把对应窗口切到最前"]
    F -->|"点击 ×"| H["按下该窗口的<br/>关闭按钮"]
    F -.->|"无网络请求"| I["🔒 仅本地运行"]
```

Office 应用在前台时，OfficeTabs 大约每 0.3 秒检查一次窗口；前台应用、桌面空间或屏幕布局变化时也会刷新。

### 快速开始

**系统要求：** macOS 13 Ventura 或更高版本（Apple Silicon 或 Intel），已安装 Microsoft Office for Mac，以及 Xcode 命令行工具（`xcode-select --install`）。

**1. 克隆仓库**

```bash
git clone https://github.com/askeyzhao-pixel/OfficeTabs-for-Mac.git
cd OfficeTabs-for-Mac
```

**2. 编译并安装**

```bash
bash build.sh
```

`build.sh` 会按本机架构编译，安装到 `/Applications/OfficeTabs.app`，进行本地临时签名（ad-hoc）并启动。如果只想编译、不安装，运行 `bash build.sh --compile-only`（产物在 `build/OfficeTabs`）。

**3. 授予辅助功能权限**

> [!IMPORTANT]
> OfficeTabs 需要「辅助功能」权限来读取、切换、关闭和调整 Office 窗口。没有授权时，标签栏不会出现。

1. 打开 **系统设置 → 隐私与安全性 → 辅助功能**，也可以从菜单栏 OfficeTabs 图标选择 **打开辅助功能设置…**。
2. 如果列表里没有 OfficeTabs，点 **「+」**，选择 `/Applications/OfficeTabs.app` 并打开开关。
3. 切换到 Excel、Word 或 PowerPoint，窗口上方会出现标签栏。

> [!TIP]
> 从源码重新编译后，临时签名会变化，旧的授权可能失效。如果标签栏不再出现，在辅助功能列表中选中 OfficeTabs，点 **「−」** 删除，再点 **「+」** 重新添加 `/Applications/OfficeTabs.app` 并打开开关，然后重新启动 OfficeTabs。

程序使用本地临时签名，未经 Apple 公证。自己从源码编译不受影响。

### 使用方法

- 打开 Excel、Word 或 PowerPoint 并切到前台，当前窗口上方会出现标签栏。
- 点击标签切换文件；点击标签上的 `×` 关闭该文件。
- 菜单栏图标菜单：

| 菜单项 | 作用 |
| --- | --- |
| 状态行 | 显示是否已授权辅助功能，以及打开了多少个文件 |
| **启用标签栏** | 开关标签栏；停用时会还原被下移的窗口 |
| **开机自动启动** | 登录 macOS 后自动运行 |
| **打开辅助功能设置…** | 打开辅助功能设置 |
| **刷新标签栏** | 重新检测并刷新 |
| **退出 OfficeTabs** | 退出（菜单打开时可用 `⌘Q`） |

<details>
<summary><b>常见问题</b></summary>

**会修改我的文件吗？**
不会。它只通过辅助功能接口读取窗口信息，以及移动、切换或关闭窗口，不会打开或写入任何 Office 文档。

**全屏模式下会怎样？**
全屏窗口不能被移动，标签栏会保持在屏幕顶部范围内，可能会覆盖窗口顶部的一部分。

**窗口最大化时会怎样？**
如果窗口顶到菜单栏下方，OfficeTabs 会把它向下挪 34pt，让标题栏保持可见。

**有「+」按钮新建文件吗？**
没有。标签栏只列出、切换和关闭已经打开的窗口。

**有快捷键吗？**
OfficeTabs 没有添加自己的快捷键，用鼠标点击标签即可。

**看不到菜单栏图标？**
在带刘海的 MacBook 上，菜单栏图标较多时可能被刘海挡住。可以运行 `open -a OfficeTabs` 重新打开。

</details>

<details>
<summary><b>故障排查</b></summary>

- **日志文件：** OfficeTabs 会在 `~/Library/Logs/OfficeTabs.log` 写入少量本地日志（启动、权限状态 `trusted=true/false`、窗口下移记录）。日志中包含窗口标题，也就是文件名。
  ```bash
  tail -n 50 ~/Library/Logs/OfficeTabs.log
  ```
- **标签栏不出现：** 查看日志是否为 `trusted=true`。如果是 `trusted=false`，按上文重新授权（先用「−」删除，再用「+」添加），然后重新启动。
- **重新编译之后：** 临时签名会变化，请按同样方法重新授权。
- **刷新：** 在菜单栏图标中选择 **刷新标签栏**。

</details>

<details>
<summary><b>架构与隐私</b></summary>

- 全部源码在一个 Swift 文件 `Sources/OfficeTabs.swift` 中，使用 Cocoa（AppKit）、ApplicationServices（辅助功能）和 ServiceManagement（开机自动启动）。
- 标签栏是带毛玻璃背景的 `NSPanel`，悬浮在其他窗口之上。
- 程序是菜单栏代理应用（`LSUIElement`），Bundle ID 为 `com.askey.OfficeTabs`，版本 1.0.0。
- 为了稳定识别窗口，使用了未公开符号 `_AXUIElementGetWindow`，一些开源窗口管理工具也在使用；失败时会退回到按辅助功能元素匹配。
- 没有任何联网代码、统计或遥测，唯一写入的数据是本地日志文件。
- Office 更新后窗口行为如有变化，可能需要相应调整。

</details>

### 项目结构

```
OfficeTabs-for-Mac/
├── Sources/OfficeTabs.swift   # 全部源码
├── Info.plist                 # 应用信息
├── build.sh                   # 编译并安装脚本
├── assets/                    # README 配图（SVG）
├── README.md
└── LICENSE
```

---

<div align="center">

Released under the [MIT License](LICENSE) · 基于 [MIT 许可证](LICENSE) 开源

If OfficeTabs for Mac helps you, please consider giving it a ⭐ on GitHub.
如果这个工具对你有帮助，欢迎在 GitHub 上点个 ⭐ Star 支持一下。

</div>
