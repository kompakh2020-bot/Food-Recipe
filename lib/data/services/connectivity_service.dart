import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  /// Synchronously check if the device is currently connected to any network.
  Future<bool> get isConnected async {
    final List<ConnectivityResult> results = await _connectivity.checkConnectivity();
    return _checkConnection(results);
  }

  /// Broadcasts boolean internet connectivity status changes.
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map((results) => _checkConnection(results));
  }

  bool _checkConnection(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    // Returns true if any active connection is other than 'none'
    return results.any((result) => result != ConnectivityResult.none);
  }
}
