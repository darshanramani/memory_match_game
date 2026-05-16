import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MemoryMatchApp());
}

class MemoryMatchApp extends StatelessWidget {
  const MemoryMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memory Match Game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xfff7f4ff),
      ),
      home: const MemoryGameScreen(),
    );
  }
}

class MemoryCard {
  final int id;
  final String value;
  bool isFlipped;
  bool isMatched;

  MemoryCard({
    required this.id,
    required this.value,
    this.isFlipped = false,
    this.isMatched = false,
  });
}

class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key});

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  final List<String> _icons = [
    '🐶',
    '🐱',
    '🦊',
    '🐼',
    '🐸',
    '🦁',
    '🐵',
    '🐰',
  ];

  late List<MemoryCard> _cards;

  int? _firstSelectedIndex;
  int? _secondSelectedIndex;

  int _moves = 0;
  int _matches = 0;
  int _seconds = 0;
  int _score = 0;

  bool _canTap = true;
  Timer? _timer;
  bool _timerStarted = false;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    final List<String> gameValues = [..._icons, ..._icons];
    gameValues.shuffle(Random());

    _cards = List.generate(
      gameValues.length,
      (index) => MemoryCard(
        id: index,
        value: gameValues[index],
      ),
    );

    _firstSelectedIndex = null;
    _secondSelectedIndex = null;
    _moves = 0;
    _matches = 0;
    _seconds = 0;
    _score = 0;
    _canTap = true;
    _timerStarted = false;

    _timer?.cancel();

    setState(() {});
  }

  void _startTimer() {
    if (_timerStarted) return;

    _timerStarted = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _seconds++;
      });
    });
  }

  void _onCardTap(int index) {
    if (!_canTap) return;
    if (_cards[index].isFlipped || _cards[index].isMatched) return;

    _startTimer();

    setState(() {
      _cards[index].isFlipped = true;
    });

    if (_firstSelectedIndex == null) {
      _firstSelectedIndex = index;
    } else {
      _secondSelectedIndex = index;
      _moves++;
      _canTap = false;

      _checkMatch();
    }
  }

  void _checkMatch() {
    final firstCard = _cards[_firstSelectedIndex!];
    final secondCard = _cards[_secondSelectedIndex!];

    if (firstCard.value == secondCard.value) {
      setState(() {
        firstCard.isMatched = true;
        secondCard.isMatched = true;
        _matches++;
        _score += 10;
        _resetSelection();
      });

      if (_matches == _icons.length) {
        _gameCompleted();
      }
    } else {
      Future.delayed(const Duration(milliseconds: 800), () {
        setState(() {
          firstCard.isFlipped = false;
          secondCard.isFlipped = false;
          if (_score > 0) {
            _score -= 1;
          }
          _resetSelection();
        });
      });
    }
  }

  void _resetSelection() {
    _firstSelectedIndex = null;
    _secondSelectedIndex = null;
    _canTap = true;
  }

  void _gameCompleted() {
    _timer?.cancel();

    Future.delayed(const Duration(milliseconds: 400), () {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Congratulations!',
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'You matched all pairs successfully.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text('Moves: $_moves'),
                Text('Time: ${_formatTime(_seconds)}'),
                Text('Score: $_score'),
              ],
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  _startNewGame();
                },
                child: const Text('Play Again'),
              ),
            ],
          );
        },
      );
    });
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;

    final minuteText = minutes.toString().padLeft(2, '0');
    final secondText = seconds.toString().padLeft(2, '0');

    return '$minuteText:$secondText';
  }

  int _getCrossAxisCount(double width) {
    if (width >= 900) {
      return 4;
    } else if (width >= 600) {
      return 4;
    } else {
      return 4;
    }
  }

  double _getCardSpacing(double width) {
    if (width >= 700) {
      return 16;
    }
    return 10;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completedPairs = '$_matches/${_icons.length}';

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final cardSpacing = _getCardSpacing(width);

            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xfff7f4ff),
                    Color(0xfffff7e8),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 12),
                        _buildStatusBar(completedPairs),
                        const SizedBox(height: 16),
                        Expanded(
                          child: GridView.builder(
                            itemCount: _cards.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: _getCrossAxisCount(width),
                              crossAxisSpacing: cardSpacing,
                              mainAxisSpacing: cardSpacing,
                            ),
                            itemBuilder: (context, index) {
                              return _buildMemoryCard(index);
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _startNewGame,
                            icon: const Icon(Icons.restart_alt),
                            label: const Text('Restart Game'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.deepPurple,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Column(
        children: [
          Text(
            'Memory Match',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Find all matching card pairs',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBar(String completedPairs) {
    return Row(
      children: [
        Expanded(
          child: _buildInfoBox(
            title: 'Moves',
            value: '$_moves',
            icon: Icons.touch_app,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildInfoBox(
            title: 'Time',
            value: _formatTime(_seconds),
            icon: Icons.timer,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildInfoBox(
            title: 'Pairs',
            value: completedPairs,
            icon: Icons.favorite,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoBox({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.deepPurple.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: Colors.deepPurple,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemoryCard(int index) {
    final card = _cards[index];
    final showFront = card.isFlipped || card.isMatched;

    return GestureDetector(
      onTap: () => _onCardTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: showFront ? Colors.white : _cardBackColor(index),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: showFront
                ? Colors.deepPurple.withOpacity(0.25)
                : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: showFront
              ? Center(
                  key: ValueKey('front-$index'),
                  child: Text(
                    card.value,
                    style: const TextStyle(fontSize: 42),
                  ),
                )
              : const Center(
                  key: ValueKey('back'),
                  child: Text(
                    '?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Color _cardBackColor(int index) {
    final colors = [
      Colors.deepPurple,
      Colors.orange,
      Colors.pink,
      Colors.teal,
      Colors.indigo,
      Colors.green,
      Colors.redAccent,
      Colors.blue,
    ];

    return colors[index % colors.length];
  }
}