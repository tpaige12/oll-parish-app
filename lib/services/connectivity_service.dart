import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  // Check current network availability.
  Future<bool> hasNetworkConnection() async {
    final results = await _connectivity.checkConnectivity();

    return _isConnected(results);
  }

  // Monitor changes in network availability.
  Stream<bool> get connectionChanges {
    return _connectivity.onConnectivityChanged.map(_isConnected).distinct();
  }

  // Determine whether a network connection is available.
  bool _isConnected(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}
