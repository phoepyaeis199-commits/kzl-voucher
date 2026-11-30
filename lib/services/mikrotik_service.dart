import 'dart:math';
import 'package:router_os_client/router_os_client.dart';

class MikrotikService {
  RouterOSClient? _client;
  bool get isConnected => _client != null;

  Future<void> connect({
    required String address,
    required int port,
    required String username,
    required String password,
    bool useSsl = false,
  }) async {
    await disconnect();
    final client = RouterOSClient(
      address: address.trim(),
      user: username.trim(),
      password: password,
      port: port,
      useSsl: useSsl,
      timeout: const Duration(seconds: 12),
      verbose: false,
    );
    final ok = await client.login();
    if (!ok) {
      client.close();
      throw Exception('Router login မအောင်မြင်ပါ။ Username / Password / API service စစ်ပါ။');
    }
    _client = client;
  }

  Future<List<String>> getProfiles() async {
    final client = _client;
    if (client == null) throw Exception('Router မချိတ်ဆက်ရသေးပါ။');
    final rows = await client.talk(['/ip/hotspot/user/profile/print']);
    final profiles = rows
        .map((row) => row['name'] ?? '')
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return profiles;
  }

  Future<void> createVoucher({
    required String username,
    required String password,
    required String profile,
  }) async {
    final client = _client;
    if (client == null) throw Exception('Router မချိတ်ဆက်ရသေးပါ။');
    await client.talk([
      '/ip/hotspot/user/add',
      '=name=$username',
      '=password=$password',
      '=profile=$profile',
      '=comment=Created by MikroTik Voucher App',
    ]);
  }

  String generateCode({String prefix = '', int length = 6}) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    return '$prefix${List.generate(length, (_) => chars[random.nextInt(chars.length)]).join()}';
  }

  Future<void> disconnect() async {
    final old = _client;
    _client = null;
    old?.close();
  }
}
