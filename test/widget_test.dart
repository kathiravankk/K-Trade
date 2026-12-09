import 'package:flutter_test/flutter_test.dart';
import 'package:k_trade/app.dart';
import 'package:k_trade/core/di/service_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('KTradeApp renders Watchlist, Markets, Holdings and Order Ticket',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final locator = await ServiceLocator.init();

    await tester.pumpWidget(KTradeApp(locator: locator));
    await tester.pump(const Duration(milliseconds: 200));

    // Watchlist tab is active initially with seeded Core Leaders watchlist.
    expect(find.text('Watchlist'), findsWidgets);
    expect(find.text('RELIANCE'), findsWidgets);

    // Switch to Markets tab.
    await tester.tap(find.text('Markets'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Live Markets'), findsOneWidget);

    // Tap RELIANCE row to open Buy/Sell Order Ticket.
    await tester.tap(find.text('RELIANCE').first);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('BUY'), findsOneWidget);
    expect(find.text('SELL'), findsOneWidget);
    expect(find.text('Quantity (Shares)'), findsOneWidget);

    // Close bottom sheet and switch to Holdings tab.
    await tester.tapAt(const Offset(10, 10));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Holdings'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('No Holdings Yet'), findsOneWidget);

    locator.marketRepository.dispose();
  });
}
