import 'package:freezed_annotation/freezed_annotation.dart';

part 'map_test_event.freezed.dart';

/// What can happen on the screen of the test map.
@freezed
sealed class MapTestEvent with _$MapTestEvent {
  /// The screen opened: load the map in the file [fileName].
  const factory MapTestEvent.opened(String fileName) = MapTestOpened;
}
