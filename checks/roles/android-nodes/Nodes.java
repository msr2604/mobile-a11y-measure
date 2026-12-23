import android.accessibilityservice.AccessibilityServiceInfo;
import android.app.UiAutomation;
import android.graphics.Rect;
import android.os.HandlerThread;
import android.view.accessibility.AccessibilityNodeInfo;
import java.lang.reflect.Constructor;

// Prints what the app on screen exposes to assistive technology, one JSON object per control.
// Run through app_process from the adb shell. It leaves TalkBack running.
//   Nodes                 every element on screen
//   Nodes click <name>    activates the control with that name, prints the events the app sends, then everything again
public class Nodes {
    static String only = null;
    public static void main(String[] args) throws Exception {
        android.os.Looper.class.getMethod("prepareMainLooper").invoke(null);
        HandlerThread t = new HandlerThread("nodes");
        t.start();
        Class<?> conn = Class.forName("android.app.UiAutomationConnection");
        Object c = conn.getDeclaredConstructor().newInstance();
        Constructor<?> k = null;
        for (Constructor<?> x : UiAutomation.class.getDeclaredConstructors())
            if (x.getParameterCount() == 2 && x.getParameterTypes()[0] == android.os.Looper.class) k = x;
        k.setAccessible(true);
        UiAutomation ui = (UiAutomation) k.newInstance(t.getLooper(), c);
        UiAutomation.class.getMethod("connect", int.class).invoke(ui, UiAutomation.FLAG_DONT_SUPPRESS_ACCESSIBILITY_SERVICES);
        AccessibilityServiceInfo info = ui.getServiceInfo();
        info.flags |= AccessibilityServiceInfo.FLAG_REPORT_VIEW_IDS;
        ui.setServiceInfo(info);
        Thread.sleep(1500);
        if (args.length == 2 && args[0].equals("click")) {
            AccessibilityNodeInfo n = find(ui.getRootInActiveWindow(), args[1]);
            while (n != null && !n.isClickable()) n = n.getParent();
            ui.setOnAccessibilityEventListener(e -> System.err.println("event " + android.view.accessibility.AccessibilityEvent.eventTypeToString(e.getEventType())
                + " changes=" + e.getContentChangeTypes() + " class=" + e.getClassName() + " checked=" + e.isChecked() + " text=" + e.getText()));
            System.err.println("click " + args[1] + ": " + (n != null && n.performAction(AccessibilityNodeInfo.ACTION_CLICK)));
            Thread.sleep(1500);
        }
        print(ui.getRootInActiveWindow());
        System.exit(0);
    }
    static AccessibilityNodeInfo find(AccessibilityNodeInfo n, String name) {
        if (n == null) return null;
        if (name.contentEquals(n.getText() == null ? "" : n.getText()) || name.contentEquals(n.getContentDescription() == null ? "" : n.getContentDescription())) return n;
        for (int i = 0; i < n.getChildCount(); i++) { AccessibilityNodeInfo f = find(n.getChild(i), name); if (f != null) return f; }
        return null;
    }
    static String q(CharSequence s) { return s == null ? "null" : org.json.JSONObject.quote(s.toString()); }
    static void print(AccessibilityNodeInfo n) {
        if (n == null) return;
        {
            Rect r = new Rect(); n.getBoundsInScreen(r);
            AccessibilityNodeInfo.RangeInfo g = n.getRangeInfo();
            System.out.println("{\"text\":" + q(n.getText()) + ",\"description\":" + q(n.getContentDescription())
                + ",\"class\":" + q(n.getClassName()) + ",\"roleDescription\":" + q(n.getExtras().getCharSequence("AccessibilityNodeInfo.roleDescription"))
                + ",\"stateDescription\":" + q(n.getStateDescription()) + ",\"checkable\":" + n.isCheckable() + ",\"checked\":" + n.isChecked()
                + ",\"selected\":" + n.isSelected() + ",\"clickable\":" + n.isClickable() + ",\"heading\":" + n.isHeading()
                + ",\"range\":" + (g == null ? "null" : "" + g.getCurrent()) + ",\"bounds\":" + q(r.toShortString()) + "}");
        }
        for (int i = 0; i < n.getChildCount(); i++) print(n.getChild(i));
    }
}
