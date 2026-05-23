import 'package:flutter/material.dart';

class CustomDialog {
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String content,
    String? confirmText,
    String? cancelText,
    Color? confirmColor,
    Color? cancelColor,
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
    bool dismissible = true,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: dismissible,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          if (cancelText != null)
            TextButton(
              onPressed: onCancel ?? () => Navigator.pop(context),
              child: Text(
                cancelText,
                style: TextStyle(color: cancelColor),
              ),
            ),
          TextButton(
            onPressed: () {
              onConfirm();
              Navigator.pop(context);
            },
            child: Text(
              confirmText ?? 'موافق',
              style: TextStyle(color: confirmColor ?? Colors.blue),
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> confirmation({
    required BuildContext context,
    required String title,
    required String content,
    String confirmText = 'نعم',
    String cancelText = 'لا',
    Color confirmColor = Colors.blue,
    Color cancelColor = Colors.grey,
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
  }) {
    return show(
      context: context,
      title: title,
      content: content,
      confirmText: confirmText,
      cancelText: cancelText,
      confirmColor: confirmColor,
      cancelColor: cancelColor,
      onConfirm: onConfirm,
      onCancel: onCancel,
    );
  }

  static Future<void> error({
    required BuildContext context,
    required String title,
    required String content,
    String buttonText = 'حسناً',
  }) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          title,
          style: const TextStyle(color: Colors.red),
        ),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }

  static Future<void> success({
    required BuildContext context,
    required String title,
    required String content,
    String buttonText = 'حسناً',
  }) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          title,
          style: const TextStyle(color: Colors.green),
        ),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }

  static Future<void> loading({
    required BuildContext context,
    String message = 'جاري التحميل...',
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Text(message),
          ],
        ),
      ),
    );
  }

  static Future<T?> options<T>({
    required BuildContext context,
    required String title,
    required List<DialogOption<T>> options,
  }) async {
    return await showDialog<T>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: options
                .map(
                  (option) => ListTile(
                    leading: option.icon != null ? Icon(option.icon) : null,
                    title: Text(option.label),
                    onTap: () {
                      Navigator.pop(context, option.value);
                    },
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  static Future<String?> input({
    required BuildContext context,
    required String title,
    required String hintText,
    String? initialValue,
    TextInputType keyboardType = TextInputType.text,
    bool autoFocus = true,
  }) async {
    final controller = TextEditingController(text: initialValue);

    return await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: hintText),
          keyboardType: keyboardType,
          autofocus: autoFocus,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}

class DialogOption<T> {
  final String label;
  final T value;
  final IconData? icon;

  DialogOption({
    required this.label,
    required this.value,
    this.icon,
  });
}
