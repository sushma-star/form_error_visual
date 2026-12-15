import 'dart:collection';

import 'package:flutter/foundation.dart';
// ignore: unnecessary_import
import 'package:meta/meta.dart' show internal;

import 'form_error.dart';

abstract interface class FormErrorHost {
  bool runValidators();

  void resetFields();

  void rememberValues();

  void syncNow();

  Future<bool> reveal(String id, {required bool focus});

  void shakeInvalidFields();
}

class FormErrorController extends ChangeNotifier {
  FormErrorHost? _host;
  Map<String, String> _serverErrors = const {};
  List<FormError> _errors = const [];
  List<FormFieldInfo> _fields = const [];
  String? _currentId;

  List<FormError> get errors => _errors;

  List<FormFieldInfo> get fields => _fields;

  bool get hasErrors => _errors.isNotEmpty;

  Map<String, String> get serverErrors => UnmodifiableMapView(_serverErrors);

  int get currentIndex => _errors.indexWhere((e) => e.id == _currentId);

  String? errorFor(String id) {
    for (final error in _errors) {
      if (error.id == id) return error.message;
    }
    return null;
  }

  bool validate({bool revealFirstError = true}) {
    final host = _requireHost();
    _serverErrors = const {};
    final valid = host.runValidators();
    _currentId = null;
    host.syncNow();
    if (!valid) _present(host, revealFirstError);
    return valid;
  }

  void setServerErrors(
    Map<String, String> errors, {
    bool revealFirstError = true,
  }) {
    final host = _requireHost();
    _serverErrors = Map.of(errors);
    host.rememberValues();
    _currentId = null;
    host.syncNow();
    notifyListeners();
    if (errors.isNotEmpty) _present(host, revealFirstError);
  }

  void clearServerErrors([String? id]) {
    if (id == null ? _serverErrors.isEmpty : !_serverErrors.containsKey(id)) {
      return;
    }
    _serverErrors = id == null ? const {} : (Map.of(_serverErrors)..remove(id));
    _host?.syncNow();
    notifyListeners();
  }

  void reset() {
    _serverErrors = const {};
    _currentId = null;
    final host = _requireHost();
    host.resetFields();
    host.syncNow();
    notifyListeners();
  }

  void refresh() => _host?.syncNow();

  Future<bool> goTo(String id, {bool focus = true}) {
    if (errorFor(id) != null && _currentId != id) {
      _currentId = id;
      notifyListeners();
    }
    return _host?.reveal(id, focus: focus) ?? Future.value(false);
  }

  Future<bool> next() => _step(1);

  Future<bool> previous() => _step(-1);

  Future<bool> _step(int delta) {
    final ids = _reachableIds;
    if (ids.isEmpty) return Future.value(false);
    final index = _currentId == null ? -1 : ids.indexOf(_currentId!);
    final target = index == -1
        ? (delta > 0 ? 0 : ids.length - 1)
        : (index + delta) % ids.length;
    return goTo(ids[target]);
  }

  List<String> get _reachableIds => [
        for (final error in _errors)
          if (error.label != null) error.id,
      ];

  void _present(FormErrorHost host, bool revealFirstError) {
    host.shakeInvalidFields();
    final ids = _reachableIds;
    if (revealFirstError && ids.isNotEmpty) goTo(ids.first);
  }

  FormErrorHost _requireHost() {
    final host = _host;
    if (host == null) {
      throw StateError(
        'This FormErrorController is not attached. '
        'Pass it to a FormErrorVisualizer which is on screen.',
      );
    }
    return host;
  }

  @internal
  void attach(FormErrorHost host) {
    assert(
      _host == null || _host == host,
      'A FormErrorController can only be used by one FormErrorVisualizer.',
    );
    _host = host;
  }

  @internal
  void detach(FormErrorHost host) {
    if (_host == host) _host = null;
  }

  @internal
  void update(List<FormError> errors, List<FormFieldInfo> fields) {
    if (listEquals(errors, _errors) && listEquals(fields, _fields)) return;
    _errors = List.unmodifiable(errors);
    _fields = List.unmodifiable(fields);
    if (currentIndex == -1) _currentId = null;
    notifyListeners();
  }
}
