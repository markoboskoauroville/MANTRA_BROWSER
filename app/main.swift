// main.swift: Chromium (CEF) starts first on its own profile, then its message loop runs the app (as in Suno Desk).
import AppKit

let app = CEFApplication.shared
let profile = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    .appendingPathComponent("\(Bundle.main.bundleIdentifier ?? "community.auroville.mantrabrowser")/CEF").path
guard CEFRuntime.start(withCachePath: profile, userAgent: nil) else {
    NSLog("Mantra Browser: Chromium did not start")
    exit(1)
}
let appDelegate = AppDelegate()
app.delegate = appDelegate
app.setActivationPolicy(.regular)
CEFRuntime.runMessageLoop()
CEFRuntime.shutdown()
exit(0)
