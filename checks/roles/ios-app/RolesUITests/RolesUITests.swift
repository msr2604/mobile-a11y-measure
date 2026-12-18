import XCTest

/// Walks the Roles app with VoiceOver and prints what it says, one line per swipe:
///   VOROLE<TAB>step<TAB>speech      (step is "start", "top", a number, or "3+" for a late hint)
/// Uses Apple's VoiceOver automation (XCUIDevice.shared.voiceOverService, Xcode 27+),
/// which only works inside a UI test. It can move and read, not double-tap.
final class RolesUITests: XCTestCase {
    @MainActor
    func testWalk() throws {
        let voiceOver = XCUIDevice.shared.voiceOverService
        // TARGET_APP (a bundle ID) walks another installed app, e.g. the Flutter build.
        let target = ProcessInfo.processInfo.environment["TARGET_APP"] ?? ""
        let app = target.isEmpty ? XCUIApplication() : XCUIApplication(bundleIdentifier: target)
        defer { try? voiceOver.disable() }

        // Open the app with VoiceOver off, then turn it on, so the first focus lands in the app.
        if voiceOver.isEnabled { try voiceOver.disable() }
        app.launch()
        sleep(2)
        try voiceOver.enable()
        sleep(3)
        emit("start", try voiceOver.currentSpeech().utterance)
        // Step away and back, so the first item is read as an item, not as the app opening.
        _ = try voiceOver.moveForward()
        emit("top", try voiceOver.moveBackward().utterance)

        var last = ""
        var repeats = 0
        for step in 1...30 {
            let said = try voiceOver.moveForward().utterance
            emit("\(step)", said)
            // VoiceOver may add a hint after a pause; report it if the last speech changed.
            sleep(2)
            let later = try voiceOver.currentSpeech().utterance
            if later != said { emit("\(step)+", later) }
            repeats = said == last ? repeats + 1 : 0
            if repeats >= 2 { break } // end of the screen
            last = said
        }
    }

    private func emit(_ step: String, _ speech: String) {
        print("VOROLE\t\(step)\t\(speech.replacingOccurrences(of: "\n", with: " "))")
    }
}
