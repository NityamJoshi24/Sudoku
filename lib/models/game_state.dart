import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/sudoku_generator.dart';

class _Move {
  final int row, col;
  final int prevValue;
  final int newValue;
  final Set<int> prevNotes;
  final bool wasNoteMove;

  _Move({
    required this.row,
    required this.col,
    required this.prevValue,
    required this.newValue,
    required this.prevNotes,
    required this.wasNoteMove,
  });
}

class GameState extends ChangeNotifier {
  late List<List<int>>      _board;
  late List<List<int>>      _solution;
  late List<List<bool>>     _given;    // ← bool, not int
  late List<List<bool>>     _errors;   // ← bool, not int
  late List<List<Set<int>>> _notes;    // ← Set<int>, not int

  int?   _selRow;
  int?   _selCol;
  String _difficulty    = 'easy';
  bool   _notesMode     = false;
  int    _hintsLeft     = 3;
  int    _mistakesLeft  = 3;
  bool   _gameOver      = false;
  bool   _won           = false;
  int    _seconds       = 0;

  final List<_Move> _history = [];

  // ── Getters ──────────────────────────────────────────
  List<List<int>>      get board        => _board;
  List<List<bool>>     get given        => _given;
  List<List<bool>>     get errors       => _errors;
  List<List<Set<int>>> get notes        => _notes;
  int?                 get selRow       => _selRow;
  int?                 get selCol       => _selCol;
  String               get difficulty   => _difficulty;
  bool                 get notesMode    => _notesMode;
  int                  get hintsLeft    => _hintsLeft;
  int                  get mistakesLeft => _mistakesLeft;
  bool                 get gameOver     => _gameOver;
  bool                 get won          => _won;
  int                  get seconds      => _seconds;

  String get timerString {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0'); // ← was ~/ 60, should be % 60
    return '$m:$s';
  }

  int get selectedValue {
    if (_selRow == null || _selCol == null) return 0;
    return _board[_selRow!][_selCol!];
  }

  bool isRelated(int row, int col) {
    if (_selRow == null || _selCol == null) return false;
    return row == _selRow ||
        col == _selCol ||
        (row ~/ 3 == _selRow! ~/ 3 && col ~/ 3 == _selCol! ~/ 3);
  }

  // ── Constructor ───────────────────────────────────────
  GameState() {
    _startNewGame('easy'); // ← constructor only calls this, nothing else
  }

  // ── Methods (outside constructor!) ───────────────────
  void newGame(String difficulty) => _startNewGame(difficulty);

  void _startNewGame(String difficulty) {
    _difficulty = difficulty;

    final result = SudokuGenerator.generate(difficulty);
    print('result keys: ${result.keys}');
    print('puzzle: ${result['puzzle']}');
    print('solution: ${result['solution']}');
    final puzzle = result['puzzle']!;
    _solution    = result['solution']!;
    _board       = SudokuGenerator.copyBoard(puzzle);

    _given  = List.generate(9, (r) => List.generate(9, (c) => puzzle[r][c] != 0));
    _errors = List.generate(9, (_) => List.filled(9, false));
    _notes  = List.generate(9, (_) => List.generate(9, (_) => <int>{}));

    _selRow       = null;
    _selCol       = null;
    _notesMode    = false;
    _hintsLeft    = 3;
    _mistakesLeft = 3;
    _gameOver     = false;
    _won          = false;
    _seconds      = 0;
    _history.clear();

    notifyListeners();
  }

  void tick() {
    if (!_gameOver && !_won) {
      _seconds++;
      notifyListeners();
    }
  }

  void selectCell(int row, int col) {
    _selRow = row;
    _selCol = col;
    notifyListeners();
  }

  void toggleNotesMode() {
    _notesMode = !_notesMode;
    notifyListeners();
  }

  void inputNumber(int num) {
    if (_selRow == null || _selCol == null) return;
    final r = _selRow!;
    final c = _selCol!;
    if (_given[r][c] || _gameOver || _won) return;

    if (_notesMode) {
      _history.add(_Move(
        row: r, col: c,
        prevValue: _board[r][c],
        newValue: _board[r][c],
        prevNotes: Set<int>.from(_notes[r][c]),
        wasNoteMove: true,
      ));
      if (_notes[r][c].contains(num)) {
        _notes[r][c].remove(num);
      } else {
        _notes[r][c].add(num);
      }
    } else {
      _history.add(_Move(
        row: r, col: c,
        prevValue: _board[r][c],
        newValue: num,
        prevNotes: Set<int>.from(_notes[r][c]),
        wasNoteMove: false,
      ));
      _board[r][c] = num;
      _notes[r][c].clear();

      if (num != 0) {
        _errors[r][c] = (num != _solution[r][c]);
        if (_errors[r][c]) {
          _mistakesLeft--;
          if (_mistakesLeft <= 0) _gameOver = true;
        } else {
          _checkWin();
        }
      } else {
        _errors[r][c] = false;
      }
    }

    notifyListeners();
  }

  void erase() => inputNumber(0);

  void undo() {
    if (_history.isEmpty) return;
    final move = _history.removeLast();
    _board[move.row][move.col]  = move.prevValue;
    _notes[move.row][move.col]  = move.prevNotes;
    _errors[move.row][move.col] = false;
    notifyListeners();
  }

  void hint() {
    if (_hintsLeft <= 0 || _selRow == null || _selCol == null) return;
    final r = _selRow!;
    final c = _selCol!;
    if (_given[r][c]) return;

    _hintsLeft--;
    _board[r][c]  = _solution[r][c];
    _notes[r][c].clear();
    _errors[r][c] = false;
    _given[r][c]  = true;
    _checkWin();
    notifyListeners();
  }

  void _checkWin() {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (_board[r][c] != _solution[r][c]) return;
      }
    }
    _won = true;
  }
}