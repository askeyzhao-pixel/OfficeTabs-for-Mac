import Cocoa
import ApplicationServices
import ServiceManagement

// MARK: - Private API: AXUIElement -> CGWindowID (stable window identity)

@_silgen_name("_AXUIElementGetWindow")
func _AXUIElementGetWindow(_ element: AXUIElement, _ windowID: inout CGWindowID) -> AXError

let barHeight: CGFloat = 34

// MARK: - Lightweight localization: follow the macOS preferred language (Simplified Chinese vs English)

let isChineseUI: Bool = Locale.preferredLanguages.first?.lowercased().hasPrefix("zh") == true

/// Returns the Simplified Chinese string on Chinese systems, otherwise the English string.
func L(_ zh: String, _ en: String) -> String { isChineseUI ? zh : en }

func hexColor(_ hex: UInt32) -> NSColor {
    NSColor(calibratedRed: CGFloat((hex >> 16) & 0xFF) / 255.0,
            green: CGFloat((hex >> 8) & 0xFF) / 255.0,
            blue: CGFloat(hex & 0xFF) / 255.0, alpha: 1.0)
}

struct OfficeApp {
    let bundleID: String
    let name: String
    let accent: NSColor
    let unit: String   // 工作簿 / 文档 / 演示文稿
}

let officeApps: [OfficeApp] = [
    OfficeApp(bundleID: "com.microsoft.Excel", name: "Excel", accent: hexColor(0x107C41), unit: L("个工作簿", "workbook(s)")),
    OfficeApp(bundleID: "com.microsoft.Word", name: "Word", accent: hexColor(0x185ABD), unit: L("个文档", "document(s)")),
    OfficeApp(bundleID: "com.microsoft.Powerpoint", name: "PowerPoint", accent: hexColor(0xC43E1C), unit: L("个演示文稿", "presentation(s)")),
]

func officeApp(for bundleID: String?) -> OfficeApp? {
    guard let b = bundleID else { return nil }
    return officeApps.first { $0.bundleID == b }
}

func log(_ s: String) {
    let line = "\(ISO8601DateFormatter().string(from: Date())) \(s)\n"
    let path = NSHomeDirectory() + "/Library/Logs/OfficeTabs.log"
    if let h = FileHandle(forWritingAtPath: path) {
        h.seekToEndOfFile(); h.write(line.data(using: .utf8)!); h.closeFile()
    } else {
        try? line.write(toFile: path, atomically: true, encoding: .utf8)
    }
}

// MARK: - Model

struct DocWindow {
    let key: String
    let element: AXUIElement
    let title: String
    let minimized: Bool
    let isMain: Bool
    let fullScreen: Bool
    let axFrame: CGRect?   // AX coords: origin top-left of primary display
}

// MARK: - Office window reader (Accessibility), one per Office app so tab order stays stable per app

final class OfficeReader {
    let app: OfficeApp
    private var order: [String] = []
    private var fallbackIDs: [(AXUIElement, String)] = []
    private var fallbackCounter = 0

    init(app: OfficeApp) { self.app = app }

