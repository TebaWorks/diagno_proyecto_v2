# Diagno

Aplicación Android de **asistencia preventiva para la mantención automotriz**, con inteligencia artificial en línea y sin conexión.
Proyecto de Título TIHI84 – INACAP · Académico guía: Manuel Rojas
Equipo: Mathias Muñoz · Rody Sebastián Ñehuen · Mauricio Robles
Versión actual: **1.2**

> Diagno orienta y deriva a un taller cuando corresponde. No reemplaza una inspección mecánica ni entrega diagnósticos definitivos.

## Descarga
El APK firmado está en **[Releases](../../releases)** (`Diagno-release.apk`).

## Funcionalidades
- **Cuentas:** registro en dos pasos con validaciones, verificación anti-bots (hCaptcha), verificación del correo con código de 6 dígitos, inicio con Google, recuperación de contraseña y eliminación de cuenta.
- **Sesión persistente:** una vez iniciada, la app funciona sin internet.
- **Protección de datos:** consentimiento explícito y versionado, política de privacidad en la app y supresión de la cuenta. Considera la Ley 19.628 y aplica desde el diseño los principios de la Ley 21.719.
- **Vehículos y chequeos:** registro de uno o más vehículos y chequeos preventivos guiados paso a paso.
- **Asistente en línea (Gemini + Tavily):** responde con los datos del vehículo y el nivel del usuario (novato, intermedio o avanzado), calcula el estado de mantención, busca en la web solo si falta información y deriva a taller ante riesgos.
- **Historial:** las conversaciones se guardan y se pueden continuar.
- **Modo sin conexión:** fichas sincronizadas al teléfono, búsqueda por palabras clave y sinónimos y, si está instalado, el modelo Gemma local anclado a esas fichas. Si no hay información confiable, se abstiene y deriva.

## Arquitectura
```
App Android (Kotlin + XML)
 ├─ SQLite: fichas sin conexión
 ├─ Gemma 4 E2B con LiteRT-LM (opcional, 2,59 GB, verificado con SHA-256)
 ├─ hCaptcha: verificación antes del registro y del acceso con Google
 └─ HTTPS + JWT ──► Supabase (us-east-1)
                     ├─ Auth (correo con código, Google)
                     ├─ PostgreSQL: 18 tablas, todas con RLS
                     ├─ Storage: bucket privado "fotos"
                     └─ Edge Functions
                          ├─ chat ──► Gemini 3.1 Flash-Lite
                          │        └─► Tavily (solo si falta información)
                          └─ eliminar-cuenta
Cloudflare R2: distribución del modelo Gemma
```
El teléfono nunca llama directo a Gemini ni a Tavily: todas las solicitudes pasan por la Edge Function `chat`, que es la única que tiene las claves.

## Tecnologías
| Capa | Tecnología |
|---|---|
| App | Kotlin + XML + Material 3, supabase-kt, Credential Manager, CameraX, LiteRT-LM, hCaptcha |
| Backend | Supabase: Auth, PostgreSQL con RLS, Storage, Edge Functions (TypeScript/Deno) |
| IA | Google Gemini (en línea), Gemma (en el dispositivo), Tavily (búsqueda web) |
| Calidad | Pruebas unitarias con Gradle, GitHub Actions (CI) |

## Estructura
- `android/` – aplicación (abrir esta carpeta en Android Studio)
- `supabase/functions/` – funciones `chat` y `eliminar-cuenta`
- `supabase/migrations/` – esquema, funciones y políticas RLS, en orden (`014_politicas_rls.sql` contiene las políticas vigentes en producción)
- `docs/` – informe final, diagramas, evidencia de pruebas y capturas
- `.github/workflows/android.yml` – integración continua
- `subir.ps1` – despliega las funciones y sube los cambios

## Requisitos
- Android Studio (versión reciente) con JDK 17
- Teléfono o emulador con **Android 8.0 o superior** (API 26)
- Node.js, para usar la CLI de Supabase con `npx` (solo si se despliega el backend)

