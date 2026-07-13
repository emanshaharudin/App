import 'dart:math';
import 'package:flutter/material.dart';

class TicTacToeGame extends StatefulWidget {
  const TicTacToeGame({super.key});

  @override
  State<TicTacToeGame> createState() => _TicTacToeGameState();
}

class _TicTacToeGameState extends State<TicTacToeGame> {
  List<String> board = List.filled(9, '');
  bool isPlayerXTurn = true;
  bool isVsAI = true;
  String winner = '';
  List<int> winningLine = [];
  int scoreX = 0;
  int scoreO = 0;
  int draws = 0;

  void resetGame() {
    setState(() {
      board = List.filled(9, '');
      isPlayerXTurn = true;
      winner = '';
      winningLine = [];
    });
  }

  void resetScores() {
    setState(() {
      scoreX = 0;
      scoreO = 0;
      draws = 0;
      resetGame();
    });
  }

  bool checkWin(String player) {
    const winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
      [0, 4, 8], [2, 4, 6]             // Diagonals
    ];

    for (var pattern in winPatterns) {
      if (board[pattern[0]] == player &&
          board[pattern[1]] == player &&
          board[pattern[2]] == player) {
        winningLine = pattern;
        return true;
      }
    }
    return false;
  }

  bool isBoardFull() {
    return !board.contains('');
  }

  void makeMove(int index) {
    if (board[index] != '' || winner != '') return;

    setState(() {
      String currentPlayer = isPlayerXTurn ? 'X' : 'O';
      board[index] = currentPlayer;

      if (checkWin(currentPlayer)) {
        winner = currentPlayer;
        if (winner == 'X') {
          scoreX++;
        } else {
          scoreO++;
        }
      } else if (isBoardFull()) {
        winner = 'Draw';
        draws++;
      } else {
        isPlayerXTurn = !isPlayerXTurn;
        if (isVsAI && !isPlayerXTurn) {
          // Trigger AI move
          Future.delayed(const Duration(milliseconds: 400), makeAIMove);
        }
      }
    });
  }

  void makeAIMove() {
    if (winner != '' || isBoardFull()) return;

    // AI logic: minimax or simple block/win heuristic
    int bestMove = findBestMove();
    if (bestMove != -1) {
      setState(() {
        board[bestMove] = 'O';
        if (checkWin('O')) {
          winner = 'O';
          scoreO++;
        } else if (isBoardFull()) {
          winner = 'Draw';
          draws++;
        } else {
          isPlayerXTurn = true;
        }
      });
    }
  }

  int findBestMove() {
    // 1. Try to win
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = 'O';
        bool wins = checkWin('O');
        board[i] = '';
        winningLine = []; // reset win line calculated during virtual check
        if (wins) return i;
      }
    }

    // 2. Try to block X
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = 'X';
        bool wins = checkWin('X');
        board[i] = '';
        winningLine = [];
        if (wins) return i;
      }
    }

    // 3. Take center if free
    if (board[4] == '') return 4;

    // 4. Take corners
    List<int> corners = [0, 2, 6, 8];
    List<int> availableCorners = corners.where((c) => board[c] == '').toList();
    if (availableCorners.isNotEmpty) {
      return availableCorners[Random().nextInt(availableCorners.length)];
    }

    // 5. Take whatever is left
    List<int> emptyIndices = [];
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') emptyIndices.add(i);
    }
    if (emptyIndices.isNotEmpty) {
      return emptyIndices[Random().nextInt(emptyIndices.length)];
    }

    return -1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Tic-Tac-Toe', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset Scores',
            onPressed: resetScores,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 15),
            // Game Mode Switcher
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('Vs AI', style: TextStyle(color: Colors.white)),
                  selected: isVsAI,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: const Color(0xFF2C2C2C),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        isVsAI = true;
                        resetGame();
                      });
                    }
                  },
                ),
                const SizedBox(width: 15),
                ChoiceChip(
                  label: const Text('2 Players', style: TextStyle(color: Colors.white)),
                  selected: !isVsAI,
                  selectedColor: Colors.deepPurple,
                  backgroundColor: const Color(0xFF2C2C2C),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        isVsAI = false;
                        resetGame();
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Score Board
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _scoreTile('Player X', scoreX, Colors.blueAccent, isPlayerXTurn && winner == ''),
                  _scoreTile('Draws', draws, Colors.grey, false),
                  _scoreTile(isVsAI ? 'Smart AI' : 'Player O', scoreO, Colors.redAccent, !isPlayerXTurn && winner == ''),
                ],
              ),
            ),
            const SizedBox(height: 30),
            // Game Board
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 9,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemBuilder: (context, index) {
                        bool isWinningCell = winningLine.contains(index);
                        return GestureDetector(
                          onTap: () => makeMove(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            decoration: BoxDecoration(
                              color: isWinningCell
                                  ? Colors.deepPurple.withOpacity(0.4)
                                  : const Color(0xFF1E1E1E),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: isWinningCell
                                    ? Colors.deepPurple
                                    : const Color(0xFF2C2C2C),
                                width: 2,
                              ),
                              boxShadow: [
                                if (isWinningCell)
                                  BoxShadow(
                                    color: Colors.deepPurple.withOpacity(0.5),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                board[index],
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: board[index] == 'X'
                                      ? Colors.blueAccent
                                      : Colors.redAccent,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            // Status & Action button
            Padding(
              padding: const EdgeInsets.only(bottom: 30.0),
              child: Column(
                children: [
                  if (winner != '') ...[
                    Text(
                      winner == 'Draw'
                          ? "It's a Draw!"
                          : "Winner: $winner!",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton.icon(
                      onPressed: resetGame,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Play Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                    ),
                  ] else ...[
                    Text(
                      isPlayerXTurn ? "Player X's Turn" : "${isVsAI ? 'AI' : 'Player O'}'s Turn",
                      style: const TextStyle(
                        fontSize: 20,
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

  Widget _scoreTile(String title, int score, Color color, bool isActive) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? color : const Color(0xFF2C2C2C),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(color: isActive ? color : Colors.white70, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text('$score', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }
}
