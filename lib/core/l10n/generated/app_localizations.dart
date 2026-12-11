import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Querencia'**
  String get appTitle;

  /// No description provided for @placeholderComingSoon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get placeholderComingSoon;

  /// No description provided for @startupLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando…'**
  String get startupLoading;

  /// No description provided for @errorGenericTitle.
  ///
  /// In es, this message translates to:
  /// **'Algo ha ido mal'**
  String get errorGenericTitle;

  /// No description provided for @errorGenericBody.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido iniciar el juego. Vuelve a intentarlo más tarde.'**
  String get errorGenericBody;

  /// No description provided for @errorStorageTitle.
  ///
  /// In es, this message translates to:
  /// **'No se puede abrir tu partida'**
  String get errorStorageTitle;

  /// No description provided for @errorStorageBody.
  ///
  /// In es, this message translates to:
  /// **'Tus datos están a salvo y no se han modificado. Cierra el juego y ábrelo otra vez; si sigue igual, escribe a soporte.'**
  String get errorStorageBody;

  /// No description provided for @errorDesignDataTitle.
  ///
  /// In es, this message translates to:
  /// **'Los datos de diseño no son válidos'**
  String get errorDesignDataTitle;

  /// No description provided for @errorDesignDataBody.
  ///
  /// In es, this message translates to:
  /// **'Estos archivos no cumplen su esquema. Corrígelos y vuelve a abrir el juego.'**
  String get errorDesignDataBody;

  /// No description provided for @errorDesignDataItem.
  ///
  /// In es, this message translates to:
  /// **'{file} · {field} · {reason}'**
  String errorDesignDataItem(Object field, Object file, Object reason);

  /// No description provided for @errorDesignDataWholeFile.
  ///
  /// In es, this message translates to:
  /// **'(todo el archivo)'**
  String get errorDesignDataWholeFile;

  /// No description provided for @homeTestTitle.
  ///
  /// In es, this message translates to:
  /// **'Pantalla de prueba'**
  String get homeTestTitle;

  /// No description provided for @homeTestGameTime.
  ///
  /// In es, this message translates to:
  /// **'Hora de juego: {time}'**
  String homeTestGameTime(Object time);

  /// No description provided for @homeTestLastPlayed.
  ///
  /// In es, this message translates to:
  /// **'Última vez jugada: {date}'**
  String homeTestLastPlayed(Object date);

  /// No description provided for @homeTestNeverPlayed.
  ///
  /// In es, this message translates to:
  /// **'Todavía no has jugado'**
  String get homeTestNeverPlayed;

  /// No description provided for @homeTestCatchUpSteps.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Sin pasos que recuperar} =1{1 paso recuperado} other{{n} pasos recuperados}}'**
  String homeTestCatchUpSteps(num n);

  /// No description provided for @homeTestCatchUpCapped.
  ///
  /// In es, this message translates to:
  /// **'Ausencia muy larga: solo se recupera el tiempo máximo permitido'**
  String get homeTestCatchUpCapped;

  /// No description provided for @homeTestClockWentBack.
  ///
  /// In es, this message translates to:
  /// **'El reloj del dispositivo va por detrás de la última vez jugada: no se recupera tiempo'**
  String get homeTestClockWentBack;

  /// No description provided for @coinsAmount.
  ///
  /// In es, this message translates to:
  /// **'{amount} monedas'**
  String coinsAmount(Object amount);

  /// No description provided for @languageSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @homeTestOpenDebug.
  ///
  /// In es, this message translates to:
  /// **'Abrir menú de depuración'**
  String get homeTestOpenDebug;

  /// No description provided for @debugMenuTitle.
  ///
  /// In es, this message translates to:
  /// **'Menú de depuración'**
  String get debugMenuTitle;

  /// No description provided for @debugSpeedLabel.
  ///
  /// In es, this message translates to:
  /// **'Velocidad del tiempo'**
  String get debugSpeedLabel;

  /// No description provided for @debugSpeedValue.
  ///
  /// In es, this message translates to:
  /// **'×{x}'**
  String debugSpeedValue(Object x);

  /// No description provided for @debugSkipDays.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Saltar 1 día} other{Saltar {n} días}}'**
  String debugSkipDays(num n);

  /// No description provided for @debugSimulateAbsence.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Simular una ausencia de 1 día} other{Simular una ausencia de {n} días}}'**
  String debugSimulateAbsence(num n);

  /// No description provided for @debugAbsenceDone.
  ///
  /// In es, this message translates to:
  /// **'Ausencia simulada. Cierra la app y vuelve a abrirla para verla.'**
  String get debugAbsenceDone;

  /// No description provided for @debugLanguageLabel.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get debugLanguageLabel;

  /// No description provided for @mapTestOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir mapa'**
  String get mapTestOpen;

  /// No description provided for @mapTestLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando el mapa…'**
  String get mapTestLoading;

  /// No description provided for @errorMapTitle.
  ///
  /// In es, this message translates to:
  /// **'El mapa no es válido'**
  String get errorMapTitle;

  /// No description provided for @errorMapBody.
  ///
  /// In es, this message translates to:
  /// **'Estos archivos del mapa tienen errores. Corrígelos y vuelve a abrir el mapa.'**
  String get errorMapBody;

  /// No description provided for @bigMapOpen.
  ///
  /// In es, this message translates to:
  /// **'Mapa grande'**
  String get bigMapOpen;

  /// No description provided for @joystickSideLabel.
  ///
  /// In es, this message translates to:
  /// **'Lado del joystick'**
  String get joystickSideLabel;

  /// No description provided for @joystickSideLeft.
  ///
  /// In es, this message translates to:
  /// **'Izquierda'**
  String get joystickSideLeft;

  /// No description provided for @joystickSideRight.
  ///
  /// In es, this message translates to:
  /// **'Derecha'**
  String get joystickSideRight;

  /// No description provided for @actionEnter.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get actionEnter;

  /// No description provided for @actionPickUp.
  ///
  /// In es, this message translates to:
  /// **'Recoger'**
  String get actionPickUp;

  /// No description provided for @actionPet.
  ///
  /// In es, this message translates to:
  /// **'Acariciar'**
  String get actionPet;

  /// No description provided for @actionUse.
  ///
  /// In es, this message translates to:
  /// **'Usar'**
  String get actionUse;

  /// No description provided for @artLoadingSlow.
  ///
  /// In es, this message translates to:
  /// **'La carga tarda más de {seconds} s'**
  String artLoadingSlow(Object seconds);

  /// No description provided for @animalCounter.
  ///
  /// In es, this message translates to:
  /// **'{visible}/{total} animales · {fps} fps · {ms} ms · {mb} MB'**
  String animalCounter(
    Object fps,
    Object mb,
    Object ms,
    Object total,
    Object visible,
  );

  /// No description provided for @henCountMore.
  ///
  /// In es, this message translates to:
  /// **'Más gallinas'**
  String get henCountMore;

  /// No description provided for @henCountFewer.
  ///
  /// In es, this message translates to:
  /// **'Menos gallinas'**
  String get henCountFewer;

  /// No description provided for @counterHide.
  ///
  /// In es, this message translates to:
  /// **'Ocultar datos'**
  String get counterHide;

  /// No description provided for @counterShow.
  ///
  /// In es, this message translates to:
  /// **'Mostrar datos'**
  String get counterShow;

  /// No description provided for @errorArtTitle.
  ///
  /// In es, this message translates to:
  /// **'El arte no es válido'**
  String get errorArtTitle;

  /// No description provided for @errorArtBody.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el arte de {model}. Corrígelo y vuelve a abrir el mapa.'**
  String errorArtBody(Object model);

  /// No description provided for @measureStart.
  ///
  /// In es, this message translates to:
  /// **'Medir'**
  String get measureStart;

  /// No description provided for @measureCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get measureCancel;

  /// No description provided for @measureWarming.
  ///
  /// In es, this message translates to:
  /// **'Calentando {repetition}/{repetitions} · {seconds} s'**
  String measureWarming(Object repetition, Object repetitions, Object seconds);

  /// No description provided for @measureCapturing.
  ///
  /// In es, this message translates to:
  /// **'Midiendo {repetition}/{repetitions} · {seconds} s'**
  String measureCapturing(
    Object repetition,
    Object repetitions,
    Object seconds,
  );

  /// No description provided for @measureResult.
  ///
  /// In es, this message translates to:
  /// **'{animals} animales · lógica {logic} ms · dibujo {draw} ms · fotograma p95 {frame} ms'**
  String measureResult(Object animals, Object draw, Object frame, Object logic);

  /// No description provided for @seasonSpring.
  ///
  /// In es, this message translates to:
  /// **'Primavera'**
  String get seasonSpring;

  /// No description provided for @seasonSummer.
  ///
  /// In es, this message translates to:
  /// **'Verano'**
  String get seasonSummer;

  /// No description provided for @seasonAutumn.
  ///
  /// In es, this message translates to:
  /// **'Otoño'**
  String get seasonAutumn;

  /// No description provided for @seasonWinter.
  ///
  /// In es, this message translates to:
  /// **'Invierno'**
  String get seasonWinter;

  /// No description provided for @weatherSunny.
  ///
  /// In es, this message translates to:
  /// **'Soleado'**
  String get weatherSunny;

  /// No description provided for @weatherCloudy.
  ///
  /// In es, this message translates to:
  /// **'Nublado'**
  String get weatherCloudy;

  /// No description provided for @weatherRain.
  ///
  /// In es, this message translates to:
  /// **'Lluvia'**
  String get weatherRain;

  /// No description provided for @weatherStorm.
  ///
  /// In es, this message translates to:
  /// **'Tormenta'**
  String get weatherStorm;

  /// No description provided for @weatherSnow.
  ///
  /// In es, this message translates to:
  /// **'Nieve'**
  String get weatherSnow;

  /// No description provided for @weatherFog.
  ///
  /// In es, this message translates to:
  /// **'Niebla'**
  String get weatherFog;

  /// No description provided for @lightNight.
  ///
  /// In es, this message translates to:
  /// **'Noche'**
  String get lightNight;

  /// No description provided for @lightDawn.
  ///
  /// In es, this message translates to:
  /// **'Amanecer'**
  String get lightDawn;

  /// No description provided for @lightDay.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get lightDay;

  /// No description provided for @lightDusk.
  ///
  /// In es, this message translates to:
  /// **'Atardecer'**
  String get lightDusk;

  /// No description provided for @hemisphereAutomatic.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get hemisphereAutomatic;

  /// No description provided for @hemisphereNorth.
  ///
  /// In es, this message translates to:
  /// **'Norte'**
  String get hemisphereNorth;

  /// No description provided for @hemisphereSouth.
  ///
  /// In es, this message translates to:
  /// **'Sur'**
  String get hemisphereSouth;

  /// No description provided for @debugWorldTimeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tiempo del mundo'**
  String get debugWorldTimeTitle;

  /// No description provided for @debugHemisphereLine.
  ///
  /// In es, this message translates to:
  /// **'Hemisferio: {preference} · efectivo: {effective}'**
  String debugHemisphereLine(Object effective, Object preference);

  /// No description provided for @debugRegionLine.
  ///
  /// In es, this message translates to:
  /// **'Región: {region} · zona horaria: {zone}'**
  String debugRegionLine(Object region, Object zone);

  /// No description provided for @debugSeasonLine.
  ///
  /// In es, this message translates to:
  /// **'{season}: del {first} al {last}'**
  String debugSeasonLine(Object first, Object last, Object season);

  /// No description provided for @debugSunLine.
  ///
  /// In es, this message translates to:
  /// **'Amanece {sunrise} · Anochece {sunset}'**
  String debugSunLine(Object sunrise, Object sunset);

  /// No description provided for @debugLightPhaseLine.
  ///
  /// In es, this message translates to:
  /// **'Luz: {phase}'**
  String debugLightPhaseLine(Object phase);

  /// No description provided for @debugWeatherLine.
  ///
  /// In es, this message translates to:
  /// **'Clima de la mañana: {weather}'**
  String debugWeatherLine(Object weather);

  /// No description provided for @debugWeatherChangeLine.
  ///
  /// In es, this message translates to:
  /// **'A las {time} cambia a {weather}'**
  String debugWeatherChangeLine(Object time, Object weather);

  /// No description provided for @debugWeatherNoChange.
  ///
  /// In es, this message translates to:
  /// **'Hoy no cambia el clima'**
  String get debugWeatherNoChange;

  /// No description provided for @debugDayResolved.
  ///
  /// In es, this message translates to:
  /// **'Día resuelto'**
  String get debugDayResolved;

  /// No description provided for @debugDayNotResolved.
  ///
  /// In es, this message translates to:
  /// **'Día sin resolver'**
  String get debugDayNotResolved;

  /// No description provided for @debugForceWeather.
  ///
  /// In es, this message translates to:
  /// **'Forzar clima'**
  String get debugForceWeather;

  /// No description provided for @debugForceSeason.
  ///
  /// In es, this message translates to:
  /// **'Forzar estación'**
  String get debugForceSeason;

  /// No description provided for @debugForceNone.
  ///
  /// In es, this message translates to:
  /// **'Sin forzar'**
  String get debugForceNone;

  /// No description provided for @debugNoRegion.
  ///
  /// In es, this message translates to:
  /// **'—'**
  String get debugNoRegion;

  /// No description provided for @mapOpenDebug.
  ///
  /// In es, this message translates to:
  /// **'Depuración'**
  String get mapOpenDebug;

  /// No description provided for @measureLightOff.
  ///
  /// In es, this message translates to:
  /// **'Sin capa'**
  String get measureLightOff;

  /// No description provided for @measureLightStormNight.
  ///
  /// In es, this message translates to:
  /// **'Tormenta noche'**
  String get measureLightStormNight;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
