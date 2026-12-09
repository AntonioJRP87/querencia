import 'dart:convert';

const _directions = ['s', 'sw', 'w', 'nw', 'n', 'ne', 'e', 'se'];

/// The JSON of an exported model (format 1), small and complete: the
/// [animations] have the given number of frames in each direction.
///
/// [change] edits the document before it is written, to break it.
String spriteSheetJson({
  String model = 'dog',
  String format = '1',
  int fps = 12,
  Map<String, int> animations = const {'idle': 2, 'walk': 3},
  List<String> directions = _directions,
  void Function(Map<String, Object?> json)? change,
}) {
  final json = <String, Object?>{
    'format': format,
    'unit': 'px',
    'fps': fps,
    'model': model,
    'type': 'pet',
    'canvas': {'width': 512, 'height': 512},
    'directions': directions,
    'passes': {
      'body': {
        'atlases': [
          {
            'name': '${model}_body_00',
            'file': '${model}_body_00.png',
            'width': 64,
            'height': 64,
          },
        ],
      },
    },
    'animations': [
      for (final entry in animations.entries)
        {
          'name': entry.key,
          'loop': true,
          'frames': entry.value,
          'directions': {
            for (final d in directions)
              d: [
                for (var i = 0; i < entry.value; i++)
                  {
                    'name': '${model}_${entry.key}_${d}_$i',
                    'index': i,
                    'body': {
                      'atlas': '${model}_body_00',
                      'rect': {'x': i * 10, 'y': 0, 'w': 10, 'h': 12},
                      'offset': {'x': 100, 'y': 120},
                      'pivot_canvas': {'x': 256.0, 'y': 256.0},
                      'pivot_trimmed': {'x': 156.0, 'y': 136.5},
                    },
                  },
              ],
          },
        },
    ],
  };
  change?.call(json);
  return jsonEncode(json);
}
