import 'package:flutter/material.dart';

void main() => runApp(const SergeScalperApp());

class SergeScalperApp extends StatelessWidget {
  const SergeScalperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Serge Scalper',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0F17),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00D395),
          secondary: Color(0xFF3B82F6),
          error: Color(0xFFEF4444),
        ),
      ),
      home: const BotHomePage(),
    );
  }
}

class BotHomePage extends StatefulWidget {
  const BotHomePage({super.key});

  @override
  State<BotHomePage> createState() => _BotHomePageState();
}

class _BotHomePageState extends State<BotHomePage> {
  bool _connected = false;
  bool _autoTrading = false;
  bool _emergencyStopped = false;
  String _mode = 'DEMO';

  @override
  Widget build(BuildContext context) {
    final status = _emergencyStopped
        ? 'EMERGENCY STOP'
        : !_connected
            ? 'DISCONNECTED'
            : _autoTrading
                ? 'AUTO ($_mode)'
                : 'IDLE ($_mode)';

    return Scaffold(
      appBar: AppBar(title: const Text('Serge Scalper')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Status: $status', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() {
                _connected = true;
                _emergencyStopped = false;
              }),
              child: const Text('CONNECT MT5'),
            ),
            ElevatedButton(
              onPressed: _connected
                  ? () => setState(() {
                      _autoTrading = true;
                      _emergencyStopped = false;
                    })
                  : null,
              child: const Text('START AUTO TRADING'),
            ),
            OutlinedButton(
              onPressed: () => setState(() => _autoTrading = false),
              child: const Text('STOP TRADING'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red.shade900),
              onPressed: () => setState(() {
                _autoTrading = false;
                _emergencyStopped = true;
              }),
              child: const Text('EMERGENCY STOP'),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('LIVE Mode (HFM)'),
              value: _mode == 'LIVE',
              onChanged: (v) => setState(() {
                _mode = v ? 'LIVE' : 'DEMO';
                _autoTrading = false;
              }),
            ),
          ],
        ),
      ),
    );
  }
}
