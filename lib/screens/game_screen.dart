import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/game_state.dart';
import 'package:flutter_application_1/widgets/number_pad.dart';
import 'package:flutter_application_1/widgets/sudoku_board.dart';
import 'package:provider/provider.dart';

class GameScreen extends StatefulWidget {
  final String difficulty;

  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GameState>().newGame(widget.difficulty);
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        context.read<GameState>().tick();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _showResultDialog(BuildContext context, bool won) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(won ? 'You Won!' : 'Game Over'),
        content: Text(
          won
              ? 'Congratulations! You solved the puzzle.'
              : 'No mistakes left. Better luck next time!',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Home'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<GameState>().newGame(widget.difficulty);
            },
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final title = _capitalize(game.difficulty);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if ((game.won || game.gameOver) &&
          ModalRoute.of(context)?.isCurrent == true) {
        _showResultDialog(context, game.won);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2EAFF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  game.timerString,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E4DB7),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEFF3FF), Color(0xFFF8FAFF)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                child: Column(
                  children: [
                    _StatusBar(
                      mistakesLeft: game.mistakesLeft,
                      hintsLeft: game.hintsLeft,
                    ),
                    const SizedBox(height: 12),
                    const SudokuBoard(),
                    const SizedBox(height: 14),
                    const _ActionRow(),
                    const SizedBox(height: 12),
                    const NumberPad(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _capitalize(String s) {
    if (s.isEmpty) {
      return s;
    }
    return s[0].toUpperCase() + s.substring(1);
  }
}

class _StatusBar extends StatelessWidget {
  final int mistakesLeft;
  final int hintsLeft;

  const _StatusBar({required this.hintsLeft, required this.mistakesLeft});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD7E1FA)),
      ),
      child: Row(
        children: [
          Row(
            children: List.generate(
              3,
              (i) => Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(
                  Icons.favorite,
                  size: 19,
                  color: i < mistakesLeft
                      ? const Color(0xFFE65353)
                      : const Color(0xFFD5DBE9),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('Mistakes ${3 - mistakesLeft}/3'),
          const Spacer(),
          const Icon(
            Icons.lightbulb_rounded,
            size: 18,
            color: Color(0xFF1E4DB7),
          ),
          const SizedBox(width: 4),
          Text('Hints $hintsLeft'),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow();

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ActionButton(
          icon: Icons.undo_rounded,
          label: 'Undo',
          onTap: game.undo,
        ),
        _ActionButton(
          icon: Icons.backspace_outlined,
          label: 'Erase',
          onTap: game.erase,
        ),
        _ActionButton(
          icon: game.notesMode
              ? Icons.edit_note_rounded
              : Icons.edit_note_outlined,
          label: 'Notes',
          active: game.notesMode,
          onTap: game.toggleNotesMode,
        ),
        _ActionButton(
          icon: Icons.lightbulb_outline_rounded,
          label: 'Hint',
          countText: '${game.hintsLeft}',
          onTap: game.hintsLeft > 0 ? game.hint : () {},
          disabled: game.hintsLeft <= 0,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? countText;
  final VoidCallback onTap;
  final bool active;
  final bool disabled;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.countText,
    this.active = false,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final foregroundColor = disabled
        ? const Color(0xFFA4AEC8)
        : active
        ? const Color(0xFF1E4DB7)
        : const Color(0xFF344A7B);

    final backgroundColor = disabled
        ? const Color(0xFFE9EDF8)
        : active
        ? const Color(0xFFDDE8FF)
        : Colors.white;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: InkWell(
          onTap: disabled ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD7E1FA)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: foregroundColor, size: 22),
                const SizedBox(height: 4),
                Text(
                  countText == null ? label : '$label $countText',
                  style: TextStyle(
                    fontSize: 11,
                    color: foregroundColor,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