    static func isTrusted(prompt: Bool = false) -> Bool {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt] as CFDictionary
        return AXIsProcessTrustedWithOptions(opts)
    }

    func runningApp() -> NSRunningApplication? {
        NSRunningApplication.runningApplications(withBundleIdentifier: app.bundleID).first
    }

    private func attr(_ el: AXUIElement, _ name: String) -> CFTypeRef? {
        var v: CFTypeRef?
        let e = AXUIElementCopyAttributeValue(el, name as CFString, &v)
        return e == .success ? v : nil
    }

    private func stringAttr(_ el: AXUIElement, _ name: String) -> String? { attr(el, name) as? String }
    private func boolAttr(_ el: AXUIElement, _ name: String) -> Bool { (attr(el, name) as? Bool) ?? false }

    private func frame(_ el: AXUIElement) -> CGRect? {
        guard let p = attr(el, kAXPositionAttribute), let s = attr(el, kAXSizeAttribute),
              CFGetTypeID(p) == AXValueGetTypeID(), CFGetTypeID(s) == AXValueGetTypeID() else { return nil }
        var pt = CGPoint.zero, sz = CGSize.zero
        AXValueGetValue(p as! AXValue, .cgPoint, &pt)
        AXValueGetValue(s as! AXValue, .cgSize, &sz)
        return CGRect(origin: pt, size: sz)
    }

    private func key(for el: AXUIElement) -> String {
        var wid: CGWindowID = 0
        if _AXUIElementGetWindow(el, &wid) == .success && wid != 0 { return "w\(wid)" }
        if let hit = fallbackIDs.first(where: { CFEqual($0.0, el) }) { return hit.1 }
        fallbackCounter += 1
        let k = "f\(fallbackCounter)"
        fallbackIDs.append((el, k))
        return k
    }

    /// Returns document windows in stable insertion order.
    func read() -> [DocWindow] {
        guard let ra = runningApp() else { order = []; fallbackIDs = []; return [] }
        let appEl = AXUIElementCreateApplication(ra.processIdentifier)
        AXUIElementSetMessagingTimeout(appEl, 1.0)
        guard let wins = attr(appEl, kAXWindowsAttribute) as? [AXUIElement] else { return [] }
        let mainWin = attr(appEl, kAXMainWindowAttribute).map { $0 as! AXUIElement }

        var found: [String: DocWindow] = [:]
        var seenOrder: [String] = []
        for w in wins {
            guard stringAttr(w, kAXRoleAttribute) == (kAXWindowRole as String) else { continue }
            guard stringAttr(w, kAXSubroleAttribute) == (kAXStandardWindowSubrole as String) else { continue }
            let title = (stringAttr(w, kAXTitleAttribute) ?? "").trimmingCharacters(in: .whitespaces)
            if title.isEmpty { continue }
            let minimized = boolAttr(w, kAXMinimizedAttribute)
            let f = frame(w)
            if !minimized, let f = f, (f.width <= 200 || f.height <= 150) { continue }
            let k = key(for: w)
            if found[k] != nil { continue }
            let isMain = mainWin.map { CFEqual($0, w) } ?? false
            let fullScreen = boolAttr(w, "AXFullScreen")
            found[k] = DocWindow(key: k, element: w, title: title, minimized: minimized, isMain: isMain, fullScreen: fullScreen, axFrame: f)
            seenOrder.append(k)
        }
        order = order.filter { found[$0] != nil }
        for k in seenOrder where !order.contains(k) { order.append(k) }
        fallbackIDs = fallbackIDs.filter { found[$0.1] != nil }
        return order.compactMap { found[$0] }
    }

    func activate(_ d: DocWindow) {
        if d.minimized {
            AXUIElementSetAttributeValue(d.element, kAXMinimizedAttribute as CFString, kCFBooleanFalse)
        }
        AXUIElementSetAttributeValue(d.element, kAXMainAttribute as CFString, kCFBooleanTrue)
        AXUIElementPerformAction(d.element, kAXRaiseAction as CFString)
        runningApp()?.activate(options: [.activateIgnoringOtherApps])
    }


    /// Screen whose AX-coordinate rect contains the window center, plus that screen's visible area in AX coords.
    static func screenInfo(for ax: CGRect) -> (screen: NSScreen, visibleTopAX: CGFloat, visibleBottomAX: CGFloat)? {
        guard let primary = NSScreen.screens.first else { return nil }
        let primaryHeight = primary.frame.height
        let appKitRect = CGRect(x: ax.origin.x, y: primaryHeight - ax.origin.y - ax.height, width: ax.width, height: ax.height)
        let center = CGPoint(x: appKitRect.midX, y: appKitRect.midY)
        let screen = NSScreen.screens.first(where: { $0.frame.contains(center) })
            ?? NSScreen.screens.max(by: { a, b in
                a.frame.intersection(appKitRect).area < b.frame.intersection(appKitRect).area })
            ?? primary
        let vf = screen.visibleFrame
        return (screen, primaryHeight - vf.maxY, primaryHeight - vf.minY)
    }

    private var lastNudge: [String: Date] = [:]
    private var nudged: [String: (el: AXUIElement, origPos: CGPoint, origSize: CGSize, newPos: CGPoint, newSize: CGSize)] = [:]

    private func setPoint(_ el: AXUIElement, _ p: CGPoint) {
        var p = p
        if let v = AXValueCreate(.cgPoint, &p) { AXUIElementSetAttributeValue(el, kAXPositionAttribute as CFString, v) }
    }
    private func setSize(_ el: AXUIElement, _ s: CGSize) {
        var s = s
        if let v = AXValueCreate(.cgSize, &s) { AXUIElementSetAttributeValue(el, kAXSizeAttribute as CFString, v) }
    }

    /// True when two AX frames match within a small pixel tolerance (avoids AX float jitter).
    static func framesMatch(_ a: CGRect, _ b: CGRect, tolerance: CGFloat = 2) -> Bool {
        abs(a.origin.x - b.origin.x) <= tolerance
            && abs(a.origin.y - b.origin.y) <= tolerance
            && abs(a.width - b.width) <= tolerance
            && abs(a.height - b.height) <= tolerance
    }

    /// Whether this document window is eligible for Auto-Stack move/resize.
    /// Skips sheets/dialogs (already filtered by read()), minimized, and fullscreen windows.
    static func isStackable(_ d: DocWindow) -> Bool {
        !d.minimized && !d.fullScreen && d.axFrame != nil
    }

    /// Move and resize a single stackable window to `frame` (AX coordinates). Returns true if changed.
    @discardableResult
    func applyFrame(_ frame: CGRect, to d: DocWindow) -> Bool {
        guard OfficeReader.isStackable(d) else { return false }
        if let cur = d.axFrame ?? self.frame(d.element), OfficeReader.framesMatch(cur, frame) { return false }
        // Size then position — Office apps often clamp more reliably in that order.
        setSize(d.element, frame.size)
        setPoint(d.element, frame.origin)
        // Re-apply size after position; some Office builds adjust size when origin changes.
        setSize(d.element, frame.size)
        return true
    }

    /// Align every stackable document window to `frame`. Skips the optional `exceptKey` window.
    /// Returns how many windows were moved/resized.
    @discardableResult
    func alignWindows(_ docs: [DocWindow], to frame: CGRect, exceptKey: String? = nil) -> Int {
        var changed = 0
        for d in docs {
            if let exceptKey, d.key == exceptKey { continue }
            guard OfficeReader.isStackable(d) else { continue }
            if applyFrame(frame, to: d) {
                changed += 1
                log("auto-stack \(d.key) '\(d.title)' → x=\(frame.origin.x) y=\(frame.origin.y) w=\(frame.width) h=\(frame.height)")
            }
        }
        return changed
    }

    /// If a non-fullscreen Office window sits too high to leave room for the tab bar,
    /// push it down below the bar (and shrink it if its bottom would go off-screen).
    /// Returns true if the window was changed.
    func makeRoomIfNeeded(_ d: DocWindow) -> Bool {
        guard !d.fullScreen, !d.minimized, let ax = d.axFrame, let info = OfficeReader.screenInfo(for: ax) else { return false }
        let target = info.visibleTopAX + barHeight
        guard ax.origin.y < target - 1 else { return false }
        if NSEvent.pressedMouseButtons != 0 { return false }
        if let t = lastNudge[d.key], Date().timeIntervalSince(t) < 0.6 { return false }
        lastNudge[d.key] = Date()

        var newSize = ax.size
        if target + ax.height > info.visibleBottomAX + 1 {
            newSize.height = max(200, info.visibleBottomAX - target)
        }
        let newPos = CGPoint(x: ax.origin.x, y: target)
        if nudged[d.key] == nil {
            nudged[d.key] = (d.element, ax.origin, ax.size, newPos, newSize)
        }
        if newSize != ax.size { setSize(d.element, newSize) }
        setPoint(d.element, newPos)
        log("nudged \(d.key) '\(d.title)' from y=\(ax.origin.y) h=\(ax.height) to y=\(newPos.y) h=\(newSize.height)")
        return true
    }

    /// Best-effort restore of windows we moved, when the tab bar is disabled or the app quits.
    func restoreNudged() {
        for (_, n) in nudged {
            setPoint(n.el, n.origPos)
            setSize(n.el, n.origSize)
        }
        nudged.removeAll()
    }

    func currentFrame(_ d: DocWindow) -> CGRect? { frame(d.element) }

    /// Presses the window's own close button, so the Office app shows its native "Save?" prompt.
    func close(_ d: DocWindow) {
        guard let btn = attr(d.element, kAXCloseButtonAttribute) else { return }
        AXUIElementPerformAction(btn as! AXUIElement, kAXPressAction as CFString)
    }
}

