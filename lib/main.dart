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
  int _tab = 0;
  bool _connected = false;
  bool _autoTrading = false;
  bool _emergencyStopped = false;
  String _mode = 'DEMO';

  double _riskPct = 0.5;
  double _slPips = 8.0;
  double _tpPips = 12.0;
  double _maxDailyLossPct = 2.0;
  int _maxTrades = 12;
  String _session = '07:00 - 20:00 UTC';

  Future<void> _confirmLive() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Emeza LIVE HFM MT5?'),
        content: const Text(
          'Tangirira kuri DEMO mbere. Emeza gusa niba waragenzuye risk, spread, na VPS ya MT5.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Reka')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Emeza LIVE')),
        ],
      ),
    );
    if (ok == true) {
      setState(() {
        _mode = 'LIVE';
        _autoTrading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_buildDashboard(), _buildSettings()];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Serge Scalper'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ChoiceChip(
              label: Text(_mode),
              selected: _mode == 'LIVE',
              onSelected: (_) =>
                  _mode == 'DEMO' ? _confirmLive() : setState(() => _mode = 'DEMO'),
            ),
          ),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.tune), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    final status = _emergencyStopped
        ? 'EMERGENCY STOP'
        : !_connected
            ? 'DISCONNECTED (NO VPS)'
            : _autoTrading
                ? 'AUTO TRADING ($_mode)'
                : 'CONNECTED / IDLE';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF131A26),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text('Status: $status  •  EURUSD M1  •  Risk ${_riskPct.toStringAsFixed(1)}%'),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.8,
          children: const [
            _Card('Balance', '\$10,000.00'),
            _Card('Equity', '\$10,000.00'),
            _Card('Free Margin', '\$10,000.00'),
            _Card('Daily P&L', '\$0.00'),
          ],
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => setState(() {
            _connected = true;
            _emergencyStopped = false;
          }),
          child: const Text('CONNECT MT5'),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _connected
                    ? () => setState(() {
                        _autoTrading = true;
                        _emergencyStopped = false;
                      })
                    : null,
                child: const Text('START AUTO TRADING'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _autoTrading = false),
                child: const Text('STOP TRADING'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF991B1B)),
          onPressed: () => setState(() {
            _autoTrading = false;
            _emergencyStopped = true;
          }),
          child: const Text('EMERGENCY STOP'),
        ),
        const SizedBox(height: 12),
        const Text(
          'Icyitonderwa: Iyi APK ni controller yonyine. Gucuruza bya nyabyo kuri HFM MT5 bisaba FastAPI + MQL5 EA ku VPS.',
          style: TextStyle(color: Colors.white60, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildSettings() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Risk per trade: ${_riskPct.toStringAsFixed(1)}%'),
        Slider(
          value: _riskPct,
          min: 0.1,
          max: 2.0,
          divisions: 19,
          onChanged: (v) => setState(() => _riskPct = v),
        ),
        ListTile(title: const Text('Stop Loss (pips)'), trailing: Text('$_slPips')),
        ListTile(title: const Text('Take Profit (pips)'), trailing: Text('$_tpPips')),
        ListTile(title: const Text('Max Daily Loss (%)'), trailing: Text('$_maxDailyLossPct%')),
        ListTile(title: const Text('Max Trades / Day'), trailing: Text('$_maxTrades')),
        ListTile(title: const Text('Trading Session'), trailing: Text(_session)),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final String value;
  const _Card(this.title, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF131A26),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: const TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
