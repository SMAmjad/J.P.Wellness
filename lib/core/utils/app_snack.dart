import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Root messenger used for every in-app message.
///
/// `Get.snackbar` from GetX fails on current Flutter ("No Overlay widget
/// found"), so messages go through Flutter's own ScaffoldMessenger instead.
/// Pass this key to `GetMaterialApp.scaffoldMessengerKey`.
final GlobalKey<ScaffoldMessengerState> appMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Drop-in replacement for `Get.snackbar` with the parameters this app uses.
/// Position and margin hints are accepted for compatibility; messages always
/// appear as a floating bar at the bottom of the screen.
void showAppSnack(
  String title,
  String message, {
  SnackPosition? snackPosition,
  Color? backgroundColor,
  Color? colorText,
  Duration? duration,
  EdgeInsets? margin,
  double? borderRadius,
  Widget? icon,
  double? maxWidth,
}) {
  final messenger = appMessengerKey.currentState;
  if (messenger == null) {
    debugPrint('$title: $message');
    return;
  }
  final textColor = colorText ?? Colors.white;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        backgroundColor: backgroundColor ?? const Color(0xFF1E293B),
        duration: duration ?? const Duration(seconds: 3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 12),
        ),
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[icon, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  if (message.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(message, style: TextStyle(color: textColor, fontSize: 14)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
}
