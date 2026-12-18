import SwiftUI

// The same items as the native, Flutter, React Native and Compose roles apps, built the usual SwiftUI way,
// in a fixed order so a VoiceOver walk records what is said for each role and state.
@main
struct RolesSwiftUIApp: App {
    var body: some Scene {
        WindowGroup {
            // 13. Tabs: a real TabView, Home selected (its tab bar comes after "End of list")
            TabView {
                Tab("Home", systemImage: "house") { Screen() }
                Tab("Search", systemImage: "magnifyingglass") { Text("Search") }
            }
        }
    }
}

// A checkbox look for Toggle (iOS has no built-in checkbox style).
struct CheckboxStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            Label { configuration.label } icon: { Image(systemName: configuration.isOn ? "checkmark.square" : "square") }
        }
    }
}

struct Screen: View {
    @State var email = false
    @State var size = "Medium"
    @State var wifi = true
    @State var bold = false
    @State var colour = "Red"
    @State var brightness = 0.6
    @State var showPassword = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                // 1. Heading
                Text("Roles check").font(.title).accessibilityAddTraits(.isHeader)
                // 2. Button
                Button("Continue") {}
                // 3. Checkbox: Toggle with a checkbox style, off
                Toggle("Email updates", isOn: $email).toggleStyle(CheckboxStyle())
                // 4. Single choice: segmented Picker, Medium selected
                Picker("Size", selection: $size) {
                    ForEach(["Small", "Medium", "Large"], id: \.self) { Text($0) }
                }.pickerStyle(.segmented)
                // 5. Switch, on
                Toggle("Wi-Fi", isOn: $wifi)
                // 6. Toggle button, off
                Toggle("Bold", isOn: $bold).toggleStyle(.button)
                // 7. Dropdown: menu Picker
                Picker("Colour", selection: $colour) {
                    ForEach(["Red", "Green", "Blue"], id: \.self) { Text($0) }
                }.pickerStyle(.menu)
                // 8. Link inside text (Markdown)
                Text("Read the [privacy policy](https://example.com/privacy).")
                // 9. Link on its own
                Link("Terms of use", destination: URL(string: "https://example.com/terms")!)
                // 10. Button marked selected
                Button("Standard shipping") {}.accessibilityAddTraits(.isSelected)
                // 11. Custom radio, selected (iOS has no radio trait)
                Text("Express shipping").onTapGesture {}.accessibilityAddTraits([.isButton, .isSelected])
                // 12. Custom radio, not selected
                Text("Pickup").onTapGesture {}.accessibilityAddTraits(.isButton)
                // 14. Slider with a label
                Slider(value: $brightness) { Text("Brightness") }
                // 15. Icon toggle, on
                Toggle(isOn: $showPassword) { Image(systemName: "eye") }
                    .toggleStyle(.button).accessibilityLabel("Show password")
                // 16. End marker
                Text("End of list")
            }.padding()
        }
    }
}
