/// Compares two ARB files (already decoded from JSON).
///
/// Returns one message per difference: keys that exist in only one file and
/// keys whose placeholders (`{name}`, or the argument of a plural or select)
/// differ. Metadata entries (those starting with `@`) are ignored.
List<String> compareArbs(
  Map<String, dynamic> first,
  Map<String, dynamic> second,
) {
  final firstKeys = _messageKeys(first);
  final secondKeys = _messageKeys(second);
  final problems = <String>[];

  for (final key in firstKeys.difference(secondKeys)) {
    problems.add('key "$key" is missing in the second file');
  }
  for (final key in secondKeys.difference(firstKeys)) {
    problems.add('key "$key" is missing in the first file');
  }
  for (final key in firstKeys.intersection(secondKeys)) {
    final a = _placeholders(first[key]);
    final b = _placeholders(second[key]);
    if (a.length != b.length || !a.containsAll(b)) {
      problems.add(
        'key "$key" has different placeholders: '
        '${a.toList()..sort()} vs ${b.toList()..sort()}',
      );
    }
  }
  return problems..sort();
}

Set<String> _messageKeys(Map<String, dynamic> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

Set<String> _placeholders(Object? message) {
  if (message is! String) return {};
  return RegExp(
    r'\{\s*(\w+)\s*[,}]',
  ).allMatches(message).map((m) => m.group(1)!).toSet();
}
