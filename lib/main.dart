import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

// main(), MyApp(), and CreditCardWidget() remain the same.

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Metallic Credit Card Stack',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const CardStackScreen(),
    );
  }
}

class CardStackScreen extends StatefulWidget {
  const CardStackScreen({super.key});

  @override
  State<CardStackScreen> createState() => _CardStackScreenState();
}

class _CardStackScreenState extends State<CardStackScreen>
    with TickerProviderStateMixin {
  final List<Map<String, dynamic>> cards = [
    {
      "cardNumber": "4532 **** **** 9081",
      "cardHolder": "ARSH K MANDAL",
      "expiry": "10/29",
      "gradient": [
        const Color(0xFF434343),
        const Color(0xFF000000),
        const Color(0xFF434343),
      ],
      "logo":
          "assets/images/sbi-card-logo-png_seeklogo-556510-removebg-preview.png",
      "bgImage": "assets/images/lion-1015153_1280.jpg",
    },
    {
      "cardNumber": "5234 **** **** 1289",
      "cardHolder": "ARSH K MANDAL",
      "expiry": "12/28",
      "gradient": [const Color(0xFF1F1C2C), const Color(0xFF928DAB)],
      "logo":
          "assets/images/sbi-card-logo-png_seeklogo-556510-removebg-preview.png",
      "bgImage": "assets/images/mountain-6538890_1280.jpg",
    },
    {
      "cardNumber": "4028 **** **** 9922",
      "cardHolder": "A K MANDAL",
      "expiry": "08/27",
      "gradient": [const Color(0xFF283048), const Color(0xFF859398)],
      "logo":
          "assets/images/sbi-card-logo-png_seeklogo-556510-removebg-preview.png",
      "bgImage": "assets/images/background-2400765_1280.webp",
    },
    {
      "cardNumber": "5239 **** **** 5544",
      "cardHolder": "ARSH MANDAL",
      "expiry": "06/30",
      "gradient": [const Color(0xFF3C3B3F), const Color(0xFF605C3C)],
      "logo":
          "assets/images/sbi-card-logo-png_seeklogo-556510-removebg-preview.png",
      "bgImage": "assets/images/abstract-1460532_1280.webp",
    },
  ];

  double _dragDelta = 0;
  double _verticalOffset = 0.0;

  int? _selectedCardIndex;
  late AnimationController _selectionController;

  Map<int, Map<String, double>> _initialCardStates = {};

  // --- Start of changes ---

  // Flag to ensure onTap is processed only once per gesture.
  bool _isTapProcessing = false;

  @override
  void initState() {
    super.initState();
    _selectionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  void _onCardTapped(int index) {
    // If a card is already selected OR a tap is already being processed, do nothing.
    // The hit-test order is from top to bottom, so the first onTap event received
    // is for the visually topmost card at the tap location.
    if (_selectedCardIndex != null || _isTapProcessing) return;

    // Set the flag to true to prevent other onTap events from firing for this gesture.
    _isTapProcessing = true;

    setState(() {
      _selectedCardIndex = index;
      _initialCardStates = {};

      for (int i = 0; i < cards.length; i++) {
        final stylingIndex = cards.length - 1 - i;
        _initialCardStates[i] = {
          'top': -10.0 * stylingIndex - (_dragDelta * stylingIndex * 40),
          'scale':
              1 - (stylingIndex * 0.05) + (_dragDelta * stylingIndex * 0.01),
          'rotationX':
              pi / 4 * _dragDelta * (1 - (stylingIndex / cards.length)),
        };
      }
    });

    _selectionController.forward().whenComplete(() {
      // Reset the flag when the selection animation is complete.
      _isTapProcessing = false;
    });
  }

  void _resetSelection() {
    _selectionController.reverse().then((_) {
      setState(() {
        _selectedCardIndex = null;
        _initialCardStates = {};
        _isTapProcessing = false; // Also reset flag here
      });
    });
  }

  // --- End of changes ---

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    if (_selectedCardIndex != null) return;

    setState(() {
      _dragDelta += details.delta.dy / 200;
      _dragDelta = _dragDelta.clamp(0.0, 1.0);

      _verticalOffset += details.delta.dy;
      _verticalOffset = _verticalOffset.clamp(0.0, 300.0);
    });
  }

  @override
  void dispose() {
    _selectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenPadding = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: _selectedCardIndex != null
          ? FloatingActionButton(
              onPressed: _resetSelection,
              backgroundColor: Colors.black,
              child: const Icon(Icons.arrow_back, color: Colors.white),
            )
          : null,
      body: Center(
        child: GestureDetector(
          onVerticalDragUpdate: _onVerticalDragUpdate,
          child: AnimatedBuilder(
            animation: _selectionController,
            builder: (context, child) {
              final selectionValue = CurveTween(
                curve: Curves.easeOut,
              ).transform(_selectionController.value);

              return Transform.translate(
                offset: Offset(0, _verticalOffset),
                child: SizedBox(
                  height: 500,
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: List.generate(cards.length, (index) {
                      final stylingIndex = cards.length - 1 - index;
                      final isSelectedCard = _selectedCardIndex == index;

                      double topOffset =
                          -10.0 * stylingIndex -
                          (_dragDelta * stylingIndex * 40);
                      double scale =
                          1 -
                          (stylingIndex * 0.05) +
                          (_dragDelta * stylingIndex * 0.01);
                      double rotationX =
                          pi /
                          4 *
                          _dragDelta *
                          (1 - (stylingIndex / cards.length));
                      double opacity = 1.0;

                      if (_selectedCardIndex != null) {
                        final initialTop = _initialCardStates[index]!['top']!;
                        final initialScale =
                            _initialCardStates[index]!['scale']!;
                        final initialRotation =
                            _initialCardStates[index]!['rotationX']!;

                        if (isSelectedCard) {
                          final targetTop =
                              screenPadding.top - _verticalOffset + 20;
                          topOffset = lerpDouble(
                            initialTop,
                            targetTop,
                            selectionValue,
                          )!;
                          scale = lerpDouble(
                            initialScale,
                            1.05,
                            selectionValue,
                          )!;
                          rotationX = lerpDouble(
                            initialRotation,
                            0.0,
                            selectionValue,
                          )!;
                        } else {
                          opacity = 1.0 - selectionValue;
                        }
                      }

                      return Positioned(
                        top: topOffset,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(
                          // Now, we only ignore pointers on non-selected cards AFTER a selection has been made.
                          ignoring:
                              _selectedCardIndex != null && !isSelectedCard,
                          child: Opacity(
                            opacity: opacity,
                            child: GestureDetector(
                              // This allows taps to pass through to cards underneath.
                              behavior: HitTestBehavior.translucent,
                              onTap: () {
                                print('Card tapped: $index');
                                _onCardTapped(index);
                              },
                              child: Transform(
                                alignment: Alignment.topCenter,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.001)
                                  ..rotateX(rotationX),
                                child: Transform.scale(
                                  scale: scale,
                                  alignment: Alignment.topCenter,
                                  child: CreditCardWidget(
                                    cardNumber: cards[index]["cardNumber"],
                                    cardHolder: cards[index]["cardHolder"],
                                    expiryDate: cards[index]["expiry"],
                                    gradientColors: List<Color>.from(
                                      cards[index]["gradient"],
                                    ),
                                    logo: cards[index]["logo"],
                                    bgImage: cards[index]["bgImage"],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class CreditCardWidget extends StatelessWidget {
  final String cardNumber;
  final String cardHolder;
  final String expiryDate;
  final List<Color> gradientColors;
  final String logo;
  final String bgImage;
  const CreditCardWidget({
    super.key,
    required this.cardNumber,
    required this.cardHolder,
    required this.expiryDate,
    required this.gradientColors,
    required this.logo,
    required this.bgImage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(bgImage),
          opacity: 0.8,
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 20,
            spreadRadius: -5,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.25),
                    Colors.transparent,
                    Colors.white.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: 40,
                      width: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFE0E0E0),
                            Color(0xFFBDBDBD),
                            Color(0xFF9E9E9E),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 3,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/images/Unknown-1-removebg-preview.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Image.asset(
                      logo,
                      height: 20,
                      fit: BoxFit.cover,
                      color: Colors.white70,
                    ),
                  ],
                ),
                const SizedBox(height: 35),
                Text(
                  cardNumber,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    letterSpacing: 2.5,
                    fontFamily: 'CourierPrime',
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'VALID THRU',
                          style: TextStyle(color: Colors.white54, fontSize: 10),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          expiryDate,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          cardHolder.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Image.asset(
                          'assets/images/images-removebg-preview.png',
                          height: 40,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
