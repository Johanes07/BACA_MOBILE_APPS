import 'dart:async';

import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../theme/app_theme.dart';

enum AppToastType {
  info,
  success,
  warning,
  error,
}

/// Unified, Forui-inspired floating toast system shared across the entire app.
///
/// Usage from any screen or widget:
/// ```dart
/// AppToast.success(context, 'Mutasi rekening berhasil diperbarui.');
/// AppToast.info(context, 'Fitur QRIS segera tersedia.', title: 'Informasi');
/// AppToast.warning(context, 'Saldo hampir mencapai batas minimum.');
/// AppToast.error(context, 'Gagal memproses transaksi.');
/// ```
class AppToast {
  const AppToast._();

  static OverlayEntry? _activeEntry;
  static Timer? _dismissTimer;

  static void show(
    BuildContext context,
    String message, {
    String? title,
    AppToastType type = AppToastType.info,
    Duration duration = const Duration(milliseconds: 2800),
    IconData? icon,
  }) {
    dismiss();

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _FloatingToastOverlay(
        title: title,
        message: message,
        type: type,
        customIcon: icon,
        duration: duration,
        onDismissed: () {
          if (_activeEntry == entry) {
            dismiss();
          }
        },
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }

  static void success(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(milliseconds: 2800),
  }) {
    show(
      context,
      message,
      title: title ?? 'Berhasil',
      type: AppToastType.success,
      duration: duration,
    );
  }

  static void info(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(milliseconds: 2800),
  }) {
    show(
      context,
      message,
      title: title,
      type: AppToastType.info,
      duration: duration,
    );
  }

  static void warning(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(milliseconds: 3000),
  }) {
    show(
      context,
      message,
      title: title ?? 'Perhatian',
      type: AppToastType.warning,
      duration: duration,
    );
  }

  static void error(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(milliseconds: 3200),
  }) {
    show(
      context,
      message,
      title: title ?? 'Terjadi Kesalahan',
      type: AppToastType.error,
      duration: duration,
    );
  }

  static void dismiss() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _activeEntry?.remove();
    _activeEntry = null;
  }
}

class _FloatingToastOverlay extends StatefulWidget {
  const _FloatingToastOverlay({
    required this.message,
    required this.type,
    required this.duration,
    required this.onDismissed,
    this.title,
    this.customIcon,
  });

  final String? title;
  final String message;
  final AppToastType type;
  final IconData? customIcon;
  final Duration duration;
  final VoidCallback onDismissed;

  @override
  State<_FloatingToastOverlay> createState() => _FloatingToastOverlayState();
}

class _FloatingToastOverlayState extends State<_FloatingToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 220),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ));

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      ),
    );

    _controller.forward();

    AppToast._dismissTimer?.cancel();
    AppToast._dismissTimer = Timer(widget.duration, _close);
  }

  Future<void> _close() async {
    if (_isClosing || !mounted) return;
    _isClosing = true;
    AppToast._dismissTimer?.cancel();
    await _controller.reverse();
    if (mounted) {
      widget.onDismissed();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  _ToastVisualStyle get _style {
    switch (widget.type) {
      case AppToastType.success:
        return _ToastVisualStyle(
          icon: widget.customIcon ?? PhosphorIconsFill.checkCircle,
          iconColor: const Color(0xFF059669),
          iconBgColor: const Color(0xFFECFDF5),
          accentColor: const Color(0xFF10B981),
        );
      case AppToastType.warning:
        return _ToastVisualStyle(
          icon: widget.customIcon ?? PhosphorIconsFill.warningCircle,
          iconColor: const Color(0xFFD97706),
          iconBgColor: const Color(0xFFFEF3C7),
          accentColor: const Color(0xFFF59E0B),
        );
      case AppToastType.error:
        return _ToastVisualStyle(
          icon: widget.customIcon ?? PhosphorIconsFill.xCircle,
          iconColor: const Color(0xFFDC2626),
          iconBgColor: const Color(0xFFFEE2E2),
          accentColor: const Color(0xFFEF4444),
        );
      case AppToastType.info:
        return _ToastVisualStyle(
          icon: widget.customIcon ?? PhosphorIconsFill.info,
          iconColor: AppColors.primaryBlue,
          iconBgColor: AppColors.softBlueSurface,
          accentColor: AppColors.primaryBlue,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final style = _style;

    return Positioned(
      top: topPadding + 10,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Dismissible(
                key: ValueKey('${widget.message}_${widget.type.name}'),
                direction: DismissDirection.up,
                onDismissed: (_) => widget.onDismissed(),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF07173E).withValues(alpha: 0.14),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: const Color(0xFF07173E).withValues(alpha: 0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Stack(
                      children: [
                        // Subtle left accent bar
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          width: 3.5,
                          child: ColoredBox(color: style.accentColor),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: style.iconBgColor,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Center(
                                  child: PhosphorIcon(
                                    style.icon,
                                    color: style.iconColor,
                                    size: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (widget.title != null &&
                                        widget.title!.isNotEmpty) ...[
                                      Text(
                                        widget.title!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.15,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                    ],
                                    Text(
                                      widget.message,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: widget.title != null
                                            ? AppColors.textSecondary
                                            : AppColors.textPrimary,
                                        fontSize: 12.5,
                                        fontWeight: widget.title != null
                                            ? FontWeight.w500
                                            : FontWeight.w600,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: _close,
                                borderRadius: BorderRadius.circular(999),
                                child: const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: PhosphorIcon(
                                    PhosphorIconsBold.x,
                                    color: Color(0xFF94A3B8),
                                    size: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastVisualStyle {
  const _ToastVisualStyle({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.accentColor,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final Color accentColor;
}