## Compilar la app
1. Clonar el repositorio y abrir la carpeta `android/` en Android Studio.
2. Esperar la sincronización de Gradle.
3. **Run** para una versión de desarrollo (debug).

La URL de Supabase, su clave pública y la clave pública del sitio de hCaptcha están en `android/app/build.gradle.kts`. No se necesita ningún archivo adicional para compilar.

### Versión firmada (release)
1. **Build → Generate Signed App Bundle / APK → APK**.
2. Usar un keystore propio. **El keystore nunca se sube al repositorio.**
3. Variante **release**.
4. Para que el inicio con Google funcione en release, registrar el SHA-1 de ese keystore como cliente Android en Google Cloud.

> R8 está desactivado (`optimization { enable = false }`) porque rompía la serialización de supabase-kt.

## Instalar el APK
1. Descargar `Diagno-release.apk` desde Releases.
2. En el teléfono, permitir la instalación de aplicaciones desde esa fuente.
3. Si había una versión de desarrollo instalada, desinstalarla primero: Android no acepta una actualización con una firma distinta.

## Montar el backend (Supabase)
1. Crear un proyecto en Supabase.
2. Ejecutar los scripts de `supabase/migrations/` en orden desde el SQL Editor. Crean las tablas, las funciones y las políticas RLS (incluidas las del bucket `fotos`).
3. En **Storage**, crear el bucket `fotos` como **privado**.
4. **Authentication:**
   - Correo con código OTP de 6 dígitos y SMTP propio.
   - Proveedor Google con el Client ID web, y un cliente Android por cada SHA-1 (debug y release).
5. Crear los secretos de las funciones (solo los nombres; los valores nunca van en el repositorio):
   ```
   npx supabase secrets set GEMINI_API_KEY=... TAVILY_API_KEY=... GEMINI_MODEL=gemini-3.1-flash-lite GEMINI_MODEL_FICHAS=gemini-3.1-flash-lite --remote=<ref-del-proyecto>
   ```
6. Desplegar las funciones:
   ```
   npx supabase functions deploy chat --remote=<ref-del-proyecto>
   npx supabase functions deploy eliminar-cuenta --remote=<ref-del-proyecto>
   ```
7. En `android/app/build.gradle.kts`, reemplazar la URL y la clave pública de Supabase por las del proyecto nuevo, y la clave del sitio de hCaptcha por una propia (dashboard.hcaptcha.com).

## Pruebas
Desde la carpeta `android/`:
```
.\gradlew.bat testDebugUnitTest
```
GitHub Actions ejecuta las pruebas unitarias y compila el APK en cada push a `main`. Además se hicieron pruebas de la API (consulta normal, fuera de catálogo y emergencia), aislamiento entre cuentas (RLS), pruebas exploratorias en dispositivo físico y sesiones con usuarios externos (UAT). Los detalles están en `docs/`.

## Seguridad
- El repositorio solo contiene claves **públicas**: la de Supabase, protegida por RLS en las 18 tablas, y la del sitio de hCaptcha.
- Las claves de Gemini y Tavily son secretos del servidor y solo las lee la Edge Function `chat`.
- hCaptcha verifica que sea una persona antes de crear una cuenta o de ingresar con Google.
- La función `chat` limita el tamaño de los mensajes y las consultas por minuto, y no expone detalles internos en sus errores.
- Las respuestas del asistente solo las puede escribir el servidor; el usuario solo puede insertar sus propios mensajes.
- Las fotos se guardan en un bucket privado, separadas por carpeta de usuario.
- El modelo Gemma se descarga solo por HTTPS y se verifica con SHA-256 antes de activarse.

## Limitaciones conocidas
- No lee OBD-II ni analiza audio; no hay versión iOS, pagos ni notificaciones push.
- Las fotos y el análisis completo requieren internet.
- El captcha se verifica del lado del cliente; la validación del token en el servidor (protección de captcha de Supabase Auth) queda como mejora.
- Faltan métricas cuantitativas de uso (tiempo de tarea, precisión de las orientaciones).

## Documentación
En `docs/`: informe final, diagramas (BPMN, C4, secuencia UML), matriz de casos de prueba, evidencia de pruebas y capturas.