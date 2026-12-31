import 'package:flutter/material.dart';

void main() => runApp(const UtilityCalculatorApp());

class UtilityCalculatorApp extends StatelessWidget {
  const UtilityCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit & CGPA Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const HomeTabs(),
    );
  }
}

class HomeTabs extends StatefulWidget {
  const HomeTabs({super.key});

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? 'Unit Converter' : 'CGPA Calculator'),
      ),
      body: _index == 0 ? const UnitConverterTab() : const CgpaCalculatorTab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.swap_horiz),
            label: 'Units',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            label: 'CGPA',
          ),
        ],
      ),
    );
  }
}

class UnitConverterTab extends StatefulWidget {
  const UnitConverterTab({super.key});

  @override
  State<UnitConverterTab> createState() => _UnitConverterTabState();
}

class _UnitConverterTabState extends State<UnitConverterTab> {
  final _inputController = TextEditingController(text: '100');
  String _conversion = 'Meters → Kilometers';
  String _result = '0.1000 km';

  final List<String> _options = const [
    'Meters → Kilometers',
    'Kilometers → Meters',
    'Celsius → Fahrenheit',
    'Fahrenheit → Celsius',
    'Kilograms → Pounds',
    'Pounds → Kilograms',
  ];

  void _convert() {
    final value = double.tryParse(_inputController.text.trim());
    if (value == null) {
      setState(() => _result = 'Enter a valid number');
      return;
    }

    String output;
    switch (_conversion) {
      case 'Meters → Kilometers':
        output = '${(value / 1000).toStringAsFixed(4)} km';
        break;
      case 'Kilometers → Meters':
        output = '${(value * 1000).toStringAsFixed(2)} m';
        break;
      case 'Celsius → Fahrenheit':
        output = '${((value * 9 / 5) + 32).toStringAsFixed(2)} °F';
        break;
      case 'Fahrenheit → Celsius':
        output = '${((value - 32) * 5 / 9).toStringAsFixed(2)} °C';
        break;
      case 'Kilograms → Pounds':
        output = '${(value * 2.20462).toStringAsFixed(2)} lb';
        break;
      default:
        output = '${(value / 2.20462).toStringAsFixed(2)} kg';
    }

    setState(() => _result = output);
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    value: _conversion,
                    decoration: const InputDecoration(
                      labelText: 'Conversion Type',
                      border: OutlineInputBorder(),
                    ),
                    items: _options
                        .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => _conversion = v);
                      _convert();
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _inputController,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Value to convert',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => _convert(),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _result,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CourseEntry {
  final String name;
  final int units;
  final String grade;

  _CourseEntry(this.name, this.units, this.grade);

  int get gradePoint {
    switch (grade) {
      case 'A':
        return 5;
      case 'B':
        return 4;
      case 'C':
        return 3;
      case 'D':
        return 2;
      case 'E':
        return 1;
      default:
        return 0;
    }
  }
}

class CgpaCalculatorTab extends StatefulWidget {
  const CgpaCalculatorTab({super.key});

  @override
  State<CgpaCalculatorTab> createState() => _CgpaCalculatorTabState();
}

class _CgpaCalculatorTabState extends State<CgpaCalculatorTab> {
  final _courseController = TextEditingController();
  final _unitsController = TextEditingController(text: '3');
  String _grade = 'A';

  final List<_CourseEntry> _courses = [
    _CourseEntry('CSC 307', 3, 'A'),
    _CourseEntry('SEN 305', 3, 'A'),
    _CourseEntry('CSC 301', 2, 'B'),
  ];

  double get _gpa {
    if (_courses.isEmpty) return 0;
    final totalPoints =
    _courses.fold<int>(0, (sum, c) => sum + c.units * c.gradePoint);
    final totalUnits = _courses.fold<int>(0, (sum, c) => sum + c.units);
    return totalUnits == 0 ? 0 : totalPoints / totalUnits;
  }

  void _addCourse() {
    final name = _courseController.text.trim();
    final units = int.tryParse(_unitsController.text.trim());
    if (name.isEmpty || units == null || units <= 0) return;

    setState(() {
      _courses.add(_CourseEntry(name.toUpperCase(), units, _grade));
      _courseController.clear();
    });
  }

  @override
  void dispose() {
    _courseController.dispose();
    _unitsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('Current GPA (5.0 Scale)'),
                      const SizedBox(height: 6),
                      Text(
                        _gpa.toStringAsFixed(2),
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _courseController,
                        decoration: const InputDecoration(
                          labelText: 'Course Code (e.g. CSC 309)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _unitsController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Units',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _grade,
                              decoration: const InputDecoration(
                                labelText: 'Grade',
                                border: OutlineInputBorder(),
                              ),
                              items: const ['A', 'B', 'C', 'D', 'E', 'F']
                                  .map((g) => DropdownMenuItem(
                                value: g,
                                child: Text(g),
                              ))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _grade = v);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _addCourse,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Course'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ..._courses.asMap().entries.map((entry) {
                final i = entry.key;
                final c = entry.value;
                return Card(
                  child: ListTile(
                    title: Text(c.name),
                    subtitle: Text('${c.units} units • Grade ${c.grade}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => setState(() => _courses.removeAt(i)),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}