package pl.lovestory.corporate

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast

class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        render()
    }

    override fun onResume() {
        super.onResume()
        // The user returns here after granting the overlay permission.
    }

    private fun render() {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(28, 48, 28, 28)
        }
        root.addView(TextView(this).apply {
            text = "♡ LOVE Story"
            textSize = 30f
            gravity = Gravity.CENTER
        }, ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
        root.addView(TextView(this).apply {
            text = "Małe, pływające logo"
            textSize = 20f
            setPadding(0, 24, 0, 12)
        })
        root.addView(TextView(this).apply {
            text = "Logo pojawi się nad innymi aplikacjami dopiero po Twojej zgodzie. Możesz je przesuwać i wyłączyć w każdej chwili. Aplikacja nie odczytuje zawartości ekranu ani danych innych aplikacji."
            textSize = 15f
            setPadding(0, 0, 0, 22)
        })
        root.addView(Button(this).apply {
            text = "Nadaj uprawnienie do wyświetlania"
            setOnClickListener {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")))
                }
            }
        }, ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
        root.addView(Button(this).apply {
            text = "Pokaż logo"
            setOnClickListener {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this@MainActivity)) {
                    Toast.makeText(this@MainActivity, "Najpierw nadaj uprawnienie wyświetlania.", Toast.LENGTH_LONG).show()
                } else {
                    val intent = Intent(this@MainActivity, LogoOverlayService::class.java)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(intent) else startService(intent)
                    Toast.makeText(this@MainActivity, "Logo LOVE Story jest widoczne.", Toast.LENGTH_SHORT).show()
                }
            }
        }, ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
        root.addView(Button(this).apply {
            text = "Ukryj logo / wyłącz"
            setOnClickListener { stopService(Intent(this@MainActivity, LogoOverlayService::class.java)) }
        }, ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
        root.addView(TextView(this).apply {
            text = "Działanie w tle jest sygnalizowane stałym powiadomieniem Androida. Zatrzymanie usługi usuwa logo."
            textSize = 13f
            setPadding(0, 22, 0, 0)
        })
        setContentView(root)
    }
}