// MARK: - Tab views

final class TabView: NSView {
    let key: String
    private let titleLabel = NSTextField(labelWithString: "")
    private let closeButton = NSButton()
    private let accentBar = NSView()
    private var hovering = false
    private var tracking: NSTrackingArea?
    var isActive = false { didSet { needsDisplay = true; updateStyle() } }
    var accent: NSColor = .controlAccentColor { didSet { accentBar.layer?.backgroundColor = accent.cgColor } }
    var onSelect: (() -> Void)?
    var onClose: (() -> Void)?

    static let maxTitleWidth: CGFloat = 180
    static let minWidth: CGFloat = 90

    init(key: String, title: String) {
        self.key = key
        super.init(frame: .zero)
        wantsLayer = true
        layer?.cornerRadius = 6
        toolTip = title

        titleLabel.stringValue = TabView.cleanTitle(title)
        titleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.font = NSFont.systemFont(ofSize: 12)
        titleLabel.textColor = .labelColor
        titleLabel.toolTip = title
        addSubview(titleLabel)

        closeButton.isBordered = false
        closeButton.bezelStyle = .inline
        closeButton.imagePosition = .imageOnly
        if let img = NSImage(systemSymbolName: "xmark", accessibilityDescription: L("关闭", "Close")) {
            closeButton.image = img.withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 9, weight: .semibold))
        } else {
            closeButton.title = "×"
        }
        closeButton.contentTintColor = .secondaryLabelColor
        closeButton.target = self
        closeButton.action = #selector(closeTapped)
        closeButton.toolTip = L("关闭此文件（如有未保存内容，Office 会询问是否保存）", "Close this file (if there are unsaved changes, Office will ask whether to save)")
        addSubview(closeButton)

        accentBar.wantsLayer = true
        accentBar.layer?.cornerRadius = 1
        addSubview(accentBar)
    }

    required init?(coder: NSCoder) { fatalError() }

    func setTitle(_ t: String) {
        toolTip = t
        titleLabel.toolTip = t
        titleLabel.stringValue = TabView.cleanTitle(t)
    }

    static func cleanTitle(_ t: String) -> String {
        for suffix in [" - Excel", " - Word", " - PowerPoint"] where t.hasSuffix(suffix) {
            return String(t.dropLast(suffix.count))
        }
        return t
    }

    static func preferredWidth(for title: String) -> CGFloat {
        let s = cleanTitle(title) as NSString
        let w = s.size(withAttributes: [.font: NSFont.systemFont(ofSize: 12, weight: .semibold)]).width
        return max(minWidth, min(maxTitleWidth, ceil(w)) + 14 + 22 + 8)
    }

    override func layout() {
        super.layout()
        let h = bounds.height
        closeButton.frame = CGRect(x: bounds.width - 22 - 4, y: (h - 18) / 2, width: 18, height: 18)
        titleLabel.frame = CGRect(x: 10, y: (h - 16) / 2, width: max(0, bounds.width - 10 - 26), height: 16)
        accentBar.frame = CGRect(x: 8, y: 1, width: max(0, bounds.width - 16), height: 2.5)
    }

    private func updateStyle() {
        titleLabel.font = NSFont.systemFont(ofSize: 12, weight: isActive ? .semibold : .regular)
        titleLabel.textColor = isActive ? .labelColor : .secondaryLabelColor
        accentBar.isHidden = !isActive
    }

    override func draw(_ dirtyRect: NSRect) {
        if isActive {
            NSColor.labelColor.withAlphaComponent(0.10).setFill()
            NSBezierPath(roundedRect: bounds, xRadius: 6, yRadius: 6).fill()
        } else if hovering {
            NSColor.labelColor.withAlphaComponent(0.05).setFill()
            NSBezierPath(roundedRect: bounds, xRadius: 6, yRadius: 6).fill()
        }
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let t = tracking { removeTrackingArea(t) }
        let t = NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self, userInfo: nil)
        addTrackingArea(t)
        tracking = t
    }

    override func mouseEntered(with event: NSEvent) { hovering = true; needsDisplay = true }
    override func mouseExited(with event: NSEvent) { hovering = false; needsDisplay = true }

    override func mouseDown(with event: NSEvent) { onSelect?() }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    @objc private func closeTapped() { onClose?() }
}

