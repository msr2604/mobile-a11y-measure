// One screen of React Native core components and accessibilityRole/State workarounds,
// in the same order and with the same labels as the native roles apps, so a TalkBack or
// VoiceOver walk records what each one is announced as.
import React, { useState } from 'react';
import { Button, Pressable, ScrollView, StyleSheet, Switch, Text, View } from 'react-native';
import type { AccessibilityRole, AccessibilityState } from 'react-native';

// A tappable line of text with only the role and state given.
function Item({ label, role, state, onPress = () => {} }: { label: string; role: AccessibilityRole; state?: AccessibilityState; onPress?: () => void }) {
  return (
    <Pressable accessibilityRole={role} accessibilityState={state} onPress={onPress} style={styles.row}>
      <Text style={styles.text}>{label}</Text>
    </Pressable>
  );
}

export default function App() {
  const [email, setEmail] = useState(false);
  return (
    <ScrollView contentContainerStyle={styles.page}>
      {/* 1. Heading */}
      <Text accessibilityRole="header" style={styles.heading}>Roles check</Text>
      {/* 2. Plain button (core Button) */}
      <Button title="Continue" onPress={() => {}} />
      {/* 3. Checkbox, unchecked (no core checkbox) */}
      <Item label="Email updates" role="checkbox" state={{ checked: email }} onPress={() => setEmail(!email)} />
      {/* 4. Radio group, middle option selected */}
      <View accessibilityRole="radiogroup">
        {['Small', 'Medium', 'Large'].map((s) => (
          <Item key={s} label={s} role="radio" state={{ checked: s === 'Medium' }} />
        ))}
      </View>
      {/* 5. Switch, on (core Switch) */}
      <Switch value={true} onValueChange={() => {}} accessibilityLabel="Wi-Fi" />
      {/* 6. Toggle with a fixed name, off */}
      <Item label="Bold" role="togglebutton" state={{ checked: false }} />
      {/* 7. Dropdown with a visible label (no core dropdown) */}
      <Pressable accessibilityRole="combobox" accessibilityLabel="Colour" accessibilityValue={{ text: 'Red' }}
        accessibilityState={{ expanded: false }} onPress={() => {}} style={styles.row}>
        <Text style={styles.text}>Colour: Red</Text>
      </Pressable>
      {/* 8. Link inside text */}
      <Text style={styles.text}>
        Read the <Text accessibilityRole="link" onPress={() => {}} style={styles.link}>privacy policy</Text>.
      </Text>
      {/* 9. Custom link */}
      <Item label="Terms of use" role="link" />
      {/* 10. Button marked selected */}
      <Item label="Standard shipping" role="button" state={{ selected: true }} />
      {/* 11. Radio that uses `selected` instead of `checked`, selected */}
      <Item label="Express shipping" role="radio" state={{ selected: true }} />
      {/* 12. The same, not selected */}
      <Item label="Pickup" role="radio" state={{ selected: false }} />
      {/* 13. Tabs, first selected */}
      <View accessibilityRole="tablist" style={styles.tabs}>
        <Item label="Home" role="tab" state={{ selected: true }} />
        <Item label="Search" role="tab" state={{ selected: false }} />
      </View>
      {/* 14. Slider at 60% (no core slider) */}
      <View accessible accessibilityRole="adjustable" accessibilityLabel="Brightness"
        accessibilityValue={{ min: 0, max: 100, now: 60 }}
        accessibilityActions={[{ name: 'increment' }, { name: 'decrement' }]} onAccessibilityAction={() => {}}
        style={styles.row}>
        <Text style={styles.text} importantForAccessibility="no" accessibilityElementsHidden>Brightness 60%</Text>
      </View>
      {/* 15. Password visibility button, on */}
      <Item label="Show password" role="togglebutton" state={{ checked: true }} />
      {/* 16. End marker */}
      <Text style={styles.text}>End of list</Text>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  page: { padding: 16, paddingTop: 48 },
  heading: { fontSize: 24 },
  row: { paddingVertical: 8 },
  text: { fontSize: 18 },
  link: { color: '#1858c4', textDecorationLine: 'underline' },
  tabs: { flexDirection: 'row', gap: 24 },
});
