import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/game_state.dart';
import 'package:provider/provider.dart';

class SudokuCell extends StatelessWidget {
  final int row;
  final int col;

  const SudokuCell({super.key, required this.col, required this.row});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final value = game.board[row][col];
    final isGiven = game.given[row][col];
    final isError = game.errors[row][col];
    final isSelected = game.selRow == row && game.selCol == col;
    final isRelated = game.isRelated(row, col);
    final isHighlighted =
        game.selectedValue != 0 && value == game.selectedValue;
    final cellNotes = game.notes[row][col];

    Color bgColor;
    if (isSelected) {
      bgColor = const Color(0xFFBFD3FF);
    } else if (isError) {
      bgColor = const Color(0xFFFFD9DC);
    } else if (isHighlighted) {
      bgColor = const Color(0xFFDDE8FF);
    } else if (isRelated) {
      bgColor = const Color(0xFFEEF3FF);
    } else {
      bgColor = Colors.white;
    }

    final border = Border(
      top: BorderSide(
        width: row % 3 == 0 ? 1.6 : 0.45,
        color: const Color(0xFF40558A),
      ),
      left: BorderSide(
        width: col % 3 == 0 ? 1.6 : 0.45,
        color: const Color(0xFF40558A),
      ),
      bottom: BorderSide(
        width: row == 8 ? 1.6 : 0.45,
        color: const Color(0xFF40558A),
      ),
      right: BorderSide(
        width: col == 8 ? 1.6 : 0.45,
        color: const Color(0xFF40558A),
      ),
    );

    Widget content;
    if (value != 0) {
      content = Center(
        child: Text(
          '$value',
          style: TextStyle(
            fontSize: 22,
            fontWeight: isGiven ? FontWeight.w700 : FontWeight.w600,
            color: isError
                ? const Color(0xFFBF2C2C)
                : isGiven
                ? const Color(0xFF1E2A4F)
                : const Color(0xFF1E4DB7),
          ),
        ),
      );
    } else if (cellNotes.isNotEmpty) {
      content = _NotesGrid(notes: cellNotes);
    } else {
      content = const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () => context.read<GameState>().selectCell(row, col),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        decoration: BoxDecoration(color: bgColor, border: border),
        child: content,
      ),
    );
  }
}

class _NotesGrid extends StatelessWidget {
  final Set<int> notes;

  const _NotesGrid({required this.notes});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(1.5),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: List.generate(9, (i) {
          final num = i + 1;
          return Center(
            child: Text(
              notes.contains(num) ? '$num' : '',
              style: const TextStyle(
                fontSize: 8,
                color: Color(0xFF51618D),
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }),
      ),
    );
  }
}
