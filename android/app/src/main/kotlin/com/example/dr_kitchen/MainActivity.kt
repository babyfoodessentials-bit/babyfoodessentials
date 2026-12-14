package com.babyfoodessentials.app

import android.view.WindowManager.LayoutParams // إضافة استدعاء الحماية
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine // إضافة محرك فلاتر

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // هذا السطر هو المسؤول عن منع تصوير الشاشة 🚫
        // سيجعل الشاشة تظهر سوداء تماماً في السكرين شوت أو تسجيل الفيديو
        window.addFlags(LayoutParams.FLAG_SECURE)
    }
}