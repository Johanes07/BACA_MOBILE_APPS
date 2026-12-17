import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../home/models/bank_card_model.dart';

enum CardBackStyle {
  oceanWaves,
  brushedMetal,
  neonLines,
}

class ManagedCardState {
  ManagedCardState({
    required this.card,
    required this.shortLabel,
    required this.fullNumber,
    required this.cvv,
    required this.usedDailyLimit,
    required this.maxDailyLimit,
    required this.limitCeiling,
    required this.glowColor,
    required this.backGradientColors,
    required this.backAccentColor,
    required this.backStyle,
    this.isFrozen = false,
    this.allowOnline = true,
    this.allowContactless = true,
    this.allowInternational = false,
    this.allowAtm = true,
  });

  final BankCardModel card;
  final String shortLabel;
  final String fullNumber;
  final String cvv;
  final int usedDailyLimit;
  int maxDailyLimit;
  final int limitCeiling;
  final Color glowColor;
  final List<Color> backGradientColors;
  final Color backAccentColor;
  final CardBackStyle backStyle;
  bool isFrozen;
  bool allowOnline;
  bool allowContactless;
  bool allowInternational;
  bool allowAtm;

  static List<ManagedCardState> createDefaults() {
    final cards = BankCardModel.sampleCards;
    return [
      ManagedCardState(
        card: cards[0],
        shortLabel: 'Debit',
        fullNumber: '4532  8810  2944  ${cards[0].lastFourDigits}',
        cvv: '842',
        usedDailyLimit: 1450000,
        maxDailyLimit: 25000000,
        limitCeiling: 50000000,
        glowColor: const Color(0xFF0A84D6),
        // Matches kartu1.png (deep royal blue -> ocean blue -> bright cyan)
        backGradientColors: const [
          Color(0xFF06429C),
          Color(0xFF0C74C4),
          Color(0xFF1CB4DC),
          Color(0xFF0649A4),
        ],
        backAccentColor: const Color(0xFFBAE6FD),
        backStyle: CardBackStyle.oceanWaves,
        allowOnline: true,
        allowContactless: true,
        allowInternational: false,
        allowAtm: true,
      ),
      ManagedCardState(
        card: cards[1],
        shortLabel: 'Platinum',
        fullNumber: '5412  7721  6038  ${cards[1].lastFourDigits}',
        cvv: '319',
        usedDailyLimit: 8200000,
        maxDailyLimit: 75000000,
        limitCeiling: 150000000,
        glowColor: const Color(0xFF27272A),
        // Matches kartu2.png (brushed dark titanium / charcoal metal)
        backGradientColors: const [
          Color(0xFF141517),
          Color(0xFF2B2D31),
          Color(0xFF3E4046),
          Color(0xFF18191C),
        ],
        backAccentColor: const Color(0xFFD4D4D8),
        backStyle: CardBackStyle.brushedMetal,
        allowOnline: true,
        allowContactless: true,
        allowInternational: true,
        allowAtm: true,
      ),
      ManagedCardState(
        card: cards[2],
        shortLabel: 'Virtual',
        fullNumber: '4111  9045  3312  ${cards[2].lastFourDigits}',
        cvv: '607',
        usedDailyLimit: 640000,
        maxDailyLimit: 10000000,
        limitCeiling: 25000000,
        glowColor: const Color(0xFF7E22CE),
        // Matches kartu3.png (deep royal violet -> neon purple -> magenta accent)
        backGradientColors: const [
          Color(0xFF2A0C72),
          Color(0xFF5D19B8),
          Color(0xFF7E22CE),
          Color(0xFF330F7A),
        ],
        backAccentColor: const Color(0xFFF0ABFC),
        backStyle: CardBackStyle.neonLines,
        allowOnline: true,
        allowContactless: false,
        allowInternational: true,
        allowAtm: false,
      ),
    ];
  }
}

/// Interactive 3D credit/debit card using the real card PNG assets with:
/// - Smooth metallic shimmer sweep
/// - Silky 3D spring flip with depth lift & dynamic light reflection
/// - Realistic color-matched back side per card (Debit / Platinum / Virtual)
/// - Animated reveal of full card number & CVV
/// - Frosted freeze overlay when blocked
class AnimatedBankCard3D extends StatefulWidget {
  const AnimatedBankCard3D({
    super.key,
    required this.state,
    required this.holderName,
    required this.revealDetails,
    required this.isActive,
  });

  final ManagedCardState state;
  final String holderName;
  final bool revealDetails;
  final bool isActive;

  @override
  State<AnimatedBankCard3D> createState() => _AnimatedBankCard3DState();
}

