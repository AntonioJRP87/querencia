/// Pure functions that check the architecture rules of `lib/`.
///
/// Paths are relative to the repository root and use forward slashes, for
/// example `lib/features/farm/domain/entities/animal.dart`.
library;

/// A broken architecture rule.
class LayerViolation {
  /// Creates a violation of [rule] found in [file].
  const LayerViolation({
    required this.file,
    required this.rule,
    required this.detail,
  });

  /// File where the rule is broken.
  final String file;

  /// Identifier of the broken rule.
  final String rule;

  /// The offending import or usage.
  final String detail;

  @override
  String toString() => '$file breaks "$rule": $detail';
}

/// Returns the import and export URIs of [source], ignoring comments.
List<String> extractImports(String source) {
  final code = _stripComments(source);
  return RegExp(
    r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  ).allMatches(code).map((m) => m.group(1)!).toList();
}

/// Checks the dependency rules between layers.
///
/// [importsByFile] maps each file to the URIs it imports.
List<LayerViolation> checkLayerDependencies(
  Map<String, List<String>> importsByFile,
) {
  final violations = <LayerViolation>[];
  importsByFile.forEach((file, imports) {
    for (final raw in imports) {
      final import = _resolve(file, raw);
      final rule = _brokenRule(file, import);
      if (rule != null) {
        violations.add(LayerViolation(file: file, rule: rule, detail: raw));
      }
    }
  });
  return violations;
}

/// Checks that no file uses Cubit or a `setState` that holds logic.
///
/// [sourcesByFile] maps each file to its source code.
List<LayerViolation> checkForbiddenUsages(Map<String, String> sourcesByFile) {
  final violations = <LayerViolation>[];
  sourcesByFile.forEach((file, source) {
    final code = _stripComments(source);
    if (RegExp(r'\bCubit\b').hasMatch(code)) {
      violations.add(
        LayerViolation(file: file, rule: 'no-cubit', detail: 'Cubit'),
      );
    }
    final logic = _setStateWithLogic(code);
    if (logic != null) {
      violations.add(
        LayerViolation(file: file, rule: 'no-setstate-logic', detail: logic),
      );
    }
  });
  return violations;
}

/// Checks that `DateTime.now()` is only called inside `lib/core/time`, where
/// the game clock lives.
///
/// [sourcesByFile] maps each file to its source code.
List<LayerViolation> checkDateTimeNow(Map<String, String> sourcesByFile) {
  final call = RegExp(r'\bDateTime\s*\.\s*now\s*\(');
  final violations = <LayerViolation>[];
  sourcesByFile.forEach((file, source) {
    if (file.startsWith('lib/core/time/')) return;
    if (call.hasMatch(_stripComments(source))) {
      violations.add(
        LayerViolation(
          file: file,
          rule: 'no-datetime-now',
          detail: 'DateTime.now()',
        ),
      );
    }
  });
  return violations;
}

/// Removes comments but keeps string literals untouched, so a `//` inside a
/// string (a URL, for example) does not hide the code that follows it.
String _stripComments(String source) {
  final out = StringBuffer();
  var i = 0;
  while (i < source.length) {
    final char = source[i];
    if (char == "'" || char == '"') {
      final end = _stringEnd(source, i);
      out.write(source.substring(i, end));
      i = end;
    } else if (source.startsWith('//', i)) {
      while (i < source.length && source[i] != '\n') {
        i++;
      }
    } else if (source.startsWith('/*', i)) {
      final end = source.indexOf('*/', i + 2);
      i = end < 0 ? source.length : end + 2;
    } else {
      out.write(char);
      i++;
    }
  }
  return out.toString();
}

/// Index just after the string literal that starts at [start].
int _stringEnd(String source, int start) {
  final quote = source[start];
  final triple = quote * 3;
  if (source.startsWith(triple, start)) {
    final end = source.indexOf(triple, start + 3);
    return end < 0 ? source.length : end + 3;
  }
  var i = start + 1;
  while (i < source.length) {
    final char = source[i];
    if (char == r'\') {
      i += 2;
    } else if (char == quote) {
      return i + 1;
    } else if (char == '\n') {
      return i;
    } else {
      i++;
    }
  }
  return source.length;
}

