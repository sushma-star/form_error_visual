import 'package:flutter/widgets.dart';

import 'form_error.dart';
import 'form_error_controller.dart';
import 'form_error_field.dart';
import 'form_error_style.dart';

class FormErrorVisualizer extends StatefulWidget {
  const FormErrorVisualizer({
    super.key,
    required this.controller,
    required this.child,
    this.style = const FormErrorStyle(),
    this.autovalidateMode,
    this.onChanged,
  });

  final FormErrorController controller;

  final Widget child;

  final FormErrorStyle style;

  final AutovalidateMode? autovalidateMode;

  final VoidCallback? onChanged;

  @override
  State<FormErrorVisualizer> createState() => _FormErrorVisualizerState();
}

class _FormErrorVisualizerState extends State<FormErrorVisualizer>
    implements FormErrorHost, FormErrorRegistry {
  final _formKey = GlobalKey<FormState>();
  final _fields = <FormErrorFieldState>[];
  bool _syncScheduled = false;

  @override
  void initState() {
    super.initState();
    widget.controller.attach(this);
  }

  @override
  void didUpdateWidget(FormErrorVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.detach(this);
      widget.controller.attach(this);
      scheduleSync();
    }
  }

  @override
  void dispose() {
    widget.controller.detach(this);
    super.dispose();
  }

  @override
  void register(FormErrorFieldState field) {
    assert(
      _fields.every((f) => f.widget.id != field.widget.id),
      'Two FormErrorFields have the id "${field.widget.id}".',
    );
    _fields.add(field);
    scheduleSync();
  }

  @override
  void unregister(FormErrorFieldState field) {
    _fields.remove(field);
    scheduleSync();
  }

  @override
  void scheduleSync() {
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _syncScheduled = false;
        if (mounted) syncNow();
      })
      ..ensureVisualUpdate();
  }

  @override
  bool runValidators() {
    for (final field in _fields) {
      field.markChecked();
    }
    final stale = _fields.where((f) => f.hasStaleServerError).toList();
    final invalid = _formKey.currentState!.validateGranularly();
    if (stale.isEmpty) return invalid.isEmpty;

    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted) return;
        _formKey.currentState!.validate();
        scheduleSync();
      })
      ..ensureVisualUpdate();
    final staleInputs = {for (final field in stale) field.findInput()};
    return invalid.every(staleInputs.contains) &&
        stale.every((f) => f.validatorMessage == null);
  }

  @override
  void rememberValues() {
    for (final field in _fields) {
      field.rememberValue();
    }
  }

  @override
  void resetFields() {
    _formKey.currentState!.reset();
    for (final field in _fields) {
      field.markUnchecked();
    }
  }

  @override
  void syncNow() {
    _sortByPosition();
    final controller = widget.controller;
    final server = controller.serverErrors;
    final errors = <FormError>[];
    final infos = <FormFieldInfo>[];
    for (final field in _fields) {
      final id = field.widget.id;
      final label = field.widget.label;
      final serverMessage = server[id];
      final message = serverMessage ?? field.validatorMessage;
      if (message != null) {
        errors.add(
          FormError(
            id: id,
            label: label,
            message: message,
            source: serverMessage != null
                ? FormErrorSource.server
                : FormErrorSource.validator,
          ),
        );
      }
      infos.add(
        FormFieldInfo(
          id: id,
          label: label,
          status: message != null
              ? FormFieldStatus.invalid
              : field.isKnownValid
                  ? FormFieldStatus.valid
                  : FormFieldStatus.untouched,
        ),
      );
    }
    final ids = {for (final field in _fields) field.widget.id};
    for (final entry in server.entries) {
      if (ids.contains(entry.key)) continue;
      errors.add(
        FormError(
          id: entry.key,
          message: entry.value,
          source: FormErrorSource.server,
        ),
      );
    }
    controller.update(errors, infos);
  }

  void _sortByPosition() {
    final offsets = {for (final field in _fields) field: field.position};
    if (offsets.values.contains(null)) return;
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    _fields.sort((a, b) {
      final p = offsets[a]!;
      final q = offsets[b]!;
      final byRow = p.dy.compareTo(q.dy);
      if (byRow != 0) return byRow;
      return direction == TextDirection.ltr
          ? p.dx.compareTo(q.dx)
          : q.dx.compareTo(p.dx);
    });
  }

  @override
  Future<bool> reveal(String id, {required bool focus}) async {
    for (final field in _fields) {
      if (field.widget.id == id) {
        await field.reveal(focus: focus);
        return true;
      }
    }
    return false;
  }

  @override
  void shakeInvalidFields() {
    for (final field in _fields) {
      if (widget.controller.errorFor(field.widget.id) != null) field.shake();
    }
  }

  void _handleChanged() {
    final server = widget.controller.serverErrors;
    if (server.isNotEmpty) {
      for (final field in List.of(_fields)) {
        if (server.containsKey(field.widget.id) && field.valueChanged) {
          widget.controller.clearServerErrors(field.widget.id);
        }
      }
    }
    scheduleSync();
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return FormErrorScope(
      controller: widget.controller,
      registry: this,
      style: widget.style,
      child: Form(
        key: _formKey,
        autovalidateMode: widget.autovalidateMode,
        onChanged: _handleChanged,
        child: widget.child,
      ),
    );
  }
}
