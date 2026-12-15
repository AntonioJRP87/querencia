import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Runs `tool/sync_player_art.sh` with a stand-in for `gh` that gives the
/// artifacts that a run of the continuous integration would, and checks what
/// the script copies and writes.
void main() {
  late Directory folder;
  late File fakeGh;
  late String dest;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('querencia_sync_player_');
    fakeGh = File('${folder.path}/gh')
      ..writeAsStringSync(_fakeGh)
      ..createSync();
    Process.runSync('chmod', ['+x', fakeGh.path]);
    dest = '${folder.path}/assets/player';
  });

  tearDown(() => folder.deleteSync(recursive: true));

  ProcessResult run(
    List<String> args, {
    Map<String, String> environment = const {},
  }) => Process.runSync(
    'bash',
    ['tool/sync_player_art.sh', '--dest', dest, ...args],
    environment: {'GH': fakeGh.path, 'FAKE_DIR': folder.path, ...environment},
  );

  List<String> names() => Directory(
    dest,
  ).listSync().map((e) => e.path.split('/').last).toList()..sort();

  test('copies the JSON, the atlases and the index, and nothing else', () {
    final result = run(['--run', '42']);

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(names(), [
      'PROVENANCE.md',
      'player-body-s1.json',
      'player-body-s1_idle_s_body_00.png',
      'player-hair-short-s1.json',
      'player_art_index.json',
    ]);
    expect(File('$dest/player_art_index.json').readAsStringSync(), '{"i":1}\n');
  });

  test('copies lossless WebP atlases and takes away the old PNG ones', () {
    Directory(dest).createSync(recursive: true);
    File('$dest/player-body-s1_idle_s_body_00.png').writeAsStringSync('old');

    final result = run(
      ['--run', '42'],
      environment: {'FAKE_ATLAS_EXT': 'webp'},
    );

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(names(), [
      'PROVENANCE.md',
      'player-body-s1.json',
      'player-body-s1_idle_s_body_00.webp',
      'player-hair-short-s1.json',
      'player_art_index.json',
    ]);
  });

  test('writes where the art comes from', () {
    run(['--run', '42']);

    final note = File('$dest/PROVENANCE.md').readAsStringSync();
    expect(note, contains('https://github.com/x/y/actions/runs/42'));
    expect(note, contains('abc1234def'));
    expect(note, contains('2026-12-14T15:00:00Z'));
    expect(note, contains('Layers: 2'));
    // The commit of the stand-in does not exist, so it cannot say.
    expect(note, contains('Blender: unknown'));
    expect(note, contains('exported (tiles/s): unknown'));
  });

  test('says the speeds and the Blender that a real commit had', () {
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
        RegExp(
          r'exported \(tiles/s\): walk [\d.]+, tired [\d.]+, run [\d.]+',
        ),
      ),
    );
    expect(note, matches(RegExp(r'Blender: \d+\.\d+')));
  });

  test('without --run takes the last successful run on develop', () {
    final result = run([]);

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(File('$dest/PROVENANCE.md').readAsStringSync(), contains('runs/99'));
  });

  test('takes away the layers and atlases that the new run no longer has', () {
    Directory(dest).createSync(recursive: true);
    File('$dest/player-body-s2.json').writeAsStringSync('old');
    File('$dest/player-body-s2_idle_s_body_00.png').writeAsStringSync('old');

    run(['--run', '42']);

    expect(File('$dest/player-body-s2.json').existsSync(), isFalse);
    expect(
      File('$dest/player-body-s2_idle_s_body_00.png').existsSync(),
      isFalse,
    );
    expect(File('$dest/player-body-s1.json').existsSync(), isTrue);
  });

  test('changes nothing if an artifact cannot be downloaded', () {
    Directory(dest).createSync(recursive: true);
    File('$dest/player-body-s1.json').writeAsStringSync('old');

    final result = run(['--run', '42'], environment: {'FAKE_NO_REVIEW': '1'});

    expect(result.exitCode, isNot(0));
    expect(File('$dest/player-body-s1.json').readAsStringSync(), 'old');
    expect(File('$dest/PROVENANCE.md').existsSync(), isFalse);
  });

  test('says so if the review has no index', () {
    final result = run(['--run', '42'], environment: {'FAKE_NO_INDEX': '1'});

    expect(result.exitCode, 1);
    expect('${result.stderr}', contains('no player_art_index.json'));
    expect(Directory(dest).existsSync(), isFalse);
  });

  test('says so if the art has no atlas', () {
    final result = run(['--run', '42'], environment: {'FAKE_NO_ATLAS': '1'});

    expect(result.exitCode, 1);
    expect('${result.stderr}', contains('no atlas'));
    expect(Directory(dest).existsSync(), isFalse);
  });

  test('says so if the art has no layer', () {
    final result = run(['--run', '42'], environment: {'FAKE_NO_JSON': '1'});

    expect(result.exitCode, 1);
    expect('${result.stderr}', contains('no layer JSON'));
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
  "run view"*createdAt*) echo "2026-12-14T15:00:00Z" ;;
  "run download"*)
    name=""; dir=""
    while [ $# -gt 0 ]; do
      case "$1" in -n) name=$2; shift 2 ;; -D) dir=$2; shift 2 ;; *) shift ;; esac
    done
    mkdir -p "$dir"
    case "$name" in
      player-art)
        if [ -z "${FAKE_NO_JSON:-}" ]; then
          echo "{}" > "$dir/player-body-s1.json"
          echo "{}" > "$dir/player-hair-short-s1.json"
        fi
        if [ -z "${FAKE_NO_ATLAS:-}" ]; then echo "atlas" > "$dir/player-body-s1_idle_s_body_00.${FAKE_ATLAS_EXT:-png}"; fi
        echo "other" > "$dir/other.txt" ;;
      player-review)
        if [ -n "${FAKE_NO_REVIEW:-}" ]; then echo "no artifact" >&2; exit 1; fi
        mkdir -p "$dir/review/sheets"
        echo "sheet" > "$dir/review/sheets/s.png"
        if [ -z "${FAKE_NO_INDEX:-}" ]; then echo '{"i":1}' > "$dir/review/player_art_index.json"; fi ;;
      *) echo "unexpected artifact: $name" >&2; exit 1 ;;
    esac ;;
  *) echo "unexpected: $args" >&2; exit 2 ;;
esac
''';
