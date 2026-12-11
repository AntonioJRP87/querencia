import 'package:mocktail/mocktail.dart';
import 'package:querencia/features/world_time/domain/repositories/device_sources.dart';
import 'package:querencia/features/world_time/domain/repositories/world_time_repository.dart';

/// A mocktail double of [WorldTimeRepository].
class MockWorldTimeRepository extends Mock implements WorldTimeRepository {}

/// A mocktail double of [RegionSource].
class MockRegionSource extends Mock implements RegionSource {}

/// A mocktail double of [SeedSource].
class MockSeedSource extends Mock implements SeedSource {}
