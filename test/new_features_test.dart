import 'package:automate_the_internet_mobile/app.dart';
import 'package:automate_the_internet_mobile/core/di/app_scope.dart';
import 'package:automate_the_internet_mobile/core/routing/app_router.dart';
import 'package:automate_the_internet_mobile/data/network/mock_backend.dart';
import 'package:automate_the_internet_mobile/features/challenges/tabs/dynamic_controls_tab.dart';
import 'package:automate_the_internet_mobile/features/challenges/tabs/overlays_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder byId(String id) => find.byKey(ValueKey<String>(id));

void _usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
}

Future<AppServices> _pumpRoute(WidgetTester tester, String route) async {
  final services = AppServices(backend: MockBackend()..baseLatencyMs = 0);
  await tester.pumpWidget(
    AppScope(
      services: services,
      child: ListenableBuilder(
        listenable: services.settings,
        builder: (context, _) => MaterialApp(
          themeMode: services.settings.themeMode,
          darkTheme: ThemeData.dark(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          onGenerateInitialRoutes: (_) => [
            AppRouter.onGenerateRoute(RouteSettings(name: route)),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return services;
}

String textOf(WidgetTester tester, String id) {
  final widget = tester.widget(byId(id));
  if (widget is Text) return widget.data!;
  return tester
      .widget<Text>(find.descendant(of: byId(id), matching: find.byType(Text)))
      .data!;
}

void main() {
  testWidgets('home search filters modules and shows the empty state', (
    tester,
  ) async {
    _usePhoneScreen(tester);
    await _pumpRoute(tester, AppRoutes.home);

    await tester.enterText(byId('home_search_input'), 'payment');
    await tester.pumpAndSettle();
    expect(byId('home_card_shop'), findsOneWidget);
    expect(byId('home_card_auth'), findsNothing);
    expect(textOf(tester, 'home_results_count'), '1 modules');

    await tester.enterText(byId('home_search_input'), 'zzz');
    await tester.pumpAndSettle();
    expect(byId('home_search_empty'), findsOneWidget);

    await tester.tap(byId('home_clear_filters_button'));
    await tester.pumpAndSettle();
    expect(byId('home_card_auth'), findsOneWidget);

    await tester.ensureVisible(byId('home_filter_device'));
    await tester.pumpAndSettle();
    await tester.tap(byId('home_filter_device'));
    await tester.pumpAndSettle();
    expect(byId('home_card_device'), findsOneWidget);
    expect(byId('home_card_forms'), findsNothing);
  });

  testWidgets('visiting a module updates the home progress', (tester) async {
    _usePhoneScreen(tester);
    await _pumpRoute(tester, AppRoutes.home);
    expect(textOf(tester, 'home_progress_value'), '0 / 12');

    await tester.tap(byId('home_card_forms'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(textOf(tester, 'home_progress_value'), '1 / 12');
  });

  testWidgets('settings switches theme and resets app data', (tester) async {
    _usePhoneScreen(tester);
    final services = await _pumpRoute(tester, AppRoutes.settings);

    await tester.tap(byId('settings_theme_dark'));
    await tester.pumpAndSettle();
    expect(services.settings.themeMode, ThemeMode.dark);
    expect(textOf(tester, 'settings_theme_value'), 'dark');

    // Email digest depends on push notifications.
    await tester.tap(byId('settings_push_switch'));
    await tester.pumpAndSettle();
    final email = tester.widget<SwitchListTile>(
      find.descendant(
        of: byId('settings_email_switch'),
        matching: find.byType(SwitchListTile),
      ),
    );
    expect(email.onChanged, isNull);

    await tester.tap(byId('settings_language_tile'));
    await tester.pumpAndSettle();
    await tester.tap(byId('settings_language_option_español'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'settings_language_value'), 'Español');

    await tester.scrollUntilVisible(byId('settings_reset_button'), 200);
    await tester.tap(byId('settings_reset_button'));
    await tester.pumpAndSettle();
    await tester.tap(byId('settings_reset_confirm_button'));
    await tester.pumpAndSettle();
    expect(services.settings.themeMode, ThemeMode.light);
    expect(services.settings.language, 'English');
    expect(byId('settings_snackbar'), findsOneWidget);
  });

  testWidgets('add/remove elements keeps stable ids', (tester) async {
    _usePhoneScreen(tester);
    await _pumpRoute(tester, AppRoutes.challenges);

    for (var i = 0; i < 3; i++) {
      await tester.tap(byId('challenges_add_button'));
    }
    await tester.pump();
    expect(textOf(tester, 'challenges_element_count'), '3');

    await tester.tap(byId('challenges_delete_button_2'));
    await tester.pump();
    expect(byId('challenges_element_2'), findsNothing);
    expect(byId('challenges_element_1'), findsOneWidget);
    expect(byId('challenges_element_3'), findsOneWidget);
  });

  testWidgets('dynamic controls change after the async delay', (tester) async {
    _usePhoneScreen(tester);
    await _pumpRoute(tester, AppRoutes.challenges);
    await tester.ensureVisible(byId('challenges_tab_controls'));
    await tester.pumpAndSettle();
    await tester.tap(byId('challenges_tab_controls'));
    await tester.pumpAndSettle();

    await tester.tap(byId('challenges_toggle_checkbox_button'));
    await tester.pump();
    expect(byId('challenges_checkbox_loading'), findsOneWidget);
    expect(byId('challenges_dynamic_checkbox'), findsOneWidget);

    await tester.pump(DynamicControlsTab.delay);
    await tester.pump();
    expect(byId('challenges_dynamic_checkbox'), findsNothing);
    expect(textOf(tester, 'challenges_checkbox_message'), "It's gone!");

    await tester.tap(byId('challenges_toggle_input_button'));
    await tester.pump(DynamicControlsTab.delay);
    await tester.pump();
    final field = tester.widget<TextField>(
      find.descendant(
        of: byId('challenges_dynamic_input'),
        matching: find.byType(TextField),
      ),
    );
    expect(field.enabled, isTrue);
    expect(textOf(tester, 'challenges_input_message'), "It's enabled!");
  });

  testWidgets('data table sorts, paginates and deletes rows', (tester) async {
    _usePhoneScreen(tester);
    await _pumpRoute(tester, AppRoutes.challenges);
    await tester.ensureVisible(byId('challenges_tab_table'));
    await tester.pumpAndSettle();
    await tester.tap(byId('challenges_tab_table'));
    await tester.pumpAndSettle();

    expect(textOf(tester, 'challenges_table_page'), 'Page 1 of 5 · 24 rows');
    // Sorted by name ascending: Ada Lovelace (id 1) comes first.
    expect(byId('challenges_table_cell_1_name'), findsOneWidget);

    await tester.tap(byId('challenges_table_header_name'));
    await tester.pumpAndSettle();
    expect(byId('challenges_table_cell_1_name'), findsNothing);

    await tester.tap(byId('challenges_table_next_button'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'challenges_table_page'), 'Page 2 of 5 · 24 rows');

    await tester.enterText(byId('challenges_table_search_input'), 'turing');
    await tester.pumpAndSettle();
    expect(textOf(tester, 'challenges_table_page'), 'Page 1 of 1 · 1 rows');

    await tester.tap(byId('challenges_table_select_2'));
    await tester.pump();
    await tester.tap(byId('challenges_table_delete_button'));
    await tester.pumpAndSettle();
    expect(byId('challenges_table_empty'), findsOneWidget);
  });

  testWidgets('entry ad and cookie banner block interaction', (tester) async {
    _usePhoneScreen(tester);
    await _pumpRoute(tester, AppRoutes.challenges);
    await tester.ensureVisible(byId('challenges_tab_overlays'));
    await tester.pumpAndSettle();
    await tester.tap(byId('challenges_tab_overlays'));
    await tester.pumpAndSettle();
    await tester.pump(OverlaysTab.adDelay);
    await tester.pumpAndSettle();

    expect(byId('challenges_ad_title'), findsOneWidget);
    await tester.tap(byId('challenges_ad_close_button'));
    await tester.pumpAndSettle();

    // The banner sits over the Subscribe button and swallows the tap.
    await tester.tap(byId('challenges_subscribe_button'), warnIfMissed: false);
    await tester.pump();
    expect(textOf(tester, 'challenges_subscribe_count'), '0');

    await tester.tap(byId('challenges_cookie_accept_button'));
    await tester.pump();
    expect(textOf(tester, 'challenges_cookie_status'), 'accepted');
    await tester.tap(byId('challenges_subscribe_button'));
    await tester.pump();
    expect(textOf(tester, 'challenges_subscribe_count'), '1');
  });

  testWidgets('deep link without required arguments shows not found', (
    tester,
  ) async {
    _usePhoneScreen(tester);
    await _pumpRoute(tester, AppRoutes.productDetail);
    expect(byId('not_found_title'), findsOneWidget);

    await tester.tap(byId('not_found_home_button'));
    await tester.pumpAndSettle();
    expect(byId('home_screen_title'), findsOneWidget);
  });

  testWidgets('splash keeps a deep-linked screen on top', (tester) async {
    _usePhoneScreen(tester);
    final services = AppServices(backend: MockBackend()..baseLatencyMs = 0);
    tester.platformDispatcher.defaultRouteNameTestValue = AppRoutes.settings;
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    await tester.pumpWidget(AutomateTheInternetApp(services: services));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(byId('home_screen_title'), findsOneWidget);
  });
}
