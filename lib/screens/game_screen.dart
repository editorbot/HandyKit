import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

enum GameMode { single, two }
enum Player { X, O }

class GameStats {
  int singlePlayerWins;
  int singlePlayerLosses;
  int singlePlayerDraws;
  int twoPlayerXWins;
  int twoPlayerOWins;
  int twoPlayerDraws;

  GameStats({
    this.singlePlayerWins = 0,
    this.singlePlayerLosses = 0,
    this.singlePlayerDraws = 0,
    this.twoPlayerXWins = 0,
    this.twoPlayerOWins = 0,
    this.twoPlayerDraws = 0,
  });

  Map<String, dynamic> toJson() => {
    'singlePlayerWins': singlePlayerWins,
    'singlePlayerLosses': singlePlayerLosses,
    'singlePlayerDraws': singlePlayerDraws,
    'twoPlayerXWins': twoPlayerXWins,
    'twoPlayerOWins': twoPlayerOWins,
    'twoPlayerDraws': twoPlayerDraws,
  };

  factory GameStats.fromJson(Map<String, dynamic> json) => GameStats(
    singlePlayerWins: json['singlePlayerWins'] ?? 0,
    singlePlayerLosses: json['singlePlayerLosses'] ?? 0,
    singlePlayerDraws: json['singlePlayerDraws'] ?? 0,
    twoPlayerXWins: json['twoPlayerXWins'] ?? 0,
    twoPlayerOWins: json['twoPlayerOWins'] ?? 0,
    twoPlayerDraws: json['twoPlayerDraws'] ?? 0,
  );
}

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<Player?> _board = List.filled(9, null);
  Player _currentPlayer = Player.X;
  String? _winner;
  GameMode? _gameMode;
  GameStats _stats = GameStats();
  bool _showStats = false;
  bool _isAiThinking = false;

  static const String _gameStatsKey = 'handykit_game_stats';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    final statsJson = prefs.getString(_gameStatsKey);
    if (statsJson != null) {
      setState(() {
        _stats = GameStats.fromJson(json.decode(statsJson));
      });
    }
  }

  Future<void> _saveStats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_gameStatsKey, json.encode(_stats.toJson()));
  }

  String? _checkWinner(List<Player?> board) {
    final winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // columns
      [0, 4, 8], [2, 4, 6], // diagonals
    ];

    for (final pattern in winPatterns) {
      final a = board[pattern[0]];
      final b = board[pattern[1]];
      final c = board[pattern[2]];
      if (a != null && a == b && a == c) {
        return a == Player.X ? 'X' : 'O';
      }
    }

    if (board.every((cell) => cell != null)) {
      return 'draw';
    }

    return null;
  }

  int _minimax(List<Player?> board, int depth, bool isMaximizing) {
    final result = _checkWinner(board);
    if (result == 'O') return 10 - depth;
    if (result == 'X') return depth - 10;
    if (result == 'draw') return 0;

    if (isMaximizing) {
      int bestScore = -999999;
      for (int i = 0; i < 9; i++) {
        if (board[i] == null) {
          board[i] = Player.O;
          final score = _minimax(board, depth + 1, false);
          board[i] = null;
          bestScore = score > bestScore ? score : bestScore;
        }
      }
      return bestScore;
    } else {
      int bestScore = 999999;
      for (int i = 0; i < 9; i++) {
        if (board[i] == null) {
          board[i] = Player.X;
          final score = _minimax(board, depth + 1, true);
          board[i] = null;
          bestScore = score < bestScore ? score : bestScore;
        }
      }
      return bestScore;
    }
  }

  Future<void> _aiMove() async {
    setState(() {
      _isAiThinking = true;
    });

    await Future.delayed(const Duration(milliseconds: 500));

    final newBoard = List<Player?>.from(_board);
    int bestScore = -999999;
    int bestMove = -1;

    for (int i = 0; i < 9; i++) {
      if (newBoard[i] == null) {
        newBoard[i] = Player.O;
        final score = _minimax(newBoard, 0, false);
        newBoard[i] = null;
        if (score > bestScore) {
          bestScore = score;
          bestMove = i;
        }
      }
    }

    if (bestMove != -1) {
      _handleMove(bestMove);
    }

    setState(() {
      _isAiThinking = false;
    });
  }

  void _handleMove(int index) {
    if (_board[index] != null || _winner != null || _isAiThinking) return;

    setState(() {
      _board[index] = _currentPlayer;
    });

    final result = _checkWinner(_board);
    if (result != null) {
      setState(() {
        _winner = result;
      });
      _updateStats(result);
    } else {
      setState(() {
        _currentPlayer = _currentPlayer == Player.X ? Player.O : Player.X;
      });

      if (_gameMode == GameMode.single && _currentPlayer == Player.O) {
        _aiMove();
      }
    }
  }

  void _updateStats(String result) {
    setState(() {
      if (_gameMode == GameMode.single) {
        if (result == 'X') {
          _stats.singlePlayerWins++;
        } else if (result == 'O') {
          _stats.singlePlayerLosses++;
        } else {
          _stats.singlePlayerDraws++;
        }
      } else if (_gameMode == GameMode.two) {
        if (result == 'X') {
          _stats.twoPlayerXWins++;
        } else if (result == 'O') {
          _stats.twoPlayerOWins++;
        } else {
          _stats.twoPlayerDraws++;
        }
      }
    });
    _saveStats();
  }

  void _resetGame() {
    setState(() {
      _board = List.filled(9, null);
      _currentPlayer = Player.X;
      _winner = null;
      _isAiThinking = false;
    });
  }

  void _resetStats() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Statistics'),
        content: const Text('Are you sure you want to reset all game statistics?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _stats = GameStats();
              });
              _saveStats();
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (_gameMode == null) _buildModeSelection() else _buildGame(),
        if (_showStats) _buildStatsModal(),
      ],
    );
  }

  Widget _buildStatsModal() {
    return GestureDetector(
      onTap: () => setState(() => _showStats = false),
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Game Statistics',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 15),
                        child: Expanded(
                          child: IconButton(
                            icon: const Icon(Icons.close, size: 28),
                            onPressed: () => setState(() => _showStats = false),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Single Player',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4A90E2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildStatRow('Wins:', _stats.singlePlayerWins),
                  _buildStatRow('Losses:', _stats.singlePlayerLosses),
                  _buildStatRow('Draws:', _stats.singlePlayerDraws),
                  const SizedBox(height: 24),
                  const Text(
                    'Two Players',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4A90E2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildStatRow('Player X Wins:', _stats.twoPlayerXWins),
                  _buildStatRow('Player O Wins:', _stats.twoPlayerOWins),
                  _buildStatRow('Draws:', _stats.twoPlayerDraws),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _resetStats,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B6B),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size(double.infinity, 0),
                    ),
                    child: const Text(
                      'Reset Statistics',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, int value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFe0e0e0), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF666666),
            ),
          ),
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeSelection() {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a1a2e),
              Color(0xFF16213e),
              Color(0xFF0f3460),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      'Tic-Tac-Toe',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.bar_chart, color: Color(0xFFFFD700), size: 28),
                      onPressed: () => setState(() => _showStats = true),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Choose Game Mode',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      _buildModeButton(
                        icon: Icons.smart_toy,
                        title: 'Single Player',
                        subtitle: 'Play against AI',
                        onTap: () => setState(() => _gameMode = GameMode.single),
                      ),
                      const SizedBox(height: 20),
                      _buildModeButton(
                        icon: Icons.people,
                        title: 'Two Players',
                        subtitle: 'Play with a friend',
                        onTap: () => setState(() => _gameMode = GameMode.two),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Icon(icon, size: 60, color: Colors.white),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGame() {
    final screenWidth = MediaQuery.of(context).size.width;
    final cellSize = (screenWidth - 80) / 4;

    return Scaffold(
      body: Expanded(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1a1a2e),
                Color(0xFF16213e),
                Color(0xFF0f3460),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                        onPressed: () => setState(() {
                          _gameMode = null;
                          _resetGame();
                        }),
                      ),
                      Text(
                        _gameMode == GameMode.single ? 'vs AI' : '2 Players',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.bar_chart, color: Color(0xFFFFD700), size: 28),
                        onPressed: () => setState(() => _showStats = true),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Status
                      Container(
                        margin: const EdgeInsets.only(bottom: 32),
                        child: _winner != null
                            ? Text(
                          _winner == 'draw' ? "It's a Draw!" : 'Player $_winner Wins!',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFFD700),
                          ),
                        )
                            : Text(
                          'Current Player: ${_currentPlayer.name}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      // Board
                      Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: List.generate(3, (row) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(3, (col) {
                                final index = row * 3 + col;
                                return _buildCell(index, cellSize);
                              }),
                            );
                          }),
                        ),
                      ),
                      // New Game Button
                      Container(
                        margin: const EdgeInsets.only(top: 32),
                        child: ElevatedButton.icon(
                          onPressed: _resetGame,
                          icon: const Icon(Icons.refresh, size: 24),
                          label: const Text(
                            'New Game',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4A90E2),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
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
    );
  }

  Widget _buildCell(int index, double size) {
    final player = _board[index];
    return GestureDetector(
      onTap: () => _handleMove(index),
      child: Container(
        width: size,
        height: size,
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: player == Player.X
              ? Icon(Icons.close, size: size * 0.6, color: const Color(0xFFFF6B6B))
              : player == Player.O
              ? Icon(Icons.circle_outlined, size: size * 0.6, color: const Color(0xFF4A90E2))
              : null,
        ),
      ),
    );
  }
}