package measure.roles;

import android.app.Activity;
import android.os.Bundle;
import android.text.SpannableString;
import android.text.Spanned;
import android.text.method.LinkMovementMethod;
import android.text.style.URLSpan;
import android.view.View;
import android.view.accessibility.AccessibilityNodeInfo;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.LinearLayout;
import android.widget.RadioButton;
import android.widget.RadioGroup;
import android.widget.ScrollView;
import android.widget.SeekBar;
import android.widget.Spinner;
import android.widget.Switch;
import android.widget.TextView;
import android.widget.ToggleButton;

// One screen of framework widgets and common custom workarounds, in a fixed order,
// so a TalkBack walk (swipe right) can record what is announced for each role and state.
public class MainActivity extends Activity {
    // The extra AndroidX ViewCompat/AccessibilityNodeInfoCompat.setRoleDescription writes; TalkBack reads it.
    static final String ROLE_DESCRIPTION = "AccessibilityNodeInfo.roleDescription";

    LinearLayout list;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        list = new LinearLayout(this);
        list.setOrientation(LinearLayout.VERTICAL);
        int pad = (int) (16 * getResources().getDisplayMetrics().density);
        list.setPadding(pad, pad * 3, pad, pad);

        // 1. Heading
        TextView heading = text("Roles check");
        heading.setTextSize(24);
        heading.setAccessibilityHeading(true);

        // 2. Plain button (baseline)
        Button button = add(new Button(this));
        button.setText("Continue");

        // 3. Checkbox
        CheckBox box = add(new CheckBox(this));
        box.setText("Email updates");

        // 4. Radio group, middle option selected
        RadioGroup group = add(new RadioGroup(this));
        String[] sizes = {"Small", "Medium", "Large"};
        for (int i = 0; i < sizes.length; i++) {
            RadioButton r = new RadioButton(this);
            r.setId(100 + i);
            r.setText(sizes[i]);
            group.addView(r);
        }
        group.check(101);

        // 5. Switch, on
        Switch wifi = add(new Switch(this));
        wifi.setText("Wi-Fi");
        wifi.setChecked(true);

        // 6. Toggle button, off. It keeps its own ON and OFF text, which is also its state;
        // the name is a content description.
        ToggleButton bold = add(new ToggleButton(this));
        bold.setContentDescription("Bold");
        bold.setChecked(false);

        // 6b. The same toggle button, on
        ToggleButton italic = add(new ToggleButton(this));
        italic.setContentDescription("Italic");
        italic.setChecked(true);

        // 7. Dropdown (Spinner) with a visible label
        TextView colourLabel = text("Colour");
        Spinner spinner = add(new Spinner(this));
        spinner.setId(200);
        colourLabel.setLabelFor(200);
        spinner.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_item,
                new String[] {"Red", "Green", "Blue"}));

        // 8. Link inside text (URLSpan)
        SpannableString s = new SpannableString("Read the privacy policy.");
        s.setSpan(new URLSpan("https://example.com/privacy"), 9, 23, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
        TextView inline = text("");
        inline.setText(s);
        inline.setMovementMethod(LinkMovementMethod.getInstance());

        // 9. Custom link: clickable text with roleDescription "Link"
        TextView terms = text("Terms of use");
        terms.setOnClickListener(v -> {});
        terms.setAccessibilityDelegate(new View.AccessibilityDelegate() {
            @Override
            public void onInitializeAccessibilityNodeInfo(View host, AccessibilityNodeInfo info) {
                super.onInitializeAccessibilityNodeInfo(host, info);
                info.getExtras().putCharSequence(ROLE_DESCRIPTION, "Link");
            }
        });

        // 10. iOS-style workaround: a button marked selected
        Button standard = add(new Button(this));
        standard.setText("Standard shipping");
        standard.setSelected(true);

        // 11. Custom radio: roleDescription "Radio button" + stateDescription "Selected"
        TextView express = text("Express shipping");
        express.setOnClickListener(v -> {});
        express.setStateDescription("Selected");
        express.setAccessibilityDelegate(new View.AccessibilityDelegate() {
            @Override
            public void onInitializeAccessibilityNodeInfo(View host, AccessibilityNodeInfo info) {
                super.onInitializeAccessibilityNodeInfo(host, info);
                info.getExtras().putCharSequence(ROLE_DESCRIPTION, "Radio button");
            }
        });

        // 12. Custom radio: class name RadioButton + checkable, not checked
        TextView pickup = text("Pickup");
        pickup.setOnClickListener(v -> {});
        pickup.setAccessibilityDelegate(new View.AccessibilityDelegate() {
            @Override
            public void onInitializeAccessibilityNodeInfo(View host, AccessibilityNodeInfo info) {
                super.onInitializeAccessibilityNodeInfo(host, info);
                info.setClassName(RadioButton.class.getName());
                info.setCheckable(true);
                info.setChecked(false);
            }
        });

        // 13. Slider at 60% with a name
        SeekBar brightness = add(new SeekBar(this));
        brightness.setProgress(60);
        brightness.setContentDescription("Brightness");

        // 14. End marker
        text("End of list");

        ScrollView scroll = new ScrollView(this);
        scroll.addView(list);
        setContentView(scroll);
    }

    TextView text(String t) {
        TextView v = add(new TextView(this));
        v.setText(t);
        v.setTextSize(18);
        int p = (int) (8 * getResources().getDisplayMetrics().density);
        v.setPadding(0, p, 0, p);
        return v;
    }

    <T extends View> T add(T v) {
        list.addView(v);
        return v;
    }
}
