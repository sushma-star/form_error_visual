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
