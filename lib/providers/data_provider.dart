import 'package:flutter/foundation.dart';
import '../models/step_data.dart';
import '../models/heart_rate.dart';
import '../models/battery.dart';
import '../services/mi_band_service.dart';

class DataProvider with ChangeNotifier {
  final MiBandService miBandService;

  DataProvider(this.miBandService);

  List<StepData> _steps = [];
  HeartRate? _heartRate;
  BatteryData? _battery;

  List<StepData> get steps => _steps;
  HeartRate? get heartRate => _heartRate;
  BatteryData? get battery => _battery;

  /// Обновление уровня батареи
  Future<void> fetchBatteryLevel() async {
    final level = await miBandService.getBatteryLevel();
    if (level != null) {
      _battery = BatteryData(level: level, time: DateTime.now());
      notifyListeners();
    }
  }

  /// Подписка на пульс
  void listenHeartRate() {
    miBandService.listenHeartRate().listen((bpm) {
      _heartRate = HeartRate(time: DateTime.now(), bpm: bpm);
      notifyListeners();
    });
  }

  /// Добавить шаги вручную (например, полученные с устройства)
  void addStepData(int steps) {
    _steps.add(StepData(time: DateTime.now(), steps: steps));
    notifyListeners();
  }
}
