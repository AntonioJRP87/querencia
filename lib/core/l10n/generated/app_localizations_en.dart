// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Querencia';

  @override
  String get placeholderComingSoon => 'Coming soon';

  @override
  String get startupLoading => 'Loading…';

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String get errorGenericBody =>
      'The game could not start. Please try again later.';

  @override
  String get errorStorageTitle => 'Your game cannot be opened';

  @override
  String get errorStorageBody =>
      'Your data is safe and has not been changed. Close the game and open it again; if it keeps happening, contact support.';

  @override
  String get errorDesignDataTitle => 'Design data is not valid';

  @override
  String get errorDesignDataBody =>
      'These files do not follow their schema. Fix them and start the game again.';

  @override
  String errorDesignDataItem(Object field, Object file, Object reason) {
    return '$file · $field · $reason';
  }

  @override
  String get errorDesignDataWholeFile => '(whole file)';

  @override
  String get homeTestTitle => 'Test screen';

  @override
  String homeTestGameTime(Object time) {
    return 'Game time: $time';
  }

  @override
  String homeTestLastPlayed(Object date) {
    return 'Last played: $date';
  }

  @override
  String get homeTestNeverPlayed => 'Not played yet';

  @override
  String homeTestCatchUpSteps(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n steps caught up',
      one: '1 step caught up',
      zero: 'No steps to catch up',
    );
    return '$_temp0';
  }

  @override
  String get homeTestCatchUpCapped =>
      'Very long absence: only the maximum allowed time was caught up';

  @override
  String get homeTestClockWentBack =>
      'The device clock is behind the last played time: no time was caught up';

  @override
  String coinsAmount(Object amount) {
    return '$amount coins';
  }

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get homeTestOpenDebug => 'Open debug menu';

  @override
  String get debugMenuTitle => 'Debug menu';

  @override
  String get debugSpeedLabel => 'Time speed';

  @override
  String debugSpeedValue(Object x) {
    return '×$x';
  }

  @override
  String debugSkipDays(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Skip $n days',
      one: 'Skip 1 day',
    );
    return '$_temp0';
  }

  @override
  String debugSimulateAbsence(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Simulate an absence of $n days',
      one: 'Simulate an absence of 1 day',
    );
    return '$_temp0';
  }

  @override
  String get debugAbsenceDone =>
      'Absence simulated. Close the app and open it again to see it.';

  @override
  String get debugLanguageLabel => 'Language';

  @override
  String get mapTestOpen => 'Open map';

  @override
  String get mapTestLoading => 'Loading the map…';

  @override
  String get errorMapTitle => 'The map is not valid';

  @override
  String get errorMapBody =>
      'These map files have errors. Fix them and open the map again.';

  @override
  String get bigMapOpen => 'Big map';

  @override
  String get joystickSideLabel => 'Joystick side';

  @override
  String get joystickSideLeft => 'Left';

  @override
  String get joystickSideRight => 'Right';

  @override
  String get actionEnter => 'Enter';

  @override
  String get actionPickUp => 'Pick up';

  @override
  String get actionPet => 'Pet';

  @override
  String get actionUse => 'Use';

  @override
  String artLoadingSlow(Object seconds) {
    return 'Loading takes more than $seconds s';
  }

  @override
  String animalCounter(
    Object fps,
    Object mb,
    Object ms,
    Object total,
    Object visible,
  ) {
    return '$visible/$total animals · $fps fps · $ms ms · $mb MB';
  }

  @override
  String get henCountMore => 'More hens';

  @override
  String get henCountFewer => 'Fewer hens';

  @override
  String get counterHide => 'Hide data';

  @override
  String get counterShow => 'Show data';

  @override
  String get errorArtTitle => 'The art is not valid';

  @override
  String errorArtBody(Object model) {
    return 'The art of $model could not be loaded. Fix it and open the map again.';
  }

  @override
  String get measureStart => 'Measure';

  @override
  String get measureCancel => 'Cancel';

  @override
  String measureWarming(Object repetition, Object repetitions, Object seconds) {
    return 'Warming up $repetition/$repetitions · $seconds s';
  }

  @override
  String measureCapturing(
    Object repetition,
    Object repetitions,
    Object seconds,
  ) {
    return 'Measuring $repetition/$repetitions · $seconds s';
  }

  @override
  String measureResult(
    Object animals,
    Object draw,
    Object frame,
    Object logic,
  ) {
    return '$animals animals · logic $logic ms · draw $draw ms · frame p95 $frame ms';
  }

  @override
  String get seasonSpring => 'Spring';

  @override
  String get seasonSummer => 'Summer';

  @override
  String get seasonAutumn => 'Autumn';

  @override
  String get seasonWinter => 'Winter';

  @override
  String get weatherSunny => 'Sunny';

  @override
  String get weatherCloudy => 'Cloudy';

  @override
  String get weatherRain => 'Rain';

  @override
  String get weatherStorm => 'Storm';

  @override
  String get weatherSnow => 'Snow';

  @override
  String get weatherFog => 'Fog';

  @override
  String get lightNight => 'Night';

  @override
  String get lightDawn => 'Dawn';

  @override
  String get lightDay => 'Day';

  @override
  String get lightDusk => 'Dusk';

  @override
  String get hemisphereAutomatic => 'Automatic';

  @override
  String get hemisphereNorth => 'North';

  @override
  String get hemisphereSouth => 'South';

  @override
  String get debugWorldTimeTitle => 'World time';

  @override
  String debugHemisphereLine(Object effective, Object preference) {
    return 'Hemisphere: $preference · in use: $effective';
  }

  @override
  String debugRegionLine(Object region, Object zone) {
    return 'Region: $region · time zone: $zone';
  }

  @override
  String debugSeasonLine(Object first, Object last, Object season) {
    return '$season: from $first to $last';
  }

  @override
  String debugSunLine(Object sunrise, Object sunset) {
    return 'Sunrise $sunrise · Sunset $sunset';
  }

  @override
  String debugLightPhaseLine(Object phase) {
    return 'Light: $phase';
  }

  @override
  String debugWeatherLine(Object weather) {
    return 'Morning weather: $weather';
  }

  @override
  String debugWeatherChangeLine(Object time, Object weather) {
    return 'At $time it changes to $weather';
  }

  @override
  String get debugWeatherNoChange => 'The weather does not change today';

  @override
  String get debugDayResolved => 'Day resolved';

  @override
  String get debugDayNotResolved => 'Day not resolved';

  @override
  String get debugForceWeather => 'Force weather';

  @override
  String get debugForceSeason => 'Force season';

  @override
  String get debugForceNone => 'Not forced';

  @override
  String get debugNoRegion => '—';

  @override
  String get mapOpenDebug => 'Debug';

  @override
  String get measureLightOff => 'No layer';

  @override
  String get measureLightStormNight => 'Storm night';
}
