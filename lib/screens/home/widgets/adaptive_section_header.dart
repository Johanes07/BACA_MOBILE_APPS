import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/app_theme.dart';

/// Section header that smoothly adapts its text colors from dark (over light
/// background) to white/light (over the dark navy upper background) based on
/// its live vertical position while scrolling.
class AdaptiveSectionHeader extends StatefulWidget {
  const AdaptiveSectionHeader({
    super.key,
    required this.title,
    required this.trailingLabel,
    required this.scrollController,
    this.onTrailingTap,
    this.trailingLightBgColor = AppColors.primaryBlue,
    this.trailingDarkBgColor = Colors.white,
    this.trailingFontWeight = FontWeight.w700,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String trailingLabel;
  final ScrollController scrollController;
  final VoidCallback? onTrailingTap;
  final Color trailingLightBgColor;
  final Color trailingDarkBgColor;
  final FontWeight trailingFontWeight;
  final EdgeInsetsGeometry padding;

  @override
  State<AdaptiveSectionHeader> createState() => _AdaptiveSectionHeaderState();
}

class _AdaptiveSectionHeaderState extends State<AdaptiveSectionHeader> {
  final GlobalKey _headerKey = GlobalKey();
  double _darknessFactor = 0.0;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_updateContrast);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateContrast());
  }

  @override
  void didUpdateWidget(covariant AdaptiveSectionHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_updateContrast);
      widget.scrollController.addListener(_updateContrast);
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateContrast());
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_updateContrast);
    super.dispose();
  }

  void _updateContrast() {
    if (!mounted) return;
    final renderObject = _headerKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final screenHeight = MediaQuery.of(context).size.height;
    if (screenHeight <= 0) return;

    final dy = renderObject.localToGlobal(Offset.zero).dy;
    final ratio = dy / screenHeight;

    // bg.jpeg transitions smoothly from dark blue (<= 0.42) to white (>= 0.56).
    const darkEnd = 0.42;
    const lightStart = 0.56;
    final next = ((lightStart - ratio) / (lightStart - darkEnd)).clamp(0.0, 1.0);

    if ((next - _darknessFactor).abs() > 0.01) {
      setState(() {
        _darknessFactor = next;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final shadText = ShadTheme.of(context).textTheme;
    final titleColor = Color.lerp(
      AppColors.textPrimary,
      Colors.white,
      _darknessFactor,
    )!;
    final trailingColor = Color.lerp(
      widget.trailingLightBgColor,
      widget.trailingDarkBgColor,
      _darknessFactor,
    )!;

    final trailingWidget = Text(
      widget.trailingLabel,
      style: shadText.small.copyWith(
        color: trailingColor,
        fontSize: 12.5,
        fontWeight: widget.trailingFontWeight,
      ),
    );

    return Padding(
      key: _headerKey,
      padding: widget.padding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: shadText.h4.copyWith(
                color: titleColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(width: 12),
          if (widget.onTrailingTap != null)
            GestureDetector(
              onTap: widget.onTrailingTap,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: trailingWidget,
              ),
            )
          else
            trailingWidget,
        ],
      ),
    );
  }
}
