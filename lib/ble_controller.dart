import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleDisplayController {
  static const String serviceUuidStr = '4fafc201-1fb5-459e-8fcc-c5c9c331914b';
  static const String charUuidStr = 'beb5483e-36e1-4688-b7f5-ea07361b26a8';

  BluetoothCharacteristic? _targetChar;
  BluetoothDevice? connectedDevice;

  bool get isWebUnsupported => kIsWeb;

  Future<String> connectAndSend({
    required String command,
    Duration scanTimeout = const Duration(seconds: 8),
  }) async {
    if (kIsWeb) {
      return 'Modo web: la conexión BLE real se prueba en tu dispositivo iOS.';
    }

    try {
      if (_targetChar == null || connectedDevice?.isConnected != true) {
        _targetChar = null;
        connectedDevice = null;

        await FlutterBluePlus.startScan(
          withServices: [Guid(serviceUuidStr)],
          timeout: scanTimeout,
        );

        BluetoothDevice? foundDevice;
        await for (final results in FlutterBluePlus.scanResults) {
          if (results.isNotEmpty) {
            foundDevice = results.first.device;
            break;
          }
          if (!FlutterBluePlus.isScanningNow) {
            break;
          }
        }

        await FlutterBluePlus.stopScan();

        if (foundDevice == null) {
          return 'No se encontró el ESP32-S3 por BLE.';
        }

       await foundDevice.connect(
        license: License.nonprofit,
        timeout: const Duration(seconds: 10),
      );
        connectedDevice = foundDevice;

        final services = await foundDevice.discoverServices();
        for (final service in services) {
          if (service.uuid.str.toLowerCase() == serviceUuidStr) {
            for (final char in service.characteristics) {
              if (char.uuid.str.toLowerCase() == charUuidStr) {
                _targetChar = char;
                break;
              }
            }
          }
        }

        if (_targetChar == null) {
          return 'Conectado, pero no se encontró la característica BLE.';
        }
      }

      final bytes = utf8.encode(command);
      await _targetChar!.write(
        bytes,
        withoutResponse: _targetChar!.properties.writeWithoutResponse,
      );

      return 'Enviado al ESP32-S3: $command';
    } catch (e) {
      return 'Error BLE: $e';
    }
  }
}