import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:jp_wellness/core/utils/custom_widgets.dart';

import '../../../data/controllers/splash_controller.dart';

class SplashScreen extends StatefulWidget {
  static const String routeName = "/splash";
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _fadeInController;
  late Animation<double> _fadeInAnimation;

  @override
  void initState() {
    super.initState();
    // For immersive splash screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

    // Setup animations
    _fadeInController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeInController,
        curve: Curves.easeIn,
      ),
    );

    // Start animation
    _fadeInController.forward();
    // navigateToNextScreen();
  }

  // Future<void> navigateToNextScreen() async {
  //   // await Future.delayed(const Duration(milliseconds: 5000));
  //   final prefs = await SharedPreferences.getInstance();
  //   final bool hasSeenIntro = prefs.getBool('hasSeenIntro') ?? false;
  //
  //   if (!mounted) return;
  //   Future.delayed(Duration(seconds: 4), () {
  //     _checkAuthState();
  //   });
  // }
  //
  // void _checkAuthState() {
  //   FirebaseAuth.instance.authStateChanges().listen((User? user) {
  //     if (user == null) {
  //       //User is not logged in, navigate to LoginScreen
  //       Get.to(() => const RoleSelectionScreen());
  //     } else {
  //       // User is logged in, navigate to HomeScreen
  //       Get.to(() => const ClientHomeScreenOne());
  //     }
  //   });
  // }


  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    _fadeInController.dispose();
    // _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Get.put(SplashController());
    
    return PopScope(
      canPop :  false,
      child: Scaffold(
          body: Stack(
            children: [
              // customSplashBg(),
              SafeArea(
                child: FadeTransition(
                  opacity: _fadeInAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        webImageWidget('assets/icons/app_icon.png', height: 150, width: 150),
                        Container(width: double.infinity,)
                      ],
                    ),
                  ),
                ),
              ),
            ],
          )
      ),
    );
  }
}
