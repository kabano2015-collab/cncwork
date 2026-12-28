import 'dart:math' as math;

double? parseMeasurement(String value) {
  final clean = value.trim().replaceAll('−', '-').replaceAll(',', '.');
  if (!RegExp(r'^[+-]?(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)$').hasMatch(clean)) {
    return null;
  }
  final number = double.tryParse(clean);
  return number != null && number.isFinite ? number : null;
}

String toggleSign(String value) {
  final clean = value.trim().replaceAll('−', '-');
  if (clean.startsWith('-')) return clean.substring(1);
  return '-${clean.startsWith('+') ? clean.substring(1) : clean}';
}

class AlignmentResult {
  const AlignmentResult({
    required this.geometricAngle,
    required this.correction,
    required this.targetB,
  });

  final double geometricAngle;
  final double correction;
  final double targetB;

  String get direction => correction < 0
      ? 'B−'
      : correction > 0
      ? 'B+'
      : 'Без поворота';

  String get instruction => correction < 0
      ? 'Против часовой стрелки'
      : correction > 0
      ? 'По часовой стрелке'
      : 'Нулевой перепад';
}

AlignmentResult? calculateAlignment({
  required double? distance,
  required double? deviation,
  required double? currentB,
}) {
  if (distance == null ||
      deviation == null ||
      currentB == null ||
      !distance.isFinite ||
      !deviation.isFinite ||
      !currentB.isFinite ||
      distance <= 0) {
    return null;
  }
  final angle = math.atan2(deviation, distance) * 180 / math.pi;
  // Подтверждено оператором при движении X+, P2−P1:
  // положительный перепад требует B− (поворот против часовой стрелки).
  final correction = angle == 0 ? 0.0 : -angle;
  final target = currentB + correction;
  if (!target.isFinite) return null;
  final wrapped = target % 360.0;
  final normalized = wrapped == 0 || wrapped == 360 ? 0.0 : wrapped;
  return AlignmentResult(
    geometricAngle: angle,
    correction: correction,
    targetB: normalized,
  );
}

String formatAngle(double angle, {bool signed = false}) {
  if (signed && angle != 0 && angle.abs() < 0.00005) {
    return '${angle < 0 ? '−' : '+'} <0,0001°';
  }
  final normalized = angle.abs() < 0.00005 ? 0.0 : angle;
  return '${signed && normalized > 0 ? '+' : ''}${normalized.toStringAsFixed(4).replaceAll('-', '−').replaceAll('.', ',')}°';
}

// Round the displayed coordinate, then wrap 360.0000 back to zero.
// The signed correction remains untouched (never infer direction from target B).
String formatTargetB(double angle) {
  final rounded = (angle * 10000).round() / 10000.0;
  return formatAngle(rounded % 360.0);
}
