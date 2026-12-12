// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Querencia';

  @override
  String get placeholderComingSoon => 'Próximamente';

  @override
  String get startupLoading => 'Cargando…';

  @override
  String get errorGenericTitle => 'Algo ha ido mal';

  @override
  String get errorGenericBody =>
      'No se ha podido iniciar el juego. Vuelve a intentarlo más tarde.';

  @override
  String get errorStorageTitle => 'No se puede abrir tu partida';

  @override
  String get errorStorageBody =>
      'Tus datos están a salvo y no se han modificado. Cierra el juego y ábrelo otra vez; si sigue igual, escribe a soporte.';

  @override
  String get errorDesignDataTitle => 'Los datos de diseño no son válidos';

  @override
  String get errorDesignDataBody =>
      'Estos archivos no cumplen su esquema. Corrígelos y vuelve a abrir el juego.';

  @override
  String errorDesignDataItem(Object field, Object file, Object reason) {
    return '$file · $field · $reason';
  }

  @override
  String get errorDesignDataWholeFile => '(todo el archivo)';

  @override
  String get homeTestTitle => 'Pantalla de prueba';

  @override
  String homeTestGameTime(Object time) {
    return 'Hora de juego: $time';
  }

  @override
  String homeTestLastPlayed(Object date) {
    return 'Última vez jugada: $date';
  }

  @override
  String get homeTestNeverPlayed => 'Todavía no has jugado';

  @override
  String homeTestCatchUpSteps(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pasos recuperados',
      one: '1 paso recuperado',
      zero: 'Sin pasos que recuperar',
    );
    return '$_temp0';
  }

  @override
  String get homeTestCatchUpCapped =>
      'Ausencia muy larga: solo se recupera el tiempo máximo permitido';

  @override
  String get homeTestClockWentBack =>
      'El reloj del dispositivo va por detrás de la última vez jugada: no se recupera tiempo';

  @override
  String coinsAmount(Object amount) {
    return '$amount monedas';
  }

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get homeTestOpenDebug => 'Abrir menú de depuración';

  @override
  String get debugMenuTitle => 'Menú de depuración';

  @override
  String get debugSpeedLabel => 'Velocidad del tiempo';

  @override
  String debugSpeedValue(Object x) {
    return '×$x';
  }

  @override
  String debugSkipDays(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Saltar $n días',
      one: 'Saltar 1 día',
    );
    return '$_temp0';
  }

  @override
  String debugSimulateAbsence(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Simular una ausencia de $n días',
      one: 'Simular una ausencia de 1 día',
    );
    return '$_temp0';
  }

  @override
  String get debugAbsenceDone =>
      'Ausencia simulada. Cierra la app y vuelve a abrirla para verla.';

  @override
  String get debugLanguageLabel => 'Idioma';

  @override
  String get mapTestOpen => 'Abrir mapa';

  @override
  String get mapTestLoading => 'Cargando el mapa…';

  @override
  String get errorMapTitle => 'El mapa no es válido';

  @override
  String get errorMapBody =>
      'Estos archivos del mapa tienen errores. Corrígelos y vuelve a abrir el mapa.';

  @override
  String get bigMapOpen => 'Mapa grande';

  @override
  String get joystickSideLabel => 'Lado del joystick';

  @override
  String get joystickSideLeft => 'Izquierda';

  @override
  String get joystickSideRight => 'Derecha';

  @override
  String get actionEnter => 'Entrar';

  @override
  String get actionPickUp => 'Recoger';

  @override
  String get actionPet => 'Acariciar';

  @override
  String get actionUse => 'Usar';

  @override
  String artLoadingSlow(Object seconds) {
    return 'La carga tarda más de $seconds s';
  }

  @override
  String animalCounter(
    Object fps,
    Object mb,
    Object ms,
    Object total,
    Object visible,
  ) {
    return '$visible/$total animales · $fps fps · $ms ms · $mb MB';
  }

  @override
  String get henCountMore => 'Más gallinas';

  @override
  String get henCountFewer => 'Menos gallinas';

  @override
  String get counterHide => 'Ocultar datos';

  @override
  String get counterShow => 'Mostrar datos';

  @override
  String get errorArtTitle => 'El arte no es válido';

  @override
  String errorArtBody(Object model) {
    return 'No se pudo cargar el arte de $model. Corrígelo y vuelve a abrir el mapa.';
  }

  @override
  String get measureStart => 'Medir';

  @override
  String get measureCancel => 'Cancelar';

  @override
  String measureWarming(Object repetition, Object repetitions, Object seconds) {
    return 'Calentando $repetition/$repetitions · $seconds s';
  }

  @override
  String measureCapturing(
    Object repetition,
    Object repetitions,
    Object seconds,
  ) {
    return 'Midiendo $repetition/$repetitions · $seconds s';
  }

  @override
  String measureResult(
    Object animals,
    Object draw,
    Object frame,
    Object logic,
  ) {
    return '$animals animales · lógica $logic ms · dibujo $draw ms · fotograma p95 $frame ms';
  }

  @override
  String get seasonSpring => 'Primavera';

  @override
  String get seasonSummer => 'Verano';

  @override
  String get seasonAutumn => 'Otoño';

  @override
  String get seasonWinter => 'Invierno';

  @override
  String get weatherSunny => 'Soleado';

  @override
  String get weatherCloudy => 'Nublado';

  @override
  String get weatherRain => 'Lluvia';

  @override
  String get weatherStorm => 'Tormenta';

  @override
  String get weatherSnow => 'Nieve';

  @override
  String get weatherFog => 'Niebla';

  @override
  String get lightNight => 'Noche';

  @override
  String get lightDawn => 'Amanecer';

  @override
  String get lightDay => 'Día';

  @override
  String get lightDusk => 'Atardecer';

  @override
  String get hemisphereAutomatic => 'Automático';

  @override
  String get hemisphereNorth => 'Norte';

  @override
  String get hemisphereSouth => 'Sur';

  @override
  String get debugWorldTimeTitle => 'Tiempo del mundo';

  @override
  String debugHemisphereLine(Object effective, Object preference) {
    return 'Hemisferio: $preference · efectivo: $effective';
  }

  @override
  String debugRegionLine(Object region, Object zone) {
    return 'Región: $region · zona horaria: $zone';
  }

  @override
  String debugSeasonLine(Object first, Object last, Object season) {
    return '$season: del $first al $last';
  }

  @override
  String debugSunLine(Object sunrise, Object sunset) {
    return 'Amanece $sunrise · Anochece $sunset';
  }

  @override
  String debugLightPhaseLine(Object phase) {
    return 'Luz: $phase';
  }

  @override
  String debugWeatherLine(Object weather) {
    return 'Clima de la mañana: $weather';
  }

  @override
  String debugWeatherChangeLine(Object time, Object weather) {
    return 'A las $time cambia a $weather';
  }

  @override
  String get debugWeatherNoChange => 'Hoy no cambia el clima';

  @override
  String get debugDayResolved => 'Día resuelto';

  @override
  String get debugDayNotResolved => 'Día sin resolver';

  @override
  String get debugForceWeather => 'Forzar clima';

  @override
  String get debugForceSeason => 'Forzar estación';

  @override
  String get debugForceNone => 'Sin forzar';

  @override
  String get debugNoRegion => '—';

  @override
  String get mapOpenDebug => 'Depuración';

  @override
  String get measureLightOff => 'Sin capa';

  @override
  String get measureLightStormNight => 'Tormenta noche';
}
