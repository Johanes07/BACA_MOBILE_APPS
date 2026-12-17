import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/bank_card_model.dart';
import 'wallet_pocket_parts.dart';

class WalletCardPocket extends StatefulWidget {
  const WalletCardPocket({
    super.key,
    required this.cards,
    required this.onAddBalanceTap,
    required this.onQuickTransferTap,
  });

  final List<BankCardModel> cards;
  final ValueChanged<BankCardModel> onAddBalanceTap;
  final ValueChanged<BankCardModel> onQuickTransferTap;

  @override
  State<WalletCardPocket> createState() => _WalletCardPocketState();
}

class _WalletCardPocketState extends State<WalletCardPocket>
    with TickerProviderStateMixin {
  int _activeIndex = 0;
  int? _peekingIndex;
  bool _isExtracted = false;
  bool _isThrowingBack = false;
  bool _hideBalance = false;
  double _soloDragY = 0;

  late final AnimationController _extractController;
  late final AnimationController _throwBackController;

  @override
  void initState() {
    super.initState();
    _extractController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    );
    _throwBackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 640),
    );
  }

  @override
  void dispose() {
    _extractController.dispose();
    _throwBackController.dispose();
    super.dispose();
  }

  /// Tap: raise the tapped card first ("naik dulu ke atas"), do NOT extract yet.
  void _onCardTap(int index) {
    if (_isExtracted || _isThrowingBack) return;
    setState(() {
      _activeIndex = index;
      _peekingIndex = _peekingIndex == index ? null : index;
    });
  }

  /// Swipe up on a card in the wallet: fly up + 3D spin, hide wallet & other cards.
  Future<void> _extractCard(int index) async {
    if (_isExtracted || _isThrowingBack) return;
    setState(() {
      _activeIndex = index;
      _peekingIndex = index;
      _isExtracted = true;
      _soloDragY = 0;
    });
    _throwBackController.reset();
    await _extractController.forward(from: 0);
  }

  /// Swipe up on the solo extracted card: toss/throw arc back into the wallet.
  Future<void> _throwCardBack() async {
    if (!_isExtracted || _isThrowingBack) return;
    setState(() {
      _isThrowingBack = true;
      _soloDragY = 0;
    });
    await _throwBackController.forward(from: 0);
    if (!mounted) return;
    setState(() {
      _isExtracted = false;
      _isThrowingBack = false;
      _peekingIndex = null;
    });
    _extractController.reset();
    _throwBackController.reset();
  }

  @override
  Widget build(BuildContext context) {
    final activeCard = widget.cards[_activeIndex];
    final totalCards = widget.cards.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final walletHeight = width / 1.5;
          final topHeadroom = walletHeight * 0.28;
          final totalHeight = walletHeight + topHeadroom;

          final cardWidth = width * 0.77;
          final cardHeight = cardWidth / 1.586;
          final baseCardTop = topHeadroom + walletHeight * 0.14;
          final stairStep = walletHeight * 0.105;
          final horizontalInset = (width - cardWidth) / 2;

          final orderedIndices = List<int>.generate(
            totalCards,
            (i) => (totalCards - 1) - i,
          );

          return AnimatedBuilder(
            animation: Listenable.merge([
              _extractController,
              _throwBackController,
            ]),
            builder: (context, _) {
              final extractT = _extractController.value;
              final throwT = _throwBackController.value;

              final double walletVisibility = _isThrowingBack
                  ? Curves.easeOut.transform(
                      ((throwT - 0.30) / 0.70).clamp(0.0, 1.0),
                    )
                  : _isExtracted
                      ? (1.0 -
                          Curves.easeOut.transform(
                            (extractT / 0.45).clamp(0.0, 1.0),
                          ))
                      : 1.0;

              final walletSlideY = (1.0 - walletVisibility) * 56.0;

              return SizedBox(
                width: width,
                height: totalHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (walletVisibility > 0.01)
                      Positioned(
                        top: topHeadroom + walletSlideY,
                        left: 0,
                        right: 0,
                        height: walletHeight,
                        child: Opacity(
                          opacity: walletVisibility,
                          child: Image.asset(
                            'assets/homepage/wallet.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ...orderedIndices.map((cardIndex) {
                      final isSelected = cardIndex == _activeIndex;
                      if (isSelected && (_isExtracted || _isThrowingBack)) {
                        return const SizedBox.shrink();
                      }
                      if (walletVisibility <= 0.01) {
                        return const SizedBox.shrink();
                      }

                      final card = widget.cards[cardIndex];
                      final isPeeking = _peekingIndex == cardIndex;
                      final stairOffsetY = cardIndex * stairStep;
                      final scale = 1.0 - (cardIndex * 0.045);
                      final peekOffsetY = isPeeking ? -26.0 : 0.0;

                      return AnimatedPositioned(
                        duration: const Duration(milliseconds: 260),
                        curve: isPeeking
                            ? Curves.easeOutBack
                            : Curves.easeOutCubic,
                        top: baseCardTop -
                            stairOffsetY +
                            peekOffsetY +
                            walletSlideY,
                        left: horizontalInset,
                        width: cardWidth,
                        height: cardHeight,
                        child: Opacity(
                          opacity: walletVisibility,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _onCardTap(cardIndex),
                            onVerticalDragEnd: (details) {
                              if ((details.primaryVelocity ?? 0) < -160) {
                                _extractCard(cardIndex);
                              }
                            },
                            child: AnimatedScale(
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeOutBack,
                              scale: isPeeking ? scale + 0.035 : scale,
                              child: WalletCardVisual(
                                assetPath: card.assetPath,
                                imageScale: card.imageScale,
                                depthIndex: isPeeking ? 0 : cardIndex,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    if (walletVisibility > 0.01)
                      Positioned(
                        top: topHeadroom + walletSlideY,
                        left: 0,
                        right: 0,
                        height: walletHeight,
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: walletVisibility,
                            child: CustomPaint(
                              painter: PocketLipShadowPainter(),
                            ),
                          ),
                        ),
                      ),
                    if (walletVisibility > 0.01)
                      Positioned(
                        top: topHeadroom + walletSlideY,
                        left: 0,
                        right: 0,
                        height: walletHeight,
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: walletVisibility,
                            child: ClipPath(
                              clipper: WalletFrontPocketClipper(),
                              child: Image.asset(
                                'assets/homepage/wallet.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (walletVisibility > 0.01)
                      Positioned(
                        left: width * 0.13,
                        right: width * 0.13,
                        top: topHeadroom + walletHeight * 0.44 + walletSlideY,
                        bottom: walletHeight * 0.08 - walletSlideY,
                        child: IgnorePointer(
                          ignoring: walletVisibility < 0.9,
                          child: Opacity(
                            opacity: walletVisibility,
                            child: WalletPocketControls(
                              activeCard: activeCard,
                              hideBalance: _hideBalance,
                              showSwipeHint: _peekingIndex != null,
                              onToggleHideBalance: () {
                                setState(() {
                                  _hideBalance = !_hideBalance;
                                });
                              },
                              onAddBalanceTap: () =>
                                  widget.onAddBalanceTap(activeCard),
                              onQuickTransferTap: () =>
                                  widget.onQuickTransferTap(activeCard),
                            ),
                          ),
                        ),
                      ),
                    if (_isExtracted || _isThrowingBack)
                      _buildExtractedCardLayer(
                        card: activeCard,
                        cardIndex: _activeIndex,
                        totalHeight: totalHeight,
                        cardWidth: cardWidth,
                        cardHeight: cardHeight,
                        baseCardTop: baseCardTop,
                        stairStep: stairStep,
                        horizontalInset: horizontalInset,
                        extractT: extractT,
                        throwT: throwT,
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildExtractedCardLayer({
    required BankCardModel card,
    required int cardIndex,
    required double totalHeight,
    required double cardWidth,
    required double cardHeight,
    required double baseCardTop,
    required double stairStep,
    required double horizontalInset,
    required double extractT,
    required double throwT,
  }) {
    final slotTop = baseCardTop - (cardIndex * stairStep);
    final restTop = (totalHeight - cardHeight) * 0.48;

    double currentTop;
    double rotateY;
    double rotateX;
    double scale;
    double infoOpacity;

    if (_isThrowingBack) {
      final arcLift = math.sin(throwT * math.pi) * -105.0;
      final linearTop = restTop +
          (slotTop - restTop) * Curves.easeInOutCubic.transform(throwT);
      currentTop = linearTop + arcLift;
      rotateY = Curves.easeInOut.transform(throwT) * math.pi * 2;
      rotateX = math.sin(throwT * math.pi) * -0.45;
      scale = 1.12 - (0.12 * Curves.easeInOut.transform(throwT));
      infoOpacity = (1.0 - (throwT / 0.25)).clamp(0.0, 1.0);
    } else {
      final moveT = Curves.easeOutBack.transform(extractT);
      final spinT = Curves.easeInOutCubic.transform(extractT);
      final flyArc = math.sin(extractT * math.pi) * -42.0;
      currentTop = (slotTop - 26.0) +
          (restTop - (slotTop - 26.0)) * moveT +
          flyArc +
          _soloDragY;
      rotateY = spinT * math.pi * 2;
      rotateX = math.sin(extractT * math.pi) * 0.14;
      scale = 1.0 + (0.12 * Curves.easeOut.transform(extractT));
      infoOpacity = ((extractT - 0.55) / 0.45).clamp(0.0, 1.0);
    }

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateY(rotateY)
      ..rotateX(rotateX);

    return Positioned.fill(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: currentTop,
            left: horizontalInset,
            width: cardWidth,
            height: cardHeight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragUpdate: (details) {
                if (_isThrowingBack || _extractController.isAnimating) return;
                if (details.delta.dy < 0 || _soloDragY < 0) {
                  setState(() {
                    _soloDragY =
                        (_soloDragY + details.delta.dy).clamp(-120.0, 0.0);
                  });
                }
              },
              onVerticalDragEnd: (details) {
                if (_isThrowingBack || _extractController.isAnimating) return;
                final velocity = details.primaryVelocity ?? 0;
                if (_soloDragY < -45 || velocity < -220) {
                  _throwCardBack();
                } else {
                  setState(() {
                    _soloDragY = 0;
                  });
                }
              },
              child: Transform(
                alignment: Alignment.center,
                transform: matrix,
                child: Transform.scale(
                  scale: scale,
                  child: WalletCardVisual(
                    assetPath: card.assetPath,
                    imageScale: card.imageScale,
                    depthIndex: 0,
                    card: card,
                    overlayOpacity: infoOpacity,
                    hideBalance: _hideBalance,
                  ),
                ),
              ),
            ),
          ),
          if (infoOpacity > 0.01)
            Positioned(
              left: 16,
              right: 16,
              bottom: 18,
              child: Opacity(
                opacity: infoOpacity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PhosphorIcon(
                      PhosphorIconsRegular.arrowUp,
                      color: Colors.white.withValues(alpha: 0.82),
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Geser ke atas untuk kembalikan ke dompet',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
