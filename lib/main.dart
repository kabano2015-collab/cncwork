import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'alignment.dart';

const _bg = Color(0xFF0C131B);
const _panel = Color(0xFF16222F);
const _border = Color(0xFF304355);
const _muted = Color(0xFF9BACBD);
const _accent = Color(0xFF69CDE9);
const _green = Color(0xFF65E1B7);
const _amber = Color(0xFFFFCF85);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  runApp(const CNCWorkApp());
}

class CNCWorkApp extends StatelessWidget {
  const CNCWorkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CNCWork',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: _bg,
        colorScheme: const ColorScheme.dark(
          primary: _accent,
          onPrimary: _bg,
          surface: _panel,
          onSurface: Colors.white,
          error: Color(0xFFFFB4AB),
        ),
        fontFamily: 'IBM Plex Sans',
        fontFamilyFallback: const ['Arial', 'Roboto'],
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _bg,
          hintStyle: const TextStyle(color: _muted, fontSize: 20),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: _border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: _border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: _accent, width: 2),
          ),
        ),
      ),
      home: const AlignmentScreen(),
    );
  }
}

class AlignmentScreen extends StatefulWidget {
  const AlignmentScreen({super.key});

  @override
  State<AlignmentScreen> createState() => _AlignmentScreenState();
}

class _AlignmentScreenState extends State<AlignmentScreen> {
  final _distance = TextEditingController();
  final _deviation = TextEditingController();
  final _current = TextEditingController(text: '0');
  final _resultKey = GlobalKey();
  bool _attempted = false;

  double? get distance => parseMeasurement(_distance.text);
  double? get deviation => parseMeasurement(_deviation.text);
  double? get current => parseMeasurement(_current.text);
  AlignmentResult? get result => calculateAlignment(
    distance: distance,
    deviation: deviation,
    currentB: current,
  );

  @override
  void dispose() {
    _distance.dispose();
    _deviation.dispose();
    _current.dispose();
    super.dispose();
  }

