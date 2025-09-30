import 'package:flutter/material.dart';
import '../widgets/status_tile.dart';
import 'data_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mi Band")),
      body: Column(
        children: [
          ElevatedButton(
            onPressed: () {
              // TODO: вызвать BLE подключение
            },
            child: const Text("Подключить Mi Band. Hello, I'm Samandar"),
          ),
          const StatusTile(title: "Шаги", value: "0"),
          const StatusTile(title: "Пульс", value: "--"),
          const StatusTile(title: "Батарея", value: "100%"),
          ElevatedButton(
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const DataScreen()));
            },
            child: const Text("Открыть данные"),
          )
        ],
      ),
    );
  }
}
