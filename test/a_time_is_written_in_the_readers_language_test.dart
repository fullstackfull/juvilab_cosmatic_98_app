import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriapharmacy/helper/date_converter.dart';
import 'package:syriapharmacy/main.dart' show navigatorKey;

/// A conversation, a ticket and an order say the hour in the language of the page.
void main() {
  testWidgets('an Arabic reader is not told AM and PM', (tester) async {
    Future<void> read(String language) => tester.pumpWidget(MaterialApp(
        navigatorKey: navigatorKey,
        locale: Locale(language),
        supportedLocales: const [
          Locale('ar'),
          Locale('en'),
          Locale('fr'),
          Locale('it')
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const SizedBox()));
    const moment = '2026-12-06T11:53:00.000000Z';

    await read('ar');
    await tester.pumpAndSettle();
    for (final written in [
      DateConverter.getLocalTimeWithAMPM(moment),
      DateConverter.isoStringToLocalDateAndTime(moment),
      DateConverter.isoStringToLocalDateAndTimeConversation(moment),
      DateConverter.convertStringTimeToDate(DateTime.parse(moment)),
      DateConverter.convert24HourTimeTo12HourTime(DateTime.parse(moment)),
    ]) {
      expect(written, isNot(contains(RegExp('[A-Za-z]'))));
    }

    await read('en');
    await tester.pumpAndSettle();
    expect(DateConverter.convert24HourTimeTo12HourTime(DateTime.parse(moment)),
        '11:53 AM');

    // France and Italy read a clock of twenty-four hours, and the day before its month.
    for (final (language, month) in const [('fr', 'déc.'), ('it', 'dic')]) {
      await read(language);
      await tester.pumpAndSettle();
      final afternoon = DateTime(2026, 12, 6, 15, 5);
      expect(DateConverter.convert24HourTimeTo12HourTime(afternoon), '15:05');
      expect(DateConverter.timeOf(afternoon), '15:05');
      expect(DateConverter.estimatedDate(afternoon), '6 $month 2026');
      expect(DateConverter.dateStringMonthYear(afternoon), '6 $month 2026');
    }
  });
}
