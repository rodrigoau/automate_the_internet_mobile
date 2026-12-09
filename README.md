# Automate The Internet — Mobile

A Flutter (Android) app for **practicing mobile automation with Appium**. It brings together in one place the screens and challenges you find in real apps: forms, login/signup with OTP, a payment gateway with 3‑D Secure, native controls, infinite-scroll lists, waits, simulated HTTP requests, navigation, dialogs (Flutter and **native Android**) and gestures.

Everything works **offline**: requests are answered by an in-memory simulated backend with latency, HTTP status codes and real JSON bodies.

---

## 1. Running the app

```bash
flutter pub get
flutter run                      # on an Android emulator/device
flutter build apk --debug        # generates build/app/outputs/flutter-apk/app-debug.apk
flutter test                     # unit and widget tests
```

## 2. Configuring Appium (UiAutomator2)

```json
{
  "platformName": "Android",
  "appium:automationName": "UiAutomator2",
  "appium:app": "/path/to/app-debug.apk",
  "appium:appPackage": "com.example.automate_the_internet_mobile",
  "appium:appActivity": ".MainActivity",
  "appium:newCommandTimeout": 120
}
```

### How to locate elements

Every interactive element has a stable id. In Flutter it is assigned with `Semantics(identifier: ...)` and Android exposes it as **`resource-id`**:

| Strategy | Example |
|---|---|
| Id (recommended) | `AppiumBy.id("login_email_input")` |
| UiSelector | `AppiumBy.androidUIAutomator("new UiSelector().resourceId(\"login_email_input\")")` |
| XPath (avoid if there is an id) | `//*[@resource-id="login_email_input"]` |
| Accessibility id | icon buttons have a tooltip, e.g. `"Show password"` |

Notes:

- Id convention: `<screen>_<element>_<type>` → `login_submit_button`, `form_email_input`, `controls_volume_value`.
- The ids are also `ValueKey`s, so they work with the **Appium Flutter Integration Driver** (`byValueKey`).
- Flutter draws its own UI: a node's visible text may be in the `text` attribute or in `content-desc`. If `getText()` returns empty, try `getAttribute("content-desc")`.
- Buttons, checkboxes, switches and tiles expose their state (`enabled`, `checked`, `selected`) on the same element that has the id.
- The app enables the accessibility tree on startup (`ensureSemantics`), so UiAutomator2 sees every element from the first frame.
- The **native Toast and AlertDialog** (*Alerts & Dialogs* screen) are real Android views: locate them with `//android.widget.Toast` and `android:id/button1` / `android:id/button2`.

## 3. Test data

**Accounts** (password for all of them: `Test1234!`)

| Email | Behavior |
|---|---|
| `tester@automation.com` | Successful login |
| `locked@automation.com` | Error 423 "account locked" |
| `slow@automation.com` | Successful login after 5+ s (long wait) |
| `mfa@automation.com` | Asks for OTP `123456` |

Accounts created in *Sign up* can be used to log in for as long as the app stays open.

**OTP / 3‑D Secure code:** `123456`

**Cards** (any future date and any CVV)

| Number | Result |
|---|---|
| `4242 4242 4242 4242` | Approved |
| `4000 0027 6000 3184` | Requires 3‑D Secure (OTP `123456`) |
| `4000 0000 0000 0002` | Declined (error screen) |
| `4000 0000 0000 9995` | Insufficient funds |
| `4000 0000 0000 0119` | 500 processing error (inline message) |
| Any other valid number (Luhn) | Approved |

## 4. Screens and challenges

The app opens with a **2.5 s splash screen** (first challenge: wait for `home_screen_title`). The Home screen lists each module with the id `home_card_<module>`.

### Login & Sign up (`home_card_auth`)
- **Login**: `login_email_input`, `login_password_input`, `login_password_input_toggle`, `login_remember_checkbox`, `login_submit_button`, `login_error_message`, `login_forgot_password_link`, `login_signup_link`.
- **Sign up**: live validation, password checklist with `checked` state (`signup_rule_length|upper|lower|digit|special`), mandatory terms, success dialog (`signup_success_continue_button`) that returns to login with the email prefilled.
- **OTP**: 6 boxes (`otp_digit_1` … `otp_digit_6`) with automatic focus advance; sending the full code to one box fills them all. Resend button enabled after 30 s (`otp_resend_timer` → `otp_resend_button`).
- **Forgot / Reset password**: email → OTP → new password → back to login with a snackbar.
- **Profile**: `profile_welcome_message`, logout with a confirmation dialog.

### Forms (`home_card_forms`)
A long form with different keyboards (email, phone, number, URL, multiline with counter), radio group, dropdown, date picker, time picker, chips, switch and checkbox. Errors appear after the first submit. The result is shown on another screen with one id per field (`result_full_name`, `result_email`, …).

### Controls (`home_card_controls`)
Each section has a *readout* with the current value to assert against:
tri‑state "select all" checkbox plus a disabled one · radios with a disabled option · dependent switches (Location requires Wi‑Fi) · classic dropdown · **searchable dropdown** (`DropdownMenu`) · **dependent dropdowns** (country → city) · overflow menu · choice chips and deletable chips · segmented button · slider and range slider · stepper with limits · star rating.

