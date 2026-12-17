import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'animated_bank_card_3d.dart';

/// Silky 60/120fps physical 3D card-deck shuffle widget:
/// - Swiping LEFT or RIGHT always sweeps the front card out along a single
///   continuous Bezier arc and tucks it to the VERY BACK of the stack while the
///   next card glides forward into focus.
/// - Each card is isolated in a [RepaintBoundary] and animated via
///   [AnimatedBuilder] so transitions run smoothly on the GPU.
class InteractiveCardDeck3D extends StatefulWidget {
  const InteractiveCardDeck3D({
    super.key,
    required this.cards,
    required this.selectedIndex,
    required this.holderName,
    required this.revealDetails,
    required this.onIndexChanged,
  });

  final List<ManagedCardState> cards;
  final int selectedIndex;
  final String holderName;
  final bool revealDetails;
  final ValueChanged<int> onIndexChanged;

  @override
  State<InteractiveCardDeck3D> createState() => _InteractiveCardDeck3DState();
}

class _InteractiveCardDeck3DState extends State<InteractiveCardDeck3D>
    with TickerProviderStateMixin {
  late final AnimationController _snapBackController;
  late final AnimationController _shuffleController;
  late final Listenable _animListenable;

  /// Current visual stack order: index 0 is front-most, last is back-most.
  late List<int> _deckOrder;
  List<int>? _nextOrder;

  final ValueNotifier<double> _dragX = ValueNotifier<double>(0.0);
  double _snapStartX = 0.0;
  double _shuffleStartX = 0.0;
  int _shuffleDir = -1; // -1 = swing left, +1 = swing right
  int? _movingCardIndex;
  bool _notifyOnComplete = false;

  bool get _isShuffling => _shuffleController.isAnimating;
  bool get _isSnappingBack => _snapBackController.isAnimating;

  @override
  void initState() {
    super.initState();
    _deckOrder = _buildInitialOrder(widget.selectedIndex);

    _snapBackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _dragX.value = 0.0;
          _snapBackController.reset();
        }
      });

    _shuffleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          final committed = _nextOrder;
          final shouldNotify = _notifyOnComplete;
          _nextOrder = null;
          _movingCardIndex = null;
          _notifyOnComplete = false;
          _dragX.value = 0.0;
          _shuffleController.reset();

          if (committed != null) {
            setState(() {
              _deckOrder = committed;
            });
            if (shouldNotify) {
              widget.onIndexChanged(committed.first);
            }
          }
        }
      });

    _animListenable = Listenable.merge([
      _shuffleController,
      _snapBackController,
      _dragX,
    ]);
  }

  List<int> _buildInitialOrder(int frontIndex) {
    final len = widget.cards.length;
    return List.generate(len, (i) => (frontIndex + i) % len);
  }

  /// Places [targetIndex] at the front (index 0) and tucks the outgoing front
  /// card to the VERY BACK (last index) while keeping the remaining cards in order.
  List<int> _computeNextOrder(int targetIndex) {
    final oldFront = _deckOrder.first;
    final middle = _deckOrder
        .where((idx) => idx != oldFront && idx != targetIndex)
        .toList();
    return [targetIndex, ...middle, oldFront];
  }

  @override
  void didUpdateWidget(covariant InteractiveCardDeck3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != _deckOrder.first && !_isShuffling) {
      _startShuffle(
        targetIndex: widget.selectedIndex,
        direction: widget.selectedIndex > _deckOrder.first ? -1 : 1,
        notifyParent: false,
      );
    }
  }

  @override
  void dispose() {
    _dragX.dispose();
    _snapBackController.dispose();
    _shuffleController.dispose();
    super.dispose();
  }

  void _startShuffle({
    required int targetIndex,
    required int direction,
    required bool notifyParent,
  }) {
    if (_isShuffling || targetIndex == _deckOrder.first) return;
    _snapBackController.stop();
    HapticFeedback.selectionClick();

    setState(() {
      _movingCardIndex = _deckOrder.first;
      _nextOrder = _computeNextOrder(targetIndex);
      _shuffleDir = direction;
      _shuffleStartX = _currentDragX;
      _notifyOnComplete = notifyParent;
    });
    _shuffleController.forward(from: 0.0);
  }

  double get _currentDragX {
    if (_isSnappingBack) {
      final t = Curves.easeOutBack.transform(_snapBackController.value);
      return _snapStartX * (1.0 - t);
    }
    return _dragX.value;
  }

  void _onDragStart(DragStartDetails details) {
    if (_isShuffling) return;
    if (_isSnappingBack) {
      _dragX.value = _currentDragX;
      _snapBackController.stop();
    }
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_isShuffling) return;
    _dragX.value += details.delta.dx;
  }

  void _onDragEnd(DragEndDetails details) {
    if (_isShuffling) return;
    final vx = details.velocity.pixelsPerSecond.dx;
    final dragVal = _dragX.value;
    final shouldCycle = dragVal.abs() > 54 || vx.abs() > 320;

    if (shouldCycle && widget.cards.length > 1) {
      final dir = (dragVal != 0 ? dragVal : vx) < 0 ? -1 : 1;
      // Both left & right swipe bring the card directly behind (_deckOrder[1])
      // to the front while tucking the current front card to the very back.
      _startShuffle(
        targetIndex: _deckOrder[1],
        direction: dir,
        notifyParent: true,
      );
    } else {
      _snapStartX = dragVal;
      _snapBackController.forward(from: 0.0);
    }
  }

  double _depthToY(double depth) => 6.0 + depth * 15.0;
  double _depthToScale(double depth) => (1.0 - depth * 0.065).clamp(0.80, 1.0);
  double _depthToDim(double depth) => (depth * 0.11).clamp(0.0, 0.26);

  @override
  Widget build(BuildContext context) {
    final count = widget.cards.length;
    if (count == 0) return const SizedBox.shrink();

    // Build stable GPU-cached card widgets once per build
    final cardWidgets = <int, Widget>{
      for (int i = 0; i < count; i++)
        i: RepaintBoundary(
          child: AnimatedBankCard3D(
            key: ValueKey('deck_card_$i'),
            state: widget.cards[i],
            holderName: widget.holderName,
            revealDetails: !_isShuffling &&
                i == _deckOrder.first &&
                widget.revealDetails,
            isActive: !_isShuffling && i == _deckOrder.first,
          ),
        ),
    };

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: _onDragStart,
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      child: SizedBox(
        height: 242,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 40).clamp(260.0, 360.0);
            final backDepth = (count - 1).toDouble();

            return AnimatedBuilder(
              animation: _animListenable,
              builder: (context, _) {
                final liveDragX = _currentDragX;
                final rawT = _isShuffling ? _shuffleController.value : 0.0;
                // Single continuous silky curve — zero mid-air stall
                final s = Curves.easeInOutSine.transform(rawT);
                final isPastHalfway = _isShuffling && s >= 0.5;

                final dragProgress = _isShuffling
                    ? Curves.easeInOutCubic.transform(rawT)
                    : (liveDragX.abs() / 160.0).clamp(0.0, 1.0);

                // Z draw order (back-most drawn first, front-most drawn last)
                final List<int> drawOrder;
                if (!_isShuffling) {
                  drawOrder = _deckOrder.reversed.toList();
                } else if (!isPastHalfway) {
                  final others = _nextOrder!
                      .where((id) => id != _movingCardIndex)
                      .toList()
                      .reversed
                      .toList();
                  drawOrder = [...others, _movingCardIndex!];
                } else {
                  final others = _nextOrder!
                      .where((id) => id != _movingCardIndex)
                      .toList()
                      .reversed
                      .toList();
                  drawOrder = [_movingCardIndex!, ...others];
                }

                // Quadratic Bezier control point so outgoing card smoothly arcs
                // from _shuffleStartX -> peakX (at s=0.5) -> 0.0 (at s=1.0)
                final peakX = _shuffleDir * (cardWidth * 0.72);
                final controlX = (2.0 * peakX) - (0.5 * _shuffleStartX);

                return Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: drawOrder.map((cardIndex) {
                    final isMoving =
                        _isShuffling && cardIndex == _movingCardIndex;

                    double tx = 0.0;
                    double ty = 6.0;
                    double scale = 1.0;
                    double rotateZ = 0.0;
                    double rotateY = 0.0;
                    double dimOpacity = 0.0;

                    if (isMoving) {
                      final invS = 1.0 - s;
                      tx = (invS * invS * _shuffleStartX) +
                          (2.0 * invS * s * controlX);
                      final arcLift = math.sin(s * math.pi);
                      ty = lerpDouble(6.0, _depthToY(backDepth), s)! -
                          (arcLift * 14.0);
                      scale = lerpDouble(1.0, _depthToScale(backDepth), s)!;
                      final normX = (tx / cardWidth).clamp(-1.2, 1.2);
                      rotateZ = normX * 0.11;
                      rotateY = -normX * 0.16;
                      dimOpacity =
                          lerpDouble(0.0, _depthToDim(backDepth), s)!;
                    } else if (_isShuffling) {
                      final oldDepth =
                          _deckOrder.indexOf(cardIndex).toDouble();
                      final newDepth =
                          _nextOrder!.indexOf(cardIndex).toDouble();
                      final curDepth =
                          lerpDouble(oldDepth, newDepth, dragProgress)!;
                      // Subtle opposite counter-glide so cards pass gracefully
                      final passNudge = newDepth == 0
                          ? -_shuffleDir * math.sin(s * math.pi) * 14.0
                          : 0.0;
                      tx = passNudge;
                      ty = _depthToY(curDepth);
                      scale = _depthToScale(curDepth);
                      rotateZ = (passNudge / cardWidth) * 0.06;
                      dimOpacity = _depthToDim(curDepth);
                    } else {
                      final depth = _deckOrder.indexOf(cardIndex).toDouble();
                      if (depth == 0) {
                        final norm = (liveDragX / cardWidth).clamp(-1.2, 1.2);
                        tx = liveDragX;
                        ty = 6.0 - norm.abs() * 10.0;
                        scale = 1.0;
                        rotateZ = norm * 0.09;
                        rotateY = -norm * 0.16;
                        dimOpacity = 0.0;
                      } else {
                        final curDepth = (depth - dragProgress * 0.85)
                            .clamp(0.0, backDepth);
                        ty = _depthToY(curDepth);
                        scale = _depthToScale(curDepth);
                        dimOpacity = _depthToDim(curDepth);
                      }
                    }

                    final isActiveFront =
                        !_isShuffling && cardIndex == _deckOrder.first;

                    return Positioned(
                      key: ValueKey('deck_slot_$cardIndex'),
                      top: 0,
                      width: cardWidth,
                      child: GestureDetector(
                        onTap: isActiveFront
                            ? null
                            : () => _startShuffle(
                                  targetIndex: cardIndex,
                                  direction: -1,
                                  notifyParent: true,
                                ),
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0014)
                            ..translateByDouble(tx, ty, 0.0, 1.0)
                            ..rotateZ(rotateZ)
                            ..rotateY(rotateY)
                            ..scaleByDouble(scale, scale, 1.0, 1.0),
                          child: Stack(
                            children: [
                              IgnorePointer(
                                ignoring: !isActiveFront,
                                child: cardWidgets[cardIndex]!,
                              ),
                              if (dimOpacity > 0.005)
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(22),
                                        color: Colors.black
                                            .withValues(alpha: dimOpacity),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
