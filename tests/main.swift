// The contract and the gate, tested on the runner before every build (tests/run.sh).
import AppKit
var fails = 0
func t(_ n: String, _ ok: Bool) { print(ok ? "PASS" : "FAIL", n); if !ok { fails += 1 } }
func p(_ s: String) -> Page? { URL(string: s).flatMap(Contract.page) }
t("address and title", p("mantrabrowser://open?address=http%3A%2F%2F127.0.0.1%3A8865%2Fdashboard%23text&title=Vox%20to%20Txt") == Page(address: "http://127.0.0.1:8865/dashboard#text", title: "Vox to Txt"))
t("no title", p("mantrabrowser://open?address=http%3A%2F%2F127.0.0.1%3A1%2F") == Page(address: "http://127.0.0.1:1/", title: nil))
t("no address", p("mantrabrowser://open?title=x") == nil)
t("another word", p("mantrabrowser://quit?address=http%3A%2F%2F127.0.0.1%2F") == nil)
t("a foreign address", p("mantrabrowser://open?address=https%3A%2F%2Fexample.com") == nil)
for s in ["http://127.0.0.1/", "http://127.0.0.1:8865/dashboard?a=1#b"] { t("in: " + s, Contract.mayLoad(s)) }
for s in ["https://example.com/", "http://127.0.0.1.example.com/", "http://127.0.0.1@example.com/", "http://127.0.0.1\\@example.com/", "http://localhost:8865/",
          "file:///etc/hosts", "javascript:alert(1)", "data:text/html,x", "chrome://version", "http://192.168.1.2/", ""] { t("out: " + s, !Contract.mayLoad(s)) }
t("a web link goes out", Contract.isWeb("https://example.com") && !Contract.isWeb("file:///x"))
// Where the window opens (Screens.swift). The BenQ is the main screen (origin 0,0), the MacBook Pro stands right of it.
let benq = Screens.Screen(frame: NSRect(x: 0, y: 0, width: 2560, height: 1440), visible: NSRect(x: 0, y: 0, width: 2560, height: 1415), builtIn: false)
let mac = Screens.Screen(frame: NSRect(x: 2560, y: 200, width: 1512, height: 982), visible: NSRect(x: 2560, y: 270, width: 1512, height: 880), builtIn: true)
let fresh = NSRect(x: 0, y: 0, width: 940, height: 780)
for (order, two) in [("the BenQ first", [benq, mac]), ("the MacBook Pro first", [mac, benq])] {
    let f = Screens.frame(fresh, saved: false, on: two)
    t("\(order): no saved place, it opens inside the MacBook Pro screen, its size kept", mac.visible.contains(f) && f.size == fresh.size)
    for (what, his) in [("on the BenQ", NSRect(x: 800, y: 300, width: 940, height: 780)), ("on the MacBook Pro", NSRect(x: 2600, y: 300, width: 940, height: 780)),
                        ("over both screens", NSRect(x: 2200, y: 300, width: 940, height: 780)), ("half off the BenQ", NSRect(x: -500, y: -300, width: 940, height: 780)),
                        ("larger than the MacBook Pro screen", NSRect(x: 100, y: 100, width: 2000, height: 1200))] {
        t("\(order): his place \(what) is not touched", Screens.frame(his, saved: true, on: two) == his)
    }
}
t("a new window larger than the MacBook Pro screen is fitted into it",
    mac.visible.contains(Screens.frame(NSRect(x: 100, y: 100, width: 2000, height: 1200), saved: false, on: [benq, mac])))
t("lid closed: his place on the BenQ is not touched", Screens.frame(fresh, saved: true, on: [benq]) == fresh)
t("lid closed, no saved place: it opens on the screen that is left", benq.visible.contains(Screens.frame(fresh, saved: false, on: [benq])))
let gone = Screens.frame(NSRect(x: 5000, y: 300, width: 940, height: 780), saved: true, on: [benq, mac])
t("its screen is gone, right of both: the nearest one, the MacBook Pro", mac.visible.contains(gone) && gone.size == fresh.size)
t("its screen is gone, left of both: the nearest one, the BenQ", benq.visible.contains(Screens.frame(NSRect(x: -3000, y: 300, width: 940, height: 780), saved: true, on: [benq, mac])))
exit(fails == 0 ? 0 : 1)