### Lists & Scrolling (`home_card_lists`)
Tabs `lists_tab_<x>`:
- **Scroll**: 100 lazy rows; find item 87 ("You found me!"). Off-screen rows **do not exist** until you scroll.
- **Search**: live filter with a counter and an empty state.
- **Swipe**: swipe right to archive and left to delete, with UNDO.
- **Refresh**: pull‑to‑refresh (1.5–3 s).
- **Infinite**: pagination against the simulated API; loader at the bottom and a "You reached the end" message.
- **Reorder**: drag from the handle (`lists_reorder_handle_<item>`).
- **Expand**: FAQ whose content only exists once expanded.

### Shop & Payments (`home_card_shop`)
Catalog (loading, category filters, sorting, out-of-stock product with a disabled button) → detail → cart (quantities limited by stock, delete with confirmation) → *login or guest* dialog → shipping (form + shipping method) → payment (automatic card and date formatting, detected card brand, card preview, "Processing payment…" overlay) → 3‑D Secure → confirmation with order number. The back button is blocked while the payment is processing.

### Waits & Synchronization (`home_card_waits`)
1. Element that appears after 3 s · 2. Loader that disappears after 4 s · 3. Button enabled after a countdown · 4. Progress bar up to 100 % · 5. Text that changes (Pending → Delivered) · 6. **Random delay of 1–8 s** (a fixed `sleep` will fail) · 7. Async validation with debounce · 8. Message that disappears after 2 s · 9. Automatic redirect to another screen.
The `waits_reset_button` button resets every scenario.

### API Requests (`home_card_api`)
- Select an endpoint (`api_endpoint_dropdown`), edit the JSON body, send it and assert `api_response_status` ("200 OK", "404 Not Found"…), `api_response_time` and `api_response_body`.
- **Network conditions** (applies to the whole app): 0–5 s latency, random latency, force a 500 error, offline mode. Ideal for testing error and retry states on the other screens.
- **Request log** (`api_log_button`): history of every request made by the app.
- **Users directory**: loading/empty/error states, server-side search with debounce, detail in a bottom sheet and deletion with confirmation (DELETE).

Simulated endpoints: `POST /auth/login|signup|forgot-password|verify-otp|reset-password`, `GET /users?page=&limit=&q=`, `GET|DELETE /users/{id}`, `GET /products`, `POST /payments`, `POST /payments/{id}/confirm`, `POST /echo`, `GET /status/{code}`, `GET /delay/{seconds}`.

### Navigation (`home_card_navigation`)
Drawer (`nav_drawer_button`), swipeable tabs, bottom navigation that keeps each tab's state, a 5-level back stack with "back to start", and a screen that **returns a result** (`nav_picked_color_value`). The Android back button works on all of them.

### Alerts & Dialogs (`home_card_alerts`)
Simple alert, confirmation (confirm / cancel / tap outside), prompt with input, options dialog, non-dismissible dialog that requires ticking a checkbox, 3 s loading dialog, bottom sheet, snackbar with UNDO, material banner, tooltip (long press), date / date range / time pickers and **native Toast + AlertDialog**. The result of each action appears in `alerts_last_result`.

### Gestures (`home_card_gestures`)
Tap, double tap, long press, swipe with direction detection, **drag & drop** (long press + move), `PageView` carousel, **pinch to zoom** (multi‑touch) and "slide to unlock".

## 5. Example (Java + Appium java-client)

```java
WebDriverWait wait = new WebDriverWait(driver, Duration.ofSeconds(15));

wait.until(ExpectedConditions.visibilityOfElementLocated(AppiumBy.id("home_card_auth"))).click();

driver.findElement(AppiumBy.id("login_email_input")).sendKeys("slow@automation.com");
driver.findElement(AppiumBy.id("login_password_input")).sendKeys("Test1234!");
driver.findElement(AppiumBy.id("login_submit_button")).click();

// slow@automation.com takes 5+ s: use an explicit wait, never Thread.sleep
WebElement welcome = new WebDriverWait(driver, Duration.ofSeconds(20))
    .until(ExpectedConditions.visibilityOfElementLocated(AppiumBy.id("profile_welcome_message")));
```

## 6. Example (Python)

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

## 7. Architecture

```
lib/
  main.dart / app.dart          # startup, theme and router
  core/
    automation/test_id.dart     # .testId() / .actionId() -> resource-id + ValueKey
    di/app_scope.dart           # dependency injection (InheritedWidget)
    routing/app_router.dart     # named routes
    theme/                      # Material 3, light/dark mode
    platform/native_ui.dart     # MethodChannel -> native Toast / AlertDialog
    utils/                      # validators and formatters (card, date)
    widgets/                    # shared components
  data/
    network/                    # simulated backend, request/response
    models/ repositories/       # Auth, Shop, Users, Cart
  features/<module>/            # one folder per practice module
android/app/src/main/kotlin/.../MainActivity.kt   # native channel
test/                           # backend, validators and widgets
```

- Material 3, no external dependencies (Flutter SDK only).
- State with `ChangeNotifier` + `ListenableBuilder`; services injected with `AppScope`.
- Screens with loading, error and empty states; buttons disabled while requests are in flight.
- `flutter test` renders every route at phone size to catch layout errors.
