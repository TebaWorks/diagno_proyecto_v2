package com.example.proyectofinal.ui.theme

import android.content.Intent
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.widget.LinearLayout
import android.widget.TextView
import androidx.activity.ComponentActivity
import androidx.activity.enableEdgeToEdge
import androidx.core.content.ContextCompat
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import com.example.proyectofinal.R
import com.google.android.material.button.MaterialButton

// Guía de inicio rápido: recorre las funciones principales de Diagno
class GuiaInicioActivity : ComponentActivity() {

    private data class Paso(
        val numero: String,
        val titulo: String,
        val texto: String,
        val accion: String?,
        val destino: Class<*>?
    )

    private val pasos = listOf(
        Paso("1", "Bienvenido a Diagno",
            "Diagno te ayuda a cuidar tu auto antes de que algo falle. " +
                    "En menos de un minuto te mostramos lo esencial.",
            null, null),
        Paso("2", "Registra tu vehículo",
            "Agrega marca, modelo, año y kilometraje. Con eso las respuestas " +
                    "se adaptan a tu auto y no a uno genérico.",
            "Ir a Mis vehículos", VehiculoActivity::class.java),
        Paso("3", "Pregunta al asistente",
            "Cuéntale al chat qué notas: ruidos, luces en el tablero o una foto " +
                    "del problema. Te dirá qué revisar y si es seguro seguir manejando.",
            "Abrir el chat", chat_con_ia::class.java),
        Paso("4", "Haz un chequeo guiado",
            "Revisa paso a paso neumáticos, niveles, luces y frenos. " +
                    "Ideal antes de un viaje largo.",
            "Comenzar chequeo", ChequeoGuiadoActivity::class.java),
        Paso("5", "Funciona sin señal",
            "Tus consultas quedan en el Historial y puedes continuarlas. " +
                    "Si te quedas sin internet, Diagno responde con la información " +
                    "guardada en tu teléfono.",
            "Ver mi historial", HistorialActivity::class.java)
    )

    private var actual = 0

    private lateinit var tvNumero: TextView
    private lateinit var tvTitulo: TextView
    private lateinit var tvTexto: TextView
    private lateinit var btnAccion: MaterialButton
    private lateinit var btnAnterior: MaterialButton
    private lateinit var btnSiguiente: MaterialButton
    private lateinit var puntos: LinearLayout

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()

        val dp = resources.displayMetrics.density
        fun px(v: Int) = (v * dp).toInt()
        fun color(id: Int) = ContextCompat.getColor(this, id)

        val raiz = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(color(R.color.diagno_fondo))
            setPadding(px(24), px(16), px(24), px(24))
        }

        // Cerrar
        raiz.addView(TextView(this).apply {
            text = "Cerrar"
            setTextColor(color(R.color.diagno_texto_sec))
            textSize = 15f
            setPadding(px(8), px(8), px(8), px(8))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { gravity = Gravity.END }
            setOnClickListener { finish() }
        })

        raiz.addView(View(this), LinearLayout.LayoutParams(0, 0, 1f))

        // Círculo con el número del paso
        tvNumero = TextView(this).apply {
            gravity = Gravity.CENTER
            textSize = 32f
            setTypeface(typeface, Typeface.BOLD)
            setTextColor(color(android.R.color.white))
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(color(R.color.diagno_naranja))
            }
            layoutParams = LinearLayout.LayoutParams(px(88), px(88)).apply {
                gravity = Gravity.CENTER_HORIZONTAL
            }
        }
        raiz.addView(tvNumero)

        tvTitulo = TextView(this).apply {
            gravity = Gravity.CENTER
            textSize = 24f
            setTypeface(typeface, Typeface.BOLD)
            setTextColor(color(R.color.diagno_texto))
            setPadding(0, px(28), 0, px(12))
        }
        raiz.addView(tvTitulo)

        tvTexto = TextView(this).apply {
            gravity = Gravity.CENTER
            textSize = 16f
            setLineSpacing(0f, 1.2f)
            setTextColor(color(R.color.diagno_texto_sec))
        }
        raiz.addView(tvTexto)

        btnAccion = MaterialButton(
            this, null, com.google.android.material.R.attr.materialButtonOutlinedStyle
        ).apply {
            isAllCaps = false
            setTextColor(color(R.color.diagno_naranja))
            strokeColor = ContextCompat.getColorStateList(context, R.color.diagno_naranja)
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { gravity = Gravity.CENTER_HORIZONTAL; topMargin = px(24) }
        }
        raiz.addView(btnAccion)

        raiz.addView(View(this), LinearLayout.LayoutParams(0, 0, 1f))

        // Indicador de páginas
        puntos = LinearLayout(this).apply {
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, px(20))
        }
        raiz.addView(puntos)

        // Anterior / Siguiente
        val fila = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        btnAnterior = MaterialButton(
            this, null, com.google.android.material.R.attr.materialButtonOutlinedStyle
        ).apply {
            text = "Anterior"
            isAllCaps = false
            setTextColor(color(R.color.diagno_texto))
            strokeColor = ContextCompat.getColorStateList(context, R.color.diagno_borde)
            layoutParams = LinearLayout.LayoutParams(0, px(52), 1f).apply { marginEnd = px(8) }
            setOnClickListener { if (actual > 0) { actual--; mostrar() } }
        }
        btnSiguiente = MaterialButton(this).apply {
            isAllCaps = false
            setBackgroundColor(color(R.color.diagno_naranja))
            setTextColor(color(android.R.color.white))
            layoutParams = LinearLayout.LayoutParams(0, px(52), 1f).apply { marginStart = px(8) }
            setOnClickListener {
                if (actual < pasos.lastIndex) { actual++; mostrar() } else finish()
            }
        }
        fila.addView(btnAnterior)
        fila.addView(btnSiguiente)
        raiz.addView(fila)

        setContentView(raiz)
        ViewCompat.setOnApplyWindowInsetsListener(raiz) { v, insets ->
            val b = insets.getInsets(WindowInsetsCompat.Type.systemBars())
            v.setPadding(px(24), b.top + px(16), px(24), b.bottom + px(24))
            insets
        }

        mostrar()
    }

    private fun mostrar() {
        val p = pasos[actual]
        val dp = resources.displayMetrics.density

        tvNumero.text = p.numero
        tvTitulo.text = p.titulo
        tvTexto.text = p.texto

        if (p.destino != null) {
            btnAccion.visibility = View.VISIBLE
            btnAccion.text = p.accion
            btnAccion.setOnClickListener { startActivity(Intent(this, p.destino)) }
        } else {
            btnAccion.visibility = View.INVISIBLE
        }

        btnAnterior.isEnabled = actual > 0
        btnAnterior.alpha = if (actual > 0) 1f else 0.4f
        btnSiguiente.text = if (actual == pasos.lastIndex) "Empezar" else "Siguiente"

        puntos.removeAllViews()
        pasos.indices.forEach { i ->
            puntos.addView(View(this).apply {
                background = GradientDrawable().apply {
                    cornerRadius = 8 * dp
                    setColor(
                        ContextCompat.getColor(
                            context,
                            if (i == actual) R.color.diagno_naranja else R.color.diagno_borde
                        )
                    )
                }
                layoutParams = LinearLayout.LayoutParams(
                    ((if (i == actual) 22 else 8) * dp).toInt(), (8 * dp).toInt()
                ).apply { marginStart = (4 * dp).toInt(); marginEnd = (4 * dp).toInt() }
            })
        }
    }
}