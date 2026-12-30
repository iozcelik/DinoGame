package com.iozcelik.dinodunyasi.kontrol;

import android.app.Activity;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.pm.Signature;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.provider.DocumentsContract;
import android.text.TextUtils;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;

/** Local comparison only. Never installs, loads, or runs the selected APK. */
public final class CheckActivity extends Activity {
    private static final int PICK = 43;
    private static final String START = "Oyun dosyasını kontrol et";
    private static final String INTRO = "İndirilenler klasöründeki Dino43.apk dosyasını seç. "
            + "Dosyanın 0.4.3 sürümüyle aynı olup olmadığını ve Android’in paketi okuyup okuyamadığını kontrol edeceğiz.";
    private TextView title, explanation;
    private Button select;
    private Thread worker;

    private int dp(int size) {
        return Math.round(size * getResources().getDisplayMetrics().density);
    }

    private TextView line(LinearLayout parent, int size, int color, boolean bold, int gap) {
        TextView label = new TextView(this);
        label.setTextSize(size);
        label.setTextColor(color);
        label.setLineSpacing(0, 1.12f);
        if (bold) label.setTypeface(Typeface.DEFAULT_BOLD);
        label.setPadding(0, dp(gap), 0, 0);
        parent.addView(label);
        return label;
    }

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        int green = 0xff0c302a, gold = 0xffffc361, light = 0xffc9dfd7;
        ScrollView page = new ScrollView(this);
        page.setFillViewport(true);
        page.setBackgroundColor(green);
        page.setOnApplyWindowInsetsListener((v, i) -> {
            v.setPadding(i.getSystemWindowInsetLeft(), i.getSystemWindowInsetTop(),
                    i.getSystemWindowInsetRight(), i.getSystemWindowInsetBottom());
            return i;
        });
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setGravity(Gravity.CENTER);
        page.addView(root);
        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setPadding(dp(24), dp(22), dp(24), dp(22));
        root.addView(box);
        root.addOnLayoutChangeListener((v, l, t, r, b, ol, ot, or, ob) -> {
            int width = Math.min(dp(600), r - l);
            if (width > 0 && box.getLayoutParams().width != width) {
                box.getLayoutParams().width = width;
                box.requestLayout();
            }
        });
        line(box, 14, gold, true, 0).setText("DİNO KONTROL    /    0.4.3");
        title = line(box, 26, 0xffffffff, true, 16);
        title.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);
        explanation = line(box, 17, light, false, 10);
        select = new Button(this);
        select.setAllCaps(false);
        select.setText("Dino43.apk’yı seç");
        select.setTextSize(18);
        select.setTextColor(green);
        select.setMinHeight(dp(56));
        GradientDrawable shape = new GradientDrawable();
        shape.setCornerRadius(dp(15));
        shape.setColor(gold);
        select.setBackground(shape);
        select.setOnClickListener(v -> pick());
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(-1, -2);
        params.topMargin = dp(22);
        box.addView(select, params);
        line(box, 14, light, false, 18).setText("Yalnızca seçtiğin dosya incelenir. "
                + "Dosya yüklenmez, kurulmaz ve değiştirilmez.");
        line(box, 13, light, false, 8).setText("Android " + Build.VERSION.RELEASE
                + "   ·   " + TextUtils.join(", ", Build.SUPPORTED_ABIS));
        setContentView(page);
        show(START, INTRO);
    }

    private void show(String heading, String text) {
        title.setText(heading);
        explanation.setText(text);
        select.setEnabled(true);
        select.setAlpha(1);
    }

    private void pick() {
        // Some file managers mark APK downloads as generic binary files.
        Intent choose = new Intent(Intent.ACTION_OPEN_DOCUMENT)
                .setType("*/*").addCategory(Intent.CATEGORY_OPENABLE);
        if (Build.VERSION.SDK_INT >= 26) {
            choose.putExtra(DocumentsContract.EXTRA_INITIAL_URI, DocumentsContract
                    .buildDocumentUri("com.android.externalstorage.documents", "primary:Download"));
        }
        try {
            startActivityForResult(choose, PICK);
        } catch (android.content.ActivityNotFoundException | SecurityException e) {
            show("D1 · Dosya seçici açılamadı", "Android’in Dosyalar uygulamasını kontrol et.");
        }
    }

    @Override protected void onActivityResult(int request, int result, Intent data) {
        super.onActivityResult(request, result, data);
        if (request != PICK || result != RESULT_OK || data == null) return;
        Uri file = data.getData();
        if (file == null || !"content".equals(file.getScheme())) {
            show("D2 · Dosya açılamadı", "Dahili depolamadaki İndirilenler klasöründen seç.");
            return;
        }
        select.setEnabled(false);
        select.setAlpha(.65f);
        title.setText("Dosya kontrol ediliyor…");
        explanation.setText("Bu işlem birkaç saniye sürebilir.");
        worker = new Thread(() -> read(file), "DinoKontrol");
        worker.start();
    }

    private void finishCheck(String heading, String text) {
        runOnUiThread(() -> {
            if (!isDestroyed() && !isFinishing()) show(heading, text);
        });
    }

    private void read(Uri file) {
        File copy = null;
        try {
            if (getCacheDir().getUsableSpace() < Archive.LENGTH) {
                finishCheck("D3 · Boş alan yetersiz", "Kontrol için dahili depolamada en az 64 MB boş alan gerekiyor.");
                return;
            }
            copy = File.createTempFile("dino", ".apk", getCacheDir());
            Archive.Result result;
            try (InputStream input = getContentResolver().openInputStream(file);
                 FileOutputStream output = new FileOutputStream(copy)) {
                if (input == null) throw new IOException();
                result = Archive.copyAndCheck(input, output);
            }
            if (result == Archive.Result.SAME) {
                parse(copy);
            } else if (result == Archive.Result.SHORT) {
                finishCheck("D4 · Dosya daha küçük", "Dino43.apk dosyasını seçtiysen indirme eksik olabilir. "
                        + "Beklenen boyut 63.604.566 bayt.");
            } else if (result == Archive.Result.LONG) {
                finishCheck("D5 · Dosya daha büyük", "Seçilen dosya 0.4.3 paketiyle eşleşmiyor. Dino43.apk dosyasını seç.");
            } else {
                finishCheck("D6 · İçerik farklı", "Boyut doğru ama içerik GitHub’daki Dino43.apk ile eşleşmiyor. "
                        + "Bu dosyayı kurma.");
            }
        } catch (IOException | RuntimeException e) {
            finishCheck("D2 · Dosya okunamadı", "Dino43.apk’yı dahili depolamaya kopyalayıp tekrar seç. "
                    + "Boş alanı da kontrol et.");
        } finally {
            if (copy != null) copy.delete();
        }
    }

    @SuppressWarnings("deprecation")
    private void parse(File copy) {
        try {
            boolean modern = Build.VERSION.SDK_INT >= 28;
            PackageInfo info = getPackageManager().getPackageArchiveInfo(copy.getAbsolutePath(),
                    modern ? PackageManager.GET_SIGNING_CERTIFICATES : PackageManager.GET_SIGNATURES);
            if (info != null && Archive.PACKAGE.equals(info.packageName) && info.versionCode == 7) {
                Signature[] signatures = modern && info.signingInfo != null
                        ? info.signingInfo.getApkContentsSigners() : info.signatures;
                if (signatures != null && signatures.length == 1
                        && Archive.sameSigner(signatures[0].toByteArray())) {
                    finishCheck("D0 · Dosya doğrulandı", "Dino43.apk GitHub’daki dosyayla aynı. Android oyun paketini ve "
                            + "imzasını okuyabildi. Kurulum hâlâ başarısızsa başka bir dosya yöneticisinden açmayı dene.");
                    return;
                }
                finishCheck("D8 · İmza bilgisi okunamadı", "İçerik aynı, ancak Android beklenen imza bilgilerini vermedi.");
                return;
            }
        } catch (RuntimeException ignored) {
            // Android can throw instead of returning null on some devices.
        }
        finishCheck("D7 · Paket okunamadı", "Dosya GitHub’dakiyle aynı, ancak Android paket bilgilerini okuyamadı.");
    }

    @Override protected void onDestroy() {
        if (worker != null) worker.interrupt();
        super.onDestroy();
    }
}
