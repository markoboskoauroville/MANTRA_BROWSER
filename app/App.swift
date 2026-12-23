// Mantra Browser (Mantra): the one bare window, on Chromium (CEF), in which our apps' settings pages open (Marko,
// 23.12.2026: "Use what's already built in engine CEF inside our own Swift app"). No address bar; gear and X upper right;
// size and place remembered; only pages of this Mac. How an app opens its page: Contract.swift.
import AppKit
import SwiftUI

let VERSION = 1
let APP_NAME = "Mantra Browser (Mantra)"

// Started from main.swift (Chromium needs its own start and message loop).
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, CEFWebViewDelegate {
    private var window: NSWindow!
    private var web: CEFWebView!
    private let note = NSTextField(labelWithString: "")
    private var asked: Page?                    // an open call that came before the window was there
    private var page = Page(address: "http://127.0.0.1:8865/dashboard", title: "Vox to Txt")
    private var failing = false, tries = 0, turn = 0

    func application(_ a: NSApplication, open urls: [URL]) {
        guard let p = urls.compactMap(Contract.page).last else { NSSound.beep(); return }
        if window == nil { asked = p } else { show(p) }
    }

    func applicationDidFinishLaunching(_ n: Notification) {
        build(); buildMenu()
        let d = UserDefaults.standard
        if let a = d.string(forKey: "address"), Contract.isLocal(a) { page = Page(address: a, title: d.string(forKey: "title")) }
        show(asked ?? page)
        Updater.checkAtStart()
    }

    private func build() {
        let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1100, height: 760),
                         styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        w.isReleasedWhenClosed = false
        w.appearance = NSAppearance(named: .darkAqua)
        w.backgroundColor = NSColor(red: 0x14 / 255, green: 0x12 / 255, blue: 0x10 / 255, alpha: 1)
        w.titlebarAppearsTransparent = true
        w.minSize = NSSize(width: 420, height: 320)
        w.delegate = self
        if !w.setFrameUsingName("MantraBrowser") { w.center() }
        w.setFrameAutosaveName("MantraBrowser")

        let corner = NSTitlebarAccessoryViewController()
        corner.layoutAttribute = .trailing
        let h = NSHostingView(rootView: HStack(spacing: 2) {
            GearButton {
                Text("Mantra Browser v\(VERSION)").font(.system(size: 12))
                Text(CEFRuntime.versionString).font(.system(size: 11)).foregroundColor(.secondary)
                Button("Check for updates") { Updater.checkAtStart(delay: 0, manual: true) }
            }
            QuitX()
        }.padding(.trailing, 8))
        h.frame.size = h.fittingSize
        corner.view = h
        w.addTitlebarAccessoryViewController(corner)

        let c = w.contentView!
        web = CEFWebView(frame: c.bounds)
        web.autoresizingMask = [.width, .height]
        web.delegate = self
        c.addSubview(web)
        note.textColor = .secondaryLabelColor; note.font = .systemFont(ofSize: 13); note.alignment = .center
        note.translatesAutoresizingMaskIntoConstraints = false; note.isHidden = true
        c.addSubview(note)
        NSLayoutConstraint.activate([note.centerXAnchor.constraint(equalTo: c.centerXAnchor), note.centerYAnchor.constraint(equalTo: c.centerYAnchor)])
        window = w
    }

    private func show(_ p: Page) {
        page = p; tries = 0; turn += 1
        let d = UserDefaults.standard
        d.set(p.address, forKey: "address"); d.set(p.title, forKey: "title")
        window.title = p.title ?? "Settings"
        Screens.place(window)
        window.makeKeyAndOrderFront(nil)
        web.load(p.address)
    }

    @objc func reload() { show(page) }

    // MARK: Chromium

    func cefWebView(_ v: CEFWebView, mayOpenURL url: String, newWindow: Bool, userGesture: Bool) -> Bool {
        if !newWindow && Contract.mayLoad(url) { return true }
        if userGesture, Contract.isWeb(url), let u = URL(string: url) { NSWorkspace.shared.open(u) }
        return false
    }

    func cefWebView(_ v: CEFWebView, didChangeTitle t: String) { if page.title == nil && !failing && !t.isEmpty { window.title = t } }

    func cefWebViewLoadingStateChanged(_ v: CEFWebView) { if v.isLoading { failing = false } }

    func cefWebView(_ v: CEFWebView, didFinishLoadWithStatus s: Int) {
        guard !failing else { return }
        tries = 0; note.isHidden = true; web.isHidden = false
    }

    /// The app behind the page may still be starting: six tries, two seconds apart, then it is said and left alone.
    func cefWebView(_ v: CEFWebView, didFailLoadURL u: String, code: Int, text: String) {
        failing = true; tries += 1
        let name = page.title ?? "The app"
        note.stringValue = tries < 6 ? "\(name) does not answer yet, trying again" : "\(name) is not running. Start it, then press ⌘R."
        note.isHidden = false; web.isHidden = true
        guard tries < 6 else { return }
        let mine = turn
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self, self.turn == mine else { return }
            self.web.load(self.page.address)
        }
    }

    // MARK: the window

    /// Chromium closes its page first, then the window goes, and with it the app: no process stays.
    func windowShouldClose(_ s: NSWindow) -> Bool { web.tryClose() }
    func applicationShouldTerminateAfterLastWindowClosed(_ s: NSApplication) -> Bool { true }

    private func buildMenu() {
        let bar = NSMenu()
        func menu(_ title: String, _ items: [(String, Selector, String)]) {
            let i = NSMenuItem(), m = NSMenu(title: title)
            for (t, s, k) in items { m.addItem(withTitle: t, action: s, keyEquivalent: k) }
            i.submenu = m; bar.addItem(i)
        }
        menu(APP_NAME, [("Quit Mantra Browser", #selector(NSApplication.terminate(_:)), "q")])
        menu("Edit", [("Undo", Selector(("undo:")), "z"), ("Redo", Selector(("redo:")), "Z"), ("Cut", #selector(NSText.cut(_:)), "x"),
                      ("Copy", #selector(NSText.copy(_:)), "c"), ("Paste", #selector(NSText.paste(_:)), "v"), ("Select All", #selector(NSText.selectAll(_:)), "a")])
        menu("Window", [("Reload", #selector(reload), "r"), ("Close", #selector(NSWindow.performClose(_:)), "w"), ("Minimize", #selector(NSWindow.performMiniaturize(_:)), "m")])
        NSApp.mainMenu = bar
    }
}
