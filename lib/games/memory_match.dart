import 'dart:async';
import 'package:flutter/material.dart';

class MemoryMatchGame extends StatefulWidget {
  const MemoryMatchGame({super.key});

  @override
  State<MemoryMatchGame> createState() => _MemoryMatchGameState();
}

class _MemoryMatchGameState extends State<MemoryMatchGame> {
  // 16 cards (8 pairs)
  final List<String> cardSymbols = [
    '🍎', '🍎',
    '🍌', '🍌',
    '🍇', '🍇',
    '🍒', '🍒',
    '🍉', '🍉',
    '🥝', '🥝',
    '🍓', '🍓',
    '🍍', '🍍',
  ];

  List<String> shuffledCards = [];
  List<bool> cardFlips = [];
  List<bool> cardMatches = [];

  int? firstSelectedIndex;
  bool isBusy = false;
  int moves = 0;
  int pairsFound = 0;
  bool isCompleted = false;

  @override
  void initState() {
    super.initState();
    resetGame();
  }

  void resetGame() {
    setState(() {
      shuffledCards = List.from(cardSymbols)..shuffle();
      cardFlips = List.filled(16, false);
      cardMatches = List.filled(16, false);
      firstSelectedIndex = null;
      isBusy = false;
      moves = 0;
      pairsFound = 0;
      isCompleted = false;
    });
  }

  void cardTapped(int index) {
    if (isBusy || cardFlips[index] || cardMatches[index]) return;

    setState(() {
      cardFlips[index] = true;
    });

    if (firstSelectedIndex == null) {
      // First card clicked
      firstSelectedIndex = index;
    } else {
      // Second card clicked
      moves++;
      int firstIndex = firstSelectedIndex!;
      firstSelectedIndex = null;

      if (shuffledCards[firstIndex] == shuffledCards[index]) {
        // Match!
        setState(() {
          cardMatches[firstIndex] = true;
          cardMatches[index] = true;
          pairsFound++;
          if (pairsFound == 8) {
            isCompleted = true;
          }
        });
      } else {
        // Not a match, flip back
        isBusy = true;
        Timer(const Duration(milliseconds: 800), () {
          setState(() {
            cardFlips[firstIndex] = false;
            cardFlips[index] = false;
            isBusy = false;
          });
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Memory Match', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Restart Game',
            onPressed: resetGame,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 15),
            // Statistics Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statTile('Moves', '$moves', Colors.blueAccent),
                  _statTile('Pairs Found', '$pairsFound / 8', Colors.greenAccent),
                ],
              ),
            ),
            const SizedBox(height: 25),
            // Card Grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: GridView.builder(
                  itemCount: 16,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    bool isRevealed = cardFlips[index] || cardMatches[index];
                    return GestureDetector(
                      onTap: () => cardTapped(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          color: isRevealed
                              ? const Color(0xFF1E1E1E)
                              : Colors.deepPurple,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: cardMatches[index]
                                ? Colors.green
                                : (isRevealed ? Colors.deepPurple : Colors.deepPurpleAccent),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(2, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            isRevealed ? shuffledCards[index] : '❓',
                            style: const TextStyle(fontSize: 32),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Play Again / Win Message
            Padding(
              padding: const EdgeInsets.only(bottom: 40.0),
              child: Column(
                children: [
                  if (isCompleted) ...[
                    const Text(
                      'Well Done! You matched all!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton.icon(
                      onPressed: resetGame,
                      icon: const Icon(Icons.replay),
                      label: const Text('Play Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ] else ...[
                    const Text(
                      'Match all the matching fruit cards!',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statTile(String label, String value, Color color) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C2C2C), width: 1.5),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 5),
          Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