/// Turns an import URI into `dart:...`, `package:other/...` or a
/// repository path such as `lib/core/errors/failure.dart`.
String _resolve(String file, String import) {
  const ownPackage = 'package:querencia/';
  if (import.startsWith('dart:')) return import;
  if (import.startsWith(ownPackage)) {
    return 'lib/${import.substring(ownPackage.length)}';
  }
  if (import.startsWith('package:')) return import;
  return Uri.parse('/$file').resolve(import).path.substring(1);
}

final _featureFile = RegExp(
  '^lib/features/([^/]+)/(domain|data|presentation)/',
);
final _featureData = RegExp('^lib/features/[^/]+/data/');
final _featurePresentation = RegExp('^lib/features/[^/]+/presentation/');
final _featureDomain = RegExp('^lib/features/[^/]+/domain/');
final _coreFile = RegExp('^lib/core/([^/]+)/');

const _domainPackages = {
  'fpdart',
  'equatable',
  'freezed_annotation',
  'meta',
  'collection',
};
const _domainCoreAreas = ['lib/core/errors/', 'lib/core/time/'];
const _compositionRoots = {'di', 'router', 'app'};

String? _brokenRule(String file, String import) {
  final feature = _featureFile.firstMatch(file);
  if (feature != null) {
    switch (feature.group(2)) {
      case 'domain':
        return _domainAllows(import) ? null : 'domain-independent';
      case 'presentation':
        final data =
            _featureData.hasMatch(import) || import.startsWith('package:drift');
        return data ? 'presentation-no-data' : null;
    }
    return null;
  }
  if (file.startsWith('lib/game/')) {
    final forbidden =
        _featureData.hasMatch(import) ||
        _featurePresentation.hasMatch(import) ||
        import.startsWith('lib/core/di/') ||
        import.startsWith('package:drift');
    return forbidden ? 'game-use-cases-only' : null;
  }
  final core = _coreFile.firstMatch(file);
  if (core != null &&
      !_compositionRoots.contains(core.group(1)) &&
      import.startsWith('lib/features/')) {
    return 'core-no-features';
  }
  return null;
}

bool _domainAllows(String import) {
  if (import.startsWith('dart:')) {
    return import != 'dart:ui' && import != 'dart:io';
  }
  if (import.startsWith('package:')) {
    final name = import.substring('package:'.length).split('/').first;
    return _domainPackages.contains(name);
  }
  return _featureDomain.hasMatch(import) ||
      _domainCoreAreas.any(import.startsWith);
}

/// Returns the offending `setState` call, or null if there is none.
String? _setStateWithLogic(String code) {
  for (final match in RegExp(r'\bsetState\s*\(').allMatches(code)) {
    final open = match.end - 1;
    final close = _matchingParen(code, open);
    final call = code.substring(
      match.start,
      close < 0 ? code.length : close + 1,
    );
    final inner = close < 0 ? '' : code.substring(open + 1, close).trim();
    if (!_isSimpleSetStateCallback(inner)) return call;
  }
  return null;
}

int _matchingParen(String code, int open) {
  var depth = 0;
  for (var i = open; i < code.length; i++) {
    if (code[i] == '(') depth++;
    if (code[i] == ')') {
      depth--;
      if (depth == 0) return i;
    }
  }
  return -1;
}

/// Accepts `() {}`, `() { x = y; }` and `() => x = y`.
bool _isSimpleSetStateCallback(String callback) {
  if (!callback.startsWith('()')) return false;
  final rest = callback.substring(2).trim();
  late final String body;
  if (rest.startsWith('=>')) {
    body = rest.substring(2);
  } else if (rest.startsWith('{') && rest.endsWith('}')) {
    body = rest.substring(1, rest.length - 1);
  } else {
    return false;
  }
  var statement = body.trim();
  if (statement.endsWith(';')) {
    statement = statement.substring(0, statement.length - 1).trim();
  }
  if (statement.isEmpty) return true;
  return RegExp(r'^[A-Za-z_][\w.\[\]]*\s*=\s*[^;(){}=]*$').hasMatch(statement);
}
