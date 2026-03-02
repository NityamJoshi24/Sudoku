import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/game_state.dart';
import 'package:provider/provider.dart';

class NumberPad extends StatelessWidget {
  const NumberPad({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(9, (i) {
        final num = i + 1;

        var placed = 0;
        for (var r = 0; r < 9; r++) {
          for (var c = 0; c < 9; c++) {
            if (game.board[r][c] == num && !game.errors[r][c]) {
              placed++;
            }
          }
        }

        final complete = placed >= 9;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: AspectRatio(
              aspectRatio: 0.76,
              child: TextButton(
                onPressed: complete ? null : () => game.inputNumber(num),
                style: TextButton.styleFrom(
                  backgroundColor: complete
                      ? const Color(0xFFE6ECFA)
                      : const Color(0xFFEAF0FF),
                  foregroundColor: complete
                      ? const Color(0xFF9AA4C4)
                      : const Color(0xFF1E4DB7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: complete
                          ? const Color(0xFFD8DFF1)
                          : const Color(0xFFD2DDF8),
                    ),
                  ),
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  '$num',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: complete
                        ? const Color(0xFF9AA4C4)
                        : const Color(0xFF1E4DB7),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
