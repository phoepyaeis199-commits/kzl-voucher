import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'services/mikrotik_service.dart';
import 'services/printer_service.dart';

void main() => runApp(const VoucherApp());

class VoucherApp extends StatelessWidget {
  const VoucherApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'MikroTik Voucher',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF176B87), useMaterial3: true),
        home: const VoucherHome(),
      );
}

class VoucherHome extends StatefulWidget {
  const VoucherHome({super.key});
  @override
  State<VoucherHome> createState() => _VoucherHomeState();
}

class _VoucherHomeState extends State<VoucherHome> {
  final _router = MikrotikService();
  final _printer = PrinterService();
  final _ip = TextEditingController(text: '192.168.88.1');
  final _port = TextEditingController(text: '8728');
  final _user = TextEditingController(text: 'voucher-app');
  final _pass = TextEditingController();
  final _shop = TextEditingController(text: 'MY WIFI SHOP');
  final _prefix = TextEditingController(text: 'W');
  final _count = TextEditingController(text: '1');
  List<String> _profiles = [];
  String? _profile;
  List<BluetoothInfo> _devices = [];
  String? _printerMac;
  bool _busy = false;
  bool _connected = false;
  String _status = 'Router မချိတ်ဆက်ရသေးပါ။';
  final List<Map<String, String>> _created = [];

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _connectRouter() async {
    setState(() => _busy = true);
    try {
      await _router.connect(address: _ip.text, port: int.parse(_port.text), username: _user.text, password: _pass.text);
      final profiles = await _router.getProfiles();
      setState(() {
        _connected = true;
        _profiles = profiles;
        _profile = profiles.contains('default') ? 'default' : (profiles.isNotEmpty ? profiles.first : null);
        _status = 'Router ချိတ်ဆက်ပြီးပါပြီ။';
      });
      _message('Router ချိတ်ဆက်မှု အောင်မြင်ပါတယ်။');
    } catch (e) {
      setState(() { _connected = false; _status = 'ချိတ်ဆက်မှု မအောင်မြင်ပါ။'; });
      _message(e.toString());
    } finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _loadPrinters() async {
    final status = await Permission.bluetoothConnect.request();
    await Permission.bluetoothScan.request();
    if (!status.isGranted) { _message('Bluetooth permission ပေးပါ။'); return; }
    try {
      final enabled = await _printer.bluetoothEnabled;
      if (!enabled) { _message('ဖုန်း Bluetooth ကို ဖွင့်ပါ။'); return; }
      final devices = await _printer.pairedDevices;
      setState(() {
        _devices = devices;
        if (devices.isNotEmpty) _printerMac ??= devices.first.macAdress;
      });
      if (devices.isEmpty) _message('Printer ကို ဖုန်း Bluetooth Settings မှာ အရင် Pair လုပ်ပါ။');
    } catch (e) { _message('Printer ရှာမရပါ: $e'); }
  }

  Future<void> _generate() async {
    if (!_connected) { _message('အရင် Router ချိတ်ဆက်ပါ။'); return; }
    if (_profile == null) { _message('Hotspot Profile မရှိပါ။'); return; }
    final count = int.tryParse(_count.text) ?? 0;
    if (count < 1 || count > 100) { _message('Voucher အရေအတွက်ကို 1 မှ 100 အတွင်း ထည့်ပါ။'); return; }
    setState(() => _busy = true);
    try {
      final batch = <Map<String, String>>[];
      for (var i = 0; i < count; i++) {
        final code = _router.generateCode(prefix: _prefix.text.trim().toUpperCase());
        await _router.createVoucher(username: code, password: code, profile: _profile!);
        batch.add({'username': code, 'password': code, 'profile': _profile!});
      }
      setState(() => _created.insertAll(0, batch));
      _message('$count ခု Voucher Router ထဲ ဖန်တီးပြီးပါပြီ။');
    } catch (e) { _message('Voucher ဖန်တီးရာတွင် အမှား: $e'); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _print(Map<String, String> voucher) async {
    if (_printerMac == null) { _message('Printer ကို အရင်ရွေးချယ်ပါ။'); return; }
    setState(() => _busy = true);
    try {
      final ok = await _printer.connect(_printerMac!);
      if (!ok) throw Exception('Printer ချိတ်ဆက်မရပါ။');
      final printed = await _printer.printVoucher(
        shopName: _shop.text.trim().isEmpty ? 'WIFI SHOP' : _shop.text.trim(),
        username: voucher['username']!, password: voucher['password']!, profile: voucher['profile']!);
      if (!printed) throw Exception('Printer က စာရွက်မထုတ်နိုင်ပါ။');
      _message('Voucher Print အောင်မြင်ပါတယ်။');
    } catch (e) { _message(e.toString()); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  @override
  void dispose() {
    _router.disconnect();
    _ip.dispose(); _port.dispose(); _user.dispose(); _pass.dispose(); _shop.dispose(); _prefix.dispose(); _count.dispose();
    super.dispose();
  }

  Widget _field(String label, TextEditingController controller, {bool secret = false, TextInputType? type}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(controller: controller, obscureText: secret, keyboardType: type,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true)),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('MikroTik Voucher'), actions: [IconButton(onPressed: _loadPrinters, icon: const Icon(Icons.print))]),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('RouterOS v7 Connection', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _field('Router IP Address', _ip),
        Row(children: [Expanded(child: _field('API Port', _port, type: TextInputType.number)), const SizedBox(width: 8), Expanded(child: _field('Username', _user))]),
        _field('Password', _pass, secret: true),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: _busy ? null : _connectRouter, child: const Text('Connect Router'))),
        const SizedBox(height: 6), Text(_status, style: TextStyle(color: _connected ? Colors.green : Colors.orange)),
      ]))),
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Voucher Settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 12),
        _field('ဆိုင်နာမည်', _shop),
        if (_profiles.isEmpty) const Text('Router ချိတ်ပြီးမှ Profile ရွေးနိုင်ပါမယ်။') else DropdownButtonFormField<String>(value: _profile, decoration: const InputDecoration(labelText: 'Hotspot Profile', border: OutlineInputBorder()), items: _profiles.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(), onChanged: (v) => setState(() => _profile = v)),
        const SizedBox(height: 10), Row(children: [Expanded(child: _field('Prefix', _prefix)), const SizedBox(width: 8), Expanded(child: _field('အရေအတွက် (1-100)', _count, type: TextInputType.number))]),
        SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _busy ? null : _generate, icon: const Icon(Icons.add), label: const Text('Generate Vouchers'))),
      ]))),
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Bluetooth 58mm Printer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: _loadPrinters, icon: const Icon(Icons.bluetooth_searching), label: const Text('Paired Printer များရှာရန်')),
        DropdownButtonFormField<String>(value: _printerMac, decoration: const InputDecoration(labelText: 'Printer ရွေးရန်'), items: _devices.map((d) => DropdownMenuItem(value: d.macAdress, child: Text('${d.name} (${d.macAdress})'))).toList(), onChanged: (v) => setState(() => _printerMac = v)),
        const SizedBox(height: 6), const Text('ဖုန်း Bluetooth Settings မှ Printer ကို အရင် Pair လုပ်ထားပါ။', style: TextStyle(fontSize: 12)),
      ]))),
      const SizedBox(height: 8), Text('ထုတ်ထားသော Voucher (${_created.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      if (_created.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Center(child: Text('Voucher မရှိသေးပါ။'))),
      ..._created.map((v) => Card(child: ListTile(leading: const Icon(Icons.confirmation_number), title: Text(v['username']!), subtitle: Text('Password: ${v['password']}  •  ${v['profile']}'), trailing: IconButton(tooltip: 'Print', onPressed: _busy ? null : () => _print(v), icon: const Icon(Icons.print))))),
      if (_busy) const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
      const SizedBox(height: 24),
      const Text('မှတ်ချက်: ဒီ Starter ဗားရှင်းမှာ Voucher ကို Router ထဲဖန်တီးပြီး App ဖွင့်ထားစဉ်စာရင်းထဲပြထားပါတယ်။ Persistent History၊ duplicate retry၊ bulk print တို့ကို နောက်အဆင့်မှာ ထပ်ထည့်နိုင်ပါတယ်။', style: TextStyle(fontSize: 12, color: Colors.grey)),
    ]),
  );
}
