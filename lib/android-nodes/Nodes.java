import android.accessibilityservice.AccessibilityServiceInfo;
import android.app.UiAutomation;
import android.graphics.Rect;
import android.os.HandlerThread;
import android.view.accessibility.AccessibilityNodeInfo;
import java.lang.reflect.Constructor;

// Prints what the app on screen exposes to assistive technology, one JSON object per control.
// Run through app_process from the adb shell. It leaves TalkBack running.
//   Nodes                 every element on screen
//   Nodes click <name>    (or id:<view id>) activates the control with that name, prints the events the app sends, then everything again
//   Nodes increase <id>   asks the slider with that view id to go up one step, and prints its value before and after
//   Nodes focus <id>      moves the screen reader's focus to the control with that view id, so that it is spoken
//   Nodes listen <sec>    prints every event for that long
public class Nodes {
    static final java.util.List<String> COMMANDS = java.util.Arrays.asList("click", "increase", "focus", "listen");
    public static void main(String[] args) throws Exception {
        // A mistyped command must not pass for a screen dump.
        if (args.length != 0 && (args.length != 2 || !COMMANDS.contains(args[0]))) {
            System.err.println("usage: Nodes [click <name>|id:<view id>] [increase <view id>] [focus <view id>] [listen <seconds>]");
            System.exit(2);
        }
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
        if (args.length == 2 && args[0].equals("listen")) {
            ui.setOnAccessibilityEventListener(e -> System.out.println(event(e)));
            System.out.println("listening");
            Thread.sleep(1000L * Integer.parseInt(args[1]));
            System.exit(0);
        }
        if (args.length == 2 && args[0].equals("focus")) {
            AccessibilityNodeInfo n = byId(ui.getRootInActiveWindow(), args[1]);
            System.out.println("focus " + args[1] + ": " + (n != null && n.performAction(AccessibilityNodeInfo.ACTION_ACCESSIBILITY_FOCUS)));
            System.exit(0);
        }
        if (args.length == 2 && args[0].equals("increase")) {
            AccessibilityNodeInfo n = byId(ui.getRootInActiveWindow(), args[1]);
            if (n == null) { System.err.println("increase " + args[1] + ": no control with that view id"); System.exit(1); }
            String before = value(n);
            boolean accepted = n.performAction(AccessibilityNodeInfo.ACTION_SCROLL_FORWARD);
            Thread.sleep(500);
            n.refresh();
            System.out.println("{\"id\":" + q(args[1]) + ",\"accepted\":" + accepted + ",\"before\":" + before + ",\"after\":" + value(n) + "}");
            System.exit(0);
        }
        if (args.length == 2 && args[0].equals("click")) {
            AccessibilityNodeInfo n = args[1].startsWith("id:") ? byId(ui.getRootInActiveWindow(), args[1].substring(3)) : find(ui.getRootInActiveWindow(), args[1]);
            while (n != null && !n.isClickable()) n = n.getParent();
            ui.setOnAccessibilityEventListener(e -> System.err.println(event(e)));
            System.err.println("click " + args[1] + ": " + (n != null && n.performAction(AccessibilityNodeInfo.ACTION_CLICK)));
            Thread.sleep(1500);
        }
        print(ui.getRootInActiveWindow(), 0);
        System.exit(0);
    }
    static String event(android.view.accessibility.AccessibilityEvent e) {
        return "event " + android.view.accessibility.AccessibilityEvent.eventTypeToString(e.getEventType())
            + " changes=" + e.getContentChangeTypes() + " class=" + e.getClassName() + " checked=" + e.isChecked() + " text=" + e.getText();
    }
    static String value(AccessibilityNodeInfo n) { return n.getRangeInfo() == null ? "null" : "" + n.getRangeInfo().getCurrent(); }
    static AccessibilityNodeInfo byId(AccessibilityNodeInfo n, String id) {
        if (n == null) return null;
        if (n.getViewIdResourceName() != null && n.getViewIdResourceName().endsWith("/" + id)) return n;
        for (int i = 0; i < n.getChildCount(); i++) { AccessibilityNodeInfo f = byId(n.getChild(i), id); if (f != null) return f; }
        return null;
    }
    static AccessibilityNodeInfo find(AccessibilityNodeInfo n, String name) {
        if (n == null) return null;
        if (name.contentEquals(n.getText() == null ? "" : n.getText()) || name.contentEquals(n.getContentDescription() == null ? "" : n.getContentDescription())) return n;
        for (int i = 0; i < n.getChildCount(); i++) { AccessibilityNodeInfo f = find(n.getChild(i), name); if (f != null) return f; }
        return null;
    }
    static String q(CharSequence s) { return s == null ? "null" : org.json.JSONObject.quote(s.toString()); }
    static void print(AccessibilityNodeInfo n, int depth) {
        if (n == null) return;
        Rect r = new Rect(); n.getBoundsInScreen(r);
        AccessibilityNodeInfo.RangeInfo g = n.getRangeInfo();
        StringBuilder actions = new StringBuilder();
        for (AccessibilityNodeInfo.AccessibilityAction a : n.getActionList())
            if (a.getLabel() != null) actions.append(actions.length() == 0 ? "" : ", ").append(a.getLabel());
        AccessibilityNodeInfo label = n.getLabeledBy();
        System.out.println("{\"depth\":" + depth + ",\"id\":" + q(n.getViewIdResourceName()) + ",\"labeledBy\":" + q(label == null ? null : label.getText())
            + ",\"hint\":" + q(n.getHintText()) + ",\"tooltip\":" + q(n.getTooltipText()) + ",\"actionLabels\":" + q(actions.length() == 0 ? null : actions) + ",\"text\":" + q(n.getText()) + ",\"description\":" + q(n.getContentDescription())
            + ",\"class\":" + q(n.getClassName()) + ",\"roleDescription\":" + q(n.getExtras().getCharSequence("AccessibilityNodeInfo.roleDescription"))
            + ",\"stateDescription\":" + q(n.getStateDescription()) + ",\"checkable\":" + n.isCheckable() + ",\"checked\":" + n.isChecked()
            + ",\"selected\":" + n.isSelected() + ",\"clickable\":" + n.isClickable() + ",\"heading\":" + n.isHeading()
            + ",\"range\":" + (g == null ? "null" : "" + g.getCurrent()) + ",\"bounds\":" + q(r.toShortString()) + "}");
        for (int i = 0; i < n.getChildCount(); i++) print(n.getChild(i), depth + 1);
    }
}
