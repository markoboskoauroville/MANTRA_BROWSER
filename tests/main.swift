// The contract and the gate, tested on the runner before every build (tests/run.sh).
import Foundation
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
exit(fails == 0 ? 0 : 1)
