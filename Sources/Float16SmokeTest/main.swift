import Foundation

print("Float16 IEEE smoke test")
print("OS: \(reportOS())  arch: \(reportArch())")
print("Float16: \(Float16.self) (\(MemoryLayout<Float16>.size) bytes)")
print("Float:   \(Float.self) (\(MemoryLayout<Float>.size) bytes)")
print()

var tests = SmokeTests()
let ok = tests.runAll()
tests.report()
print()
exit(ok ? EXIT_SUCCESS : EXIT_FAILURE)

private func reportOS() -> String {
    #if os(Linux)
    return "Linux"
    #elseif os(macOS)
    return "macOS"
    #else
    return "other"
    #endif
}

private func reportArch() -> String {
    #if arch(arm64)
    return "arm64"
    #elseif arch(x86_64)
    return "x86_64"
    #elseif arch(wasm32)
    return "wasm32"
    #else
    return "unknown"
    #endif
}
