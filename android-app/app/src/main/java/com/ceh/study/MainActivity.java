package com.ceh.study;
import android.app.Activity;
import android.os.Bundle;
import android.webkit.WebView;
import android.webkit.WebSettings;
import android.webkit.JavascriptInterface;
import android.speech.tts.TextToSpeech;
import java.util.Locale;

public class MainActivity extends Activity {
  private WebView w;
  private TextToSpeech tts;

  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    tts = new TextToSpeech(this, status -> {
      if (status == TextToSpeech.SUCCESS && tts != null) tts.setLanguage(Locale.ITALIAN);
    });
    w = new WebView(this);
    WebSettings s = w.getSettings();
    s.setJavaScriptEnabled(true);
    s.setDomStorageEnabled(true);
    w.addJavascriptInterface(new Bridge(), "Android");
    // Android 15 (targetSdk 35) disegna edge-to-edge: pad la WebView sotto barra di stato e nav.
    w.setOnApplyWindowInsetsListener((v, insets) -> {
      v.setPadding(insets.getSystemWindowInsetLeft(), insets.getSystemWindowInsetTop(),
                   insets.getSystemWindowInsetRight(), insets.getSystemWindowInsetBottom());
      return insets.consumeSystemWindowInsets();
    });
    getWindow().setStatusBarColor(0xFF0D1117);
    getWindow().setNavigationBarColor(0xFF161B22);
    setContentView(w);
    w.loadUrl("file:///android_asset/index.html");
  }

  public class Bridge {
    @JavascriptInterface public void speak(String t) {
      runOnUiThread(() -> { if (tts != null) tts.speak(t, TextToSpeech.QUEUE_FLUSH, null, "ceh"); });
    }
    @JavascriptInterface public void stop() {
      runOnUiThread(() -> { if (tts != null) tts.stop(); });
    }
  }

  @Override public void onBackPressed() {
    if (w.canGoBack()) w.goBack(); else super.onBackPressed();
  }
  @Override protected void onDestroy() {
    if (tts != null) { tts.stop(); tts.shutdown(); }
    super.onDestroy();
  }
}
