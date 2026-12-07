package measure.fontscale;

import android.app.Activity;
import android.os.Bundle;
import android.util.Log;
import android.util.TypedValue;
import android.widget.LinearLayout;
import android.widget.TextView;

/**
 * Shows one TextView per sp size and logs the size Android actually renders,
 * in dp, for the current system font scale. Read with: adb logcat -s FSCHECK
 */
public class MainActivity extends Activity {
    static final float[] SP = {12, 14, 16, 22, 28, 36, 57};

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        LinearLayout list = new LinearLayout(this);
        list.setOrientation(LinearLayout.VERTICAL);
        float density = getResources().getDisplayMetrics().density;
        float fontScale = getResources().getConfiguration().fontScale;
        StringBuilder json = new StringBuilder();
        json.append("{\"fontScale\":").append(fontScale)
            .append(",\"density\":").append(density)
            .append(",\"sdk\":").append(android.os.Build.VERSION.SDK_INT)
            .append(",\"sizes\":[");
        for (int i = 0; i < SP.length; i++) {
            TextView t = new TextView(this);
            t.setTextSize(TypedValue.COMPLEX_UNIT_SP, SP[i]);
            t.setText(SP[i] + " sp");
            list.addView(t);
            float dp = t.getTextSize() / density;
            if (i > 0) json.append(',');
            json.append("{\"sp\":").append(SP[i])
                .append(",\"dp\":").append(Math.round(dp * 100) / 100f).append('}');
        }
        json.append("]}");
        setContentView(list);
        Log.i("FSCHECK", json.toString());
    }
}
