import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class MiBandService {
  final BluetoothDevice device;

  MiBandService(this.device);

  /// UUID сервисов и характеристик Mi Band (примерные)
  /// ⚠️ Для реального устройства нужно уточнить через nRF Connect или docs
  final String stepsServiceUuid   = "0000180d-0000-1000-8000-00805f9b34fb"; // Heart Rate Service
  final String heartRateCharUuid  = "00002a37-0000-1000-8000-00805f9b34fb";
  final String batteryServiceUuid = "0000180f-0000-1000-8000-00805f9b34fb";
  final String batteryCharUuid    = "00002a19-0000-1000-8000-00805f9b34fb";

  /// Получить уровень батареи
  Future<int?> getBatteryLevel() async {
    try {
      var services = await device.discoverServices();
      for (var service in services) {
        if (service.uuid.toString() == batteryServiceUuid) {
          for (var char in service.characteristics) {
            if (char.uuid.toString() == batteryCharUuid) {
              var value = await char.read();
              return value.isNotEmpty ? value.first : null;
            }
          }
        }
      }
    } catch (e) {
      print("Ошибка чтения батареи: $e");
    }
    return null;
  }

  /// Подписка на пульс
  Stream<int> listenHeartRate() async* {
    var services = await device.discoverServices();
    for (var service in services) {
      if (service.uuid.toString() == stepsServiceUuid) {
        for (var char in service.characteristics) {
          if (char.uuid.toString() == heartRateCharUuid) {
            await char.setNotifyValue(true);
            yield* char.lastValueStream.map((data) => data.isNotEmpty ? data[1] : 0);
          }
        }
      }
    }
  }
}
