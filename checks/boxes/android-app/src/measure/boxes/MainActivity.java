package measure.boxes;

import android.app.Activity;
import android.graphics.Color;
import android.os.Bundle;
import android.util.DisplayMetrics;
import android.util.Log;
import android.view.View;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.LinearLayout;
import android.widget.TextView;
import org.json.JSONArray;
import org.json.JSONObject;

/**
 * Draws 24, 44 and 48 dp squares natively, and below them a WebView showing the same sizes in
 * CSS px (checks/boxes/page.html, served by tools/serve.py). Logs what it measured under the
 * tag "Boxes"; checks/boxes/android.sh reads it.
 */
public class MainActivity extends Activity {
    static final int[] SIZES = {24, 44, 48};
    static final int[] COLORS = {0xFFE00000, 0xFF0050E0, 0xFF00A000}; // same as page.html
    final View[] boxes = new View[SIZES.length];
    DisplayMetrics m;

    /** dp to px the way layout XML does it: round to the nearest whole pixel. */
    int px(float dp) { return Math.round(dp * m.density); }

    @Override
    protected void onCreate(Bundle saved) {
        super.onCreate(saved);
        m = getResources().getDisplayMetrics();
        LinearLayout col = new LinearLayout(this);
        col.setOrientation(LinearLayout.VERTICAL);
        col.setBackgroundColor(Color.WHITE);
        col.setPadding(px(16), px(64), px(16), px(16)); // clear of the status bar
        TextView label = new TextView(this);
        label.setText("Native (dp): 24, 44, 48");
        label.setTextColor(Color.BLACK);
        label.setTextSize(12);
        col.addView(label);
        LinearLayout row = new LinearLayout(this);
        row.setPadding(0, px(8), 0, px(8));
        for (int i = 0; i < SIZES.length; i++) {
            boxes[i] = new View(this);
            boxes[i].setBackgroundColor(COLORS[i]);
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(px(SIZES[i]), px(SIZES[i]));
            lp.rightMargin = px(16);
            row.addView(boxes[i], lp);
        }
        col.addView(row);
        WebView web = new WebView(this);
        web.getSettings().setJavaScriptEnabled(true);
        web.setWebViewClient(new WebViewClient());
        col.addView(web, new LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, px(140)));
        String port = getIntent().getStringExtra("port");
        web.loadUrl("http://localhost:" + (port == null ? "8791" : port) + "/boxes/page.html?label=webview");
        setContentView(col);
        row.postDelayed(this::report, 500);
    }

    void report() {
        try {
            JSONArray list = new JSONArray();
            for (int i = 0; i < SIZES.length; i++) {
                list.put(new JSONObject().put("dp", SIZES[i])
                        .put("width", boxes[i].getWidth()).put("height", boxes[i].getHeight()));
            }
            JSONObject r = new JSONObject()
                    .put("label", "native")
                    .put("density", m.density)
                    .put("densityDpi", m.densityDpi)
                    .put("widthPx", m.widthPixels)
                    .put("widthDp", m.widthPixels / m.density)
                    .put("xdpi", m.xdpi)
                    .put("boxes", list);
            Log.i("Boxes", r.toString());
        } catch (Exception e) {
            Log.e("Boxes", "report failed", e);
        }
    }
}
