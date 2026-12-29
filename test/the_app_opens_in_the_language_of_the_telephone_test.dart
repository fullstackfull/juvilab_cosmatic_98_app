import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriapharmacy/data/datasource/remote/dio/dio_client.dart';
import 'package:syriapharmacy/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:syriapharmacy/localization/controllers/localization_controller.dart';
import 'package:syriapharmacy/localization/spoken_language.dart';
import 'package:syriapharmacy/utill/app_constants.dart';

/// The app speaks the language of the telephone where the shop has it and French where it does not, until somebody chooses; and the shop is
/// asked for its answers in the same language.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => SpokenLanguage.thePhoneSpeaks(null));

  Future<SharedPreferences> chosen(String? language, {String? country}) {
    SharedPreferences.setMockInitialValues(<String, Object>{
      if (language != null) AppConstants.languageCode: language,
      if (country != null) AppConstants.countryCode: country,
    });
    return SharedPreferences.getInstance();
  }

  for (final (String phone, String spoken) in const <(String, String)>[
    ('fr', 'fr'),
    ('it', 'it'),
    ('en', 'en'),
    ('ar', 'ar'),
    ('de', 'fr'),
    ('es', 'fr'),
  ]) {
    test('a telephone in $phone opens the app in $spoken', () async {
      SpokenLanguage.thePhoneSpeaks(Locale(phone));
      final SharedPreferences preferences = await chosen(null);
      final LocalizationController controller = LocalizationController(
          sharedPreferences: preferences, dioClient: null);

      expect(controller.locale.languageCode, spoken);
      expect(AppConstants.languages[controller.languageIndex!].languageCode,
          spoken);
      expect(controller.getCurrentLanguage(), spoken == 'ar' ? 'sa' : spoken);
      expect(DioClient('https://shop.test', null,
              loggingInterceptor: LoggingInterceptor(),
              sharedPreferences: preferences).dio!.options.headers[AppConstants.langKey], spoken);
      // What the telephone speaks is not a choice of the reader.
      expect(preferences.getString(AppConstants.languageCode), isNull);
    });
  }

  test('whoever chose a language keeps it', () async {
    SpokenLanguage.thePhoneSpeaks(const Locale('it'));
    final SharedPreferences preferences =
        await chosen('ar', country: 'SA');

    expect(LocalizationController(
          sharedPreferences: preferences, dioClient: null).locale, const Locale('ar', 'SA'));
    expect(DioClient('https://shop.test', null,
              loggingInterceptor: LoggingInterceptor(),
              sharedPreferences: preferences).dio!.options.headers[AppConstants.langKey], 'ar');
  });

  test('a language the shop no longer has gives way to the one of the telephone',
      () async {
    SpokenLanguage.thePhoneSpeaks(const Locale('it'));
    final SharedPreferences preferences =
        await chosen('bn', country: 'BD');

    expect(LocalizationController(
          sharedPreferences: preferences, dioClient: null).locale, const Locale('it', 'IT'));
  });
}
