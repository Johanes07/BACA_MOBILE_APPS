import 'package:flutter/material.dart';

import '../../screens/home/home_page.dart';
import '../../screens/login/login_page.dart';
import '../theme/app_theme.dart';

class AppTransitions {
  const AppTransitions._();

  static const List<String> _homeAssets = [
    'assets/background_apps/bg.jpeg',
    'assets/homepage/wallet.png',
    'assets/homepage/kartu1.png',
    'assets/homepage/kartu2.png',
    'assets/homepage/kartu3.png',
  ];

  static const List<String> _loginAssets = [
    'assets/logo/logo.png',
    'assets/banner_login/BANNER1.png',
    'assets/banner_login/BANNER2.png',
    'assets/banner_login/BANNER3.png',
  ];

  static PageRoute<void> smoothRoute(Widget page) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 450),
      reverseTransitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fade = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(fade);

        return FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: slide,
            child: child,
          ),
        );
      },
    );
  }

  static void toHome(BuildContext context, {required String username}) {
    Navigator.of(context).pushReplacement(
      smoothRoute(
        _BrandedLoadingTransition(
          message: 'Menyiapkan beranda...',
          assetsToPrecache: _homeAssets,
          destinationBuilder: () => HomePage(username: username),
        ),
      ),
    );
  }

  static void toLogin(BuildContext context) {
    Navigator.of(context).pushReplacement(
      smoothRoute(
        _BrandedLoadingTransition(
          message: 'Keluar dari BACA mobile...',
          assetsToPrecache: _loginAssets,
          destinationBuilder: () => const LoginPage(),
        ),
      ),
    );
  }
}

class _BrandedLoadingTransition extends StatefulWidget {
  const _BrandedLoadingTransition({
    required this.message,
    required this.assetsToPrecache,
    required this.destinationBuilder,
  });

  final String message;
  final List<String> assetsToPrecache;
  final Widget Function() destinationBuilder;

  @override
  State<_BrandedLoadingTransition> createState() =>
      _BrandedLoadingTransitionState();
}

class _BrandedLoadingTransitionState extends State<_BrandedLoadingTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnimation;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.94, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _prepareAndNavigate();
    }
  }

  Future<void> _prepareAndNavigate() async {
    final precacheTasks = widget.assetsToPrecache.map((path) async {
      try {
        await precacheImage(AssetImage(path), context);
      } catch (_) {
        // Ignore individual asset failure so navigation never stalls.
      }
    });

    await Future.wait<void>([
      ...precacheTasks,
      Future<void>.delayed(const Duration(milliseconds: 750)),
    ]);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      AppTransitions.smoothRoute(widget.destinationBuilder()),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _scaleAnimation,
              child: Image.asset(
                'assets/logo/logo.png',
                width: 88,
                height: 88,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              widget.message,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
