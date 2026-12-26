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

        // Every roles app has this line at the end of its list. A walk that never reaches it is a failure, not a result.
        XCTAssertTrue(try walk(voiceOver).contains { $0.contains("End of list") }, "the walk never reached \"End of list\"")
    }

    /// Moves forward up to 30 times, printing what VoiceOver says at each stop. Returns everything it said.
    @MainActor @discardableResult
    private func walk(_ voiceOver: XCUIVoiceOverService) throws -> [String] {
        var all: [String] = []
        var last = ""
        var repeats = 0
        for step in 1...30 {
            let said = try voiceOver.moveForward().utterance
            emit("\(step)", said)
            all.append(said)
            // VoiceOver may add a hint after a pause; report it if the last speech changed.
            sleep(2)
            let later = try voiceOver.currentSpeech().utterance
            if later != said { emit("\(step)+", later) }
            repeats = said == last ? repeats + 1 : 0
            if repeats >= 2 { break } // end of the screen
            last = said
        }
        return all
    }

    /// Opens another app (TARGET_APP), taps a path of labels (TAPS, separated by "|") with VoiceOver off,
    /// then walks the screen it reaches. Each tap takes the first hittable element whose label starts
    /// with the given text. Used for Apple's own apps; it changes no setting.
    @MainActor
    func testPath() throws {
        let voiceOver = XCUIDevice.shared.voiceOverService
        let env = ProcessInfo.processInfo.environment
        let app = XCUIApplication(bundleIdentifier: try XCTUnwrap(env["TARGET_APP"]))
        defer { try? voiceOver.disable() }
        if voiceOver.isEnabled { try voiceOver.disable() }
        app.launch()
        sleep(2)
        for name in (env["TAPS"] ?? "").split(separator: "|").map(String.init) {
            let matches = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", name))
            XCTAssertTrue(matches.firstMatch.waitForExistence(timeout: 8), "nothing on screen starts with \(name)")
            let target = try XCTUnwrap(matches.allElementsBoundByIndex.first { $0.isHittable }, "\(name) can't be tapped")
            target.tap()
            sleep(2)
        }
        try voiceOver.enable()
        sleep(3)
        emit("start", try voiceOver.currentSpeech().utterance)
        try walk(voiceOver)
    }

    /// Prints what the checkbox, link and slider expose, ticks the checkbox twice, and reads it with
    /// VoiceOver after each tick. The tap is made with VoiceOver off (its automation can't double-tap).
    @MainActor
    func testState() throws {
        let voiceOver = XCUIDevice.shared.voiceOverService
        let target = ProcessInfo.processInfo.environment["TARGET_APP"] ?? ""
        let app = target.isEmpty ? XCUIApplication() : XCUIApplication(bundleIdentifier: target)
        defer { try? voiceOver.disable() }
        if voiceOver.isEnabled { try voiceOver.disable() }
        app.launch()
        sleep(2)
        func find(_ name: String) -> XCUIElement {
            app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", name)).firstMatch
        }
        func expose(_ when: String, _ name: String) {
            let e = find(name)
            guard e.exists else { return emit("expose \(when)", "\(name): not found") }
            emit("expose \(when)", "label=\(e.label) type=\(e.elementType.rawValue) value=\(e.value.map { "\($0)" } ?? "nil") selected=\(e.isSelected)")
        }
        for name in ["Email updates", "Terms of use", "Brightness"] { expose("start", name) }
        for tick in 1...2 {
            find("Email updates").tap()
            sleep(1)
            expose("tick\(tick)", "Email updates")
            // SHOTS=<folder> saves a screenshot, as proof that the tick is visible.
            if let shots = ProcessInfo.processInfo.environment["SHOTS"] {
                try app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "\(shots)/tick\(tick).png"))
            }
            try voiceOver.enable()
            sleep(3)
            var said = try voiceOver.currentSpeech().utterance
            for _ in 1...8 where !said.contains("Email updates") { said = try voiceOver.moveForward().utterance }
            XCTAssertTrue(said.contains("Email updates"), "VoiceOver never reached the checkbox")
            emit("speech tick\(tick)", said)
            try voiceOver.disable()
            sleep(1)
        }
    }

    private func emit(_ step: String, _ speech: String) {
        print("VOROLE\t\(step)\t\(speech.replacingOccurrences(of: "\n", with: " "))")
    }
}
