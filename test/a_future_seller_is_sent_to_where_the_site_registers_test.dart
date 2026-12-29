import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriapharmacy/common/basewidget/custom_button_widget.dart';
import 'package:syriapharmacy/features/more/screens/become_merchant_screen.dart';
import 'package:syriapharmacy/utill/app_constants.dart';

import 'app_screen_harness.dart';

/// Whoever wants to sell here is sent to the page where the site registers a shop. The app sent them to the address above it, where the site
/// has none and answers that there is no such page.
void main() {
  testWidgets('the button opens the registration of the site', (tester) async {
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    final opened = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(launcher,
        (call) async {
      if (call.method == 'launch') opened.add('${call.arguments['url']}');
      return true;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(launcher, null));
    await ScreenHarness.open(tester,
        screen: const BecomeMerchantScreen(), screenSize: const Size(390, 844));

    await tester.tap(find.byType(CustomButton));
    await tester.pump(const Duration(milliseconds: 400));

    expect(opened,
        <String>['${AppConstants.baseUrl}/vendor/auth/registration/index']);
  });
}
