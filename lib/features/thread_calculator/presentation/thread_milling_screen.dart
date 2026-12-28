import 'package:flutter/material.dart';

import '../domain/thread_milling_calculator.dart';

import '../domain/thread_geometry_gost.dart';

class ThreadMillingScreen extends StatefulWidget {
  const ThreadMillingScreen({super.key});

  @override
  State<ThreadMillingScreen> createState() => _ThreadMillingScreenState();
}

class _ThreadMillingScreenState extends State<ThreadMillingScreen> {
  ThreadMillingType type = ThreadMillingType.internal;

  final diameterController = TextEditingController(text: '10');
  final pitchController = TextEditingController(text: '1.5');
  final lengthController = TextEditingController(text: '20');
  final toolController = TextEditingController(text: '6');
  final teethController = TextEditingController(text: '3');
  final speedController = TextEditingController(text: '80');
  final feedController = TextEditingController(text: '0.03');

  ThreadMillingResult? result;
  GostThreadGeometry? geometry;
  String? error;

  double? number(TextEditingController controller) {
    return double.tryParse(controller.text.replaceAll(',', '.'));
  }

  void calculate() {
    try {
      final input = ThreadMillingInput(
        type: type,
        nominalDiameter: number(diameterController) ?? 0,
        pitch: number(pitchController) ?? 0,
        axialLength: number(lengthController) ?? 0,
        toolDiameter: number(toolController) ?? 0,
        teeth: int.tryParse(teethController.text) ?? 0,
        cuttingSpeed: number(speedController) ?? 0,
        feedPerTooth: number(feedController) ?? 0,
      );

      final calculated = ThreadMillingCalculator.calculate(input: input);
      final calculatedGeometry = GostThreadGeometry(
        type: type == ThreadMillingType.internal
            ? GostThreadType.internal
            : GostThreadType.external,
        nominalDiameter: number(diameterController) ?? 0,
        pitch: number(pitchController) ?? 0,
      );

      if (!calculatedGeometry.isValid) {
        throw ArgumentError('Недопустимая геометрия резьбы');
      }
      setState(() {
        result = calculated;
        geometry = calculatedGeometry;

        error = null;
      });
    } catch (e) {
      setState(() {
        result = null;
        geometry = null;
        error = e.toString().replaceFirst('Invalid argument(s): ', '');
      });
    }
  }

  @override
  void dispose() {
    diameterController.dispose();
    pitchController.dispose();
    lengthController.dispose();
    toolController.dispose();
    teethController.dispose();
    speedController.dispose();
    feedController.dispose();
    super.dispose();
  }

  Widget inputField(
    String label,
    TextEditingController controller,
    String unit,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              suffixText: unit,
              filled: true,
              fillColor: const Color(0xFF202D3A),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFFB5C2D0), fontSize: 13),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Резьбофрезерование'),
        backgroundColor: const Color(0xFF172431),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'SINGLE PROFILE THREAD MILLING',
                style: TextStyle(
                  color: Color(0xFF2997FF),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF172431),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF293B4D)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Тип резьбы'),
                    const SizedBox(height: 10),

                    SegmentedButton<ThreadMillingType>(
                      segments: const [
                        ButtonSegment(
                          value: ThreadMillingType.internal,
                          label: Text('Внутренняя'),
                        ),
                        ButtonSegment(
                          value: ThreadMillingType.external,
                          label: Text('Наружная'),
                        ),
                      ],
                      selected: {type},
                      onSelectionChanged: (selection) {
                        setState(() {
                          type = selection.first;
                          result = null;
                        });
                      },
                    ),

                    const SizedBox(height: 22),
                    const Text('ПАРАМЕТРЫ РЕЗЬБЫ'),
                    const SizedBox(height: 14),

                    inputField('Номинальный диаметр', diameterController, 'мм'),
                    inputField('Шаг резьбы', pitchController, 'мм'),
                    inputField('Осевая длина резьбы', lengthController, 'мм'),

                    const Divider(color: Color(0xFF344454)),
                    const SizedBox(height: 12),
                    const Text('ПАРАМЕТРЫ ФРЕЗЫ'),
                    const SizedBox(height: 14),

                    inputField('Диаметр фрезы', toolController, 'мм'),
                    inputField('Количество зубьев', teethController, 'шт.'),

                    const Divider(color: Color(0xFF344454)),
                    const SizedBox(height: 12),
                    const Text('РЕЖИМЫ ОБРАБОТКИ'),
                    const SizedBox(height: 14),

                    inputField('Скорость резания Vc', speedController, 'м/мин'),
                    inputField('Подача на зуб fz', feedController, 'мм/зуб'),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: calculate,
                        icon: const Icon(Icons.calculate),
                        label: const Text('РАССЧИТАТЬ'),
                      ),
                    ),
                  ],
                ),
              ),

              if (error != null) ...[
                const SizedBox(height: 16),
                Text(
                  error!,
                  style: const TextStyle(color: Colors.orangeAccent),
                ),
              ],

              if (result != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF172431),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF293B4D)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'РЕЗУЛЬТАТ РАСЧЁТА',
                        style: TextStyle(
                          color: Color(0xFF2997FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 16),

                      resultRow(
                        'Обороты шпинделя',
                        '${result!.spindleSpeed.toStringAsFixed(0)} об/мин',
                      ),
                      resultRow(
                        'Подача по окружности',
                        '${result!.circularFeed.toStringAsFixed(1)} мм/мин',
                      ),
                      resultRow(
                        'Предварительная подача по винтовой линии',
                        '${result!.programmedHelicalFeed.toStringAsFixed(1)} мм/мин',
                      ),
                      resultRow(
                        'Радиус траектории',
                        '${result!.toolPathRadius.toStringAsFixed(3)} мм',
                      ),
                      resultRow(
                        'Количество витков',
                        result!.numberOfTurns.toStringAsFixed(3),
                      ),
                      resultRow(
                        'Перемещение Z за оборот',
                        '${result!.axialMovementPerTurn.toStringAsFixed(3)} мм',
                      ),
                      resultRow(
                        'Угол винтовой линии',
                        '${result!.helixAngle.toStringAsFixed(3)}°',
                      ),

                      const Divider(color: Color(0xFF344454)),

                      resultRow('Поле допуска ГОСТ', geometry!.toleranceField),

                      resultRow(
                        'Средний диаметр',
                        '${geometry!.pitchDiameter.toStringAsFixed(3)} мм',
                      ),

                      if (type == ThreadMillingType.internal)
                        resultRow(
                          'Внутренний диаметр D1',
                          '${geometry!.minorDiameter.toStringAsFixed(3)} мм',
                        ),

                      if (type == ThreadMillingType.external)
                        resultRow(
                          'Диаметр впадин d3',
                          '${geometry!.externalRootDiameter.toStringAsFixed(3)} мм',
                        ),
                      const SizedBox(height: 12),
                      const Text(
                        'Предварительный инженерный расчёт. '
                        'Не использовать как готовую управляющую программу '
                        'без проверки геометрии инструмента, коррекции '
                        'подачи и траектории.',
                        style: TextStyle(
                          color: Colors.orangeAccent,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
