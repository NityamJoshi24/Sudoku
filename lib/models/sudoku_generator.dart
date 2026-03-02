import 'dart:math';

class SudokuGenerator {
  static final _rng = Random();

  static List<List<int>> _emptyBoard() =>
      List.generate(9, (_) => List.filled(9, 0));

  static bool _isValid(List<List<int>> board, int row, int col, int num) {
    if (board[row].contains(num)) return false;

    for (int r = 0; r < 9; r++) {
      if (board[r][col] == num) return false;
    }

    int br = (row ~/ 3) * 3;
    int bc = (col ~/ 3) * 3;

    for (int r = br; r < br + 3; r++) {
      for (int c = bc; c < bc + 3; c++) {
        if (board[r][c] == num) return false;
      }
    }
    return true;
  }


  static bool _solve(List<List<int>> board, {bool shuffle = false}) {
    for(int row = 0; row < 9; row++) {
      for(int col = 0; col < 9; col++) {
        if(board[row][col] == 0) {
          List<int> nums = List.generate(9, (i) => i + 1);
          if(shuffle) nums.shuffle(_rng);


          for(int num in nums) {
            if(_isValid(board, row, col, num)) {
              board[row][col] = num;
              if(_solve(board, shuffle: shuffle)) return true;
              board[row][col] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  static List<List<int>> copyBoard(List<List<int>> board) => board.map((row) => List<int>.from(row)).toList();

  static int _cellsToRemove(String difficulty) {
    switch(difficulty) {
      case 'easy': return 36;
      case 'medium': return 46;
      case 'hard': return 54;
      default: return 36;
    }
  }

  static Map<String, List<List<int>>> generate(String difficulty) {
    final solution = _emptyBoard();
    _solve(solution, shuffle: true);

    final puzzle = copyBoard(solution);

    final cells = List.generate(81, (i) => i)..shuffle(_rng);
    int removed = 0;

    for(int idx in cells) {
      if(removed >= _cellsToRemove(difficulty)) break;

      int r = idx ~/ 9;
      int c = idx % 9;
      int backup = puzzle[r][c];
      puzzle[r][c] = 0;

      final test = copyBoard(puzzle);
      if(_solve(test)) {
        removed++;
      } else {
        puzzle[r][c] = backup;
      }
    }

    return {'puzzle': puzzle, 'solution': solution};
  }
}

