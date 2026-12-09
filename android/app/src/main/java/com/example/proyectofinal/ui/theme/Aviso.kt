package com.example.proyectofinal.ui.theme

import android.app.Activity
import android.content.Context
import android.view.View
import android.widget.TextView
import android.widget.Toast
import androidx.core.content.ContextCompat
import com.example.proyectofinal.R
import com.google.android.material.snackbar.Snackbar

// Avisos con el estilo de la app (Snackbar) en lugar de los Toast del sistema.
// Se usa igual que Toast: Aviso.makeText(this, "texto", Toast.LENGTH_SHORT).show()
object Aviso {

    class Pendiente(private val ctx: Context, private val texto: CharSequence, private val largo: Boolean) {
        fun show() {
            val activity = ctx as? Activity
            val raiz = activity?.findViewById<View>(android.R.id.content)
            if (activity == null || raiz == null || activity.isFinishing) {
                // Sin pantalla visible: se usa el aviso del sistema
                Toast.makeText(ctx, texto, if (largo) Toast.LENGTH_LONG else Toast.LENGTH_SHORT).show()
                return
            }
            val barra = Snackbar.make(raiz, texto, if (largo) Snackbar.LENGTH_LONG else Snackbar.LENGTH_SHORT)
            barra.setBackgroundTint(ContextCompat.getColor(activity, R.color.diagno_superficie_elevada))
            barra.setTextColor(ContextCompat.getColor(activity, R.color.diagno_texto))
            barra.view.findViewById<TextView>(com.google.android.material.R.id.snackbar_text)?.maxLines = 3
            barra.show()
        }
    }

    fun makeText(ctx: Context, texto: CharSequence, duracion: Int) =
        Pendiente(ctx, texto, duracion == Toast.LENGTH_LONG)
}