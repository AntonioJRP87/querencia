import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart'
    show FontWeight, TextDirection, TextPainter, TextSpan, TextStyle;
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';

/// The action button, drawn over the world (in the viewport of the camera, so
/// it does not move with it and its units are the dp of the canvas).
///
/// It sits in the middle of the hole that [layout] gives it. With a target it
/// is whole and shows the icon and the text of its action; with nothing in
/// front it shows "Use", at [idleOpacity]. A change of target changes the icon
/// and the text in one call ([showAction]), so there is never a button with
/// the icon of one action and the text of another. When a finger goes down it
/// sinks for [pressDuration].
///
/// The icon is provisional and says so: a yellow stripe across it, like the
/// provisional actors. It only knows what to show; what the button does is the
/// business of whoever reads the touches.
class ActionButtonComponent extends PositionComponent {
  /// Creates the button of [diameter] logical pixels, at [idleOpacity] when
  /// there is no target, that sinks for [pressDuration].
  ActionButtonComponent({
    required double diameter,
    required this.idleOpacity,
    required this.pressDuration,
    required this._actionId,
    required this._text,
  }) : super(size: Vector2.all(diameter), anchor: Anchor.center);

  /// How opaque the button is when there is nothing in front.
  final double idleOpacity;

  /// How long the button stays sunk after a finger goes down.
  final Duration pressDuration;

  String _actionId;
  String _text;
  bool _hasTarget = false;
  Duration _sunkLeft = Duration.zero;

  /// The id of the action that the icon is of.
  String get actionId => _actionId;

  /// The text of the button.
  String get text => _text;

  /// Whether there is a target: the button is whole and not at rest.
  bool get hasTarget => _hasTarget;

  /// 1 with a target, [idleOpacity] without.
  double get opacity => _hasTarget ? 1 : idleOpacity;

  /// Whether the button is sunk.
  bool get isSunk => _sunkLeft > Duration.zero;

  /// Puts the button in the middle of [hole].
  void layout(ScreenRect hole) {
    position = Vector2(
      (hole.left + hole.right) / 2,
      (hole.top + hole.bottom) / 2,
    );
  }

  /// Shows the action [actionId] with its [text]; [hasTarget] says whether it
  /// is the one of a target (whole) or the one of "use" with nothing in front.
  /// Everything changes together.
  void showAction({
    required String actionId,
    required String text,
    required bool hasTarget,
  }) {
    _actionId = actionId;
    _text = text;
    _hasTarget = hasTarget;
  }

  /// A finger went down: the button sinks for [pressDuration].
  void press() => _sunkLeft = pressDuration;

  /// The press is cancelled or discarded: the button rises at once.
  void release() => _sunkLeft = Duration.zero;

  @override
  void update(double dt) {
    super.update(dt);
    if (_sunkLeft > Duration.zero) {
      _sunkLeft -= Duration(
        microseconds: (dt * Duration.microsecondsPerSecond).round(),
      );
      if (_sunkLeft < Duration.zero) _sunkLeft = Duration.zero;
    }
  }

  @override
  void render(Canvas canvas) {
    final shown = opacity;
    final scale = isSunk ? 0.92 : 1.0;
    final centre = Offset(size.x / 2, size.y / 2);
    final radius = size.x / 2 * scale;
    canvas
      ..drawCircle(
        centre,
        radius,
        Paint()..color = AppColors.woodLight.withValues(alpha: 0.85 * shown),
      )
      ..drawCircle(
        centre,
        radius - 1.5,
        Paint()
          ..color = AppColors.leather.withValues(alpha: shown)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    _paintIcon(
      canvas,
      centre.translate(0, -radius * 0.3),
      radius * 0.35,
      shown,
    );
    _paintText(canvas, centre.translate(0, radius * 0.5), radius * 1.7, shown);
  }

  /// A plain icon that is the same for every action (the real ones are not
  /// drawn yet) with a yellow stripe across it that says it is provisional.
  void _paintIcon(Canvas canvas, Offset centre, double radius, double shown) {
    canvas
      ..drawCircle(
        centre,
        radius,
        Paint()..color = AppColors.leather.withValues(alpha: shown),
      )
      ..save()
      ..clipPath(
        Path()..addOval(Rect.fromCircle(center: centre, radius: radius)),
      )
      ..drawRect(
        Rect.fromCenter(
          center: centre,
          width: radius * 2,
          height: radius * 0.6,
        ),
        Paint()..color = const Color(0xFFF2C230).withValues(alpha: shown),
      )
      ..restore();
  }

  void _paintText(Canvas canvas, Offset centre, double width, double shown) {
    final painter = TextPainter(
      text: TextSpan(
        text: _text,
        style: TextStyle(
          color: AppColors.ink.withValues(alpha: shown),
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: width);
    painter.paint(
      canvas,
      centre - Offset(painter.width / 2, painter.height / 2),
    );
  }
}
