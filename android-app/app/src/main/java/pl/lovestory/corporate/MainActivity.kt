package pl.lovestory.corporate

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(28, 48, 28, 28)
        }
        root.addView(TextView(this).apply {
            text = "♡ LOVE Story"
            textSize = 28f
        })
        root.addView(TextView(this).apply {
            text = "Tryb Korporacyjny"
            textSize = 21f
            setPadding(0, 18, 0, 12)
        })
        root.addView(TextView(this).apply {
            text = "Wersja przygotowawcza dla Androida. Aktywacja kodem będzie działać dopiero po podłączeniu bezpiecznego serwera weryfikującego. Nie wpisuj tutaj prawdziwego kodu."
            textSize = 15f
        })
        root.addView(Button(this).apply {
            text = "Otwórz ustawienie uprawnienia nakładki"
            setOnClickListener {
                if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.M) {
                    val intent = Intent(
                        Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                        Uri.parse("package:$packageName")
                    )
                    startActivity(intent)
                }
            }
        }, ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
        root.addView(TextView(this).apply {
            text = "Po nadaniu zgody wróć do aplikacji. Samo uprawnienie nie uruchamia logo — nakładka będzie dostępna dopiero po wdrożeniu weryfikacji kodu i testach."
            textSize = 13f
            setPadding(0, 18, 0, 0)
        })
        setContentView(root)
    }
}
