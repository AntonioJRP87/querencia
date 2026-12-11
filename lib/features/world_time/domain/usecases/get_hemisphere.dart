import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/repositories/device_sources.dart';
import 'package:querencia/features/world_time/domain/repositories/world_time_repository.dart';
import 'package:querencia/features/world_time/domain/services/hemisphere_resolver.dart';

/// The hemisphere of the world and where it comes from.
class HemisphereInfo extends Equatable {
  /// Creates the info.
  const HemisphereInfo({
    required this.preference,
    required this.effective,
    required this.regionCode,
  });

  /// The hemisphere chosen; `null` if it could not be read (RF-9).
  final HemispherePreference? preference;

  /// The hemisphere used.
  final Hemisphere effective;

  /// The country of the device, if it has one.
  final String? regionCode;

  @override
  List<Object?> get props => [preference, effective, regionCode];
}

/// The hemisphere to use now (spec 009, RF-4 to RF-7, RF-9): the one chosen
/// or, if automatic, the one of the region of the device, read every time.
/// It never fails: if the choice cannot be read, the north, logged.
class GetHemisphere implements UseCase<HemisphereInfo, NoParams> {
  /// Creates the use case with the rules of the seasons (for the countries
  /// of the south).
  const GetHemisphere({
    required this._repository,
    required this._regionSource,
    required this._rules,
    required this._logger,
  });

  final WorldTimeRepository _repository;
  final RegionSource _regionSource;
  final SeasonRules _rules;
  final AppLogger _logger;

  static const _resolver = HemisphereResolver();

  @override
  Future<Either<Failure, HemisphereInfo>> call(NoParams params) async {
    final region = _regionSource.regionCode();
    final read = await _repository.getHemispherePreference();
    return right(
      read.match(
        (failure) {
          _logger.info(
            'The hemisphere chosen cannot be read, using the north: '
            '${failure.message}',
          );
          return HemisphereInfo(
            preference: null,
            effective: Hemisphere.north,
            regionCode: region,
          );
        },
        (preference) => HemisphereInfo(
          preference: preference,
          effective: _resolver.resolve(
            preference: preference,
            regionCode: region,
            southCountries: _rules.southCountries,
          ),
          regionCode: region,
        ),
      ),
    );
  }
}
