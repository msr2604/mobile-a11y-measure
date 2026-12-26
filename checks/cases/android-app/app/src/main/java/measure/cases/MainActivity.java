package measure.cases;

import android.app.Activity;
import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.os.Bundle;
import android.util.Log;
import android.view.MotionEvent;
import android.view.View;
import android.view.accessibility.AccessibilityEvent;
import android.view.accessibility.AccessibilityNodeInfo;
import android.view.accessibility.AccessibilityNodeInfo.AccessibilityAction;
import android.widget.CheckBox;
import android.widget.ImageButton;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.SeekBar;
import android.widget.TextView;
import com.google.android.apps.common.testing.accessibility.framework.AccessibilityCheckPreset;
import com.google.android.apps.common.testing.accessibility.framework.AccessibilityCheckResult.AccessibilityCheckResultType;
import com.google.android.apps.common.testing.accessibility.framework.AccessibilityHierarchyCheck;
import com.google.android.apps.common.testing.accessibility.framework.AccessibilityHierarchyCheckResult;
import com.google.android.apps.common.testing.accessibility.framework.uielement.AccessibilityHierarchyAndroid;
import java.util.Locale;
import org.json.JSONObject;

/** Fifteen controls, each with one planted fault or none. The list and expected results are in cases.json. */
public class MainActivity extends Activity {
    static final int[] IDS = {R.id.case1, R.id.case2, R.id.case3, R.id.case4, R.id.case5, R.id.case6, R.id.case7,
        R.id.case8, R.id.case9, R.id.case10, R.id.case11, R.id.case12, R.id.case13, R.id.case14, R.id.case15};
    LinearLayout list;
    int next = 0;

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        list = new LinearLayout(this);
        list.setOrientation(LinearLayout.VERTICAL);
        int pad = (int) (16 * getResources().getDisplayMetrics().density);
        list.setPadding(pad, pad * 3, pad, pad * 3);

        // 1. Correct: icon button with a name
        icon(android.R.drawable.ic_menu_delete).setContentDescription("Delete");
        // 2. No name
        icon(android.R.drawable.ic_menu_delete);
        // 3. No name, but the click action has a label ("Double-tap to Delete")
        icon(android.R.drawable.ic_menu_delete).setAccessibilityDelegate(new View.AccessibilityDelegate() {
            @Override public void onInitializeAccessibilityNodeInfo(View v, AccessibilityNodeInfo n) {
                super.onInitializeAccessibilityNodeInfo(v, n);
                n.addAction(new AccessibilityAction(AccessibilityNodeInfo.ACTION_CLICK, "Delete"));
            }
        });
        // 4. The icon changes to "sound on", the name stays "Mute"
        ImageButton mute = icon(android.R.drawable.ic_lock_silent_mode);
        mute.setContentDescription("Mute");
        boolean[] muted = {false};
        mute.setOnClickListener(v -> {
            muted[0] = !muted[0];
            mute.setImageResource(muted[0] ? android.R.drawable.ic_lock_silent_mode_off : android.R.drawable.ic_lock_silent_mode);
        });
        // 5. Tappable text with no role
        text("Sign out").setOnClickListener(MainActivity::respond);
        // 6. No role; the word "button" is typed into the name
        TextView typedRole = text("Sign out");
        typedRole.setContentDescription("Sign out, button");
        typedRole.setOnClickListener(MainActivity::respond);
        // 7. Correct: stock checkbox
        CheckBox box = add(new CheckBox(this));
        box.setText("Email updates");
        // 8. The tick is only drawn
        add(new Box(this, Box.DRAWN));
        // 9. The state is typed into the name
        add(new Box(this, Box.TYPED));
        // 10. The exposed state never changes
        add(new Box(this, Box.STUCK));
        // 11. Correct: custom checkbox that exposes its state and sends a "checked changed" event
        add(new Box(this, Box.CORRECT));
        // 12. The same, without that event
        add(new Box(this, Box.QUIET));
        // 13. Correct: stock slider
        SeekBar bar = add(new SeekBar(this));
        bar.setContentDescription("Brightness");
        bar.setProgress(60);
        // 14. Slider with no value
        add(new DrawnSlider(this, false));
        // 15. Slider with a value that assistive technology can't change
        add(new DrawnSlider(this, true));
        TextView end = new TextView(this);
        end.setText("End of list");
        list.addView(end);