  void _refresh(String _) => setState(() {});
  void _reset() {
    FocusScope.of(context).unfocus();
    _distance.clear();
    _deviation.clear();
    _current.text = '0';
    setState(() => _attempted = false);
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    setState(() => _attempted = true);
    if (result != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _resultKey.currentContext;
        if (mounted && ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 220),
            alignment: 0.1,
          );
        }
      });
    }
  }

  Widget _field({
    required String label,
    required String unit,
    required String hint,
    required TextEditingController controller,
    required bool signed,
    required Key key,
    String? error,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _muted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: key,
                controller: controller,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: true,
                  signed: signed,
                ),
                textInputAction: TextInputAction.done,
                onChanged: _refresh,
                onSubmitted: (_) => _calculate(),
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                inputFormatters: [
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    final pattern = signed
                        ? r'^[+\-−]?[0-9]*[.,]?[0-9]*$'
                        : r'^[0-9]*[.,]?[0-9]*$';
                    return RegExp(pattern).hasMatch(newValue.text)
                        ? newValue
                        : oldValue;
                  }),
                ],
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w600,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  hintText: hint,
                  suffixText: unit,
                  suffixStyle: const TextStyle(color: _muted, fontSize: 14),
                  errorText: _attempted ? error : null,
                ),
              ),
            ),
            if (signed) ...[
              const SizedBox(width: 8),
              SizedBox(
                height: 58,
                width: 62,
                child: OutlinedButton(
                  key: ValueKey('sign-${key.toString()}'),
                  onPressed: () {
                    final next = toggleSign(controller.text);
                    controller.value = TextEditingValue(
                      text: next,
                      selection: TextSelection.collapsed(offset: next.length),
                    );
                    _refresh(next);
                  },
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    foregroundColor: _accent,
                    side: const BorderSide(color: _border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: Semantics(
                    label: 'Изменить знак: $label',
                    excludeSemantics: true,
                    child: const Text(
                      '+/−',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _inputs(BuildContext context) => _Surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeading(
          icon: Icons.straighten_rounded,
          title: 'Измерение',
        ),
        const SizedBox(height: 17),
        _field(
          key: const ValueKey('distance'),
          label: 'Расстояние по X+',
          unit: 'мм',
          hint: '200',
          controller: _distance,
          signed: false,
          error: distance == null || distance! <= 0
              ? 'Введите расстояние больше 0'
              : null,
        ),
        const SizedBox(height: 15),
        _field(
          key: const ValueKey('deviation'),
          label: 'Перепад индикатора, P2 − P1',
          unit: 'мм',
          hint: '0,25',
          controller: _deviation,
          signed: true,
          error: deviation == null ? 'Введите перепад со знаком' : null,
        ),
        const SizedBox(height: 15),
        _field(
          key: const ValueKey('current'),
          label: 'Текущее положение стола B',
          unit: '°',
          hint: '0',
          controller: _current,
          signed: true,
          error: current == null ? 'Введите текущую координату B' : null,
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          key: const ValueKey('calculate'),
          onPressed: _calculate,
          icon: const Icon(Icons.calculate_outlined, size: 22),
          label: const Text(
            'Рассчитать',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(53),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _result(AlignmentResult? value) {
    final active = value != null;
    final color = active ? _green : _muted;
    return _Surface(
      key: _resultKey,
      borderColor: active ? const Color(0xFF376A60) : _border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeading(
            icon: Icons.rotate_right_rounded,
            title: 'Коррекция оси B',
            color: color,
          ),
          const SizedBox(height: 15),
          Text(
            active ? formatAngle(value.correction, signed: true) : '—',
            key: const ValueKey('correction'),
            style: TextStyle(
              color: color,
              fontSize: 43,
              height: 1.08,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.6,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: active ? const Color(0xFF183B37) : _bg,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                Icon(
                  !active
                      ? Icons.info_outline
                      : value.correction < 0
                      ? Icons.rotate_left_rounded
                      : value.correction > 0
                      ? Icons.rotate_right_rounded
                      : Icons.check_circle_outline_rounded,
                  color: color,
                  size: 38,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        active ? value.direction : 'Введите измерения',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w700,
                          fontSize: 19,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        active
                            ? value.instruction
                            : 'Направление появится автоматически',
                        style: const TextStyle(color: _muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: _border, height: 1),
          const SizedBox(height: 16),
          const Text(
            'Расчётное положение B',
            style: TextStyle(color: _muted, fontSize: 13),
          ),
          const SizedBox(height: 5),
          Text(
            active ? formatTargetB(value.targetB) : '—',
            key: const ValueKey('target'),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Диапазон 0–360° · соблюдайте направление B',
            style: TextStyle(color: _muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _diagram() => _Surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeading(
          icon: Icons.show_chart_rounded,
          title: 'Схема измерения',
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 150,
          child: CustomPaint(
            painter: _MeasurementPainter(distance, deviation),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Схема показаний индикатора, не фактический вид детали. Наклон увеличен.',
          style: TextStyle(color: _muted, fontSize: 11, height: 1.4),
        ),
      ],
    ),
  );

  Widget _instruction() => _Surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading(
          icon: Icons.info_outline_rounded,
          title: 'Порядок работы',
        ),
        const SizedBox(height: 13),
        for (final (n, line) in [
          ('1', 'Обнули индикатор в первой точке P1.'),
          ('2', 'Переместись по X+ и запиши перепад P2 − P1.'),
          ('3', 'Введи расстояние и текущую координату B.'),
          (
            '4',
            'Отведи индикатор, проверь зазоры и диапазон B. После коррекции повтори измерение.',
          ),
        ]) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                n,
                style: const TextStyle(
                  color: _accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  line,
                  style: const TextStyle(fontSize: 13, height: 1.45),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
        ],
        const Divider(color: _border),
        const Text(
          'B+ ↻ по часовой • B− ↺ против часовой',
          style: TextStyle(
            color: _accent,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'Модель настроена на подтверждённое направление и измерение X+. При смене установки индикатора знак может измениться. Это калькулятор, а не команда станку.',
          style: TextStyle(color: _amber, fontSize: 12, height: 1.5),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final currentResult = result;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _bg,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(
              Icons.precision_manufacturing_rounded,
              color: _accent,
              size: 25,
            ),
            SizedBox(width: 10),
            Text(
              'CNCWork',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 21,
                letterSpacing: -.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Сбросить измерения',
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt_rounded, color: _muted),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 820;
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                wide ? 26 : 16,
                8,
                wide ? 26 : 16,
                24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1050),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Выставление детали',
                        style: TextStyle(
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Две точки · SNACO · ось B',
                        style: TextStyle(color: _muted, fontSize: 14),
                      ),
                      const SizedBox(height: 19),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  _inputs(context),
                                  const SizedBox(height: 14),
                                  _diagram(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                children: [
                                  _result(currentResult),
                                  const SizedBox(height: 14),
                                  _instruction(),
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _inputs(context),
                        const SizedBox(height: 14),
                        _result(currentResult),
                        const SizedBox(height: 14),
                        _diagram(),
                        const SizedBox(height: 14),
                        _instruction(),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Surface extends StatelessWidget {
  const _Surface({super.key, required this.child, this.borderColor = _border});
  final Widget child;
  final Color borderColor;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _panel,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: borderColor),
    ),
    child: child,
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.title,
    this.color = _accent,
  });
  final IconData icon;
  final String title;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 21, color: color),
      const SizedBox(width: 9),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}

class _MeasurementPainter extends CustomPainter {
  const _MeasurementPainter(this.distance, this.deviation);
  final double? distance;
  final double? deviation;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    if (w < 100) return;
    final x1 = 36.0;
    final x2 = w - 36;
    const baseline = 73.0;
    final raw = deviation == null || distance == null || distance! <= 0
        ? 0.0
        : math.atan2(deviation!, distance!);
    final tilt = (raw * 3200).clamp(-35.0, 35.0).toDouble();
    final p1 = Offset(x1, baseline);
    final p2 = Offset(x2, baseline - tilt);
    final grid = Paint()
      ..color = _border
      ..strokeWidth = 0.8;
    for (double y = 18; y < 120; y += 24) {
      canvas.drawLine(Offset(12, y), Offset(w - 12, y), grid);
    }
    for (double x = 12; x < w - 10; x += 24) {
      canvas.drawLine(Offset(x, 12), Offset(x, 120), grid);
    }
    final base = Paint()
      ..color = _muted
      ..strokeWidth = 1.2;
    canvas.drawLine(p1, Offset(x2, baseline), base);
    canvas.drawLine(Offset(x2, baseline), p2, base);
    final line = Paint()
      ..color = _accent
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(p1, p2, line);
    final point = Paint()..color = _green;
    canvas.drawCircle(p1, 5, point);
    canvas.drawCircle(p2, 5, point);
    canvas.drawLine(Offset(x1, 119), Offset(x2, 119), base);
    canvas.drawLine(Offset(x1, 114), Offset(x1, 124), base);
    canvas.drawLine(Offset(x2, 114), Offset(x2, 124), base);
    void label(
      String text,
      Offset position, {
      Color color = _muted,
      bool center = false,
    }) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: center ? w - 20 : 80);
      final x = (position.dx - (center ? painter.width / 2 : 0))
          .clamp(0.0, math.max(0.0, w - painter.width))
          .toDouble();
      painter.paint(canvas, Offset(x, position.dy));
      painter.dispose();
    }

    label('P1', p1 + const Offset(-8, -22), color: _green);
    label('P2', p2 + const Offset(-8, -22), color: _green);
    label(
      distance != null && distance! > 0
          ? '${distance!.toStringAsFixed(2).replaceAll('.', ',')} мм'
          : 'Расстояние X+',
      Offset(w / 2, 128),
      center: true,
    );
  }

  @override
  bool shouldRepaint(covariant _MeasurementPainter oldDelegate) =>
      oldDelegate.distance != distance || oldDelegate.deviation != deviation;
}
