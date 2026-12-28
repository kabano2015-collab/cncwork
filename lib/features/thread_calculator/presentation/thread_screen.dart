import 'package:flutter/material.dart';

import 'thread_milling_screen.dart';
import '../domain/thread_calculator.dart';
import '../domain/thread_geometry_gost.dart';
import '../domain/thread_tolerance_gost.dart';
import '../domain/thread_gost_tolerance_tables.dart';
import '../domain/thread_gost_pitch_diameter_tables.dart';
import '../domain/thread_gost_crest_diameter_tables.dart';
import '../domain/thread_gost_engagement_tables.dart';
import '../domain/thread_gost_accuracy_tables.dart';

class ThreadScreen extends StatefulWidget {
  const ThreadScreen({super.key});

  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  MetricThread selectedThread = ThreadCalculator.findThread(10, 1.5)!;

  final rpmController = TextEditingController(text: '300');
  final engagementLengthController = TextEditingController();

  String method = 'tap';

  GostThreadType selectedThreadType = GostThreadType.internal;

  int selectedPitchAccuracy = 6;
  int selectedCrestAccuracy = 6;
  String selectedBasicDeviationPosition = 'H';

  ThreadResult? result;
  ThreadToleranceResult? toleranceResult;
  String? error;

  // Доступные степени точности среднего диаметра из таблиц 5 и 6.
  List<int> get availablePitchAccuracies {
    final range = ThreadGostToleranceTables.diameterRange(
      selectedThread.diameter,
    );
    final candidates = selectedThreadType == GostThreadType.internal
        ? [4, 5, 6, 7, 8, 9]
        : [3, 4, 5, 6, 7, 8, 9, 10];

    return candidates.where((accuracy) {
      try {
        if (selectedThreadType == GostThreadType.internal) {
          ThreadGostPitchDiameterTables.internalFor(
            diameterRange: range,
            pitch: selectedThread.pitch,
            accuracy: accuracy,
          );
        } else {
          ThreadGostPitchDiameterTables.externalFor(
            diameterRange: range,
            pitch: selectedThread.pitch,
            accuracy: accuracy,
          );
        }
        return true;
      } on UnsupportedError {
        return false;
      }
    }).toList();
  }

  // Доступные степени точности диаметра выступов из таблиц 3 и 4.
  List<int> get availableCrestAccuracies {
    final candidates = selectedThreadType == GostThreadType.internal
        ? [4, 5, 6, 7, 8]
        : [4, 6, 8];

    return candidates.where((accuracy) {
      try {
        if (selectedThreadType == GostThreadType.internal) {
          ThreadGostCrestDiameterTables.internalFor(
            pitch: selectedThread.pitch,
            accuracy: accuracy,
          );
        } else {
          ThreadGostCrestDiameterTables.externalFor(
            pitch: selectedThread.pitch,
            accuracy: accuracy,
          );
        }
        return true;
      } on UnsupportedError {
        return false;
      }
    }).toList();
  }

  // Основные отклонения, реально присутствующие в таблице 7 для выбранного шага.
  List<String> get availableBasicDeviationPositions {
    final candidates = selectedThreadType == GostThreadType.internal
        ? const ['E', 'F', 'G', 'H']
        : const ['d', 'e', 'f', 'g', 'h'];
    return candidates.where((position) {
      try {
        ThreadGostAccuracyTables.basicDeviationFor(
          selectedThread.pitch,
          position,
        );
        return true;
      } on UnsupportedError {
        return false;
      }
    }).toList();
  }

  void normalizeBasicDeviationPosition() {
    final values = availableBasicDeviationPositions;
    final defaultPosition = selectedThreadType == GostThreadType.internal
        ? 'H'
        : 'g';
    if (!values.contains(selectedBasicDeviationPosition)) {
      selectedBasicDeviationPosition = values.contains(defaultPosition)
          ? defaultPosition
          : (values.isNotEmpty ? values.first : defaultPosition);
    }
  }

  // Сохраняем выбранные значения, если они есть в таблицах для новой резьбы.
  void normalizeAccuracies() {
    normalizeBasicDeviationPosition();
    final pitchValues = availablePitchAccuracies;
    final crestValues = availableCrestAccuracies;

    if (pitchValues.isEmpty || crestValues.isEmpty) {
      selectedPitchAccuracy = 6;
      selectedCrestAccuracy = 6;
      return;
    }

    if (!pitchValues.contains(selectedPitchAccuracy)) {
      selectedPitchAccuracy = pitchValues.contains(6) ? 6 : pitchValues.first;
    }

    if (!crestValues.contains(selectedCrestAccuracy)) {
      selectedCrestAccuracy = crestValues.contains(6) ? 6 : crestValues.first;
    }
  }

