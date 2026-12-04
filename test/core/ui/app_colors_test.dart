import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/ui/app_colors.dart';

void main() {
  test('gold is the wheat accent of the style guide (#D9B24A, page 4)', () {
    expect(AppColors.gold.toARGB32(), 0xFFD9B24A);
  });

  test('gold is not a pure colour: saturation at most 77 %', () {
    final hsv = HSVColor.fromColor(AppColors.gold);
    expect(hsv.saturation, lessThanOrEqualTo(0.77));
  });
}
