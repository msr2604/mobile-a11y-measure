import SwiftUI
import UIKit

/// Fifteen UIKit controls, each with one planted fault or none. The list and expected results are in cases.json.
@main struct CasesApp: App {
    var body: some Scene { WindowGroup { Screen().ignoresSafeArea() } }
}
struct Screen: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> CasesViewController { CasesViewController() }
    func updateUIViewController(_ vc: CasesViewController, context: Context) {}
}

final class CasesViewController: UIViewController {
    private let stack = UIStackView()
    private var controls: [UIView] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 8
        stack.alignment = .leading
        view.addSubview(scroll)
        scroll.addSubview(stack)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -40),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 16),
        ])

        // 1. Correct: icon button with a name
        icon("🗑").accessibilityLabel = "Delete"
        // 2. No name
        icon("🗑")
        // 3. No name, but a hint
        icon("🗑").accessibilityHint = "Deletes the message"
        // 4. The icon changes to "sound on", the name stays "Mute"
        let mute = icon("🔇")
        mute.accessibilityLabel = "Mute"
        var muted = false
        mute.addAction(UIAction { [weak self, weak mute] _ in
            muted.toggle()
            mute?.setImage(self?.picture(muted ? "🔊" : "🔇"), for: .normal)
            self?.dump("tap")
        }, for: .touchUpInside)
        // 5. Tappable text with no role
        tappable("Sign out")
        // 6. No role; the word "button" is typed into the name
        tappable("Sign out").accessibilityLabel = "Sign out, button"
        // 7. Correct: stock switch (UIKit has no checkbox)
        add(UISwitch()).accessibilityLabel = "Email updates"
        // 8. The tick is only drawn
        add(Box(.drawn, changed))
        // 9. The state is typed into the name
        add(Box(.typed, changed))
        // 10. The exposed state never changes
        add(Box(.stuck, changed))
        // 11. Correct: custom checkbox that exposes its state as a value
        add(Box(.correct, changed))
        // 12. The same as 11. The missing event is an Android fault
        add(Box(.correct, changed))
        // 13. Correct: stock slider
        let slider = add(UISlider())
        slider.accessibilityLabel = "Brightness"
        slider.value = 0.6
        slider.widthAnchor.constraint(equalToConstant: 250).isActive = true
        // 14. Slider with no value
        add(DrawnSlider(hasValue: false))
        // 15. Slider with a value that assistive technology can't change
        add(DrawnSlider(hasValue: true))
        let end = UILabel()
        end.text = "End of list"
        stack.addArrangedSubview(end)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        for case let l as UILabel in stack.arrangedSubviews { l.font = .preferredFont(forTextStyle: .body); l.adjustsFontForContentSizeCategory = true }
        dump("start")
        // INCREASE=1 asks each slider to go up one step, the way assistive technology does.
        guard ProcessInfo.processInfo.environment["INCREASE"] == "1" else { return }
        for i in 12...14 { controls[i].accessibilityIncrement() }
        dump("increase")
    }
    private func changed() { dump("tap") }

    /// Appends what each control exposes to Documents/exposed.jsonl, read by ios.sh.
    private func dump(_ when: String) {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("exposed.jsonl")
        let names: [(UIAccessibilityTraits, String)] = [(.button, "button"), (.link, "link"), (.toggleButton, "toggleButton"),
            (.adjustable, "adjustable"), (.selected, "selected"), (.staticText, "staticText"), (.image, "image")]
        var text = ""
        for (i, c) in controls.enumerated() {
            let row: [String: Any] = ["when": when, "id": "case\(i + 1)", "isElement": c.isAccessibilityElement,
                "label": c.accessibilityLabel ?? NSNull(), "value": c.accessibilityValue ?? NSNull(), "hint": c.accessibilityHint ?? NSNull(),
                "traits": names.filter { c.accessibilityTraits.contains($0.0) }.map(\.1)]
            text += String(data: try! JSONSerialization.data(withJSONObject: row, options: .sortedKeys), encoding: .utf8)! + "\n"
        }
        if let f = try? FileHandle(forWritingTo: url) { f.seekToEndOfFile(); f.write(text.data(using: .utf8)!); try? f.close() }
        else { try? text.write(to: url, atomically: true, encoding: .utf8) }
    }

    @discardableResult private func add<T: UIView>(_ v: T) -> T {
        let title = UILabel()
        title.text = "Case \(controls.count + 1)"
        stack.addArrangedSubview(title)
        controls.append(v)
        v.accessibilityIdentifier = "case\(controls.count)"
        v.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
        stack.addArrangedSubview(v)
        return v
    }
    /// The picture is drawn here because named system images bring their own accessibility label.
    private func picture(_ s: String) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 32, height: 32)).image { _ in (s as NSString).draw(at: .zero, withAttributes: [.font: UIFont.systemFont(ofSize: 26)]) }
            .withRenderingMode(.alwaysOriginal)
    }
    @discardableResult private func icon(_ s: String) -> UIButton {
        let b = add(UIButton(type: .custom))
        b.setImage(picture(s), for: .normal)
        b.widthAnchor.constraint(equalToConstant: 60).isActive = true
        return b
    }
    @discardableResult private func tappable(_ s: String) -> UILabel {
        let l = add(TouchLabel())
        l.text = s
        return l
    }
}

