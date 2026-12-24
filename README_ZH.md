<div align="center">

<img src="./assets/hero-banner-zh.svg" alt="OfficeTabs for Mac — free native tab bar for Microsoft Excel, Word and PowerPoint on macOS" width="100%" />

# OfficeTabs for Mac

**像浏览器 / WPS 一样，给 Mac 版 Excel、Word、PowerPoint 加上一排文件标签页**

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

<p>
  [English](./README.md) · **简体中文**
</p>

</div>

---


**OfficeTabs for Mac** 是一个免费、开源的 **Mac 版 Excel / Word / PowerPoint 多标签页工具**，使用原生 Swift 编写，可作为 **Office Tab for Mac 开源替代**。Mac 版 Microsoft Office 不能像浏览器或 WPS 那样，把多个打开的文件以标签页形式放在一起。OfficeTabs 会在 Excel、Word 或 PowerPoint 处于前台时，在当前窗口正上方显示一排标签，每个标签对应一个已打开的文件，鼠标点一下即可切换。

它是独立运行的辅助程序：不向 Office 注入代码，不修改任何 Office 文件，也不发起任何网络请求。

### Mac 版 Excel 多标签页的屏幕布局

<div align="center">
  <img src="./assets/window-layout-zh.svg" alt="布局示意：系统菜单栏、34pt OfficeTabs 标签栏，以及下移 34pt 后完整露出红黄绿按钮、快速访问工具栏、工具栏和公式栏的 Office 窗口" width="100%" />
</div>

标签栏是一个独立的无边框悬浮窗口，高 34pt，与 Office 窗口左右对齐。如果非全屏的 Office 窗口顶得太靠近菜单栏，OfficeTabs 会把它向下挪 34pt（底部会超出屏幕时同时缩短高度），让红黄绿按钮、自动保存和快速访问工具栏完整露出来。停用标签栏或退出 OfficeTabs 时，会尽量把移动过的窗口还原。

> [!NOTE]
> **为什么标签栏在窗口最上方，而不是工具栏（Ribbon）和公式栏之间？**
> 工具栏和公式栏属于 Office 窗口内部界面，Mac 版 Office 没有提供让其他程序嵌入界面的方式；如果把悬浮标签栏放在两者之间，会盖住公式栏或表格内容。放在窗口正上方、并让窗口下移留出空间，可以保证 Office 的所有控件都可见、可点击。

### 支持的应用：Excel / Word / PowerPoint 标签栏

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
| 📚 | **自动叠合（单窗口）模式** | 默认开启。同一 Office 应用新打开的文档窗口会自动对齐到当前活动窗口的位置和大小，文件叠在一起而不是散落全屏。拖动/缩放活动窗口或通过标签切换时，会把同应用的文档窗口保持在该统一区域（带防抖，不会在拖动过程中抢鼠标）。关掉后即可并排查看两个表格。 |
| 📐 | **跟随窗口** | 拖动或缩放窗口时标签栏跟随对齐；标签很多时可以横向滚动。 |
| ⬇️ | **自动让位** | 窗口顶到菜单栏下方时，自动下移 34pt，不遮挡标题栏。 |
| 👻 | **自动隐藏** | 切换到其他应用时隐藏，回到 Office 时重新出现。 |
| 🧭 | **菜单栏控制** | 状态行、启用/停用标签栏、自动叠合（单窗口）模式、开机自动启动、打开辅助功能设置、刷新和退出。没有 Dock 图标。 |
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
    D -->|"否"| S
    E --> S{"自动叠合模式<br/>已开启？"}
    S -->|"是"| T["把同应用其他文档窗口<br/>对齐到活动窗口的位置和大小"]
    S -->|"否"| F
    T --> F
    C --> F["原生 NSPanel 标签栏<br/>34pt 悬浮"]
    F -->|"点击标签"| G["把对应窗口切到最前<br/>并按需重新叠合"]
    F -->|"点击 ×"| H["按下该窗口的<br/>关闭按钮"]
    F -.->|"无网络请求"| I["🔒 仅本地运行"]
```

Office 应用在前台时，OfficeTabs 大约每 0.3 秒检查一次窗口；前台应用、桌面空间或屏幕布局变化时也会刷新。自动叠合模式只会移动标准文档窗口（不会动工作表/对话框/弹出层、最小化或全屏窗口），并在拖动或缩放结束后再同步其他窗口。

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
- **自动叠合（单窗口）模式**默认开启：同一应用新打开的工作簿 / 文档 / 演示文稿会叠到当前活动窗口的位置和大小上。需要并排查看两个窗口时，从菜单栏关掉该模式；再打开时会立刻按当前活动窗口重新叠合。
- 菜单栏图标菜单（自动跟随 macOS 系统语言，显示为简体中文或英文）：

| 菜单项 | 作用 |
| --- | --- |
| 状态行 | 显示是否已授权辅助功能，以及打开了多少个文件 |
| **启用标签栏** | 开关标签栏；停用时会还原被下移的窗口 |
| **自动叠合（单窗口）模式** | 让同一 Office 应用的文档窗口对齐到统一的位置和大小（默认开启，会记住设置）。关闭后可自由并排摆放；重新开启时立即按当前活动窗口叠合 |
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

**可以并排查看两个 Excel 窗口吗？**
可以。在菜单栏中关闭 **自动叠合（单窗口）模式** 后，OfficeTabs 不再自动对齐窗口，你就可以自由摆放。需要再次叠合时打开该模式即可。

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
│   ├── hero-banner.svg        # 英文横幅
│   ├── window-layout.svg      # 英文布局示意图
│   ├── hero-banner-zh.svg     # 中文横幅
│   └── window-layout-zh.svg   # 中文布局示意图
├── README.md                  # English（默认首页）
├── README_ZH.md               # 简体中文
└── LICENSE
```

---

<div align="center">

基于 [MIT 许可证](LICENSE) 开源

如果这个工具对你有帮助，欢迎在 GitHub 上点个 ⭐ Star 支持一下。

[English](./README.md) · **简体中文**

</div>
