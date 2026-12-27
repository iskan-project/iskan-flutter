Compress-Archive -Path "build\web\*" -DestinationPath "C:\Users\hp\iskan-project\iskan-web.zip" -Forceimport 'package:flutter/material.dart';

/// Displays a modal text-input dialog whose [TextEditingController] lifecycle
/// is strictly owned by an internal [StatefulWidget].
///
/// Creating the controller in `initState` and disposing it in `dispose` ensures
/// the controller stays alive throughout the dialog's pop/exit animation,
/// preventing `A TextEditingController was used after being disposed` errors
/// and cascading overlay teardown assertions.
Future<String?> showTextInputDialog({
  required BuildContext context,
  required String title,
  String? subtitle,
  String? labelText,
  String? hintText,
  String confirmLabel = 'إرسال',
  String cancelLabel = 'إلغاء',
  Color? confirmColor,
  int maxLines = 3,
  int maxLength = 1000,
  String emptyErrorText = 'هذا الحقل مطلوب',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TextInputDialog(
      title: title,
      subtitle: subtitle,
      labelText: labelText,
      hintText: hintText,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      confirmColor: confirmColor,
      maxLines: maxLines,
      maxLength: maxLength,
      emptyErrorText: emptyErrorText,
    ),
  );
}

class _TextInputDialog extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String? labelText;
  final String? hintText;
  final String confirmLabel;
  final String cancelLabel;
  final Color? confirmColor;
  final int maxLines;
  final int maxLength;
  final String emptyErrorText;

  const _TextInputDialog({
    required this.title,
    this.subtitle,
    this.labelText,
    this.hintText,
    required this.confirmLabel,
    required this.cancelLabel,
    this.confirmColor,
    required this.maxLines,
    required this.maxLength,
    required this.emptyErrorText,
  });

  @override
  State<_TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<_TextInputDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_isClosing) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isClosing = true);
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(_controller.text.trim());
  }

  void _cancel() {
    if (_isClosing) return;
    setState(() => _isClosing = true);
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text(widget.title),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.subtitle != null &&
                    widget.subtitle!.trim().isNotEmpty) ...[
                  Text(
                    widget.subtitle!,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _controller,
                  maxLines: widget.maxLines,
                  maxLength: widget.maxLength,
                  autofocus: true,
                  enabled: !_isClosing,
                  decoration: InputDecoration(
                    labelText: widget.labelText,
                    hintText: widget.hintText,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if ((v?.trim() ?? '').isEmpty) {
                      return widget.emptyErrorText;
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isClosing ? null : _cancel,
            child: Text(widget.cancelLabel),
          ),
          FilledButton(
            style: widget.confirmColor != null
                ? FilledButton.styleFrom(backgroundColor: widget.confirmColor)
                : null,
            onPressed: _isClosing ? null : _confirm,
            child: Text(widget.confirmLabel),
          ),
        ],
      ),
    );
  }
}
