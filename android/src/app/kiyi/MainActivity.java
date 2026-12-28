package app.kiyi;

import android.app.Activity;
import android.content.*;
import android.net.Uri;
import android.os.Bundle;
import android.webkit.*;
import java.io.*;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;

/** Kıyı'yı APK içindeki dosyalardan açar; internet varsa yeni sayfayı indirir, sonraki açılışta kullanır. */
public class MainActivity extends Activity {
  static final String HOST = "osgiritli.github.io", BASE = "https://" + HOST + "/kiyi/";
  static final int SURUM = 1;
  WebView w;

  public class Kopru {
    @JavascriptInterface public void kopyala(String s) {
      runOnUiThread(() -> ((ClipboardManager) getSystemService(CLIPBOARD_SERVICE)).setPrimaryClip(ClipData.newPlainText("Kıyı yedeği", s)));
    }
  }

  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    File yeni = new File(getFilesDir(), "index.html");
    SharedPreferences p = getSharedPreferences("k", 0);
    if (p.getInt("s", 0) != SURUM) { yeni.delete(); p.edit().putInt("s", SURUM).apply(); }
    w = new WebView(this);
    WebSettings s = w.getSettings();
    s.setJavaScriptEnabled(true);
    s.setDomStorageEnabled(true);
    s.setAllowFileAccess(false);
    s.setAllowContentAccess(false);
    s.setCacheMode(WebSettings.LOAD_CACHE_ELSE_NETWORK); // yalnızca yazı tipleri ağdan gelir
    s.setUserAgentString(s.getUserAgentString() + " KiyiApk/" + SURUM);
    w.addJavascriptInterface(new Kopru(), "KiyiApk");
    w.setWebViewClient(new WebViewClient() {
      @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
        if (r.getUrl().toString().startsWith(BASE)) return false;
        try { startActivity(new Intent(Intent.ACTION_VIEW, r.getUrl())); } catch (ActivityNotFoundException e) { }
        return true;
      }
      @Override public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) {
        Uri u = r.getUrl();
        if (!HOST.equals(u.getHost())) return null;
        String n = u.getPath() == null ? "" : u.getPath().replaceFirst("^/kiyi/", "");
        if (n.isEmpty()) n = "index.html";
        try {
          InputStream in = n.equals("index.html") && yeni.exists() ? new FileInputStream(yeni) : getAssets().open(n);
          String m = n.endsWith(".html") ? "text/html" : n.endsWith(".png") ? "image/png" : "application/json";
          return new WebResourceResponse(m, "UTF-8", in);
        } catch (IOException e) {
          return new WebResourceResponse("text/plain", "UTF-8", 404, "Yok", null, new ByteArrayInputStream(new byte[0]));
        }
      }
      @Override public boolean onRenderProcessGone(WebView v, RenderProcessGoneDetail d) { recreate(); return true; }
    });
    setContentView(w);
    w.loadUrl(BASE);
    new Thread(() -> guncelle(yeni)).start();
  }

  void guncelle(File yeni) {
    try {
      HttpURLConnection c = (HttpURLConnection) new URL(BASE + "index.html").openConnection();
      c.setConnectTimeout(8000); c.setReadTimeout(15000); c.setInstanceFollowRedirects(false);
      if (c.getResponseCode() != 200) return;
      ByteArrayOutputStream o = new ByteArrayOutputStream();
      try (InputStream in = c.getInputStream()) { byte[] b = new byte[16384]; for (int n; (n = in.read(b)) > 0; ) o.write(b, 0, n); }
      String t = new String(o.toByteArray(), StandardCharsets.UTF_8);
      if (!t.contains("<title>Kıyı</title>") || !t.trim().endsWith("</html>")) return;
      File g = new File(getFilesDir(), "indir.tmp");
      try (FileOutputStream f = new FileOutputStream(g)) { f.write(o.toByteArray()); f.getFD().sync(); }
      g.renameTo(yeni);
    } catch (IOException e) { /* internet yok: eldeki sürümle devam */ }
  }

  @Override public void onBackPressed() {
    w.evaluateJavascript("!!(window.kiyiGeri&&kiyiGeri())", v -> { if (!"true".equals(v)) moveTaskToBack(true); });
  }
  @Override protected void onDestroy() { w.destroy(); super.onDestroy(); }
}
