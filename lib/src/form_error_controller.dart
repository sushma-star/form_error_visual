import 'dart:collection';

import 'package:flutter/foundation.dart';
// ignore: unnecessary_import
import 'package:meta/meta.dart' show internal;

import 'form_error.dart';

abstract interface class FormErrorHost {
  bool runValidators({int? step});

  Set<String> idsInStep(int step);

  void showStep();

  void resetFields();

  void rememberValues();

  void syncNow();

  Future<bool> reveal(String id, {required bool focus});

  void shakeInvalidFields();
}

/// Validates the form, holds its errors and moves between them.
class FormErrorController extends ChangeNotifier {
  FormErrorHost? _host;
  Map<String, String> _serverErrors = const {};
  List<FormError> _errors = const [];
  List<FormFieldInfo> _fields = const [];
  List<FormStepInfo> _steps = const [];
  String? _currentId;
  int _currentStep = 0;
  int _furthestStep = 0;

  List<FormError> get errors => _errors;

  List<FormFieldInfo> get fields => _fields;

  List<FormStepInfo> get steps => _steps;

  int get currentStep => _currentStep;

  bool get isLastStep => _currentStep >= _steps.length - 1;

  bool get hasErrors => _errors.isNotEmpty;

  Map<String, String> get serverErrors => UnmodifiableMapView(_serverErrors);

  int get currentIndex => _errors.indexWhere((e) => e.id == _currentId);

  String? errorFor(String id) {
    for (final error in _errors) {
      if (error.id == id) return error.message;
    }
    return null;
  }

  /// Runs every validator and returns whether the form is valid.
  bool validate({bool revealFirstError = true}) {
    final host = _requireHost();
    _serverErrors = const {};
    final valid = host.runValidators();
    _currentId = null;
    host.syncNow();
    if (!valid) _present(host, revealFirstError);
    return valid;
  }

  /// Checks the current step and opens the next one if it is valid.
  bool nextStep() {
    final host = _requireHost();
    final ids = host.idsInStep(_currentStep);
    _serverErrors = {
      for (final entry in _serverErrors.entries)
        if (!ids.contains(entry.key)) entry.key: entry.value,
    };
    final valid = host.runValidators(step: _currentStep);
    _currentId = null;
    host.syncNow();
    if (!valid) {
      _present(host, true, within: ids);
    } else if (!isLastStep) {
      _openStep(_currentStep + 1);
    }
    return valid;
  }

  void previousStep() {
    if (_currentStep > 0) goToStep(_currentStep - 1);
  }

  /// Opens a step without checking the current one.
  void goToStep(int index) {
    RangeError.checkValidIndex(index, _steps, 'index');
    if (index != _currentStep) _openStep(index);
  }

  bool canOpenStep(int index) => index <= _furthestStep;

  void _openStep(int index) {
    _currentStep = index;
    if (index > _furthestStep) _furthestStep = index;
    notifyListeners();
    _host?.showStep();
  }

  /// Shows errors from your API, with field ids as keys.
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
    _currentStep = 0;
    _furthestStep = 0;
    final host = _requireHost();
    host.resetFields();
    host.syncNow();
    notifyListeners();
  }

  void refresh() => _host?.syncNow();

  /// Scrolls to a field, highlights it and focuses it.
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

  void _present(
    FormErrorHost host,
    bool revealFirstError, {
    Set<String>? within,
  }) {
    host.shakeInvalidFields();
    final ids = [
      for (final id in _reachableIds)
        if (within == null || within.contains(id)) id,
    ];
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
  void update(
    List<FormError> errors,
    List<FormFieldInfo> fields,
    List<FormStepInfo> steps,
  ) {
    if (listEquals(errors, _errors) &&
        listEquals(fields, _fields) &&
        listEquals(steps, _steps)) {
      return;
    }
    _steps = List.unmodifiable(steps);
    final last = steps.isEmpty ? 0 : steps.length - 1;
    if (_currentStep > last) _currentStep = last;
    if (_furthestStep > last) _furthestStep = last;
    _errors = List.unmodifiable(errors);
    _fields = List.unmodifiable(fields);
    if (currentIndex == -1) _currentId = null;
    notifyListeners();
  }
}
