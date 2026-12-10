import 'package:flutter/material.dart';

import 'colors.dart';

// lib/core/utils/pro_access_tracker.dart
import 'package:shared_preferences/shared_preferences.dart';

class FullScreenAdLoader extends StatelessWidget {
  const FullScreenAdLoader();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: MyColors.mainDarkColor,
      body: SafeArea(
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              CircularProgressIndicator(color: MyColors.newPrimaryColor),
              SizedBox(width: 20),
              Text(
                'Loading Ad...',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProAccessTracker {
  static const _kViewCount = 'pro_access_view_count';
  static const _kCloseCount = 'pro_access_close_count';
  static const _kDialogShownThisInstall = 'pro_access_dialog_shown_install';

  /// Call when ProAccessScreen is built first time.
  static Future<void> incrementView() async {
    final prefs = await SharedPreferences.getInstance();
    final c = prefs.getInt(_kViewCount) ?? 0;
    await prefs.setInt(_kViewCount, c + 1);
  }

  // static Future<int> getCloseCount() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   return prefs.getInt(_kCloseCount) ?? 0;
  // }

  static Future<bool> isDialogShownForInstall() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kDialogShownThisInstall) ?? false;
  }

  static Future<void> markDialogShownForInstall() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDialogShownThisInstall, true);
  }

  /// Call when user taps the X. Returns true if dialog was shown.
  static Future<bool> handleCloseTapAndMaybeShowDialog(
      BuildContext context, {
        required Widget dialog,
      }) async {
    final prefs = await SharedPreferences.getInstance();
    final closeCount = (prefs.getInt(_kCloseCount) ?? 0) + 1;
    await prefs.setInt(_kCloseCount, closeCount);

    final dialogShownThisInstall = prefs.getBool(_kDialogShownThisInstall) ?? false;

    // Show after the SECOND close tap, but only once per app install.
    final shouldShow = closeCount >= 2 && !dialogShownThisInstall;

    if (shouldShow) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => dialog,
      );
      await prefs.setBool(_kDialogShownThisInstall, true);
      return true;
    }
    return false;
  }

  // (Optional) expose getters for debugging/analytics
  static Future<int> getViewCount() async =>
      (await SharedPreferences.getInstance()).getInt(_kViewCount) ?? 0;

  static Future<int> getCloseCount() async =>
      (await SharedPreferences.getInstance()).getInt(_kCloseCount) ?? 0;
}


// Animated loading dots widget
class AnimatedLoadingDots extends StatefulWidget {
  @override
  _AnimatedLoadingDotsState createState() => _AnimatedLoadingDotsState();
}

class _AnimatedLoadingDotsState extends State<AnimatedLoadingDots>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            double delay = index * 0.3;
            double opacity = ((_animation.value - delay) % 1.0).clamp(0.0, 1.0);
            if (opacity > 0.5) opacity = 1.0 - opacity;
            opacity = (opacity * 2).clamp(0.0, 1.0);

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              child: Opacity(
                opacity: opacity,
                child: Text(
                  '•',
                  style: TextStyle(
                    color: MyColors.mainSecondaryColor.withOpacity(0.7),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
