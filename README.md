# Automate The Internet — Mobile

App Flutter (Android) para **practicar automatización móvil con Appium**. Reúne en un solo lugar las pantallas y retos que aparecen en apps reales: formularios, login/signup con OTP, pasarela de pago con 3‑D Secure, controles nativos, listas con scroll infinito, esperas, requests HTTP simulados, navegación, diálogos (Flutter y **nativos de Android**) y gestos.

Todo funciona **offline**: las peticiones las responde un backend simulado en memoria con latencia, códigos HTTP y cuerpos JSON reales.

---

## 1. Ejecutar la app

```bash
flutter pub get
flutter run                      # en un emulador/dispositivo Android
flutter build apk --debug        # genera build/app/outputs/flutter-apk/app-debug.apk
flutter test                     # pruebas unitarias y de widgets
```

## 2. Configurar Appium (UiAutomator2)

```json
{
  "platformName": "Android",
  "appium:automationName": "UiAutomator2",
  "appium:app": "/ruta/a/app-debug.apk",
  "appium:appPackage": "com.example.automate_the_internet_mobile",
  "appium:appActivity": ".MainActivity",
  "appium:newCommandTimeout": 120
}
```

### Cómo localizar elementos

Cada elemento interactivo tiene un id estable. En Flutter se asigna con `Semantics(identifier: ...)` y Android lo expone como **`resource-id`**:

| Estrategia | Ejemplo |
|---|---|
| Id (recomendado) | `AppiumBy.id("login_email_input")` |
| UiSelector | `AppiumBy.androidUIAutomator("new UiSelector().resourceId(\"login_email_input\")")` |
| XPath (evitar si hay id) | `//*[@resource-id="login_email_input"]` |
| Accessibility id | botones con icono tienen tooltip, p. ej. `"Show password"` |

Notas:

- Convención de ids: `<pantalla>_<elemento>_<tipo>` → `login_submit_button`, `form_email_input`, `controls_volume_value`.
- Los ids también son `ValueKey`, así que sirven con **Appium Flutter Integration Driver** (`byValueKey`).
- Flutter dibuja su propia UI: el texto visible de un nodo puede estar en el atributo `text` o en `content-desc`. Si `getText()` devuelve vacío, prueba `getAttribute("content-desc")`.
- Los botones, checkboxes, switches y tiles exponen su estado (`enabled`, `checked`, `selected`) en el mismo elemento que tiene el id.
- La app activa el árbol de accesibilidad al arrancar (`ensureSemantics`), así que UiAutomator2 ve todos los elementos desde el primer frame.
- Los **Toast y AlertDialog nativos** (pantalla *Alerts & Dialogs*) son vistas reales de Android: se localizan con `//android.widget.Toast` y `android:id/button1` / `android:id/button2`.

## 3. Datos de prueba

**Cuentas** (contraseña para todas: `Test1234!`)

| Email | Comportamiento |
|---|---|
| `tester@automation.com` | Login exitoso |
| `locked@automation.com` | Error 423 "account locked" |
| `slow@automation.com` | Login exitoso tras +5 s (espera larga) |
| `mfa@automation.com` | Pide OTP `123456` |

Las cuentas creadas en *Sign up* se pueden usar para iniciar sesión mientras la app siga abierta.

**Código OTP / 3‑D Secure:** `123456`

**Tarjetas** (cualquier fecha futura y cualquier CVV)

| Número | Resultado |
|---|---|
| `4242 4242 4242 4242` | Aprobada |
| `4000 0027 6000 3184` | Requiere 3‑D Secure (OTP `123456`) |
| `4000 0000 0000 0002` | Rechazada (pantalla de error) |
| `4000 0000 0000 9995` | Fondos insuficientes |
| `4000 0000 0000 0119` | Error de procesamiento 500 (mensaje en línea) |
| Cualquier otro número válido (Luhn) | Aprobada |

## 4. Pantallas y retos

La app abre con un **splash de 2,5 s** (primer reto: esperar a `home_screen_title`). El Home lista cada módulo con id `home_card_<modulo>`.

