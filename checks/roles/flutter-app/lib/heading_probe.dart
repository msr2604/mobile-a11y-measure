// Heading probe: the ways a Flutter app can mark a heading, one per line, so a TalkBack or
// VoiceOver walk shows which of them is announced as a heading.
// Built with FLUTTER_TARGET=lib/heading_probe.dart (the flutter-heading app of the roles check).
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(title: 'Heading probe', home: Probe()));

class Probe extends StatelessWidget {
  const Probe({super.key});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 20);
    return Scaffold(
      // 1. Flutter's own AppBar title (Material marks it with header: true)
      appBar: AppBar(title: const Text('App bar title')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            // 2. Plain text, for comparison
            const Text('Plain text', style: style),
            // 3. The header flag only
            Semantics(header: true, child: const Text('Header flag', style: style)),
            // 4. A heading level only
            Semantics(headingLevel: 1, child: const Text('Heading level one', style: style)),
            // 5. Both
            Semantics(header: true, headingLevel: 2, child: const Text('Header flag and level two', style: style)),
            // 6. End marker
            const Text('End of list', style: style),
          ],
        ),
      ),
    );
  }
}
