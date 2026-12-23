import XCTest

/// Checks the test cases with Apple's automated audit and with VoiceOver, before and after the changing cases are tapped.
/// Prints CASES<TAB>kind<TAB>details lines, read by ios.sh.
final class CasesUITests: XCTestCase {
    @MainActor func testCases() throws {
        let voiceOver = XCUIDevice.shared.voiceOverService
        defer { try? voiceOver.disable() }
        if voiceOver.isEnabled { try voiceOver.disable() }
        let app = XCUIApplication()
        app.launchEnvironment["INCREASE"] = "1"
        app.launch()
        sleep(2)
        app.launchEnvironment["INCREASE"] = "0"
        app.launch()
        sleep(2)
        try app.performAccessibilityAudit { issue in
            self.emit("audit", "\(issue.auditType.rawValue)\t\(issue.element?.identifier ?? "")\t\(issue.compactDescription)")
            return true
        }
        emit("audit", "done")
        try walk("before", app)
        for n in [4, 7, 8, 9, 10, 11, 12] {
            app.descendants(matching: .any)["case\(n)"].firstMatch.tap()
            usleep(400_000)
        }
        try walk("after", app)
    }

    @MainActor private func walk(_ when: String, _ app: XCUIApplication) throws {
        let voiceOver = XCUIDevice.shared.voiceOverService
        try voiceOver.enable()
        sleep(3)
        emit(when, try voiceOver.currentSpeech().utterance)
        for _ in 0..<60 {
            let said = try voiceOver.moveForward().utterance
            emit(when, said)
            if said.contains("End of list") { break }
        }
        try voiceOver.disable()
        sleep(1)
    }
    private func emit(_ kind: String, _ s: String) { print("CASES\t\(kind)\t\(s.replacingOccurrences(of: "\n", with: " "))") }
}
