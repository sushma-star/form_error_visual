import 'package:flutter/foundation.dart';

enum FormErrorSource {
  validator,

  server,
}

enum FormFieldStatus {
  untouched,

  valid,

  invalid,
}

/// A single error in the form.
@immutable
class FormError {
  const FormError({
    required this.id,
    required this.message,
    required this.source,
    this.label,
  });

  final String id;

  final String? label;

  final String message;

  final FormErrorSource source;

  @override
  bool operator ==(Object other) =>
      other is FormError &&
      other.id == id &&
      other.label == label &&
      other.message == message &&
      other.source == source;

  @override
  int get hashCode => Object.hash(id, label, message, source);

  @override
  String toString() => 'FormError($id: $message, ${source.name})';
}

/// The current status of one field.
@immutable
class FormFieldInfo {
  const FormFieldInfo({
    required this.id,
    required this.label,
    required this.status,
  });

  final String id;

  final String label;

  final FormFieldStatus status;

  @override
  bool operator ==(Object other) =>
      other is FormFieldInfo &&
      other.id == id &&
      other.label == label &&
      other.status == status;

  @override
  int get hashCode => Object.hash(id, label, status);

  @override
  String toString() => 'FormFieldInfo($id, ${status.name})';
}

/// The current status of one step.
@immutable
class FormStepInfo {
  const FormStepInfo({
    required this.index,
    required this.label,
    required this.status,
    required this.errorCount,
  });

  final int index;

  final String label;

  final FormFieldStatus status;

  final int errorCount;

  @override
  bool operator ==(Object other) =>
      other is FormStepInfo &&
      other.index == index &&
      other.label == label &&
      other.status == status &&
      other.errorCount == errorCount;

  @override
  int get hashCode => Object.hash(index, label, status, errorCount);

  @override
  String toString() => 'FormStepInfo($label, ${status.name}, $errorCount)';
}
