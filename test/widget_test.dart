import 'package:automate_the_internet_mobile/app.dart';
import 'package:automate_the_internet_mobile/core/di/app_scope.dart';
import 'package:automate_the_internet_mobile/core/routing/app_router.dart';
import 'package:automate_the_internet_mobile/data/models/models.dart';
import 'package:automate_the_internet_mobile/data/network/mock_backend.dart';
import 'package:automate_the_internet_mobile/features/auth/otp_screen.dart';
import 'package:automate_the_internet_mobile/features/shop/order_result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder byId(String id) => find.byKey(ValueKey<String>(id));

AppServices _fastServices() =>
    AppServices(backend: MockBackend()..baseLatencyMs = 0);

void _usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
}

Future<void> _pumpRoute(
  WidgetTester tester,
  String route, {
  Object? arguments,
}) async {
  final services = _fastServices();
  await tester.pumpWidget(
    AppScope(
      services: services,
      child: MaterialApp(
        onGenerateRoute: AppRouter.onGenerateRoute,
        onGenerateInitialRoutes: (_) => [
          AppRouter.onGenerateRoute(
            RouteSettings(name: route, arguments: arguments),
          ),
        ],
      ),
    ),
  );
}

const _product = Product(
  id: 1,
  name: 'Wireless Headphones',
  description: 'desc',
  category: 'audio',
  price: 129.99,
  rating: 4.6,
  stock: 12,
);

