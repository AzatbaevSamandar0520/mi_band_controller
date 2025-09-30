import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:io';

class BleService {
  BluetoothDevice? _connectedDevice;

  BluetoothDevice? get connectedDevice => _connectedDevice;

  /// Инициализация Bluetooth
  Future<void> initializeBluetooth() async {
    // Проверяем поддержку Bluetooth
    if (await FlutterBluePlus.isSupported == false) {
      print("Bluetooth not supported by this device");
      return;
    }

    // Обрабатываем включение/выключение Bluetooth
    var subscription = FlutterBluePlus.adapterState.listen((BluetoothAdapterState state) {
      print(state);
      if (state == BluetoothAdapterState.on) {
        print("Bluetooth is ON");
      } else {
        print("Bluetooth is OFF or not available");
      }
    });

    // Включаем Bluetooth сами, если можем
    if (Platform.isAndroid) {
      await FlutterBluePlus.turnOn();
    }

    // Отменяем, чтобы предотвратить дублирование слушателей
    subscription.cancel();
  }

  /// Сканирование BLE устройств
  Stream<List<ScanResult>> scanForDevices() {
    FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 5),
      continuousUpdates: true,
      androidUsesFineLocation: false,
    );
    return FlutterBluePlus.scanResults;
  }

  /// Подключение к устройству
  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      await device.connect(
        license: License.commercial, // ✅ Используйте одну из доступных лицензий
        timeout: const Duration(seconds: 15),
        autoConnect: false,
        // mtu: 512, // Раскомментируйте если нужно (только Android)
      );
      _connectedDevice = device;
      print("✅ Подключено: ${device.remoteId}");

      // Обнаруживаем сервисы после подключения
      await device.discoverServices();
      print("✅ Сервисы обнаружены");

    } catch (e) {
      print("❌ Ошибка подключения: $e");
      rethrow;
    }
  }

  /// Отключение от устройства
  Future<void> disconnect() async {
    if (_connectedDevice != null) {
      try {
        await _connectedDevice!.disconnect();
        print("🔌 Отключено: ${_connectedDevice!.remoteId}");
      } catch (e) {
        print("⚠️ Ошибка при отключении: $e");
      } finally {
        _connectedDevice = null;
      }
    }
  }

  /// Остановить сканирование
  Future<void> stopScan() async {
    try {
      await FlutterBluePlus.stopScan();
    } catch (e) {
      print("⚠️ Ошибка при остановке сканирования: $e");
    }
  }

  /// Состояние адаптера Bluetooth
  Stream<BluetoothAdapterState> get adapterState =>
      FlutterBluePlus.adapterState;

  /// Проверка доступности Bluetooth
  Future<bool> get isBluetoothAvailable async {
    return await FlutterBluePlus.isAvailable;
  }

  /// Проверка поддержки Bluetooth
  Future<bool> get isBluetoothSupported async {
    return await FlutterBluePlus.isSupported;
  }

  /// Включить Bluetooth (только Android)
  Future<void> turnOnBluetooth() async {
    if (Platform.isAndroid && await FlutterBluePlus.isSupported) {
      await FlutterBluePlus.turnOn();
    }
  }
}