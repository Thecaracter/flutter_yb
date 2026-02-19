import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

abstract class IConnectivityService {
  Stream<bool> get connectionStatusStream;
  Future<bool> isConnected();
  void dispose();
}

class ConnectivityService implements IConnectivityService {
  final Connectivity _connectivity = Connectivity();
  late StreamController<bool> _connectionStatusController;

  ConnectivityService() {
    _connectionStatusController = StreamController<bool>.broadcast();
    _initializeConnectivity();
  }

  void _initializeConnectivity() {
    _connectivity.onConnectivityChanged.listen((result) {
      final isConnected = result != ConnectivityResult.none;
      _connectionStatusController.add(isConnected);
    });

    _checkInitialConnection();
  }

  Future<void> _checkInitialConnection() async {
    try {
      final result = await _connectivity.checkConnectivity();
      final isConnected = result != ConnectivityResult.none;
      _connectionStatusController.add(isConnected);
    } catch (e) {
      _connectionStatusController.add(false);
    }
  }

  @override
  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;

  @override
  Future<bool> isConnected() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result != ConnectivityResult.none;
    } catch (e) {
      return false;
    }
  }

  @override
  void dispose() {
    _connectionStatusController.close();
  }
}
