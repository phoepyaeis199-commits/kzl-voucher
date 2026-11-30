import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class PrinterService {
  Future<bool> get bluetoothEnabled => PrintBluetoothThermal.bluetoothEnabled;
  Future<List<BluetoothInfo>> get pairedDevices => PrintBluetoothThermal.pairedBluetooths;

  Future<bool> connect(String macAddress) async {
    final granted = await PrintBluetoothThermal.isPermissionBluetoothGranted;
    if (!granted) {
      throw Exception('Bluetooth permission မရသေးပါ။ Android Settings မှ Nearby devices permission ပေးပါ။');
    }
    return PrintBluetoothThermal.connect(macPrinterAddress: macAddress);
  }

  Future<bool> printVoucher({
    required String shopName,
    required String username,
    required String password,
    required String profile,
  }) async {
    final connected = await PrintBluetoothThermal.connectionStatus;
    if (!connected) throw Exception('Printer မချိတ်ဆက်ထားပါ။');

    final capability = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm58, capability);
    final bytes = <int>[];
    bytes.addAll(generator.reset());
    bytes.addAll(generator.text(shopName,
        styles: const PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size2)));
    bytes.addAll(generator.hr());
    bytes.addAll(generator.text('WIFI VOUCHER', styles: const PosStyles(align: PosAlign.center, bold: true)));
    bytes.addAll(generator.text('Username: $username', styles: const PosStyles(bold: true)));
    bytes.addAll(generator.text('Password: $password', styles: const PosStyles(bold: true)));
    bytes.addAll(generator.text('Profile: $profile'));
    bytes.addAll(generator.hr());
    bytes.addAll(generator.text('Thank you!', styles: const PosStyles(align: PosAlign.center)));
    bytes.addAll(generator.feed(3));
    return PrintBluetoothThermal.writeBytes(bytes);
  }
}
