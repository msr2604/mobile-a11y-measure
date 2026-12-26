import SwiftUI
import UIKit

/// One screen of UIKit controls in a fixed order, for the VoiceOver roles check.
/// Stock controls where UIKit has one, the usual custom workaround where it doesn't.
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

    /// A stock UIButton that toggles (changesSelectionAsPrimaryAction, iOS 15+).
    private func toggle(_ title: String, on: Bool) -> UIButton {
        let b = UIButton(configuration: .gray())
        b.setTitle(title, for: .normal)
        b.changesSelectionAsPrimaryAction = true
        b.isSelected = on
        return b
    }

    @objc private func tick(_ tap: UITapGestureRecognizer) {
        guard let box = tap.view as? UILabel else { return }
        let ticked = box.accessibilityValue != "1"
        box.text = ticked ? "☑ Email updates" : "☐ Email updates"
        box.accessibilityValue = ticked ? "1" : "0"
    }

    private func build() {
        // The same 16 items, labels and order as the other roles apps. UIKit has no checkbox or
        // radio button, so those use the usual custom workaround. Extra iOS-only cases come last.

        // 1. Heading
        let heading = label("Roles check")
        heading.font = .preferredFont(forTextStyle: .title1)
        heading.accessibilityTraits = .header
        stack.addArrangedSubview(heading)

        // 2. Button
        let button = UIButton(configuration: .filled())
        button.setTitle("Continue", for: .normal)
        stack.addArrangedSubview(button)

        // 3. Checkbox, unchecked: custom (no checkbox in UIKit). The toggle-button trait says what it
        // is, and the value "0" or "1" is its state, the same way UISwitch reports on and off.
        let email = custom("Email updates", traits: [.toggleButton], value: "0")
        email.accessibilityLabel = "Email updates"
        email.text = "☐ Email updates"
        email.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tick)))
        stack.addArrangedSubview(email)

        // 4. Single choice: segmented control, Medium selected (no radio button in UIKit)
        let size = UISegmentedControl(items: ["Small", "Medium", "Large"])
        size.selectedSegmentIndex = 1
        stack.addArrangedSubview(size)

        // 5. Switch, on
        let wifi = UISwitch()
        wifi.isOn = true
        wifi.accessibilityLabel = "Wi-Fi"
        stack.addArrangedSubview(wifi)

        // 6. Toggle button, off
        stack.addArrangedSubview(toggle("Bold", on: false))

        // 7. Dropdown: pop-up button with a name
        let colour = UIButton(configuration: .gray())
        colour.menu = UIMenu(children: ["Red", "Green", "Blue"].map { name in
            UIAction(title: name, state: name == "Red" ? .on : .off) { _ in }
        })
        colour.showsMenuAsPrimaryAction = true
        colour.changesSelectionAsPrimaryAction = true
        colour.accessibilityLabel = "Colour"
        colour.accessibilityValue = "Red"
        stack.addArrangedSubview(colour)

        // 8. Link inside text
        let text = UITextView()
        text.isEditable = false
        text.isScrollEnabled = false
        let s = NSMutableAttributedString(string: "Read the privacy policy.",
                                          attributes: [.font: UIFont.preferredFont(forTextStyle: .body)])
        s.addAttribute(.link, value: URL(string: "https://example.com/privacy")!,
                       range: (s.string as NSString).range(of: "privacy policy"))
        text.attributedText = s
        stack.addArrangedSubview(text)

        // 9. Link on its own: custom, link trait
        stack.addArrangedSubview(custom("Terms of use", traits: [.link]))

        // 10. Button marked selected
        let standard = UIButton(configuration: .gray())
        standard.setTitle("Standard shipping", for: .normal)
        standard.isSelected = true
        stack.addArrangedSubview(standard)

        // 11-12. Custom radio buttons, selected and not selected
        stack.addArrangedSubview(custom("Express shipping", traits: [.button, .selected]))
        stack.addArrangedSubview(custom("Pickup", traits: [.button]))

        // 13. Tabs, Home selected
        let tabs = UITabBar()
        tabs.items = [UITabBarItem(title: "Home", image: UIImage(systemName: "house"), tag: 0),
                      UITabBarItem(title: "Search", image: UIImage(systemName: "magnifyingglass"), tag: 1)]
        tabs.selectedItem = tabs.items?.first
        tabs.widthAnchor.constraint(equalToConstant: 240).isActive = true
        stack.addArrangedSubview(tabs)

        // 14. Slider at 60% with a name
        let brightness = UISlider()
        brightness.value = 0.6
        brightness.accessibilityLabel = "Brightness"
        brightness.widthAnchor.constraint(equalToConstant: 240).isActive = true
        stack.addArrangedSubview(brightness)

        // 15. Password toggle, on
        stack.addArrangedSubview(toggle("Show password", on: true))

        // iOS-only extras: a switch that is off, and two more custom checkbox workarounds
        let bluetooth = UISwitch()
        bluetooth.isOn = false
        bluetooth.accessibilityLabel = "Bluetooth"
        stack.addArrangedSubview(bluetooth)
        stack.addArrangedSubview(custom("Text updates", traits: [.toggleButton, .selected]))   // toggle trait + selected
        stack.addArrangedSubview(custom("Newsletter", traits: [.button], value: "checked"))   // button + value

        // 16. End marker
        stack.addArrangedSubview(label("End of list"))
    }
}
