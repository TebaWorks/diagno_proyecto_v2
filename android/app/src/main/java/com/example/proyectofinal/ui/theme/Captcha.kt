package com.example.proyectofinal.ui.theme

import android.util.Log
import android.widget.Toast
import androidx.fragment.app.FragmentActivity
import com.example.proyectofinal.BuildConfig
import com.hcaptcha.sdk.HCaptcha
import com.hcaptcha.sdk.HCaptchaConfig
import com.hcaptcha.sdk.HCaptchaError
import com.hcaptcha.sdk.HCaptchaTheme

// Pide verificar que es una persona antes de continuar (ingreso con Google y registro)
object Captcha {
    fun verificar(activity: FragmentActivity, alPasar: () -> Unit) {
        if (!Conexion.hayInternet(activity)) {
            Aviso.makeText(activity, "Necesitas internet para continuar", Toast.LENGTH_SHORT).show()
            return
        }
        val config = HCaptchaConfig.builder()
            .siteKey(BuildConfig.HCAPTCHA_SITE_KEY)
            .locale("es")
            .theme(HCaptchaTheme.DARK)
            .build()

        val hCaptcha = HCaptcha.getClient(activity).setup(config)
        hCaptcha.addOnSuccessListener { alPasar() }
        hCaptcha.addOnFailureListener { e ->
            Log.w("CAPTCHA", "Verificación no completada: ${e.hCaptchaError}")
            if (e.hCaptchaError != HCaptchaError.CHALLENGE_CLOSED) {
                Aviso.makeText(
                    activity,
                    "No pudimos verificar que eres una persona. Intenta de nuevo.",
                    Toast.LENGTH_LONG
                ).show()
            }
        }
        hCaptcha.verifyWithHCaptcha()
    }
}