### Login & Sign up (`home_card_auth`)
- **Login**: `login_email_input`, `login_password_input`, `login_password_input_toggle`, `login_remember_checkbox`, `login_submit_button`, `login_error_message`, `login_forgot_password_link`, `login_signup_link`.
- **Sign up**: validación en vivo, checklist de contraseña con estado `checked` (`signup_rule_length|upper|lower|digit|special`), términos obligatorios, diálogo de éxito (`signup_success_continue_button`) que regresa al login con el email precargado.
- **OTP**: 6 casillas (`otp_digit_1` … `otp_digit_6`) con avance automático de foco; enviar el código completo a una casilla las llena todas. Botón de reenvío habilitado tras 30 s (`otp_resend_timer` → `otp_resend_button`).
- **Forgot / Reset password**: email → OTP → nueva contraseña → vuelve al login con snackbar.
- **Profile**: `profile_welcome_message`, logout con diálogo de confirmación.

### Forms (`home_card_forms`)
Formulario largo con teclados distintos (email, teléfono, número, URL, multilínea con contador), radio group, dropdown, date picker, time picker, chips, switch y checkbox. Los errores aparecen tras el primer envío. El resultado se muestra en otra pantalla con un id por campo (`result_full_name`, `result_email`, …).

### Controls (`home_card_controls`)
Cada sección tiene un *readout* con el valor actual para validar:
checkbox tri‑estado "select all" y uno deshabilitado · radios con opción deshabilitada · switches dependientes (Location requiere Wi‑Fi) · dropdown clásico · **dropdown con búsqueda** (`DropdownMenu`) · **dropdowns dependientes** (país → ciudad) · menú overflow · choice chips y chips eliminables · segmented button · slider y range slider · stepper con límites · rating de estrellas.

### Lists & Scrolling (`home_card_lists`)
Pestañas `lists_tab_<x>`:
- **Scroll**: 100 filas lazy; busca el ítem 87 ("You found me!"). Las filas fuera de pantalla **no existen** hasta hacer scroll.
- **Search**: filtro en vivo con contador y estado vacío.
- **Swipe**: deslizar a la derecha archiva y a la izquierda borra, con UNDO.
- **Refresh**: pull‑to‑refresh (1,5–3 s).
- **Infinite**: paginación contra el API simulado; loader al final y mensaje "You reached the end".
- **Reorder**: arrastrar desde el handle (`lists_reorder_handle_<item>`).
- **Expand**: FAQ cuyo contenido solo existe al expandir.

### Shop & Payments (`home_card_shop`)
Catálogo (carga, filtros por categoría, orden, producto agotado con botón deshabilitado) → detalle → carrito (cantidades limitadas por stock, eliminar con confirmación) → diálogo *login o invitado* → envío (formulario + método de envío) → pago (formato automático de tarjeta y fecha, marca detectada, vista previa de la tarjeta, overlay de "Processing payment…") → 3‑D Secure → confirmación con número de orden. El botón atrás está bloqueado mientras se procesa el pago.

### Waits & Synchronization (`home_card_waits`)
1. Elemento que aparece a los 3 s · 2. Loader que desaparece a los 4 s · 3. Botón habilitado tras una cuenta regresiva · 4. Barra de progreso hasta 100 % · 5. Texto que cambia (Pending → Delivered) · 6. **Delay aleatorio 1–8 s** (un `sleep` fijo fallará) · 7. Validación asíncrona con debounce · 8. Mensaje que desaparece a los 2 s · 9. Redirección automática a otra pantalla.
El botón `waits_reset_button` reinicia todos los escenarios.

### API Requests (`home_card_api`)
- Selecciona un endpoint (`api_endpoint_dropdown`), edita el JSON del body, envía y valida `api_response_status` ("200 OK", "404 Not Found"…), `api_response_time` y `api_response_body`.
- **Network conditions** (aplica a toda la app): latencia 0–5 s, latencia aleatoria, forzar error 500, modo offline. Ideal para probar estados de error y reintento en las demás pantallas.
- **Request log** (`api_log_button`): historial de todas las peticiones hechas por la app.
- **Users directory**: estados de carga/vacío/error, búsqueda en servidor con debounce, detalle en bottom sheet y borrado con confirmación (DELETE).

