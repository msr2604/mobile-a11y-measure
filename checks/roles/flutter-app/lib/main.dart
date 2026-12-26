// One screen of Flutter's own widgets and common Semantics workarounds, in the same
// order and with the same labels as the other roles apps, so a TalkBack or VoiceOver
// walk records what each one is announced as.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

// LINK_URL=true (--dart-define) gives the custom link a linkUrl. Flutter's Android code
// treats a link with and without a URL differently, so both are walked.
const linkUrl = bool.fromEnvironment('LINK_URL');

// The checkbox can be ticked, so a state change can be tested.
final email = ValueNotifier(false);

void main() => runApp(const MaterialApp(title: 'Roles check', home: Roles()));

class Roles extends StatelessWidget {
  const Roles({super.key});

  // A tappable line of text with only the Semantics flags given.
  Widget custom(String label, {bool? checked, bool group = false, bool link = false}) {
    // On iOS, Flutter's own radio button also reports "selected", and gives "Not selected" as a hint.
    final apple = defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS;
    return Builder(builder: (context) => Semantics(
      container: true,
      enabled: true,
      linkUrl: linkUrl && link ? Uri.parse('https://example.com/terms') : null,
      label: label,
      checked: checked,
      selected: group && apple ? checked : null,
      hint: group && apple && checked == false ? WidgetsLocalizations.of(context).radioButtonUnselectedLabel : null,
      inMutuallyExclusiveGroup: group,
      link: link,
      onTap: () {},
      child: ExcludeSemantics(
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(label, style: const TextStyle(fontSize: 18))),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          // A plain scrolling column, like the other apps (a ListView would add "1 of 16" to every item).
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Heading (headingLevel is what screen readers announce; header: true alone no longer is,
                //    see lib/heading_probe.dart)
                Semantics(headingLevel: 1, child: const Text('Roles check', style: TextStyle(fontSize: 24))),
                // 2. Plain button
                ElevatedButton(onPressed: () {}, child: const Text('Continue')),
                // 3. Checkbox, unchecked
                StatefulBuilder(builder: (_, setState) =>
                    CheckboxListTile(value: email.value, onChanged: (v) => setState(() => email.value = v!), title: const Text('Email updates'))),
                // 4. Radio group, middle option selected
                RadioGroup<String>(
                  groupValue: 'Medium',
                  onChanged: (_) {},
                  child: const Column(children: [
                    RadioListTile(value: 'Small', title: Text('Small')),
                    RadioListTile(value: 'Medium', title: Text('Medium')),
                    RadioListTile(value: 'Large', title: Text('Large')),
                  ]),
                ),
                // 5. Switch, on
                SwitchListTile(value: true, onChanged: (_) {}, title: const Text('Wi-Fi')),
                // 6. Toggle button, off
                Align(
                  alignment: Alignment.centerLeft,
                  child: ToggleButtons(isSelected: const [false], onPressed: (_) {}, children: const [Text('Bold')]),
                ),
                // 7. Dropdown with a visible label
                DropdownButtonFormField<String>(
                  initialValue: 'Red',
                  decoration: const InputDecoration(labelText: 'Colour'),
                  items: const [
                    DropdownMenuItem(value: 'Red', child: Text('Red')),
                    DropdownMenuItem(value: 'Green', child: Text('Green')),
                    DropdownMenuItem(value: 'Blue', child: Text('Blue')),
                  ],
                  onChanged: (_) {},
                ),
                // 8. Link inside text
                Text.rich(TextSpan(style: const TextStyle(fontSize: 18), children: [
                  const TextSpan(text: 'Read the '),
                  TextSpan(text: 'privacy policy', recognizer: TapGestureRecognizer()..onTap = () {}),
                  const TextSpan(text: '.'),
                ])),
                // 9. Custom link
                custom('Terms of use', link: true),
                // 10. Button marked selected
                MergeSemantics(child: Semantics(selected: true, child: ElevatedButton(onPressed: () {}, child: const Text('Standard shipping')))),
                // 11. Custom radio, selected
                custom('Express shipping', checked: true, group: true),
                // 12. Custom radio, not selected
                custom('Pickup', checked: false, group: true),
                // 13. Tabs, first selected
                const TabBar(tabs: [Tab(text: 'Home'), Tab(text: 'Search')]),
                // 14. Slider at 60% with a name
                MergeSemantics(child: Semantics(label: 'Brightness', child: Slider(value: 0.6, onChanged: (_) {}))),
                // 15. Password visibility button, on
                Row(children: [
                  IconButton(isSelected: true, onPressed: () {}, tooltip: 'Show password',
                      icon: const Icon(Icons.visibility_off), selectedIcon: const Icon(Icons.visibility)),
                ]),
                // 16. End marker
                const Text('End of list', style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
