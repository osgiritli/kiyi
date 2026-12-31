package app.kiyi;

import android.app.Activity;
import android.content.*;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.net.Uri;
import android.os.*;
import android.provider.MediaStore;
import android.view.WindowManager;
import android.webkit.*;
import java.io.*;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;

/** Kıyı'yı APK içindeki dosyalardan açar; internet varsa yeni sayfayı indirir, sonraki açılışta kullanır. */
public class MainActivity extends Activity {
  static final String HOST = "osgiritli.github.io", BASE = "https://" + HOST + "/kiyi/";
  static final int SURUM = 4;
  WebView w;
  ValueCallback<Uri[]> secim;
  Runnable sonra;

  public class Kopru {
    @JavascriptInterface public void kopyala(String s) {
      runOnUiThread(() -> ((ClipboardManager) getSystemService(CLIPBOARD_SERVICE)).setPrimaryClip(ClipData.newPlainText("Kıyı yedeği", s)));
    }
    /** Bitiş anına uyarı kurar; bildirim izni yoksa bir kez sorar. */
    @JavascriptInterface public void alarm(String bitis, String is, String b, String m) {
      long t = Long.parseLong(bitis);
      runOnUiThread(() -> {
        Uyari.kur(getApplicationContext(), t, is, b, m);
        if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission("android.permission.POST_NOTIFICATIONS") != PackageManager.PERMISSION_GRANTED) {
          sonra = () -> { if (System.currentTimeMillis() < t) Uyari.kur(getApplicationContext(), t, is, b, m); };
          requestPermissions(new String[]{"android.permission.POST_NOTIFICATIONS"}, 8);
        }
      });
    }
    @JavascriptInterface public void alarmIptal() { runOnUiThread(() -> { sonra = null; Uyari.iptal(getApplicationContext()); }); }
    /** Yolculukta ekranı açık ve loş tutar. */
    @JavascriptInterface public void ekran(boolean tut) {
      runOnUiThread(() -> {
        WindowManager.LayoutParams p = getWindow().getAttributes();
        p.screenBrightness = tut ? 0.12f : WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE;
        getWindow().setAttributes(p);
        if (tut) getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON); else getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
      });
    }
    /** Dosyayı İndirilenler/Kiyi içine yazar; aynı adlı eski dosyamızın üstüne geçer. */
    @JavascriptInterface public boolean kaydet(String ad, String tur, String metin) {
      if (Build.VERSION.SDK_INT < 29 || !ad.matches("[\\w.-]{1,80}")) return false;
      ContentResolver r = getContentResolver();
      Uri ana = MediaStore.Downloads.EXTERNAL_CONTENT_URI, u = null;
      String yer = Environment.DIRECTORY_DOWNLOADS + "/Kiyi/";
      try (Cursor c = r.query(ana, new String[]{"_id"}, "_display_name=? AND relative_path=?", new String[]{ad, yer}, null)) {
        if (c != null && c.moveToFirst()) u = ContentUris.withAppendedId(ana, c.getLong(0));
      }
      try {
        if (u == null) {
          ContentValues v = new ContentValues();
          v.put("_display_name", ad); v.put("mime_type", tur); v.put("relative_path", yer);
          u = r.insert(ana, v);
        }
        try (OutputStream o = r.openOutputStream(u, "wt")) { o.write(metin.getBytes(StandardCharsets.UTF_8)); }
        return true;
      } catch (Exception e) { return false; }
    }
  }

  @Override public void onRequestPermissionsResult(int k, String[] p, int[] s) {
    if (k == 8 && s.length > 0 && s[0] == PackageManager.PERMISSION_GRANTED && sonra != null) sonra.run();
    sonra = null;
  }
  @Override protected void onResume() { super.onResume(); Uyari.acik = true; bak(); }
  @Override protected void onPause() { Uyari.acik = false; super.onPause(); }

  @Override protected void onActivityResult(int k, int s, Intent d) {
    if (k == 7 && secim != null) { secim.onReceiveValue(s == RESULT_OK && d != null && d.getData() != null ? new Uri[]{d.getData()} : null); secim = null; }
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
    if ((getApplicationInfo().flags & ApplicationInfo.FLAG_DEBUGGABLE) != 0) WebView.setWebContentsDebuggingEnabled(true); // yalnızca deneme derlemesi
    w.setWebChromeClient(new WebChromeClient() {
      @Override public boolean onShowFileChooser(WebView v, ValueCallback<Uri[]> c, FileChooserParams p) {
        if (secim != null) secim.onReceiveValue(null);
        secim = c;
        String[] t = p.getAcceptTypes();
        boolean foto = t.length > 0 && t[0].startsWith("image/");
        try { startActivityForResult(new Intent(Intent.ACTION_GET_CONTENT).addCategory(Intent.CATEGORY_OPENABLE).setType(foto ? "image/*" : "*/*"), 7); }
        catch (ActivityNotFoundException e) { secim = null; return false; }
        return true;
      }
    });
    setContentView(w);
    w.loadUrl(BASE);
  }

  /** Her öne gelişte, en çok dakikada bir yeni sayfaya bakar; sayfa kendisi "Yenile" düğmesini gösterir. */
  long sonBakis;
  void bak() {
    if (SystemClock.elapsedRealtime() - sonBakis < 60000 && sonBakis != 0) return;
    sonBakis = SystemClock.elapsedRealtime();
    new Thread(() -> guncelle(new File(getFilesDir(), "index.html"))).start();
  }

  synchronized void guncelle(File yeni) {
    try {
      HttpURLConnection c = (HttpURLConnection) new URL(BASE + "index.html?t=" + System.currentTimeMillis() / 60000).openConnection();
      c.setUseCaches(false);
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