Endpoints simulados: `POST /auth/login|signup|forgot-password|verify-otp|reset-password`, `GET /users?page=&limit=&q=`, `GET|DELETE /users/{id}`, `GET /products`, `POST /payments`, `POST /payments/{id}/confirm`, `POST /echo`, `GET /status/{code}`, `GET /delay/{seconds}`.

### Navigation (`home_card_navigation`)
Drawer (`nav_drawer_button`), tabs con swipe, bottom navigation que conserva el estado de cada pestaña, back stack de 5 niveles con "volver al inicio" y una pantalla que **devuelve un resultado** (`nav_picked_color_value`). El botón atrás de Android funciona en todas.

### Alerts & Dialogs (`home_card_alerts`)
Alerta simple, confirmación (confirmar / cancelar / tocar fuera), prompt con input, diálogo de opciones, diálogo no descartable que requiere marcar un checkbox, diálogo de carga de 3 s, bottom sheet, snackbar con UNDO, material banner, tooltip (long press), date / date range / time pickers y **Toast + AlertDialog nativos**. El resultado de cada acción aparece en `alerts_last_result`.

### Gestures (`home_card_gestures`)
Tap, doble tap, long press, swipe con detección de dirección, **drag & drop** (long press + mover), carrusel `PageView`, **pinch to zoom** (multi‑touch) y "slide to unlock".

## 5. Ejemplo (Java + Appium java-client)

```java
WebDriverWait wait = new WebDriverWait(driver, Duration.ofSeconds(15));

wait.until(ExpectedConditions.visibilityOfElementLocated(AppiumBy.id("home_card_auth"))).click();

driver.findElement(AppiumBy.id("login_email_input")).sendKeys("slow@automation.com");
driver.findElement(AppiumBy.id("login_password_input")).sendKeys("Test1234!");
driver.findElement(AppiumBy.id("login_submit_button")).click();

// slow@automation.com tarda +5 s: espera explícita, nunca Thread.sleep
WebElement welcome = new WebDriverWait(driver, Duration.ofSeconds(20))
    .until(ExpectedConditions.visibilityOfElementLocated(AppiumBy.id("profile_welcome_message")));
```

## 6. Ejemplo (Python)

```python
from appium.webdriver.common.appiumby import AppiumBy
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC

wait = WebDriverWait(driver, 15)
wait.until(EC.element_to_be_clickable((AppiumBy.ID, "home_card_waits"))).click()

driver.find_element(AppiumBy.ID, "waits_random_button").click()
result = WebDriverWait(driver, 10).until(
    EC.visibility_of_element_located((AppiumBy.ID, "waits_random_text"))
)
```

## 7. Arquitectura

```
lib/
  main.dart / app.dart          # arranque, tema y router
  core/
    automation/test_id.dart     # .testId() / .actionId() -> resource-id + ValueKey
    di/app_scope.dart           # inyección de dependencias (InheritedWidget)
    routing/app_router.dart     # rutas nombradas
    theme/                      # Material 3, modo claro/oscuro
    platform/native_ui.dart     # MethodChannel -> Toast / AlertDialog nativos
    utils/                      # validadores y formateadores (tarjeta, fecha)
    widgets/                    # componentes compartidos
  data/
    network/                    # backend simulado, request/response
    models/ repositories/       # Auth, Shop, Users, Cart
  features/<modulo>/            # una carpeta por módulo de práctica
android/app/src/main/kotlin/.../MainActivity.kt   # canal nativo
test/                           # backend, validadores y widgets
```

- Material 3, sin dependencias externas (solo el SDK de Flutter).
- Estado con `ChangeNotifier` + `ListenableBuilder`; servicios inyectados con `AppScope`.
- Pantallas con estados de carga, error y vacío; botones deshabilitados mientras hay peticiones en curso.
- `flutter test` renderiza cada ruta en tamaño de teléfono para detectar errores de layout.
