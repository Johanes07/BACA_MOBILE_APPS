import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/navigation/app_transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_toast.dart';
import 'widgets/login_banner_carousel.dart';
import 'widgets/login_header.dart';
import 'widgets/login_quick_actions.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isIndonesian = true;

  void _showToast(String message) {
    AppToast.info(context, message);
  }

  void _goToHome() {
    AppTransitions.toHome(context, username: 'Aditya');
  }

  void _showAboutDialog() {
    showShadDialog<void>(
      context: context,
      builder: (context) => ShadDialog(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/logo/logo.png',
                width: 32,
                height: 32,
              ),
            ),
            const SizedBox(width: 10),
            const Text('BACA mobile'),
          ],
        ),
        description: Text(
          _isIndonesian
              ? 'BACA mobile versi 1.0.0\nAplikasi layanan transaksi digital yang cepat, mudah, dan aman.'
              : 'BACA mobile version 1.0.0\nFast, easy, and secure digital transaction app.',
        ),
        actions: [
          ShadButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_isIndonesian ? 'Tutup' : 'Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
          child: Column(
            children: [
              LoginHeader(
                isIndonesian: _isIndonesian,
                onToggleLanguage: () {
                  setState(() {
                    _isIndonesian = !_isIndonesian;
                  });
                },
                onSupportTap: () => _showToast(
                  _isIndonesian
                      ? 'Menghubungkan ke Bantuan Pelanggan...'
                      : 'Connecting to Customer Support...',
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      const LoginBannerCarousel(),
                      const SizedBox(height: 24),
                      _buildWelcomeText(),
                      const SizedBox(height: 20),
                      LoginQuickActions(
                        isIndonesian: _isIndonesian,
                        onCardTap: () => _showToast(
                          _isIndonesian
                              ? 'Fitur Cardless segera tersedia.'
                              : 'Cardless feature coming soon.',
                        ),
                        onFlazzTap: () => _showToast(
                          _isIndonesian
                              ? 'Fitur Flazz segera tersedia.'
                              : 'Flazz feature coming soon.',
                        ),
                        onQrisTransferTap: () => _showToast(
                          _isIndonesian
                              ? 'Fitur Pesan segera tersedia.'
                              : 'Order feature coming soon.',
                        ),
                        onScanQrisTap: () => _showToast(
                          _isIndonesian
                              ? 'Fitur Scan QRIS segera tersedia.'
                              : 'Scan QRIS feature coming soon.',
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildLoginButton(),
                      const SizedBox(height: 18),
                      _buildRegisterSection(),
                    ],
                  ),
                ),
              ),
              _buildFooter(),
            ],
          ),
        ),
    );
  }

  Widget _buildWelcomeText() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            _isIndonesian ? 'Selamat datang' : 'Welcome',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _isIndonesian
                ? 'Nikmati nyamannya dunia BACA mobile'
                : 'Enjoy the convenience of BACA mobile',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [AppColors.primaryBlue, Color(0xFF0066E6)],
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBlue.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ShadButton(
          width: double.infinity,
          height: 52,
          onPressed: _goToHome,
          backgroundColor: Colors.transparent,
          hoverBackgroundColor: Colors.transparent,
          pressedBackgroundColor: Colors.white.withValues(alpha: 0.12),
          shadows: const [],
          decoration: ShadDecoration(
            border: ShadBorder.all(
              radius: BorderRadius.circular(26),
              width: 0,
              color: Colors.transparent,
            ),
          ),
          child: Text(
            _isIndonesian ? 'Masuk' : 'Log In',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterSection() {
    return Column(
      children: [
        Text(
          _isIndonesian
              ? 'Belum punya BACA ID atau Rekening?'
              : "Don't have a BACA ID or Account yet?",
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        ShadButton.link(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          onPressed: () => _showToast(
            _isIndonesian
                ? 'Halaman registrasi segera tersedia.'
                : 'Registration page coming soon.',
          ),
          child: Text(
            _isIndonesian ? 'Registrasi Sekarang' : 'Register Now',
            style: const TextStyle(
              color: AppColors.primaryBlue,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 6),
      child: InkWell(
        onTap: _showAboutDialog,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PhosphorIcon(
                PhosphorIconsRegular.info,
                size: 16,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                _isIndonesian ? 'Tentang BACA mobile' : 'About BACA mobile',
                style: const TextStyle(
                  color: Color(0xFF475569),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
