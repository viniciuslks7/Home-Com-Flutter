import 'package:flutter/foundation.dart';

import 'data/nasa_service.dart';

enum ApodStatus { loading, ready, error }

/// ViewModel da tela Descobertas: carrega a foto astronômica do dia (NASA).
class ApodViewModel extends ChangeNotifier {
  ApodViewModel(this._service) {
    load();
  }

  final NasaService _service;

  ApodStatus _status = ApodStatus.loading;
  Apod? _apod;

  ApodStatus get status => _status;
  Apod? get apod => _apod;

  Future<void> load() async {
    _status = ApodStatus.loading;
    notifyListeners();
    try {
      _apod = await _service.fetchApod();
      _status = ApodStatus.ready;
    } catch (_) {
      _status = ApodStatus.error;
    }
    notifyListeners();
  }
}
