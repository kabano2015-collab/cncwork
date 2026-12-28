import 'package:flutter/material.dart';

import '../domain/milling_calculator.dart';
import '../domain/milling_cutting_data.dart';

class MillingScreen extends StatefulWidget {
  const MillingScreen({super.key});

  @override
  State<MillingScreen> createState() => _MillingScreenState();
}

class _MillingScreenState extends State<MillingScreen> {
  final _d = TextEditingController(text: '10');
  final _z = TextEditingController(text: '4');
  final _vc = TextEditingController(text: '120');
  final _fz = TextEditingController(text: '0.04');
  final _ap = TextEditingController(text: '2');
  final _ae = TextEditingController(text: '5');
  final _length = TextEditingController();
  final _kc = TextEditingController();
  final _overhang = TextEditingController(text: '30');
  final _feedMax = TextEditingController(text: '5000');

  // Три узловые точки кривой. Заменить значениями из паспорта станка.
  final _rpm1 = TextEditingController(text: '500');
  final _power1 = TextEditingController(text: '7.5');
  final _torque1 = TextEditingController(text: '50');
  final _rpm2 = TextEditingController(text: '2000');
  final _power2 = TextEditingController(text: '7.5');
  final _torque2 = TextEditingController(text: '35');
  final _rpm3 = TextEditingController(text: '8000');
  final _power3 = TextEditingController(text: '5.5');
  final _torque3 = TextEditingController(text: '6.6');

  MillingToolMaterial _toolMaterial = MillingToolMaterial.carbide;
  WorkpieceMaterial _workpiece = WorkpieceMaterial.structuralSteel;
  MillingToolType _toolType = MillingToolType.endMill;
  bool _useCurve = true;
  MillingResult? _result;
  String? _error;
  String? _recommendationText;