class _AnimatedBankCard3DState extends State<AnimatedBankCard3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedBankCard3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isActive && _isFlipped) {
      _isFlipped = false;
      _flipController.reverse();
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    if (!widget.isActive) return;
    HapticFeedback.lightImpact();
    setState(() {
      _isFlipped = !_isFlipped;
      if (_isFlipped) {
        _flipController.forward();
      } else {
        _flipController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cardState = widget.state;
    final card = cardState.card;

    return GestureDetector(
      onTap: _toggleFlip,
      child: AnimatedBuilder(
        animation: _flipController,
        builder: (context, _) {
          final t = Curves.easeInOutCubic.transform(_flipController.value);
          final angle = t * math.pi;
          final showBack = angle > math.pi / 2;

          // Organic depth lift & subtle vertical float at midpoint of the flip
          final midArc = math.sin(t * math.pi);
          final flipScale = 1.0 + (midArc * 0.05);
          final liftY = -midArc * 8.0;
          final subtleTiltX = midArc * 0.06;

          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..translateByDouble(0.0, liftY, 0.0, 1.0)
            ..rotateX(subtleTiltX)
            ..rotateY(angle)
            ..scaleByDouble(flipScale, flipScale, 1.0, 1.0);

          return Transform(
            alignment: Alignment.center,
            transform: transform,
            child: showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _buildBackSide(cardState),
                  )
                : _buildFrontSide(cardState, card),
          );
        },
      ),
    );
  }

  Widget _buildFrontSide(
    ManagedCardState cardState,
    BankCardModel card,
  ) {
    final textShadow = [
      Shadow(
        color: Colors.black.withValues(alpha: 0.48),
        blurRadius: 8,
        offset: const Offset(0, 1.5),
      ),
    ];

    final maskedNumber = '••••  ••••  ••••  ${card.lastFourDigits}';

    return AspectRatio(
      aspectRatio: 1.586,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: (cardState.isFrozen
                      ? const Color(0xFF64748B)
                      : cardState.glowColor)
                  .withValues(alpha: widget.isActive ? 0.34 : 0.16),
              blurRadius: widget.isActive ? 18 : 10,
              offset: Offset(0, widget.isActive ? 10 : 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Real card image asset
              Transform.scale(
                scale: card.imageScale,
                child: Image.asset(
                  card.assetPath,
                  fit: BoxFit.contain,
                  cacheWidth: 960,
                ),
              ),

              // Card details overlay (number, holder, expiry, CVV)
              Positioned(
                left: 20,
                right: 92,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: child,
                      ),
                      child: Text(
                        widget.revealDetails
                            ? cardState.fullNumber
                            : maskedNumber,
                        key: ValueKey(widget.revealDetails),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.jetBrainsMono(
                          color: Colors.white,
                          fontSize: widget.revealDetails ? 13.5 : 14.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          shadows: textShadow,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NAMA PEMEGANG',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.7,
                                  shadows: textShadow,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.holderName.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                  shadows: textShadow,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'EXP',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 8.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.6,
                                shadows: textShadow,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              card.validThru,
                              style: GoogleFonts.jetBrainsMono(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                shadows: textShadow,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CVV',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 8.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.6,
                                shadows: textShadow,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.revealDetails ? cardState.cvv : '•••',
                              style: GoogleFonts.jetBrainsMono(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                shadows: textShadow,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Subtle tap-to-flip pill hint at top-right
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PhosphorIcon(
                        PhosphorIconsRegular.arrowsClockwise,
                        color: Colors.white,
                        size: 11,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Balik',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Frosted freeze overlay when card is blocked
              AnimatedOpacity(
                opacity: cardState.isFrozen ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 280),
                child: IgnorePointer(
                  ignoring: !cardState.isFrozen,
                  child: Container(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.68),
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PhosphorIcon(
                            PhosphorIconsFill.lock,
                            color: Colors.white,
                            size: 15,
                          ),
                          SizedBox(width: 7),
                          Text(
                            'KARTU DIBLOKIR SEMENTARA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackSide(ManagedCardState cardState) {
    return AspectRatio(
      aspectRatio: 1.586,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: cardState.backGradientColors,
            stops: const [0.0, 0.38, 0.68, 1.0],
          ),
          boxShadow: [
            BoxShadow(
              color: cardState.glowColor.withValues(alpha: 0.30),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Realistic texture/waves matching the real front card artwork
              CustomPaint(
                painter: _CardBackPatternPainter(style: cardState.backStyle),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 18),
                  // Realistic glossy magnetic stripe
                  Container(
                    height: 38,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF0A0C12),
                          Color(0xFF181C26),
                          Color(0xFF07090F),
                        ],
                        stops: [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Micro-label above signature & CVV strip
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Text(
                          'AUTHORIZED SIGNATURE',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.62),
                            fontSize: 7.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'CVV',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.68),
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(width: 14),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Signature strip + CVV box
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 34,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: Colors.black.withValues(alpha: 0.08),
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CustomPaint(
                                    painter: _SignatureHatchPainter(),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        widget.holderName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(0xFF334155),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          height: 34,
                          constraints: const BoxConstraints(minWidth: 56),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            widget.revealDetails ? cardState.cvv : '•••',
                            style: GoogleFonts.jetBrainsMono(
                              color: const Color(0xFF0F172A),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Footer info + flip back hint
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${cardState.card.cardName} • Halo BACA 1500888',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PhosphorIcon(
                              PhosphorIconsRegular.arrowsClockwise,
                              color: cardState.backAccentColor,
                              size: 11,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Ketuk untuk balik',
                              style: TextStyle(
                                color: cardState.backAccentColor,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardBackPatternPainter extends CustomPainter {
  _CardBackPatternPainter({required this.style});

  final CardBackStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    switch (style) {
      case CardBackStyle.oceanWaves:
        // Soft flowing ocean-cyan ribbons matching kartu1.png
        final glowPaint = Paint()
          ..shader = RadialGradient(
            center: const Alignment(0.75, -0.7),
            radius: 0.9,
            colors: [
              const Color(0xFF38BDF8).withValues(alpha: 0.32),
              Colors.transparent,
            ],
          ).createShader(Offset.zero & size);
        canvas.drawRect(Offset.zero & size, glowPaint);

        final wavePaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = Colors.white.withValues(alpha: 0.13);

        for (int i = 0; i < 9; i++) {
          final dy = i * 4.5;
          final path = Path()
            ..moveTo(-20, size.height * 0.78 + dy)
            ..cubicTo(
              size.width * 0.28,
              size.height * 0.52 + dy,
              size.width * 0.62,
              size.height * 0.92 - dy * 0.4,
              size.width + 20,
              size.height * 0.34 + dy,
            );
          canvas.drawPath(path, wavePaint);
        }
        break;

      case CardBackStyle.brushedMetal:
        // Fine horizontal brushed titanium grain + diagonal platinum sheen matching kartu2.png
        final grainPaint = Paint()
          ..strokeWidth = 0.6
          ..color = Colors.white.withValues(alpha: 0.032);
        for (double y = 0; y < size.height; y += 2.6) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), grainPaint);
        }

        final sheenPath = Path()
          ..moveTo(size.width * 0.48, 0)
          ..lineTo(size.width * 0.86, 0)
          ..lineTo(size.width * 0.50, size.height)
          ..lineTo(size.width * 0.18, size.height)
          ..close();
        final sheenPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.11),
              Colors.white.withValues(alpha: 0.02),
              Colors.white.withValues(alpha: 0.08),
            ],
          ).createShader(Offset.zero & size);
        canvas.drawPath(sheenPath, sheenPaint);
        break;

      case CardBackStyle.neonLines:
        // Soft neon magenta/purple radial glows & geometric streaks matching kartu3.png
        final topGlow = Paint()
          ..shader = RadialGradient(
            center: const Alignment(0.7, -0.5),
            radius: 0.75,
            colors: [
              const Color(0xFFE879F9).withValues(alpha: 0.34),
              Colors.transparent,
            ],
          ).createShader(Offset.zero & size);
        canvas.drawRect(Offset.zero & size, topGlow);

        final bottomGlow = Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.65, 0.75),
            radius: 0.7,
            colors: [
              const Color(0xFFD946EF).withValues(alpha: 0.28),
              Colors.transparent,
            ],
          ).createShader(Offset.zero & size);
        canvas.drawRect(Offset.zero & size, bottomGlow);

        final neonLine = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0xFFF0ABFC).withValues(alpha: 0.28);

        final p1 = Path()
          ..moveTo(size.width * 0.52, 0)
          ..lineTo(size.width * 0.72, size.height * 0.28)
          ..lineTo(size.width + 10, size.height * 0.28);
        canvas.drawPath(p1, neonLine);

        final p2 = Path()
          ..moveTo(-10, size.height * 0.64)
          ..lineTo(size.width * 0.34, size.height * 0.64)
          ..lineTo(size.width * 0.56, size.height + 10);
        canvas.drawPath(p2, neonLine);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CardBackPatternPainter oldDelegate) =>
      oldDelegate.style != style;
}

class _SignatureHatchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF94A3B8).withValues(alpha: 0.16)
      ..strokeWidth = 1.0;

    for (double x = -size.height; x < size.width + size.height; x += 7) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height * 0.6, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
