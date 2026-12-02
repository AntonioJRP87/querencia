import 'package:mocktail/mocktail.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';

/// A mocktail double of [SessionRepository].
class MockSessionRepository extends Mock implements SessionRepository {}