        ScrollView scroll = new ScrollView(this);
        scroll.addView(list);
        setContentView(scroll);
        if (getIntent().getBooleanExtra("scan", false)) scroll.postDelayed(this::scan, 1500);
    }

    /** Runs Google's automated checks on this screen and logs one JSON line per error or warning. */
    void scan() {
        AccessibilityHierarchyAndroid screen = AccessibilityHierarchyAndroid.newBuilder(list.getRootView()).build();
        for (AccessibilityHierarchyCheck check : AccessibilityCheckPreset.getAccessibilityHierarchyChecksForPreset(AccessibilityCheckPreset.LATEST)) {
            for (AccessibilityHierarchyCheckResult r : check.runCheckOnHierarchy(screen)) {
                if (r.getType() != AccessibilityCheckResultType.ERROR && r.getType() != AccessibilityCheckResultType.WARNING) continue;
                String id = r.getElement() == null ? null : r.getElement().getResourceName();
                try {
                    Log.i("CASES", new JSONObject().put("check", check.getClass().getSimpleName()).put("type", r.getType().name())
                        .put("id", id).put("message", r.getMessage(Locale.US).toString()).toString());
                } catch (org.json.JSONException e) { throw new RuntimeException(e); }
            }
        }
        Log.i("CASES", "{\"done\":true}");
    }

    <T extends View> T add(T v) {
        TextView title = new TextView(this);
        title.setText("Case " + (next + 1));
        list.addView(title);
        v.setId(IDS[next++]);
        v.setMinimumHeight((int) (48 * getResources().getDisplayMetrics().density));
        list.addView(v);
        return v;
    }
    /** A visible response to the tap. */
    static void respond(View v) { v.setAlpha(v.getAlpha() == 1 ? 0.6f : 1); }
    ImageButton icon(int drawable) { ImageButton b = add(new ImageButton(this)); b.setImageResource(drawable); return b; }
    TextView text(String s) { TextView t = add(new TextView(this)); t.setText(s); return t; }

    /** A custom checkbox. It always draws the right tick; what it exposes depends on the fault. */
    static class Box extends TextView {
        static final int DRAWN = 0, TYPED = 1, STUCK = 2, QUIET = 3, CORRECT = 4;
        final int fault;
        boolean ticked = false;
        Box(Context c, int fault) { super(c); this.fault = fault; setText("Email updates"); setOnClickListener(v -> { ticked = !ticked; draw(); if (fault == CORRECT) sendChecked(); }); draw(); }
        /** The event that Android's own checkbox sends (CONTENT_CHANGE_TYPE_CHECKED, Android 16 and later). */
        void sendChecked() {
            AccessibilityEvent e = AccessibilityEvent.obtain(AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED);
            onInitializeAccessibilityEvent(e);
            e.setContentChangeTypes(AccessibilityEvent.CONTENT_CHANGE_TYPE_CHECKED);
            sendAccessibilityEventUnchecked(e);
        }
        void draw() {
            // The tick is a picture, so ticking sends no text change of its own.
            setCompoundDrawablesWithIntrinsicBounds(ticked ? android.R.drawable.checkbox_on_background : android.R.drawable.checkbox_off_background, 0, 0, 0);
            setContentDescription(fault == TYPED ? "Email updates, " + (ticked ? "checked" : "not checked") : "Email updates");
        }
        @Override public void onInitializeAccessibilityNodeInfo(AccessibilityNodeInfo n) {
            super.onInitializeAccessibilityNodeInfo(n);
            n.setClassName(CheckBox.class.getName());
            if (fault >= STUCK) {
                n.setCheckable(true);
                n.setChecked(fault >= QUIET && ticked);
            }
        }
        @Override public void onInitializeAccessibilityEvent(AccessibilityEvent e) {
            super.onInitializeAccessibilityEvent(e);
            e.setClassName(CheckBox.class.getName());
            e.setChecked(fault >= QUIET && ticked);
        }
    }

    /** A custom slider that starts at 60 and can be dragged. Either it exposes its value, or it handles the screen reader's adjust action, never both. */
    static class DrawnSlider extends View {
        final boolean hasValue;
        final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
        int value = 60;
        DrawnSlider(Context c, boolean hasValue) {
            super(c); this.hasValue = hasValue; setContentDescription("Brightness"); setFocusable(true);
        }
        @Override protected void onDraw(Canvas canvas) {
            float x = getWidth() * value / 100f, y = getHeight() / 2f;
            paint.setStrokeWidth(8);
            canvas.drawLine(0, y, getWidth(), y, paint);
            canvas.drawCircle(x, y, 24, paint);
        }
        @Override public boolean performAccessibilityAction(int action, Bundle args) {
            int step = action == AccessibilityNodeInfo.ACTION_SCROLL_FORWARD ? 5 : action == AccessibilityNodeInfo.ACTION_SCROLL_BACKWARD ? -5 : 0;
            if (hasValue || step == 0) return super.performAccessibilityAction(action, args);
            value = Math.max(0, Math.min(100, value + step));
            invalidate();
            return true;
        }
        @Override public boolean onTouchEvent(MotionEvent e) {
            getParent().requestDisallowInterceptTouchEvent(true);
            value = Math.max(0, Math.min(100, Math.round(100 * e.getX() / getWidth())));
            invalidate();
            return true;
        }
        @Override public void onInitializeAccessibilityNodeInfo(AccessibilityNodeInfo n) {
            super.onInitializeAccessibilityNodeInfo(n);
            n.setClassName(SeekBar.class.getName());
            if (!hasValue) {
                n.addAction(AccessibilityNodeInfo.AccessibilityAction.ACTION_SCROLL_FORWARD);
                n.addAction(AccessibilityNodeInfo.AccessibilityAction.ACTION_SCROLL_BACKWARD);
            }
            if (hasValue) n.setRangeInfo(AccessibilityNodeInfo.RangeInfo.obtain(AccessibilityNodeInfo.RangeInfo.RANGE_TYPE_INT, 0, 100, value));
        }
    }
}
