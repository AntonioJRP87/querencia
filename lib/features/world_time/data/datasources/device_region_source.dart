import 'dart:ui';

import 'package:querencia/features/world_time/domain/repositories/device_sources.dart';

/// The region of the device, from the country of its locale (spec 009,
/// RF-6). It needs no permission and no location (RNF-6).
class DeviceRegionSource implements RegionSource {
  /// Creates the source, reading the locale with [locale] or, by default,
  /// from the platform.
  DeviceRegionSource({Locale Function()? locale})
    : _locale = locale ?? (() => PlatformDispatcher.instance.locale);

  final Locale Function() _locale;

  @override
  String? regionCode() {
    final country = _locale().countryCode;
    if (country == null || country.isEmpty) return null;
    return country.toUpperCase();
  }
}
