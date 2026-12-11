import 'package:flutter/material.dart';

class DirtyFormGuard extends ChangeNotifier {
  bool _isDirty = false;
  bool get isDirty => _isDirty;

  void markDirty(bool dirty) {
    if (_isDirty == dirty) return;
    _isDirty = dirty;
    notifyListeners();
  }

  Future<bool> confirmExit(BuildContext context) async {
    if (!_isDirty) return true;
    final isArabic = Directionality.maybeOf(context) == TextDirection.rtl;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(isArabic ? 'تغييرات غير محفوظة' : 'Unsaved changes'),
        content: Text(
          isArabic
              ? 'هل تريد مغادرة الصفحة؟ ستفقد التغييرات غير المحفوظة.'
              : 'Leave this page? Unsaved changes will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(isArabic ? 'البقاء' : 'Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(isArabic ? 'المغادرة' : 'Leave'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