  double? _parse(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  String _fmt(double v, [int digits = 2]) =>
      v.toStringAsFixed(digits).replaceAll('.', ',');

  void _recommend() {
    final d = _parse(_d);
    if (d == null || !d.isFinite || d <= 0) {
      setState(() {
        _error = 'Укажи корректный диаметр фрезы.';
      });
      return;
    }
    final r = MillingCuttingData.recommendation(
      tool: _toolMaterial,
      workpiece: _workpiece,
      diameter: d,
    );
    setState(() {
      _vc.text = _fmt(r.startingVc, 1);
      _fz.text = _fmt(r.startingFz, 3);
      _recommendationText =
          'Диапазон Vc ${_fmt(r.vcMin)}–${_fmt(r.vcMax)} м/мин; '
          'fz ${_fmt(r.fzMin, 3)}–${_fmt(r.fzMax, 3)} мм/зуб. '
          'Ориентир, проверь по каталогу изготовителя.';
      _error = null;
      _result = null;
    });
  }

  void _calculate() {
    final d = _parse(_d), vc = _parse(_vc), fz = _parse(_fz);
    final ap = _parse(_ap), ae = _parse(_ae), z = int.tryParse(_z.text.trim());
    final len = _length.text.trim().isEmpty ? 0.0 : _parse(_length);
    final kc = _kc.text.trim().isEmpty ? 0.0 : _parse(_kc);
    final overhang = _overhang.text.trim().isEmpty ? 0.0 : _parse(_overhang);
    final feedMax = _parse(_feedMax);

    final curveControllers = [
      (_rpm1, _power1, _torque1),
      (_rpm2, _power2, _torque2),
      (_rpm3, _power3, _torque3),
    ];
    final curve = <SpindleLimitPoint>[];
    if (_useCurve) {
      for (final row in curveControllers) {
        final rpm = _parse(row.$1),
            power = _parse(row.$2),
            torque = _parse(row.$3);
        if (rpm == null || power == null || torque == null) {
          setState(() {
            _error = 'Заполни все три точки характеристики шпинделя.';
            _result = null;
          });
          return;
        }
        curve.add(
          SpindleLimitPoint(rpm: rpm, maxPowerKw: power, maxTorqueNm: torque),
        );
      }
    }

    if (d == null ||
        vc == null ||
        fz == null ||
        ap == null ||
        ae == null ||
        z == null ||
        len == null ||
        kc == null ||
        overhang == null ||
        feedMax == null) {
      setState(() {
        _error = 'Проверь числовые поля.';
        _result = null;
      });
      return;
    }

    try {
      final result = MillingCalculator.calculate(
        MillingInput(
          toolDiameter: d,
          teeth: z,
          cuttingSpeed: vc,
          feedPerTooth: fz,
          axialDepth: ap,
          radialWidth: ae,
          machiningLength: len,
          specificCuttingForce: kc,
          maxFeedRate: feedMax,
          toolOverhang: overhang,
          toolType: _toolType,
          spindleCurve: curve,
        ),
      );
      setState(() {
        _result = result;
        _error = null;
      });
    } on ArgumentError catch (e) {
      setState(() {
        _error = e.message.toString();
        _result = null;
      });
    }
  }

  @override
  void dispose() {
    for (final c in [
      _d,
      _z,
      _vc,
      _fz,
      _ap,
      _ae,
      _length,
      _kc,
      _overhang,
      _feedMax,
      _rpm1,
      _power1,
      _torque1,
      _rpm2,
      _power2,
      _torque2,
      _rpm3,
      _power3,
      _torque3,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _field(String label, TextEditingController c, String unit) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        filled: true,
        fillColor: const Color(0xFF202D3A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide.none,
        ),
      ),
    ),
  );

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: Color(0xFFB5C2D0))),
        ),
        const SizedBox(width: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );

  Widget _section(String title, List<Widget> children) => Card(
    color: const Color(0xFF172431),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF2997FF),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Расчёт фрезерования'),
        backgroundColor: const Color(0xFF172431),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'РЕЖИМЫ РЕЗАНИЯ',
                style: TextStyle(
                  color: Color(0xFF2997FF),
                  fontSize: 12,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Фрезерование',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              _section('Инструмент и материал', [
                DropdownButtonFormField<MillingToolMaterial>(
                  initialValue: _toolMaterial,
                  decoration: const InputDecoration(
                    labelText: 'Материал инструмента',
                  ),
                  items: MillingToolMaterial.values
                      .map(
                        (v) => DropdownMenuItem(
                          value: v,
                          child: Text(MillingCuttingData.toolLabels[v]!),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() {
                    if (v != null) _toolMaterial = v;
                  }),
                ),
                DropdownButtonFormField<WorkpieceMaterial>(
                  initialValue: _workpiece,
                  decoration: const InputDecoration(
                    labelText: 'Материал заготовки',
                  ),
                  items: WorkpieceMaterial.values
                      .map(
                        (v) => DropdownMenuItem(
                          value: v,
                          child: Text(MillingCuttingData.materialLabels[v]!),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() {
                    if (v != null) _workpiece = v;
                  }),
                ),
                DropdownButtonFormField<MillingToolType>(
                  initialValue: _toolType,
                  decoration: const InputDecoration(labelText: 'Тип фрезы'),
                  items: const [
                    DropdownMenuItem(
                      value: MillingToolType.endMill,
                      child: Text('Концевая'),
                    ),
                    DropdownMenuItem(
                      value: MillingToolType.faceMill,
                      child: Text('Торцевая'),
                    ),
                    DropdownMenuItem(
                      value: MillingToolType.diskMill,
                      child: Text('Дисковая'),
                    ),
                  ],
                  onChanged: (v) => setState(() {
                    if (v != null) _toolType = v;
                  }),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _recommend,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('ПОДОБРАТЬ СТАРТОВЫЕ Vc И fz'),
                ),
                if (_recommendationText != null)
                  Text(
                    _recommendationText!,
                    style: const TextStyle(
                      color: Color(0xFF8FC7FF),
                      fontSize: 12,
                    ),
                  ),
              ]),
              _section('Параметры обработки', [
                _field('Диаметр фрезы D', _d, 'мм'),
                _field('Количество зубьев z', _z, 'шт.'),
                _field('Скорость резания Vc', _vc, 'м/мин'),
                _field('Подача на зуб fz', _fz, 'мм/зуб'),
                _field('Осевое зацепление ap', _ap, 'мм'),
                _field('Радиальное зацепление ae', _ae, 'мм'),
                _field('Длина прохода (необязательно)', _length, 'мм'),
                _field('Удельная сила резания kc (для Pc)', _kc, 'Н/мм²'),
                _field('Вылет инструмента (необязательно)', _overhang, 'мм'),
              ]),
              _section('Характеристика шпинделя и станка', [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Учитывать кривую мощности и момента'),
                  value: _useCurve,
                  onChanged: (v) => setState(() {
                    _useCurve = v;
                  }),
                ),
                const Text(
                  'Внеси минимум три паспортные точки: обороты, доступная мощность и момент. Между точками используется линейная интерполяция.',
                  style: TextStyle(color: Color(0xFFFFC266), fontSize: 12),
                ),
                const SizedBox(height: 10),
                _field('Максимальная подача осей', _feedMax, 'мм/мин'),
                const Text('Точка 1 — низкие обороты'),
                Row(
                  children: [
                    Expanded(child: _field('Обороты', _rpm1, 'об/мин')),
                    const SizedBox(width: 6),
                    Expanded(child: _field('Мощность', _power1, 'кВт')),
                    const SizedBox(width: 6),
                    Expanded(child: _field('Момент', _torque1, 'Н·м')),
                  ],
                ),
                const Text('Точка 2 — средние обороты'),
                Row(
                  children: [
                    Expanded(child: _field('Обороты', _rpm2, 'об/мин')),
                    const SizedBox(width: 6),
                    Expanded(child: _field('Мощность', _power2, 'кВт')),
                    const SizedBox(width: 6),
                    Expanded(child: _field('Момент', _torque2, 'Н·м')),
                  ],
                ),
                const Text('Точка 3 — высокие обороты'),
                Row(
                  children: [
                    Expanded(child: _field('Обороты', _rpm3, 'об/мин')),
                    const SizedBox(width: 6),
                    Expanded(child: _field('Мощность', _power3, 'кВт')),
                    const SizedBox(width: 6),
                    Expanded(child: _field('Момент', _torque3, 'Н·м')),
                  ],
                ),
              ]),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.redAccent)),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _calculate,
                  icon: const Icon(Icons.calculate),
                  label: const Text('РАССЧИТАТЬ'),
                ),
              ),
              if (_result != null) ...[
                const SizedBox(height: 14),
                _section('Результат и нагрузка', [
                  _row('Обороты', '${_fmt(_result!.spindleRpm, 1)} об/мин'),
                  _row(
                    'Фактическая Vc',
                    '${_fmt(_result!.actualCuttingSpeed, 1)} м/мин',
                  ),
                  _row(
                    'Минутная подача',
                    '${_fmt(_result!.feedPerMinute, 1)} мм/мин',
                  ),
                  _row(
                    'Фактическая fz',
                    '${_fmt(_result!.feedRate, 4)} мм/зуб',
                  ),
                  _row(
                    'Максимальная толщина стружки hmax',
                    '${_fmt(_result!.chipThicknessMax, 4)} мм',
                  ),
                  _row(
                    'Съём материала Q',
                    '${_fmt(_result!.materialRemovalRate, 2)} см³/мин',
                  ),
                  if (_result!.cuttingPowerKw != null)
                    _row(
                      'Расчётная мощность',
                      '${_fmt(_result!.cuttingPowerKw!, 2)} кВт',
                    ),
                  if (_result!.torqueNm != null)
                    _row(
                      'Расчётный момент',
                      '${_fmt(_result!.torqueNm!, 2)} Н·м',
                    ),
                  _row(
                    'Доступная мощность в этой точке',
                    '${_fmt(_result!.maxPowerAvailableKw, 2)} кВт',
                  ),
                  _row(
                    'Доступный момент в этой точке',
                    '${_fmt(_result!.maxTorqueAvailableNm, 2)} Н·м',
                  ),
                  _row(
                    'Радиальное зацепление ae/D',
                    '${_fmt(_result!.radialEngagementRatio * 100, 1)} %',
                  ),
                  _row(
                    'Осевое зацепление ap/D',
                    '${_fmt(_result!.axialEngagementRatio * 100, 1)} %',
                  ),
                  _row(
                    'Индекс оценки режима',
                    '${_fmt(_result!.stabilityIndex, 0)}/100',
                  ),
                  _row('Оценка', _result!.stabilityLabel),
                  if (_result!.estimatedTimeMinutes != null)
                    _row(
                      'Время прохода',
                      '${_fmt(_result!.estimatedTimeMinutes!, 2)} мин',
                    ),
                  if (_result!.appliedLimits.isNotEmpty) ...[
                    const Divider(),
                    const Text(
                      'Применённые ограничения',
                      style: TextStyle(
                        color: Color(0xFF42B883),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    for (final s in _result!.appliedLimits)
                      Text(
                        '• $s',
                        style: const TextStyle(color: Color(0xFF42B883)),
                      ),
                  ],
                  if (_result!.warnings.isNotEmpty) ...[
                    const Divider(),
                    const Text(
                      'Предупреждения',
                      style: TextStyle(
                        color: Color(0xFFFFC266),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    for (final s in _result!.warnings)
                      Text(
                        '• $s',
                        style: const TextStyle(color: Color(0xFFFFC266)),
                      ),
                  ],
                  const SizedBox(height: 8),
                  const Text(
                    'Оценка устойчивости — эвристический индикатор по зацеплению и вылету, не прогноз вибраций и не гарантия отсутствия chatter. Для реального выбора режима нужны данные изготовителя инструмента, характеристика шпинделя и пробная обработка.',
                    style: TextStyle(
                      color: Color(0xFFFFC266),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
