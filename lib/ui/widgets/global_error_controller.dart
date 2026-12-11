import 'package:flutter/foundation.dart';

class GlobalErrorData {
  const GlobalErrorData({
    required this.status,
    required this.message,
    this.correlationId,
  });

  final int status;
  final String message;
  final String? correlationId;
}

class GlobalErrorController extends ChangeNotifier {
  GlobalErrorData? _error;

  GlobalErrorData? get error => _error;

  void show(GlobalErrorData error) {
    _error = error;
    notifyListeners();
  }

  void hide() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }
}
