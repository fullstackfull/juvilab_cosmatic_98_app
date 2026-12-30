import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriapharmacy/data/datasource/remote/dio/dio_client.dart';
import 'package:syriapharmacy/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:syriapharmacy/data/local/cache_response.dart';
import 'package:syriapharmacy/features/dynamic_theme/domain/models/theme_schema.dart';
import 'package:syriapharmacy/features/dynamic_theme/domain/repositories/dynamic_theme_repository.dart';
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
      expect(
          DioClient('https://shop.test', null,
                  loggingInterceptor: LoggingInterceptor(),
                  sharedPreferences: preferences)
              .dio!
              .options
              .headers[AppConstants.langKey],
          spoken);
      // What the telephone speaks is not a choice of the reader.
      expect(preferences.getString(AppConstants.languageCode), isNull);
    });
  }

  test('whoever chose a language keeps it', () async {
    SpokenLanguage.thePhoneSpeaks(const Locale('it'));
    final SharedPreferences preferences = await chosen('ar', country: 'SA');

    expect(
        LocalizationController(sharedPreferences: preferences, dioClient: null)
            .locale,
        const Locale('ar', 'SA'));
    expect(
        DioClient('https://shop.test', null,
                loggingInterceptor: LoggingInterceptor(),
                sharedPreferences: preferences)
            .dio!
            .options
            .headers[AppConstants.langKey],
        'ar');
  });

  test(
      'a language the shop no longer has gives way to the one of the telephone',
      () async {
    SpokenLanguage.thePhoneSpeaks(const Locale('it'));
    final SharedPreferences preferences = await chosen('bn', country: 'BD');

    expect(
        LocalizationController(sharedPreferences: preferences, dioClient: null)
            .locale,
        const Locale('it', 'IT'));
  });

  test(
      'a page kept in another language than the one of the telephone is not shown',
      () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final AppDatabase pages = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(pages.close);
    SpokenLanguage.thePhoneSpeaks(const Locale('fr'));
    final DynamicThemeRepository repository = DynamicThemeRepository(
      dioClient: DioClient('https://shop.test', null,
          loggingInterceptor: LoggingInterceptor(),
          sharedPreferences: await chosen(null)),
      localDatabase: pages,
    );
    final Map<String, dynamic> page = <String, dynamic>{
      'page': 'home',
      'revision': 1,
      'schema_version': 1,
      'checksum': 'in French',
      'sections': <Map<String, dynamic>>[
        <String, dynamic>{
          'uuid': 'one',
          'type': 'hero_banner',
          'variant': 'default',
          'settings': <String, dynamic>{},
          'blocks': <dynamic>[],
        },
      ],
    };
    await repository.writeCachedPayload(ThemePayload.fromJson(page), page);

    expect((await repository.readCachedPayload())?.checksum, 'in French');
    SpokenLanguage.thePhoneSpeaks(const Locale('it'));
    expect(await repository.readCachedPayload(), isNull);
  });
}