final class FlippedView: NSView { override var isFlipped: Bool { true } }

// MARK: - Tab bar panel

final class TabBarPanel: NSPanel {
    private let effect = NSVisualEffectView()
    private let scroll = NSScrollView()
    private let doc = FlippedView()
    private var tabs: [String: TabView] = [:]
    private var shownBundle: String?
    private let border = NSView()
    var onSelect: ((String) -> Void)?
    var onClose: ((String) -> Void)?

    init() {
        super.init(contentRect: CGRect(x: 0, y: 0, width: 400, height: barHeight),
                   styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isMovable = false
        hidesOnDeactivate = false
        backgroundColor = .clear
        isOpaque = false
        hasShadow = true
        isReleasedWhenClosed = false
        becomesKeyOnlyIfNeeded = true

        effect.material = .headerView
        effect.blendingMode = .behindWindow
        effect.state = .active
        effect.wantsLayer = true
        effect.layer?.cornerRadius = 8
        effect.layer?.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        effect.layer?.masksToBounds = true
        contentView = effect

        scroll.drawsBackground = false
        scroll.hasHorizontalScroller = false
        scroll.hasVerticalScroller = false
        scroll.horizontalScrollElasticity = .allowed
        scroll.verticalScrollElasticity = .none
        scroll.documentView = doc
        effect.addSubview(scroll)

        border.wantsLayer = true
        effect.addSubview(border)
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    override func layoutIfNeeded() { super.layoutIfNeeded(); layoutContent() }

    private func layoutContent() {
        let b = effect.bounds
        scroll.frame = b.insetBy(dx: 4, dy: 3)
        border.frame = CGRect(x: 0, y: 0, width: b.width, height: 0.5)
        let dark = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        border.layer?.backgroundColor = (dark ? NSColor.white.withAlphaComponent(0.15) : NSColor.black.withAlphaComponent(0.15)).cgColor
    }

    func update(docs: [DocWindow], activeKey: String?, app: OfficeApp) {
        if shownBundle != app.bundleID {
            // Switched Office app: drop old tabs so keys never collide across apps.
            for (_, t) in tabs { t.removeFromSuperview() }
            tabs.removeAll()
            shownBundle = app.bundleID
        }
        let keys = Set(docs.map { $0.key })
        for (k, t) in tabs where !keys.contains(k) { t.removeFromSuperview(); tabs[k] = nil }
        var x: CGFloat = 0
        let h = scroll.frame.height > 0 ? scroll.frame.height : barHeight - 6
        for d in docs {
            let tab: TabView
            if let existing = tabs[d.key] {
                tab = existing
                if tab.toolTip != d.title { tab.setTitle(d.title) }
            } else {
                tab = TabView(key: d.key, title: d.title)
                let k = d.key
                tab.onSelect = { [weak self] in self?.onSelect?(k) }
                tab.onClose = { [weak self] in self?.onClose?(k) }
                doc.addSubview(tab)
                tabs[d.key] = tab
            }
            tab.accent = app.accent
            let w = TabView.preferredWidth(for: d.title)
            tab.frame = CGRect(x: x, y: 0, width: w, height: h)
            tab.isActive = (d.key == activeKey)
            x += w + 2
        }
        doc.frame = CGRect(x: 0, y: 0, width: max(x, scroll.frame.width), height: h)
        if let a = activeKey, let t = tabs[a] { doc.scrollToVisible(t.frame.insetBy(dx: -8, dy: 0)) }
        layoutContent()
    }

    func show(frame: CGRect) {
        if self.frame != frame { setFrame(frame, display: true) }
        layoutContent()
        if !isVisible { orderFrontRegardless() }
    }

    func hide() { if isVisible { orderOut(nil) } }
}

// MARK: - App delegate

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private let statusLine = NSMenuItem(title: L("正在启动…", "Starting…"), action: nil, keyEquivalent: "")
    private let enableItem = NSMenuItem(title: L("启用标签栏", "Enable Tab Bar"), action: #selector(toggleEnabled), keyEquivalent: "")
    private let autoStackItem = NSMenuItem(title: L("自动叠合（单窗口）模式", "Auto-Stack (Single-Window) Mode"), action: #selector(toggleAutoStack), keyEquivalent: "")
    private let loginItem = NSMenuItem(title: L("开机自动启动", "Launch at Login"), action: #selector(toggleLogin), keyEquivalent: "")
    private let panel = TabBarPanel()
    private let readers: [String: OfficeReader] = Dictionary(uniqueKeysWithValues: officeApps.map { ($0.bundleID, OfficeReader(app: $0)) })
    private var timer: Timer?
    /// Office app currently shown / last shown (used when OfficeTabs itself is briefly frontmost).
    private var currentApp: OfficeApp?
    private var lastActiveKey: [String: String] = [:]
    private var statusText = L("正在启动…", "Starting…")

    /// Shared AX frame for Auto-Stack Mode, keyed by Office app bundle ID.
    private var stackFrame: [String: CGRect] = [:]
    /// Document-window keys already seen per Office app (used to distinguish Cmd+N / Finder opens from user move/resize).
    private var knownWindowKeys: [String: Set<String>] = [:]
    /// Last observed active-window frame while tracking settle after move/resize.
    private var lastSeenActiveFrame: [String: CGRect] = [:]
    /// When the active frame last started looking stable (for debounce).
    private var frameStableSince: [String: Date] = [:]
    /// How long the active frame must stay unchanged before we treat a move/resize as finished.
    private let stackSettleDelay: TimeInterval = 0.4

    private var enabled: Bool {
        get { UserDefaults.standard.object(forKey: "enabled") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "enabled") }
    }

    /// Auto-Stack (Single-Window) Mode: keep an Office app's document windows at one shared frame. Default ON.
    private var autoStack: Bool {
        get { UserDefaults.standard.object(forKey: "autoStack") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "autoStack") }
    }

    func applicationWillTerminate(_ notification: Notification) { readers.values.forEach { $0.restoreNudged() } }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupStatusItem()
        panel.onSelect = { [weak self] k in self?.selectTab(k) }
        panel.onClose = { [weak self] k in self?.closeTab(k) }

        let wsnc = NSWorkspace.shared.notificationCenter
        wsnc.addObserver(self, selector: #selector(refresh), name: NSWorkspace.didActivateApplicationNotification, object: nil)
        wsnc.addObserver(self, selector: #selector(refresh), name: NSWorkspace.didTerminateApplicationNotification, object: nil)
        wsnc.addObserver(self, selector: #selector(refresh), name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(refresh), name: NSApplication.didChangeScreenParametersNotification, object: nil)

        let trusted = OfficeReader.isTrusted(prompt: true)
        log("launch pid=\(ProcessInfo.processInfo.processIdentifier) trusted=\(trusted) enabled=\(enabled) autoStack=\(autoStack)")
        refresh()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let b = statusItem.button {
            var img: NSImage?
            for n in ["rectangle.topthird.inset.filled", "tablecells", "macwindow.on.rectangle"] {
                if let i = NSImage(systemSymbolName: n, accessibilityDescription: "OfficeTabs") { img = i; break }
            }
            if let img = img { img.isTemplate = true; b.image = img } else { b.title = "OT" }
            b.toolTip = "OfficeTabs"
        }
        let menu = NSMenu()
        menu.delegate = self
        statusLine.isEnabled = false
        menu.addItem(statusLine)
        menu.addItem(.separator())
        enableItem.target = self
        menu.addItem(enableItem)
        autoStackItem.target = self
        menu.addItem(autoStackItem)
        loginItem.target = self
        menu.addItem(loginItem)
        let ax = NSMenuItem(title: L("打开辅助功能设置…", "Open Accessibility Settings…"), action: #selector(openAccessibility), keyEquivalent: "")
        ax.target = self
        menu.addItem(ax)
        let restart = NSMenuItem(title: L("刷新标签栏", "Refresh Tab Bar"), action: #selector(restartBar), keyEquivalent: "")
        restart.target = self
        menu.addItem(restart)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: L("退出 OfficeTabs", "Quit OfficeTabs"), action: #selector(quitApp), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
        statusItem.menu = menu
        updateMenu()
    }

    func menuWillOpen(_ menu: NSMenu) { refresh(); updateMenu() }

    private func updateMenu() {
        enableItem.state = enabled ? .on : .off
        autoStackItem.state = autoStack ? .on : .off
        if #available(macOS 13.0, *) {
            loginItem.isEnabled = true
            loginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
        } else {
            loginItem.isEnabled = false
        }
        statusLine.title = statusText
    }

    private func computeStatus(front: OfficeApp?) {
        if !OfficeReader.isTrusted() { statusText = L("等待授予「辅助功能」权限", "Waiting for Accessibility permission"); return }
        if let a = front, let r = readers[a.bundleID] {
            let c = r.read().count
            statusText = c > 0 ? L("已连接 \(a.name)（\(c) \(a.unit)）", "Connected to \(a.name) (\(c) \(a.unit))") : L("\(a.name) 在前台，未检测到打开的窗口", "\(a.name) is in front, no open windows detected")
            return
        }
        let parts = officeApps.compactMap { a -> String? in
            guard let r = readers[a.bundleID], r.runningApp() != nil else { return nil }
            return "\(a.name) \(r.read().count)"
        }
        statusText = parts.isEmpty ? L("未检测到运行中的 Excel / Word / PowerPoint", "No running Excel / Word / PowerPoint detected") : L("Office 不在前台（已打开：", "Office is not in front (open: ") + parts.joined(separator: L("，", ", ")) + L("）", ")")
    }

    // MARK: actions

    @objc private func toggleEnabled() { enabled.toggle(); if !enabled { readers.values.forEach { $0.restoreNudged() } }; refresh(); updateMenu() }

    @objc private func toggleAutoStack() {
        autoStack.toggle()
        log("autoStack=\(autoStack)")
        if autoStack {
            // Turning ON: adopt the current active window's frame and stack others onto it immediately.
            forceAutoStack(preferExistingStack: false)
        } else {
            // Turning OFF: stop aligning so the user can place windows side-by-side freely.
            stackFrame.removeAll()
            knownWindowKeys.removeAll()
            lastSeenActiveFrame.removeAll()
            frameStableSince.removeAll()
        }
        refresh()
        updateMenu()
    }

    @objc private func toggleLogin() {
        if #available(macOS 13.0, *) {
            do {
                if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
                else { try SMAppService.mainApp.register() }
            } catch {
                log("login item error: \(error)")
                let a = NSAlert()
                a.messageText = L("无法更改开机自动启动", "Couldn't Change Launch at Login")
                a.informativeText = "\(error.localizedDescription)\n" + L("可在「系统设置 → 通用 → 登录项」中手动设置。", "You can set this manually in System Settings → General → Login Items.")
                a.runModal()
            }
        }
        updateMenu()
    }

    @objc private func openAccessibility() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func restartBar() { panel.hide(); refresh() }
    @objc private func quitApp() { NSApp.terminate(nil) }

    // MARK: frontmost

    /// The Office app whose windows the bar should show, or nil if a non-Office app is frontmost.
    private func relevantOfficeApp() -> OfficeApp? {
        guard let f = NSWorkspace.shared.frontmostApplication else { return nil }
        if let a = officeApp(for: f.bundleIdentifier) { currentApp = a; return a }
        if f.processIdentifier == ProcessInfo.processInfo.processIdentifier { return currentApp }
        return nil
    }

    private func setTimer(running: Bool) {
        if running && timer == nil {
            let t = Timer(timeInterval: 0.3, repeats: true) { [weak self] _ in self?.refresh() }
            t.tolerance = 0.05
            RunLoop.main.add(t, forMode: .common)
            timer = t
        } else if !running && timer != nil {
            timer?.invalidate(); timer = nil
        }
    }

    // MARK: positioning

    private func barFrame(for ax: CGRect, fullScreen: Bool) -> CGRect? {
        guard let primary = NSScreen.screens.first, let info = OfficeReader.screenInfo(for: ax) else { return nil }
        let screen = info.screen
        let primaryHeight = primary.frame.height
        let appKitTop = primaryHeight - ax.origin.y
        let vf = screen.visibleFrame
        var w = max(ax.width, 300)
        w = min(w, vf.width)
        var x = ax.origin.x
        if x + w > vf.maxX { x = vf.maxX - w }
        if x < vf.minX { x = vf.minX }
        var y = appKitTop
        // Full-screen windows cannot be moved, so keep the bar inside the screen there.
        if fullScreen && y + barHeight > vf.maxY { y = vf.maxY - barHeight }
        if y < vf.minY { y = vf.minY }
        return CGRect(x: x, y: y, width: w, height: barHeight)
    }

    // MARK: Auto-Stack (Single-Window) Mode

    /// Immediately stack the front Office app's document windows.
    /// - Parameter preferExistingStack: when true (tab switch), keep the shared stack frame so
    ///   switching tabs does not jump to wherever a background window was left.
    private func forceAutoStack(preferExistingStack: Bool) {
        guard autoStack, let app = relevantOfficeApp() ?? currentApp, let reader = readers[app.bundleID] else { return }
        let docs = reader.read()
        guard let active = docs.first(where: { $0.isMain && !$0.minimized && !$0.fullScreen })
            ?? docs.first(where: { !$0.minimized && !$0.fullScreen }),
              let activeFrame = active.axFrame ?? reader.currentFrame(active) else { return }

        let target: CGRect
        if preferExistingStack, let existing = stackFrame[app.bundleID] {
            target = existing
        } else {
            target = activeFrame
        }
        stackFrame[app.bundleID] = target
        knownWindowKeys[app.bundleID] = Set(docs.map(\.key))
        lastSeenActiveFrame[app.bundleID] = target
        frameStableSince[app.bundleID] = Date().addingTimeInterval(-stackSettleDelay)
        // Move the raised window onto the stack frame first, then the rest.
        reader.applyFrame(target, to: active)
        reader.alignWindows(docs, to: target, exceptKey: active.key)
    }

    /// Debounced sync during the normal refresh loop.
    /// - New windows (Cmd+N / Finder) snap onto the existing stack frame even when they become active
    ///   at a staggered offset — their frame must not replace `stackFrame`.
    /// - Only an already-known active window that the user moved/resized (and settled) updates `stackFrame`.
    /// - Avoids fighting the user while the mouse button is down (drag / resize).
    private func syncAutoStack(app: OfficeApp, reader: OfficeReader, docs: [DocWindow], active: DocWindow) {
        guard autoStack, OfficeReader.isStackable(active), let activeFrame = active.axFrame else { return }
        let bid = app.bundleID
        let currentKeys = Set(docs.map(\.key))
        var known = (knownWindowKeys[bid] ?? []).intersection(currentKeys)
        let newKeys = currentKeys.subtracting(known)
        let activeWasKnown = known.contains(active.key)

        if stackFrame[bid] == nil {
            // First eligible window: seed the shared rectangle immediately so new files can stack.
            stackFrame[bid] = activeFrame
            known = currentKeys
            knownWindowKeys[bid] = known
            lastSeenActiveFrame[bid] = activeFrame
            frameStableSince[bid] = Date().addingTimeInterval(-stackSettleDelay)
            reader.alignWindows(docs, to: activeFrame, exceptKey: active.key)
            return
        }

        guard let target = stackFrame[bid] else { return }

        // Brand-new document windows (including ones Excel/Word/PowerPoint activates at a staggered
        // offset): snap onto the existing stack frame and keep stackFrame unchanged.
        if !newKeys.isEmpty {
            for d in docs where newKeys.contains(d.key) {
                guard OfficeReader.isStackable(d) else { continue }
                reader.applyFrame(target, to: d)
                log("auto-stack new-window \(d.key) '\(d.title)' → stack frame")
            }
            known.formUnion(newKeys)
            knownWindowKeys[bid] = known
            if !activeWasKnown {
                // Active is the new staggered window — do not run settle/adopt on its offset frame.
                lastSeenActiveFrame[bid] = target
                frameStableSince[bid] = Date().addingTimeInterval(-stackSettleDelay)
                reader.alignWindows(docs, to: target, exceptKey: active.key)
                return
            }
        } else {
            knownWindowKeys[bid] = known
        }

        // Never move/resize siblings while the user is actively dragging or resizing a known window.
        if NSEvent.pressedMouseButtons != 0 {
            if activeWasKnown {
                lastSeenActiveFrame[bid] = activeFrame
                frameStableSince[bid] = Date()
            }
            return
        }

        // Only already-known windows may update the shared stack frame after a user move/resize.
        guard activeWasKnown else {
            reader.applyFrame(target, to: active)
            lastSeenActiveFrame[bid] = target
            frameStableSince[bid] = Date().addingTimeInterval(-stackSettleDelay)
            reader.alignWindows(docs, to: target, exceptKey: active.key)
            return
        }

        if let last = lastSeenActiveFrame[bid], OfficeReader.framesMatch(last, activeFrame) {
            // Frame unchanged — settle timer keeps running.
        } else {
            lastSeenActiveFrame[bid] = activeFrame
            frameStableSince[bid] = Date()
        }

        let settled = frameStableSince[bid].map { Date().timeIntervalSince($0) >= stackSettleDelay } ?? false

        if settled {
            // Known window move/resize finished: adopt as the new shared rectangle.
            stackFrame[bid] = activeFrame
        } else if !OfficeReader.framesMatch(target, activeFrame) {
            // Known active mid-settle — do not yank siblings onto the old frame.
            return
        }

        guard let finalTarget = stackFrame[bid] else { return }
        reader.alignWindows(docs, to: finalTarget, exceptKey: active.key)
    }

    // MARK: main refresh

    @objc private func refresh() {
        defer { updateMenu() }
        guard OfficeReader.isTrusted() else {
            panel.hide(); setTimer(running: false); computeStatus(front: nil)
            return
        }
        let front = relevantOfficeApp()
        computeStatus(front: front)
        setTimer(running: front != nil && enabled)
        guard enabled, let app = front, let reader = readers[app.bundleID] else { panel.hide(); return }

        var docs = reader.read()
        guard !docs.isEmpty else {
            knownWindowKeys[app.bundleID] = []
            panel.hide()
            return
        }

        var active = docs.first(where: { $0.isMain && !$0.minimized })
        if active == nil, let lk = lastActiveKey[app.bundleID] { active = docs.first(where: { $0.key == lk }) }
        if active == nil { active = docs.first(where: { !$0.minimized }) ?? docs.first }
        if let a = active, !a.minimized { lastActiveKey[app.bundleID] = a.key }

        guard var r = (active?.minimized == false ? active : nil) ?? docs.first(where: { !$0.minimized }) else { panel.hide(); return }
        if reader.makeRoomIfNeeded(r), let f = reader.currentFrame(r) {
            r = DocWindow(key: r.key, element: r.element, title: r.title, minimized: r.minimized, isMain: r.isMain, fullScreen: r.fullScreen, axFrame: f)
        }

        // Auto-Stack after make-room so the shared frame already clears the tab bar.
        if autoStack, !r.fullScreen, !r.minimized {
            syncAutoStack(app: app, reader: reader, docs: docs, active: r)
            // Re-read so the tab bar follows post-align frames (correct on multi-display setups).
            docs = reader.read()
            let activeKey = active?.key ?? r.key
            if let updated = docs.first(where: { $0.key == r.key }) {
                let f = updated.axFrame ?? reader.currentFrame(updated)
                r = DocWindow(key: updated.key, element: updated.element, title: updated.title,
                              minimized: updated.minimized, isMain: updated.isMain,
                              fullScreen: updated.fullScreen, axFrame: f)
            }
            active = docs.first(where: { $0.key == activeKey }) ?? active
        }

        guard let ax = r.axFrame, let frame = barFrame(for: ax, fullScreen: r.fullScreen) else { panel.hide(); return }

        panel.update(docs: docs, activeKey: active?.key, app: app)
        panel.show(frame: frame)
    }

    private func selectTab(_ k: String) {
        guard let app = currentApp, let reader = readers[app.bundleID] else { return }
        guard let d = reader.read().first(where: { $0.key == k }) else { refresh(); return }
        reader.activate(d)
        lastActiveKey[app.bundleID] = k
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            guard let self else { return }
            if self.autoStack {
                // Keep the shared rectangle: raise the tab, then snap it (and siblings) onto the stack frame.
                self.forceAutoStack(preferExistingStack: true)
            }
            self.refresh()
        }
    }

    private func closeTab(_ k: String) {
        guard let app = currentApp, let reader = readers[app.bundleID] else { return }
        guard let d = reader.read().first(where: { $0.key == k }) else { refresh(); return }
        reader.close(d)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in self?.refresh() }
    }
}

extension CGRect {
    var area: CGFloat { isNull ? 0 : width * height }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
