import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: Scaffold()));

class SafeHomeApp extends StatelessWidget {
  const SafeHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SafeHome',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const AlarmCounterScreen(),
    );
  }
}

class AlarmCounterScreen extends StatefulWidget {
  const AlarmCounterScreen({super.key});

  @override
  State<AlarmCounterScreen> createState() => _AlarmCounterScreenState();
}

class _AlarmCounterScreenState extends State<AlarmCounterScreen> {
  static const String _resetCommand = 'Avada Kedavra';
  static final RegExp _integerPattern = RegExp(r'^-?\d{1,6}$');

  final TextEditingController _controller = TextEditingController();
  int _alarms = 0;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final input = _controller.text;

    if (input == _resetCommand) {
      _update(0);
    } else if (_integerPattern.hasMatch(input)) {
      final next = _alarms + int.parse(input);
      _update(next < 0 ? 0 : next);
    } else {
      _showError('Введіть ціле число (до 6 цифр)');
    }
  }

  void _update(int value) {
    setState(() {
      _alarms = value;
      _error = null;
    });
    _controller.clear();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  void _showError(String message) {
    setState(() => _error = message);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final (color, icon, status) = switch (_alarms) {
      0 => (Colors.green.shade700, Icons.verified_user, 'Дім у безпеці'),
      < 3 => (Colors.orange.shade800, Icons.warning_amber, 'Зверніть увагу'),
      _ => (Colors.red.shade700, Icons.crisis_alert, 'Небезпека!'),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('SafeHome')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                Icon(icon, size: 120, color: color),
                const SizedBox(height: 8),
                Text(status, style: TextStyle(fontSize: 24, color: color)),
                const SizedBox(height: 16),
                Text(
                  '$_alarms',
                  style: TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const Text('Активні тривоги'),
                const SizedBox(height: 32),
                TextField(
                  controller: _controller,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'Зміна кількості тривог',
                    hintText: 'Наприклад, 2 або -1',
                    errorText: _error,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('Застосувати'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
