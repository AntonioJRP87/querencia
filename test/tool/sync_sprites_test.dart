import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Runs `tool/sync_sprites.sh` with a stand-in for `gh` that gives the
/// artifacts that a run of the continuous integration would, and checks what
/// the script copies and writes.
void main() {
  late Directory folder;
  late File fakeGh;
  late String dest;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('querencia_sync_');
    fakeGh = File('${folder.path}/gh')
      ..writeAsStringSync(_fakeGh)
      ..createSync();
    Process.runSync('chmod', ['+x', fakeGh.path]);
    dest = '${folder.path}/assets/sprites';
  });

  tearDown(() => folder.deleteSync(recursive: true));

  ProcessResult run(
    List<String> args, {
    Map<String, String> environment = const {},
  }) => Process.runSync(
    'bash',
    ['tool/sync_sprites.sh', '--dest', dest, ...args],
    environment: {'GH': fakeGh.path, 'FAKE_DIR': folder.path, ...environment},
  );

  test('copies the JSON and the atlases of each model, and nothing else', () {
    final result = run(['--run', '42']);

    expect(result.exitCode, 0, reason: '${result.stderr}');
    for (final model in ['border-collie', 'hen']) {
      final files = Directory(
        '$dest/$model',
      ).listSync().map((e) => e.path.split('/').last).toList()..sort();
      expect(files, ['$model.json', '${model}_body_00.png']);
    }
  });

  test('writes where the art comes from', () {
    run(['--run', '42']);

    final note = File('$dest/PROVENANCE.md').readAsStringSync();
    expect(note, contains('https://github.com/x/y/actions/runs/42'));
    expect(note, contains('abc1234def'));
    expect(note, contains('2026-12-09T13:59:55Z'));
    expect(note, contains('Models: border-collie hen'));
    // The commit of the stand-in does not exist, so it cannot say.
    expect(note, contains('Blender: unknown'));
    expect(note, contains('exported (tiles/s): unknown'));
  });

  test('says the speeds of the game that a real commit had', () {
    final sha = Process.runSync('git', [
      'rev-parse',
      'HEAD',
    ]).stdout.toString().trim();
    final script = File('${folder.path}/gh2')
      ..writeAsStringSync(_fakeGh.replaceAll('abc1234def', sha));
    Process.runSync('chmod', ['+x', script.path]);

    run(['--run', '42'], environment: {'GH': script.path});

    final note = File('$dest/PROVENANCE.md').readAsStringSync();
    expect(
      note,
      matches(
        RegExp(r'exported \(tiles/s\): walk [\d.]+, run [\d.]+, dog [\d.]+'),
      ),
    );
  });

  test('without --run takes the last successful run on develop', () {
    final result = run([]);

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(File('$dest/PROVENANCE.md').readAsStringSync(), contains('runs/99'));
  });

  test('takes away the atlases that the new run no longer has', () {
    Directory('$dest/hen').createSync(recursive: true);
    File('$dest/hen/hen_body_07.png').writeAsStringSync('old');

    run(['--run', '42']);

    expect(File('$dest/hen/hen_body_07.png').existsSync(), isFalse);
    expect(File('$dest/hen/hen_body_00.png').existsSync(), isTrue);
  });

  test('changes nothing if a model cannot be downloaded', () {
    Directory('$dest/hen').createSync(recursive: true);
    File('$dest/hen/hen.json').writeAsStringSync('old');

    final result = run(['--run', '42', '--models', 'hen cow']);

    expect(result.exitCode, isNot(0));
    expect(File('$dest/hen/hen.json').readAsStringSync(), 'old');
    expect(File('$dest/PROVENANCE.md').existsSync(), isFalse);
  });

  test('says so if an artifact has no atlas', () {
    final result = run(
      ['--run', '42', '--models', 'hen'],
      environment: {'FAKE_NO_ATLAS': '1'},
    );

    expect(result.exitCode, 1);
    expect('${result.stderr}', contains('no atlas of hen'));
    expect(Directory(dest).existsSync(), isFalse);
  });

  test('says so if there is no successful run', () {
    final result = run([], environment: {'FAKE_NO_RUN': '1'});

    expect(result.exitCode, 1);
    expect('${result.stderr}', contains('no successful run'));
  });

  test('an argument that does not exist is a wrong use', () {
    expect(run(['--nope']).exitCode, 4);
  });
}

/// A `gh` that knows `run list`, `run view` and `run download`.
const _fakeGh = r'''
#!/usr/bin/env bash
args="$*"
case "$args" in
  "run list"*)
    if [ -n "${FAKE_NO_RUN:-}" ]; then echo "null"; else echo "99"; fi ;;
  "run view"*headSha*) echo "abc1234def" ;;
  "run view"*url*)
    id=$3
    echo "https://github.com/x/y/actions/runs/$id" ;;
  "run view"*createdAt*) echo "2026-12-09T13:59:55Z" ;;
  "run download"*)
    name=""; dir=""
    while [ $# -gt 0 ]; do
      case "$1" in -n) name=$2; shift 2 ;; -D) dir=$2; shift 2 ;; *) shift ;; esac
    done
    model=${name%-output}
    if [ "$model" = "cow" ]; then echo "no artifact" >&2; exit 1; fi
    mkdir -p "$dir"
    echo "{}" > "$dir/$model.json"
    if [ -z "${FAKE_NO_ATLAS:-}" ]; then echo "png" > "$dir/${model}_body_00.png"; fi
    echo "registry" > "$dir/.querencia_export"
    echo "other" > "$dir/other.txt" ;;
  *) echo "unexpected: $args" >&2; exit 2 ;;
esac
''';
