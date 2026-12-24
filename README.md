<div align="center">

<img src="./assets/hero-banner.svg" alt="OfficeTabs for Mac — free native tab bar for Microsoft Excel, Word and PowerPoint on macOS" width="100%" />

# OfficeTabs for Mac

**Browser-style / WPS-style file tabs for Microsoft Excel, Word &amp; PowerPoint on macOS**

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
  **English** · [简体中文](./README_ZH.md)
</p>

</div>

---


**OfficeTabs for Mac** is a free, open-source **Office Tab for Mac alternative** written in native Swift. Microsoft Office for Mac has no built-in way to show several open workbooks, documents, or presentations as tabs in one window. OfficeTabs adds **Excel tabs on macOS** (and the same for Word and PowerPoint): when Excel, Word, or PowerPoint is in front, a floating tab bar appears directly above the active window, and one click on a tab switches to that file.

It is an external helper app. It does not inject code into Office, does not modify Office files, and makes no network requests.

### How it sits on screen

<div align="center">
  <img src="./assets/window-layout.svg" alt="Layout: macOS menu bar, 34pt OfficeTabs bar, and the Office window nudged down so traffic lights, Quick Access Toolbar, Ribbon and Formula Bar stay visible" width="100%" />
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
| 📚 | **Auto-Stack (Single-Window) Mode** | When enabled (default), new document windows of the same Office app are aligned to the active window's position and size so files stack in place instead of scattering. Dragging or resizing the active window, or switching tabs, keeps the same app's document windows on that shared frame (debounced so it does not fight an in-progress drag). Turn it off to place two spreadsheets side by side. |
| 📐 | **Follows the window** | The bar tracks window moves and resizes, and scrolls horizontally when there are many tabs. |
| ⬇️ | **Makes room automatically** | Moves a window that is flush with the menu bar down by 34 pt so the title bar is not covered. |
| 👻 | **Auto-hide** | Hides when you switch to another app and comes back when Office is in front again. |
| 🧭 | **Menu bar controls** | Status line, enable/disable the tab bar, Auto-Stack Mode, Launch at Login, open Accessibility settings, refresh, and quit. No Dock icon. |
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
    D -->|"no"| S
    E --> S{"Auto-Stack Mode<br/>enabled?"}
    S -->|"yes"| T["Align sibling document<br/>windows to active frame"]
    S -->|"no"| F
    T --> F
    C --> F["Native NSPanel tab bar<br/>34 pt, floating"]
    F -->|"click tab"| G["Raise that window<br/>and re-stack if needed"]
    F -->|"click ×"| H["Press window's<br/>close button"]
    F -.->|"no network requests"| I["🔒 Local only"]
```

While an Office app is in front, OfficeTabs re-checks its windows about every 0.3 seconds and also refreshes when the frontmost app, Space, or screen layout changes. Auto-Stack Mode only moves standard document windows (not sheets, dialogs, popovers, minimized, or full-screen windows), and it waits until a drag or resize has settled before syncing siblings.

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

1. Open **System Settings → Privacy &amp; Security → Accessibility**. You can also choose **Open Accessibility Settings…** from the OfficeTabs menu bar icon.
2. If OfficeTabs is not listed, click **+**, choose `/Applications/OfficeTabs.app`, and turn it on.
3. Switch to Excel, Word, or PowerPoint. The tab bar appears above the window.

> [!TIP]
> After rebuilding from source, the ad-hoc signature changes and macOS may no longer honor the old permission. If the tab bar stops appearing, select OfficeTabs in the Accessibility list, click **−** to remove it, click **+** to add `/Applications/OfficeTabs.app` again, turn it on, and relaunch OfficeTabs.

The build is ad-hoc signed and not notarized by Apple. Building it yourself from source is unaffected.

### Usage

- Open Excel, Word, or PowerPoint and bring it to the front. The tab bar appears above the active window.
- Click a tab to switch files. Click the `×` on a tab to close that file.
- With **Auto-Stack (Single-Window) Mode** on (the default), newly opened workbooks, documents, or presentations of the same app appear stacked on the active window's position and size. Turn it off from the menu bar when you want two windows side by side; turn it back on to realign them immediately.
- Menu bar icon. The menu automatically follows the macOS system language and is shown in English or Simplified Chinese:

| Menu item | Meaning |
| --- | --- |
| Status line (first, non-clickable item) | Shows whether Accessibility is granted and how many files are open |
| **Enable Tab Bar** | Enable or disable the tab bar; disabling restores windows that were moved down |
| **Auto-Stack (Single-Window) Mode** | Keep the same Office app's document windows aligned to one shared frame (default on; persisted). Off lets you place windows freely; on again stacks them to the current active window |
| **Launch at Login** | Launch at Login |
| **Open Accessibility Settings…** | Open Accessibility settings |
| **Refresh Tab Bar** | Refresh the tab bar |
| **Quit OfficeTabs** | Quit OfficeTabs (`⌘Q` while the menu is open) |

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

**Can I view two Excel windows side by side?**
Yes. Turn off **Auto-Stack (Single-Window) Mode** in the menu bar. OfficeTabs stops aligning windows so you can place them freely. Turn the mode back on when you want them stacked again.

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
- **Refresh:** choose **Refresh Tab Bar** from the menu bar icon.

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
│   ├── hero-banner.svg        # English hero banner
│   ├── window-layout.svg      # English layout diagram
│   ├── hero-banner-zh.svg     # Chinese hero banner
│   └── window-layout-zh.svg   # Chinese layout diagram
├── README.md                  # English (default)
├── README_ZH.md
└── LICENSE
```

---

<div align="center">

Released under the [MIT License](LICENSE)

If OfficeTabs for Mac helps you, please consider giving it a ⭐ on GitHub.

**English** · [简体中文](./README_ZH.md)

</div>
