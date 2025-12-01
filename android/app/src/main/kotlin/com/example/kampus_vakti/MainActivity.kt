package com.example.kampus_vakti // <-- DİKKAT: Burası senin dosyanın en üstünde ne yazıyorsa o kalsın!

import io.flutter.embedding.android.FlutterActivity
import android.os.Bundle // Bunu ekledik
import android.graphics.PixelFormat // Bunu ekledik
import android.view.WindowManager // Bunu ekledik

class MainActivity: FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // İŞTE SİHİRLİ KOD BU: Renk formatını RGBA_8888 (En yüksek kalite) yapıyoruz.
        window.setFormat(PixelFormat.RGBA_8888)
        // Gradientlerdeki geçişleri yumuşatmak için Dithering açıyoruz
        window.addFlags(WindowManager.LayoutParams.FLAG_DITHER)
    }
}