  // Расчёт режимов обработки и допусков резьбы.
  void calculate() {
    // Резьбофрезерование рассчитывается на отдельном экране.
    if (method == 'mill') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ThreadMillingScreen()),
      );
      return;
    }

    try {
      final engagementLength = double.tryParse(
        engagementLengthController.text.trim().replaceAll(',', '.'),
      );
      if (engagementLength == null ||
          !engagementLength.isFinite ||
          engagementLength <= 0) {
        setState(() {
          error = 'Введите длину свинчивания больше 0 мм';
          result = null;
          toleranceResult = null;
        });
        return;
      }

      final engagementGroup = ThreadGostEngagementTables.groupFor(
        diameter: selectedThread.diameter,
        pitch: selectedThread.pitch,
        engagementLength: engagementLength,
      );

      ThreadResult? calculation;

      // Для внутренней резьбы рассчитываем нарезание метчиком.
      // Для наружной резьбы этот расчёт не выполняется.
      if (selectedThreadType == GostThreadType.internal) {
        final rpm = double.tryParse(rpmController.text.replaceAll(',', '.'));

        if (rpm == null || !rpm.isFinite || rpm <= 0) {
          setState(() {
            error = 'Введите корректные обороты шпинделя';
            result = null;
            toleranceResult = null;
          });
          return;
        }

        calculation = ThreadCalculator.calculateTap(
          thread: selectedThread,
          rpm: rpm,
        );
      }

      // Геометрия с выбранным типом резьбы.
      final geometry = GostThreadGeometry(
        nominalDiameter: selectedThread.diameter,
        pitch: selectedThread.pitch,
        type: selectedThreadType,
      );

      // Расчёт предельных размеров по ГОСТ.
      final tolerances = ThreadToleranceGost.calculate(
        geometry: geometry,
        pitchDiameterAccuracy: selectedPitchAccuracy,
        crestDiameterAccuracy: selectedCrestAccuracy,
        engagementLengthGroup: engagementGroup,
        basicDeviationPosition: selectedBasicDeviationPosition,
      );

      setState(() {
        result = calculation;
        toleranceResult = tolerances;
        error = null;
      });
    } catch (e) {
      setState(() {
        error = 'Ошибка расчёта: $e';
        result = null;
        toleranceResult = null;
      });
    }
  }

  @override
  void dispose() {
    rpmController.dispose();
    engagementLengthController.dispose();
    super.dispose();
  }

  // Строка результата
  Widget resultRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: Color(0xFFB5C2D0), fontSize: 14),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Форматирование размера и отклонений для вывода на чертёж.
  String formatMillimeters(double value) {
    return value.toStringAsFixed(3).replaceAll('.', ',');
  }

  String formatDeviation(double microns) {
    final value = microns / 1000;
    final sign = value > 0
        ? '+'
        : value < 0
        ? '−'
        : '';
    return '$sign${value.abs().toStringAsFixed(3).replaceAll('.', ',')}';
  }

  String drawingNotation(ThreadDiameterLimits diameter) {
    final nominal = formatMillimeters(diameter.basicSize);
    final upper = formatDeviation(diameter.upperDeviationMicrons);
    final lower = formatDeviation(diameter.lowerDeviationMicrons);
    return '⌀$nominal  $upper/$lower';
  }

  // Карточка допусков отдельного диаметра.
  Widget toleranceDiameterCard(ThreadDiameterLimits diameter) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),

        Text(
          'ДИАМЕТР ${diameter.symbol}',
          style: const TextStyle(
            color: Color(0xFF2997FF),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),

        resultRow(
          'Номинальный размер',
          '${formatMillimeters(diameter.basicSize)} мм',
        ),

        resultRow(
          'Минимальный размер',
          '${formatMillimeters(diameter.minimumSize)} мм',
        ),

        resultRow(
          'Максимальный размер',
          '${formatMillimeters(diameter.maximumSize)} мм',
        ),

        resultRow(
          'Верхнее отклонение',
          '${formatDeviation(diameter.upperDeviationMicrons)} мм',
        ),

        resultRow(
          'Нижнее отклонение',
          '${formatDeviation(diameter.lowerDeviationMicrons)} мм',
        ),

        resultRow(
          'Поле допуска',
          '${diameter.toleranceMicrons.toStringAsFixed(0)} мкм',
        ),

        const SizedBox(height: 8),
        const Text(
          'ДЛЯ ЧЕРТЕЖА',
          style: TextStyle(
            color: Color(0xFF2997FF),
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF202D3A),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SelectableText(
            drawingNotation(diameter),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Divider(color: Color(0xFF344454)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Расчёт резьбы',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF172431),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'THREAD CALCULATOR',
                  style: TextStyle(
                    color: Color(0xFF2997FF),
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Метрическая резьба',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 24),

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
                      const Text('Способ обработки'),

                      const SizedBox(height: 12),

                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'tap',
                            label: Text('Метчик'),
                            icon: Icon(Icons.build),
                          ),
                          ButtonSegment(
                            value: 'mill',
                            label: Text('Резьбофреза'),
                            icon: Icon(Icons.settings),
                          ),
                        ],

                        selected: {method},

                        onSelectionChanged: (selection) {
                          setState(() {
                            method = selection.first;
                            result = null;
                            toleranceResult = null;
                            error = null;
                          });
                        },
                      ),

                      const SizedBox(height: 22),

                      const Text('Тип резьбы'),

                      const SizedBox(height: 12),

                      SegmentedButton<GostThreadType>(
                        segments: [
                          ButtonSegment<GostThreadType>(
                            value: GostThreadType.internal,
                            label: Text(
                              'Внутренняя ${selectedPitchAccuracy == selectedCrestAccuracy ? '$selectedPitchAccuracy$selectedBasicDeviationPosition' : '$selectedPitchAccuracy$selectedBasicDeviationPosition/$selectedCrestAccuracy$selectedBasicDeviationPosition'}',
                            ),
                          ),
                          ButtonSegment<GostThreadType>(
                            value: GostThreadType.external,
                            label: Text(
                              'Наружная ${selectedPitchAccuracy == selectedCrestAccuracy ? '$selectedPitchAccuracy$selectedBasicDeviationPosition' : '$selectedPitchAccuracy$selectedBasicDeviationPosition/$selectedCrestAccuracy$selectedBasicDeviationPosition'}',
                            ),
                          ),
                        ],
                        selected: {selectedThreadType},
                        onSelectionChanged: (selection) {
                          setState(() {
                            selectedThreadType = selection.first;
                            normalizeAccuracies();
                            result = null;
                            toleranceResult = null;
                            error = null;
                          });
                        },
                      ),

                      const SizedBox(height: 18),

                      const Text('Основное отклонение (таблица 7)'),

                      const SizedBox(height: 8),

                      DropdownButtonFormField<String>(
                        initialValue:
                            availableBasicDeviationPositions.contains(
                              selectedBasicDeviationPosition,
                            )
                            ? selectedBasicDeviationPosition
                            : (availableBasicDeviationPositions.isNotEmpty
                                  ? availableBasicDeviationPositions.first
                                  : null),
                        isExpanded: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFF202D3A),
                          labelText:
                              selectedThreadType == GostThreadType.internal
                              ? 'Положение поля допуска D1 / D2'
                              : 'Положение поля допуска d / d2',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: availableBasicDeviationPositions.map((position) {
                          final special = position == 'E' || position == 'F';
                          return DropdownMenuItem<String>(
                            value: position,
                            child: Text(
                              special
                                  ? '$position — специальное применение'
                                  : position,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedBasicDeviationPosition = value;
                              toleranceResult = null;
                              error = null;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 22),

                      const Text('Точность среднего диаметра'),

                      const SizedBox(height: 8),

                      DropdownButtonFormField<int>(
                        initialValue:
                            availablePitchAccuracies.contains(
                              selectedPitchAccuracy,
                            )
                            ? selectedPitchAccuracy
                            : (availablePitchAccuracies.isNotEmpty
                                  ? availablePitchAccuracies.first
                                  : null),
                        isExpanded: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFF202D3A),
                          labelText:
                              selectedThreadType == GostThreadType.internal
                              ? 'Степень точности D2'
                              : 'Степень точности d2',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: availablePitchAccuracies.map((accuracy) {
                          return DropdownMenuItem<int>(
                            value: accuracy,
                            child: Text('$accuracy'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedPitchAccuracy = value;
                              toleranceResult = null;
                              error = null;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 16),

                      const Text('Точность диаметра выступов'),

                      const SizedBox(height: 8),

                      DropdownButtonFormField<int>(
                        initialValue:
                            availableCrestAccuracies.contains(
                              selectedCrestAccuracy,
                            )
                            ? selectedCrestAccuracy
                            : (availableCrestAccuracies.isNotEmpty
                                  ? availableCrestAccuracies.first
                                  : null),
                        isExpanded: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFF202D3A),
                          labelText:
                              selectedThreadType == GostThreadType.internal
                              ? 'Степень точности D1'
                              : 'Степень точности d',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: availableCrestAccuracies.map((accuracy) {
                          return DropdownMenuItem<int>(
                            value: accuracy,
                            child: Text('$accuracy'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedCrestAccuracy = value;
                              toleranceResult = null;
                              error = null;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 22),

                      const Text('Размер резьбы'),

                      const SizedBox(height: 8),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ВЫБОР ДИАМЕТРА
                          const Text('Диаметр резьбы'),

                          const SizedBox(height: 8),

                          DropdownButtonFormField<double>(
                            initialValue: selectedThread.diameter,
                            isExpanded: true,

                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color(0xFF202D3A),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),

                            items:
                                (ThreadCalculator.standardThreads
                                        .map((thread) => thread.diameter)
                                        .toSet()
                                        .toList()
                                      ..sort())
                                    .map((diameter) {
                                      return DropdownMenuItem<double>(
                                        value: diameter,
                                        child: Text(
                                          'M${diameter.toStringAsFixed(diameter == diameter.roundToDouble() ? 0 : 1)}',
                                        ),
                                      );
                                    })
                                    .toList(),

                            onChanged: (diameter) {
                              if (diameter != null) {
                                setState(() {
                                  selectedThread =
                                      ThreadCalculator.threadsForDiameter(
                                        diameter,
                                      ).first;
                                  normalizeAccuracies();

                                  result = null;
                                  toleranceResult = null;
                                  error = null;
                                });
                              }
                            },
                          ),

                          const SizedBox(height: 16),

                          // ВЫБОР ШАГА
                          const Text('Шаг резьбы, мм'),

                          const SizedBox(height: 8),

                          DropdownButtonFormField<double>(
                            initialValue: selectedThread.pitch,
                            isExpanded: true,

                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color(0xFF202D3A),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),

                            items:
                                ThreadCalculator.threadsForDiameter(
                                  selectedThread.diameter,
                                ).map((thread) {
                                  return DropdownMenuItem<double>(
                                    value: thread.pitch,
                                    child: Text(
                                      '${thread.pitch.toStringAsFixed(2)} мм'
                                      '${thread.isDiscouraged ? ' (не рекомендуется)' : ''}',
                                    ),
                                  );
                                }).toList(),

                            onChanged: (pitch) {
                              if (pitch != null) {
                                setState(() {
                                  selectedThread = ThreadCalculator.findThread(
                                    selectedThread.diameter,
                                    pitch,
                                  )!;
                                  normalizeAccuracies();

                                  result = null;
                                  toleranceResult = null;
                                  error = null;
                                });
                              }
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      const Text('Длина свинчивания'),

                      const SizedBox(height: 8),

                      TextField(
                        controller: engagementLengthController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          suffixText: 'мм',
                          hintText: 'Например, 8',
                          filled: true,
                          fillColor: const Color(0xFF202D3A),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      const Text('Обороты шпинделя'),

                      const SizedBox(height: 8),

                      TextField(
                        controller: rpmController,

                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),

                        decoration: InputDecoration(
                          suffixText: 'об/мин',
                          filled: true,
                          fillColor: const Color(0xFF202D3A),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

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

                // ОШИБКА
                if (error != null) ...[
                  const SizedBox(height: 16),

                  Text(
                    error!,
                    style: const TextStyle(color: Colors.orangeAccent),
                  ),
                ],

                // РЕЗУЛЬТАТ РАСЧЁТА
                if (result != null || toleranceResult != null) ...[
                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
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

                        if (result != null) ...[
                          resultRow('Резьба', selectedThread.designation),

                          resultRow(
                            'Шаг',
                            '${result!.pitch.toStringAsFixed(2)} мм',
                          ),

                          resultRow(
                            'Предварительное сверло',
                            '${result!.tapDrillDiameter.toStringAsFixed(2)} мм',
                          ),

                          resultRow(
                            'Обороты шпинделя',
                            '${result!.rpm.toStringAsFixed(0)} об/мин',
                          ),

                          const Divider(color: Color(0xFF344454)),

                          resultRow(
                            'Минутная подача',
                            '${result!.feed.toStringAsFixed(1)} мм/мин',
                          ),
                        ],

                        // БЛОК ДОПУСКОВ ГОСТ
                        if (toleranceResult != null) ...[
                          const SizedBox(height: 20),

                          const Divider(color: Color(0xFF344454)),

                          const SizedBox(height: 12),

                          const Text(
                            'ДОПУСКИ РЕЗЬБЫ',
                            style: TextStyle(
                              color: Color(0xFF2997FF),
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),

                          const SizedBox(height: 12),

                          resultRow(
                            'Поле допуска',
                            toleranceResult!.toleranceField,
                          ),

                          resultRow('Стандарт', toleranceResult!.standard),

                          resultRow(
                            'Длина свинчивания',
                            '${engagementLengthController.text} мм',
                          ),

                          resultRow(
                            'Группа свинчивания',
                            toleranceResult!.engagementLengthGroup,
                          ),

                          const Divider(color: Color(0xFF344454)),

                          ...toleranceResult!.diameters.map(
                            (diameter) => toleranceDiameterCard(diameter),
                          ),
                        ],

                        if (result != null) ...[
                          const SizedBox(height: 10),
                          const Text(
                            'Диаметр сверла рассчитан приближённо. '
                            'Перед обработкой проверьте требования к резьбе, '
                            'материалу и типу метчика.',
                            style: TextStyle(
                              color: Colors.orangeAccent,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
