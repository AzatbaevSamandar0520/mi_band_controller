import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart'; // ✅ Добавьте этот импорт
import 'providers/connection_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ConnectionProvider(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mi Band Controller',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mi Band Controller'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: _showInfoDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            _buildBluetoothStatusCard(context),
            SizedBox(height: 20),
            _buildConnectionCard(context),
            SizedBox(height: 20),
            _buildFeaturesCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBluetoothStatusCard(BuildContext context) {
    return Consumer<ConnectionProvider>(
      builder: (context, provider, child) {
        return Card(
          elevation: 4,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.bluetooth,
                      color: _getStatusColor(provider),
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Статус Bluetooth',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _getStatusText(provider),
                            style: TextStyle(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                LinearProgressIndicator(
                  value: provider.isScanning ? null : 0,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConnectionCard(BuildContext context) {
    return Consumer<ConnectionProvider>(
      builder: (context, provider, child) {
        return Card(
          elevation: 4,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Управление подключением',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                if (provider.device != null) ...[
                  ListTile(
                    leading: Icon(Icons.watch, color: Colors.blue),
                    title: Text('Подключенное устройство'),
                    subtitle: Text(
                      provider.device?.remoteId.toString() ?? 'Неизвестно',
                      style: TextStyle(fontFamily: 'Monospace'),
                    ),
                  ),
                  SizedBox(height: 10),
                ],
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        icon: Icon(provider.isConnected
                            ? Icons.link_off
                            : Icons.link),
                        label: Text(provider.isConnected
                            ? 'Отключиться'
                            : 'Найти Mi Band'),
                        onPressed: () {
                          if (provider.isConnected) {
                            _disconnectDevice(provider);
                          } else {
                            _scanAndConnect(provider);
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: provider.isConnected
                              ? Colors.red
                              : Colors.blue,
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                if (provider.isScanning) ...[
                  SizedBox(height: 12),
                  Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Поиск Mi Band...',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeaturesCard(BuildContext context) {
    return Consumer<ConnectionProvider>(
      builder: (context, provider, child) {
        return Card(
          elevation: 4,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Функции Mi Band',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        _isExpanded ? Icons.expand_less : Icons.expand_more,
                      ),
                      onPressed: () {
                        setState(() {
                          _isExpanded = !_isExpanded;
                        });
                      },
                    ),
                  ],
                ),
                if (_isExpanded) ...[
                  SizedBox(height: 16),
                  _buildFeatureButton(
                    '📊 Статистика активности',
                    Icons.analytics,
                    provider.isConnected ? _showActivityStats : null,
                  ),
                  _buildFeatureButton(
                    '⏰ Будильники',
                    Icons.alarm,
                    provider.isConnected ? _showAlarms : null,
                  ),
                  _buildFeatureButton(
                    '🔔 Уведомления',
                    Icons.notifications,
                    provider.isConnected ? _showNotifications : null,
                  ),
                  _buildFeatureButton(
                    '🎨 Настройки экрана',
                    Icons.palette,
                    provider.isConnected ? _showDisplaySettings : null,
                  ),
                ] else if (!provider.isConnected) ...[
                  SizedBox(height: 8),
                  Text(
                    'Подключите Mi Band для доступа к функциям',
                    style: TextStyle(
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureButton(String title, IconData icon, VoidCallback? onPressed) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: FilledButton.icon(
        icon: Icon(icon),
        label: Text(title),
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.blue[50],
          foregroundColor: Colors.blue,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Color _getStatusColor(ConnectionProvider provider) {
    if (!provider.isBluetoothSupported) return Colors.red;
    if (provider.adapterState == BluetoothAdapterState.off) return Colors.orange;
    if (provider.isConnected) return Colors.green;
    if (provider.isScanning) return Colors.blue;
    return Colors.grey;
  }

  String _getStatusText(ConnectionProvider provider) {
    if (!provider.isBluetoothSupported) return 'Bluetooth не поддерживается';
    switch (provider.adapterState) {
      case BluetoothAdapterState.on:
        return provider.isConnected
            ? 'Подключено к Mi Band'
            : provider.isScanning
            ? 'Выполняется поиск...'
            : 'Готов к подключению';
      case BluetoothAdapterState.off:
        return 'Bluetooth выключен';
      case BluetoothAdapterState.unauthorized:
        return 'Нет разрешений Bluetooth';
      case BluetoothAdapterState.unknown:
      default:
        return 'Статус неизвестен';
    }
  }

  void _scanAndConnect(ConnectionProvider provider) async {
    try {
      await provider.scanAndConnect();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Поиск Mi Band начат...'),
          backgroundColor: Colors.blue,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _disconnectDevice(ConnectionProvider provider) async {
    await provider.disconnect();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Устройство отключено'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showActivityStats() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Статистика активности'),
        content: Text('Функция в разработке...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAlarms() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Будильники'),
        content: Text('Функция в разработке...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showNotifications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Уведомления'),
        content: Text('Функция в разработке...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showDisplaySettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Настройки экрана'),
        content: Text('Функция в разработке...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('О приложении'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mi Band Controller'),
            SizedBox(height: 8),
            Text('Версия 1.0.0'),
            SizedBox(height: 8),
            Text('Приложение для управления устройствами Mi Band через Bluetooth LE.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Закрыть'),
          ),
        ],
      ),
    );
  }
}