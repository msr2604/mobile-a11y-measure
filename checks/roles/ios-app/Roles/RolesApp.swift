import SwiftUI
import UIKit

/// One screen of UIKit controls in a fixed order, for the VoiceOver roles check.
/// Real controls first, then common custom workarounds. Mirrors the Android app where it can,
/// plus the examples in the draft MATF note for 4.1.2 (checkbox, tabs, slider, password button).
@main struct RolesApp: App {
    var body: some Scene { WindowGroup { RolesScreen().ignoresSafeArea() } }
}

struct RolesScreen: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> RolesViewController { RolesViewController() }
    func updateUIViewController(_ vc: RolesViewController, context: Context) {}
}

final class RolesViewController: UIViewController {
    private let stack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 14
        stack.alignment = .leading
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        scroll.addSubview(stack)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -16),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -16),
        ])
        build()
    }

    private func label(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.numberOfLines = 0
        return l
    }

    /// A plain view that VoiceOver treats as one element with the given name and traits.
    private func custom(_ name: String, traits: UIAccessibilityTraits, value: String? = nil) -> UILabel {
        let l = label(name)
        l.isUserInteractionEnabled = true
        l.accessibilityTraits = traits
        l.accessibilityValue = value
        return l
    }

    private func build() {
        // 1. Heading (different text from the app name, so it can't be mixed up with the app title)
        let heading = label("Controls")
        heading.font = .preferredFont(forTextStyle: .title1)
        heading.accessibilityTraits = .header
        stack.addArrangedSubview(heading)

        // 2. Real button
        let button = UIButton(configuration: .filled())
        button.setTitle("Continue", for: .normal)
        stack.addArrangedSubview(button)

        // 3. Real switch, on
        let wifi = UISwitch()
        wifi.isOn = true
        wifi.accessibilityLabel = "Wi-Fi"
        stack.addArrangedSubview(wifi)

        // 4-6. Custom checkboxes (iOS has no checkbox trait)
        stack.addArrangedSubview(custom("Email updates", traits: [.toggleButton]))                       // toggle trait, unchecked
        stack.addArrangedSubview(custom("Text updates", traits: [.toggleButton, .selected]))            // toggle trait + selected
        stack.addArrangedSubview(custom("Newsletter", traits: [.button], value: "checked"))            // button + value

        // 7-8. Custom radio buttons (iOS has no radio trait)
        stack.addArrangedSubview(custom("Standard shipping", traits: [.button, .selected]))
        stack.addArrangedSubview(custom("Express shipping", traits: [.button]))

        // 9. Real segmented control (tab-like), middle segment selected
        let size = UISegmentedControl(items: ["Small", "Medium", "Large"])
        size.selectedSegmentIndex = 1
        stack.addArrangedSubview(size)

        // 10. Tab exposed through the name only (Example 3's counter-example)
        stack.addArrangedSubview(custom("Home, selected, tab", traits: [.button]))

        // 11. Link inside text
        let text = UITextView()
        text.isEditable = false
        text.isScrollEnabled = false
        let s = NSMutableAttributedString(string: "Read the privacy policy.",
                                          attributes: [.font: UIFont.preferredFont(forTextStyle: .body)])
        s.addAttribute(.link, value: URL(string: "https://example.com/privacy")!,
                       range: (s.string as NSString).range(of: "privacy policy"))
        text.attributedText = s
        stack.addArrangedSubview(text)

        // 12. Custom link (link trait)
        stack.addArrangedSubview(custom("Terms of use", traits: [.link]))

        // 13. Real slider (Example 5)
        let brightness = UISlider()
        brightness.value = 0.6
        brightness.accessibilityLabel = "Brightness"
        brightness.widthAnchor.constraint(equalToConstant: 240).isActive = true
        stack.addArrangedSubview(brightness)

        // 14. Password button that keeps its name and exposes on/off (Example 6), on
        let show = UIButton(configuration: .plain())
        show.setTitle("Show password", for: .normal)
        show.accessibilityTraits = [.button, .toggleButton, .selected]
        stack.addArrangedSubview(show)

        // 15. Real text field
        let email = UITextField()
        email.borderStyle = .roundedRect
        email.placeholder = "Email"
        email.widthAnchor.constraint(equalToConstant: 240).isActive = true
        stack.addArrangedSubview(email)

        stack.addArrangedSubview(label("End of list"))
    }
}
