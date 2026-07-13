import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

enum Direction { up, down, left, right }

class SnakeGame extends StatefulWidget {
  const SnakeGame({super.key});

  @override
  State<SnakeGame> createState() => _SnakeGameState();
}

class _SnakeGameState extends State<SnakeGame> {
  static const int rowCount = 20;
  static const int columnCount = 15;

  List<int> snake = [45, 44, 43];
  int food = 70;
  Direction direction = Direction.right;
  Timer? timer;
  bool isPlaying = false;
  bool isPaused = false;
  int score = 0;
  int highScore = 0;
  int speedInMs = 250;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void startGame() {
    setState(() {
      snake = [45, 44, 43];
      direction = Direction.right;
      score = 0;
      isPlaying = true;
      isPaused = false;
      speedInMs = 250;
      generateFood();
    });

    timer?.cancel();
    timer = Timer.periodic(Duration(milliseconds: speedInMs), (Timer t) {
      updateGame();
    });
  }

  void generateFood() {
    final random = Random();
    while (true) {
      int nextFood = random.nextInt(rowCount * columnCount);
      if (!snake.contains(nextFood)) {
        setState(() {
          food = nextFood;
        });
        break;
      }
    }
  }

  void updateGame() {
    if (isPaused) return;

    setState(() {
      // Get the current head
      int head = snake.first;
      int nextHead = head;

      // Calculate coordinates
      int headRow = head ~/ columnCount;
      int headCol = head % columnCount;

      switch (direction) {
        case Direction.up:
          headRow--;
          break;
        case Direction.down:
          headRow++;
          break;
        case Direction.left:
          headCol--;
          break;
        case Direction.right:
          headCol++;
          break;
      }

      // Check boundary conditions or self-collisions
      if (headRow < 0 ||
          headRow >= rowCount ||
          headCol < 0 ||
          headCol >= columnCount ||
          snake.contains(headRow * columnCount + headCol)) {
        gameOver();
        return;
      }

      nextHead = headRow * columnCount + headCol;
      snake.insert(0, nextHead);

      // Check if food is eaten
      if (nextHead == food) {
        score += 10;
        if (score > highScore) {
          highScore = score;
        }
        generateFood();

        // Dynamically increase speed slightly up to a cap
        if (speedInMs > 100) {
          speedInMs -= 10;
          timer?.cancel();
          timer = Timer.periodic(Duration(milliseconds: speedInMs), (Timer t) {
            updateGame();
          });
        }
      } else {
        snake.removeLast();
      }
    });
  }

  void gameOver() {
    timer?.cancel();
    setState(() {
      isPlaying = false;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text(
            'Game Over!',
            style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 24),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Your Score: $score', style: const TextStyle(color: Colors.white, fontSize: 18)),
              const SizedBox(height: 10),
              Text('High Score: $highScore', style: const TextStyle(color: Colors.amber, fontSize: 18)),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Back to Lobby', style: TextStyle(color: Colors.grey)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
              child: const Text('Play Again', style: TextStyle(color: Colors.white)),
              onPressed: () {
                Navigator.of(context).pop();
                startGame();
              },
            ),
          ],
        );
      },
    );
  }

  void changeDirection(Direction newDirection) {
    // Prevent reverse motion
    if (direction == Direction.up && newDirection == Direction.down) return;
    if (direction == Direction.down && newDirection == Direction.up) return;
    if (direction == Direction.left && newDirection == Direction.right) return;
    if (direction == Direction.right && newDirection == Direction.left) return;

    direction = newDirection;
  }

  void togglePause() {
    setState(() {
      isPaused = !isPaused;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Snake Game', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          if (isPlaying)
            IconButton(
              icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
              onPressed: togglePause,
            )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Score Board
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _scoreBox('Score', score, Colors.blueAccent),
                  _scoreBox('High Score', highScore, Colors.amber),
                ],
              ),
            ),
            // Game Board Grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: columnCount / rowCount,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[800]!, width: 2),
                      ),
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: rowCount * columnCount,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columnCount,
                        ),
                        itemBuilder: (context, index) {
                          if (snake.first == index) {
                            // Snake Head
                            return Container(
                              margin: const EdgeInsets.all(1),
                              decoration: const BoxDecoration(
                                color: Colors.greenAccent,
                                shape: BoxShape.circle,
                              ),
                            );
                          } else if (snake.contains(index)) {
                            // Snake Body
                            return Container(
                              margin: const EdgeInsets.all(1.5),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          } else if (food == index) {
                            // Food
                            return Container(
                              margin: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: Colors.redAccent,
                                shape: BoxShape.circle,
                              ),
                            );
                          } else {
                            // Empty Cell
                            return Container(
                              margin: const EdgeInsets.all(1),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2C2C2C).withOpacity(0.3),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Controllers & Start Action
            if (!isPlaying)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: ElevatedButton.icon(
                  onPressed: startGame,
                  icon: const Icon(Icons.play_circle_fill, size: 28),
                  label: const Text('Start Game', style: TextStyle(fontSize: 20)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Column(
                  children: [
                    // D-Pad controller layout for smooth touch interaction
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: () => changeDirection(Direction.up),
                          icon: const Icon(Icons.keyboard_arrow_up, size: 40, color: Colors.white),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: () => changeDirection(Direction.left),
                          icon: const Icon(Icons.keyboard_arrow_left, size: 40, color: Colors.white),
                        ),
                        const SizedBox(width: 40),
                        IconButton(
                          onPressed: () => changeDirection(Direction.right),
                          icon: const Icon(Icons.keyboard_arrow_right, size: 40, color: Colors.white),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: () => changeDirection(Direction.down),
                          icon: const Icon(Icons.keyboard_arrow_down, size: 40, color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _scoreBox(String label, int scoreValue, Color color) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5), width: 1.5),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 5),
          Text('$scoreValue', style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