/// Text that handles touches itself. (iOS adds the button role on its own to a label with a tap gesture.)
final class TouchLabel: UILabel {
    override init(frame: CGRect) { super.init(frame: frame); isUserInteractionEnabled = true }
    required init?(coder: NSCoder) { fatalError() }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { alpha = alpha == 1 ? 0.6 : 1 }
}

/// A custom checkbox. It always draws the right tick; what it exposes depends on the fault.
final class Box: UILabel {
    enum Fault { case drawn, typed, stuck, correct }
    private let fault: Fault, changed: () -> Void
    private var ticked = false
    init(_ fault: Fault, _ changed: @escaping () -> Void) {
        self.fault = fault
        self.changed = changed
        super.init(frame: .zero)
        isUserInteractionEnabled = true
        accessibilityTraits = .toggleButton
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(toggle)))
        draw()
    }
    required init?(coder: NSCoder) { fatalError() }
    @objc private func toggle() { ticked.toggle(); draw(); changed() }
    private func draw() {
        text = (ticked ? "☑" : "☐") + " Email updates"
        accessibilityLabel = fault == .typed ? "Email updates, \(ticked ? "checked" : "not checked")" : "Email updates"
        if fault == .stuck { accessibilityValue = "0" }
        if fault == .correct { accessibilityValue = ticked ? "1" : "0" }
    }
}

/// A custom slider that starts at 60% and can be dragged. Either it exposes its value, or it handles the adjust action, never both.
final class DrawnSlider: UIView {
    private let hasValue: Bool
    private var value: CGFloat = 0.6 { didSet { setNeedsDisplay() } }
    init(hasValue: Bool) {
        self.hasValue = hasValue
        super.init(frame: .zero)
        backgroundColor = .clear
        isAccessibilityElement = true
        accessibilityLabel = "Brightness"
        accessibilityTraits = .adjustable
        widthAnchor.constraint(equalToConstant: 250).isActive = true
    }
    required init?(coder: NSCoder) { fatalError() }
    override var accessibilityValue: String? {
        get { hasValue ? "\(Int((value * 100).rounded()))%" : nil }
        set {}
    }
    override func draw(_ rect: CGRect) {
        UIColor.label.setFill()
        UIRectFill(CGRect(x: 0, y: bounds.midY - 2, width: bounds.width, height: 4))
        UIBezierPath(ovalIn: CGRect(x: bounds.width * value - 10, y: bounds.midY - 10, width: 20, height: 20)).fill()
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { move(touches) }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { move(touches) }
    override func accessibilityIncrement() { if !hasValue { value = min(1, value + 0.1) } }
    override func accessibilityDecrement() { if !hasValue { value = max(0, value - 0.1) } }
    private func move(_ touches: Set<UITouch>) {
        value = min(1, max(0, (touches.first?.location(in: self).x ?? 0) / bounds.width))
    }
}