void main() {
  testWidgets('splash navigates to home with every feature card', (
    tester,
  ) async {
    _usePhoneScreen(tester);
    await tester.pumpWidget(AutomateTheInternetApp(services: _fastServices()));
    expect(byId('splash_title'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(byId('home_screen_title'), findsOneWidget);
    expect(byId('home_card_auth'), findsOneWidget);
  });

  group('every route renders without layout errors', () {
    final routes = <String, Object?>{
      AppRoutes.home: null,
      AppRoutes.settings: null,
      AppRoutes.login: null,
      AppRoutes.signup: null,
      AppRoutes.forgotPassword: null,
      AppRoutes.otp: const OtpArgs(
        email: 'mfa@automation.com',
        purpose: OtpPurpose.login,
      ),
      AppRoutes.resetPassword: 'tester@automation.com',
      AppRoutes.profile: null,
      AppRoutes.forms: null,
      AppRoutes.formResult: {'Full name': 'Ana'},
      AppRoutes.controls: null,
      AppRoutes.lists: null,
      AppRoutes.waits: null,
      AppRoutes.api: null,
      AppRoutes.users: null,
      AppRoutes.alerts: null,
      AppRoutes.gestures: null,
      AppRoutes.challenges: null,
      AppRoutes.device: null,
      AppRoutes.navigation: null,
      AppRoutes.navTabs: null,
      AppRoutes.navBottom: null,
      AppRoutes.navStack: 1,
      AppRoutes.navPicker: null,
      AppRoutes.shop: null,
      AppRoutes.productDetail: _product,
      AppRoutes.cart: null,
      AppRoutes.shipping: null,
      AppRoutes.payment: null,
      AppRoutes.threeDs: 'pay_123',
      AppRoutes.orderResult: const OrderOutcome.failure('Declined'),
    };

    for (final MapEntry(key: route, value: args) in routes.entries) {
      testWidgets(route, (tester) async {
        _usePhoneScreen(tester);
        await _pumpRoute(tester, route, arguments: args);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        // Dispose the screen so its timers are cancelled.
        await tester.pumpWidget(const SizedBox());
      });
    }
  });

  for (final (route, prefix, tabs) in [
    (
      AppRoutes.lists,
      'lists_tab',
      ['scroll', 'search', 'swipe', 'refresh', 'infinite', 'reorder', 'expand'],
    ),
    (
      AppRoutes.gestures,
      'gestures_tab',
      ['taps', 'swipe', 'drag', 'carousel', 'zoom', 'unlock'],
    ),
    (
      AppRoutes.challenges,
      'challenges_tab',
      ['add_remove', 'controls', 'content', 'table', 'overlays'],
    ),
  ]) {
    testWidgets('every tab of $route renders', (tester) async {
      _usePhoneScreen(tester);
      await _pumpRoute(tester, route);
      for (final tab in tabs) {
        await tester.ensureVisible(byId('${prefix}_$tab'));
        await tester.pumpAndSettle();
        await tester.tap(byId('${prefix}_$tab'));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: 'tab $tab');
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('swiping the card deck updates readouts and shows next card', (
    tester,
  ) async {
    _usePhoneScreen(tester);
    await _pumpRoute(tester, AppRoutes.gestures);
    await tester.tap(byId('gestures_tab_swipe'));
    await tester.pumpAndSettle();

    String readout(String id) => tester
        .widget<Text>(
          find.descendant(of: byId(id), matching: find.byType(Text)),
        )
        .data!;

    expect(readout('gestures_swipe_card'), '#1 Indigo');

    await tester.fling(
      byId('gestures_swipe_area'),
      const Offset(-300, 0),
      1500,
    );
    // Readouts update on release, before the fly-out animation ends.
    await tester.pump();
    expect(readout('gestures_swipe_direction'), 'left');
    expect(readout('gestures_swipe_count'), '1');
    expect(readout('gestures_swipe_card'), '#2 Teal');
    await tester.pumpAndSettle();

    await tester.fling(
      byId('gestures_swipe_area'),
      const Offset(0, -300),
      1500,
    );
    await tester.pumpAndSettle();
    expect(readout('gestures_swipe_direction'), 'up');
    expect(readout('gestures_swipe_count'), '2');

    // A short, slow drag springs back without counting as a swipe.
    await tester.drag(byId('gestures_swipe_area'), const Offset(20, 0));
    await tester.pumpAndSettle();
    expect(readout('gestures_swipe_count'), '2');
  });

  testWidgets('login with valid credentials opens the profile', (tester) async {
    _usePhoneScreen(tester);
    await _pumpRoute(tester, AppRoutes.login);

    await tester.enterText(byId('login_email_input'), 'tester@automation.com');
    await tester.enterText(
      byId('login_password_input'),
      MockBackend.defaultPassword,
    );
    await tester.tap(byId('login_submit_button'));
    await tester.pumpAndSettle();

    expect(byId('profile_welcome_message'), findsOneWidget);
    expect(find.text('Welcome, Standard Tester!'), findsOneWidget);
  });

  testWidgets('login with locked account shows the error', (tester) async {
    _usePhoneScreen(tester);
    await _pumpRoute(tester, AppRoutes.login);

    await tester.enterText(byId('login_email_input'), 'locked@automation.com');
    await tester.enterText(
      byId('login_password_input'),
      MockBackend.defaultPassword,
    );
    await tester.tap(byId('login_submit_button'));
    await tester.pumpAndSettle();

    expect(byId('login_error_message'), findsOneWidget);
    expect(find.textContaining('has been locked'), findsOneWidget);
  });

  testWidgets('checkout flow: add product, ship, pay, order confirmed', (
    tester,
  ) async {
    _usePhoneScreen(tester);
    await _pumpRoute(tester, AppRoutes.shop);
    await tester.pumpAndSettle();

    await tester.tap(byId('shop_product_1_add_button'));
    // Let the "Added to cart" snackbar expire: it would cover bottom buttons.
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.tap(byId('shop_cart_button'));
    await tester.pumpAndSettle();
    expect(find.text('Checkout (1 items)'), findsOneWidget);

    await tester.tap(byId('cart_checkout_button'));
    await tester.pumpAndSettle();
    await tester.tap(byId('cart_login_dialog_guest_button'));
    await tester.pumpAndSettle();

    await tester.enterText(byId('shipping_name_input'), 'Ana Garcia');
    await tester.enterText(byId('shipping_street_input'), 'Main St 1');
    await tester.enterText(byId('shipping_city_input'), 'CDMX');
    await tester.enterText(byId('shipping_zip_input'), '01000');
    await tester.enterText(byId('shipping_phone_input'), '5512345678');
    await tester.ensureVisible(byId('shipping_country_dropdown'));
    await tester.tap(byId('shipping_country_dropdown'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mexico').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(byId('shipping_continue_button'));
    await tester.tap(byId('shipping_continue_button'));
    await tester.pumpAndSettle();

    await tester.enterText(byId('payment_card_holder_input'), 'Ana Garcia');
    await tester.enterText(
      byId('payment_card_number_input'),
      '4242424242424242',
    );
    await tester.enterText(byId('payment_expiry_input'), '1230');
    await tester.enterText(byId('payment_cvv_input'), '123');
    final cardField = tester.widget<EditableText>(
      find.descendant(
        of: byId('payment_card_number_input'),
        matching: find.byType(EditableText),
      ),
    );
    expect(cardField.controller.text, '4242 4242 4242 4242');
    await tester.ensureVisible(byId('payment_pay_button'));
    await tester.tap(byId('payment_pay_button'));
    await tester.pump();
    expect(byId('payment_processing_overlay'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Payment successful!'), findsOneWidget);
    expect(byId('order_result_order_id'), findsOneWidget);
  });
}
