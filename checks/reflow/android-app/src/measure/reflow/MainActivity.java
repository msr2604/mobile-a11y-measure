package measure.reflow;

import android.app.Activity;
import android.content.res.Configuration;
import android.os.Bundle;
import android.util.Log;
import android.graphics.Color;
import android.graphics.Insets;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.InsetDrawable;
import android.view.Gravity;
import android.view.View;
import android.view.WindowInsets;
import android.widget.TextView;

/**
 * Logs the space an app actually gets, in dp: the content area (inside system bars)
 * and the whole window. Read with: adb logcat -s RFCHECK
 * On screen it outlines that content area and shows its size, so a screenshot explains itself.
 */
public class MainActivity extends Activity {
    private TextView view;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        view = new TextView(this);
        view.setText("Reflow check");
        view.setGravity(Gravity.CENTER);
        view.setTextSize(22);
        setContentView(view);
        report();
    }

    @Override
    public void onConfigurationChanged(Configuration c) {
        super.onConfigurationChanged(c);
        report();
    }

    private void report() {
        final View content = findViewById(android.R.id.content);
        content.post(() -> {
            float d = getResources().getDisplayMetrics().density;
            Configuration c = getResources().getConfiguration();
            View root = getWindow().getDecorView();
            WindowInsets wi = root.getRootWindowInsets();
            Insets bars = wi == null ? Insets.NONE
                : wi.getInsets(WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout());
            float usableW = (root.getWidth() - bars.left - bars.right) / d;
            float usableH = (root.getHeight() - bars.top - bars.bottom) / d;
            String json = "{\"orientation\":\""
                + (c.orientation == Configuration.ORIENTATION_LANDSCAPE ? "landscape" : "portrait")
                + "\",\"densityDpi\":" + c.densityDpi
                + ",\"screenWidthDp\":" + c.screenWidthDp
                + ",\"screenHeightDp\":" + c.screenHeightDp
                + ",\"smallestWidthDp\":" + c.smallestScreenWidthDp
                + ",\"contentWidthDp\":" + Math.round(content.getWidth() / d * 10) / 10f
                + ",\"contentHeightDp\":" + Math.round(content.getHeight() / d * 10) / 10f
                + ",\"windowWidthDp\":" + Math.round(root.getWidth() / d * 10) / 10f
                + ",\"windowHeightDp\":" + Math.round(root.getHeight() / d * 10) / 10f
                + ",\"barsDp\":[" + Math.round(bars.left / d) + "," + Math.round(bars.top / d)
                + "," + Math.round(bars.right / d) + "," + Math.round(bars.bottom / d) + "]"
                + ",\"usableWidthDp\":" + Math.round(usableW * 10) / 10f
                + ",\"usableHeightDp\":" + Math.round(usableH * 10) / 10f
                + ",\"sdk\":" + android.os.Build.VERSION.SDK_INT + "}";
            GradientDrawable box = new GradientDrawable();
            box.setStroke(Math.round(3 * d), Color.rgb(24, 88, 196));
            view.setBackground(new InsetDrawable(box, bars.left, bars.top, bars.right, bars.bottom));
            view.setText("Usable space\n" + Math.round(usableW) + " × " + Math.round(usableH) + " dp");
            Log.i("RFCHECK", json);
        });
    }
}
