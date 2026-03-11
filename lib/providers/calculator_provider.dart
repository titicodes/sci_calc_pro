import 'dart:convert';
import 'dart:math' as dart_math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/math_engine.dart';
import '../models/history_entry.dart';

class CalculatorProvider extends ChangeNotifier {
  final SharedPreferences _prefs;
  final MathEngine _engine = MathEngine();

  String _expression = '';
  String _display = '0';
  String _expressionDisplay = '';
  bool _justEvaluated = false;
  bool _hasError = false;
  AngleMode _angleMode = AngleMode.deg;
  bool _isScientificMode = false;
  bool _isInverseMode = false;
  bool _isHypMode = false;
  List<HistoryEntry> _history = [];
  double? _memory = 0;

  static const _historyKey = 'calc_history';
  static const _maxHistory = 50;

  CalculatorProvider(this._prefs) {
    _loadHistory();
    _angleMode = AngleMode.values[_prefs.getInt('angle_mode') ?? 0];
    _engine.angleMode = _angleMode;
    _isScientificMode = _prefs.getBool('sci_mode') ?? false;
  }

  String get display => _display;
  String get expressionDisplay => _expressionDisplay;
  bool get hasError => _hasError;
  AngleMode get angleMode => _angleMode;
  bool get isScientificMode => _isScientificMode;
  bool get isInverseMode => _isInverseMode;
  bool get isHypMode => _isHypMode;
  List<HistoryEntry> get history => List.unmodifiable(_history);
  double? get memory => _memory;
  bool get hasMemory => _memory != null && _memory != 0;

  String get angleModeLabel {
    switch (_angleMode) {
      case AngleMode.deg: return 'DEG';
      case AngleMode.rad: return 'RAD';
      case AngleMode.grad: return 'GRD';
    }
  }

  void onButton(String label) {
    HapticFeedback.lightImpact();
    switch (label) {
      case 'C': _clear();
      case 'CE': _clearEntry();
      case '⌫': _backspace();
      case '=': _evaluate();
      case '+/-': _toggleSign();
      case '%': _percent();
      case '.': _inputDecimal();
      case 'ANS': _insertAns();
      case 'M+': _memoryAdd();
      case 'M-': _memorySub();
      case 'MR': _memoryRecall();
      case 'MC': _memoryClear();
      case 'MS': _memoryStore();
      case 'INV':
        _isInverseMode = !_isInverseMode;
        notifyListeners();
        return;
      case 'HYP':
        _isHypMode = !_isHypMode;
        notifyListeners();
        return;
      case 'DEG':
      case 'RAD':
      case 'GRD': _cycleAngleMode();
      case '(': _inputOpenParen();
      case ')': _inputCloseParen();
      case 'n!': _appendPostfix('!');
      case 'x²': _appendRawSuffix('**2');
      case 'x³': _appendRawSuffix('**3');
      case 'xʸ': _appendRawOp('**');
      case '²√x': _wrapCurrent('sqrt(', ')');
      case '³√x': _wrapCurrent('cbrt(', ')');
      case '10ˣ': _appendFunctionOpen('pow(10,');
      case '2ˣ': _appendFunctionOpen('pow(2,');
      case 'eˣ': _appendFunctionOpen('exp(');
      case 'log': _appendFunctionOpen('log(');
      case 'ln': _appendFunctionOpen('ln(');
      case 'log₂': _appendFunctionOpen('log2(');
      case 'sin':
      case 'cos':
      case 'tan':
      case 'sin⁻¹':
      case 'cos⁻¹':
      case 'tan⁻¹':
      case 'sinh':
      case 'cosh':
      case 'tanh':
      case 'sinh⁻¹':
      case 'cosh⁻¹':
      case 'tanh⁻¹':
        _appendFunctionOpen('${_trigFnName(label)}(');
      case 'π': _insertConstant('π', '3.141592653589793');
      case 'e': _insertConstant('e', '2.718281828459045');
      case 'φ': _insertConstant('φ', '1.618033988749895');
      case 'nCr': _appendRawOp('C');
      case 'nPr': _appendRawOp('P');
      case 'Rand': _insertRandom();
      case '1/x': _reciprocal();
      case '|x|': _absolute();
      default:
        if (RegExp(r'^\d$').hasMatch(label)) {
          _inputDigit(label);
        } else if (['+', '-', '×', '÷'].contains(label)) {
          _inputOperator(label);
        }
    }
    notifyListeners();
  }

  void _inputDigit(String digit) {
    if (_justEvaluated) {
      _expression = digit; _display = digit;
      _expressionDisplay = ''; _justEvaluated = false; _hasError = false;
      return;
    }
    if (_hasError) { _expression = digit; _display = digit; _hasError = false; return; }
    if (_display == '0' && digit != '.') {
      _expression = digit; _display = digit;
    } else {
      _expression += digit;
      _display = _display == '0' ? digit : _display + digit;
    }
  }

  void _inputOperator(String op) {
    _hasError = false;
    final sym = _opSym(op);
    if (_justEvaluated) {
      _justEvaluated = false;
      _expressionDisplay = '$_expression $sym ';
      _expression = '$_expression $sym ';
      _display = '0';
      return;
    }
    final trimmed = _expression.trimRight();
    if (trimmed.isNotEmpty && RegExp(r'[+\-×÷*/]$').hasMatch(trimmed)) {
      final idx = trimmed.lastIndexOf(RegExp(r'[+\-×÷*/]'));
      _expression = '${trimmed.substring(0, idx)} $sym ';
    } else {
      _expression += ' $sym ';
    }
    _expressionDisplay = _expression;
    _display = '0';
  }

  void _inputDecimal() {
    if (_justEvaluated) { _expression = '0.'; _display = '0.'; _justEvaluated = false; return; }
    if (!_display.contains('.')) { _expression += '.'; _display += '.'; }
  }

  void _inputOpenParen() {
    if (_justEvaluated) { _expression = '('; _expressionDisplay = '('; _display = '0'; _justEvaluated = false; return; }
    _expression += '('; _expressionDisplay = _expression; _display = '0';
  }

  void _inputCloseParen() { _expression += ')'; _expressionDisplay = _expression; }

  void _appendFunctionOpen(String fn) {
    if (_justEvaluated) _justEvaluated = false;
    _expression += fn; _expressionDisplay = _expression; _display = '0';
  }

  void _appendPostfix(String p) { _expression += p; _expressionDisplay = _expression; }

  void _appendRawOp(String op) {
    if (_justEvaluated) _justEvaluated = false;
    _expression += op; _expressionDisplay = _expression; _display = '0';
  }

  void _appendRawSuffix(String s) { _expression += s; _expressionDisplay = _expression; }

  void _wrapCurrent(String pre, String post) {
    if (_justEvaluated) _justEvaluated = false;
    _expression = '$pre$_expression$post'; _expressionDisplay = _expression;
  }

  void _insertConstant(String sym, String val) {
    if (_justEvaluated) { _expression = val; _display = sym; _justEvaluated = false; return; }
    _expression += val; _display = sym;
  }

  void _insertAns() {
    if (_history.isEmpty) return;
    final ans = _history.first.result;
    if (_justEvaluated) { _expression = ans; _display = ans; _justEvaluated = false; return; }
    _expression += ans; _display = ans;
  }

  void _insertRandom() {
    final val = dart_math.Random().nextDouble();
    final str = val.toStringAsFixed(6);
    _expression = str; _display = str; _justEvaluated = true;
  }

  void _reciprocal() {
    if (_expression.isEmpty) return;
    _expression = '1/($_expression)'; _evaluate();
  }

  void _absolute() {
    if (_expression.isEmpty) return;
    _expression = 'abs($_expression)'; _evaluate();
  }

  void _percent() {
    final r = _engine.evaluate(_expression);
    if (r.isOk) { final p = r.value! / 100; _expression = p.toString(); _display = _fmt(p); }
  }

  void _toggleSign() {
    final r = _engine.evaluate(_expression);
    if (r.isOk) { final n = -r.value!; _expression = n.toString(); _display = _fmt(n); return; }
    if (_display.startsWith('-')) {
      _display = _display.substring(1);
      if (_expression.startsWith('-')) _expression = _expression.substring(1);
    } else { _display = '-$_display'; _expression = '-$_expression'; }
  }

  void _clear() { _expression = ''; _display = '0'; _expressionDisplay = ''; _hasError = false; _justEvaluated = false; }

  void _clearEntry() {
    _display = '0';
    final parts = _expression.trimRight().split(' ');
    if (parts.isNotEmpty) { parts.removeLast(); _expression = parts.join(' '); if (_expression.isNotEmpty) _expression += ' '; }
    else { _expression = ''; }
    _hasError = false;
  }

  void _backspace() {
    if (_hasError) { _clear(); return; }
    if (_expression.isNotEmpty) _expression = _expression.substring(0, _expression.length - 1);
    if (_expression.isEmpty) { _display = '0'; }
    else {
      final t = _expression.trimRight();
      final i = t.lastIndexOf(' ');
      _display = i >= 0 ? t.substring(i + 1) : t;
      if (_display.isEmpty) _display = '0';
    }
    _justEvaluated = false;
  }

  void _evaluate() {
    if (_expression.isEmpty) return;
    String expr = _expression;
    final open = expr.split('(').length - 1;
    final close = expr.split(')').length - 1;
    if (open > close) expr += ')' * (open - close);
    expr = _expand(expr);
    final r = _engine.evaluate(expr);
    if (r.isOk) {
      final f = _fmt(r.value!);
      _addHistory(_expression, f);
      _expressionDisplay = '$_expression =';
      _display = f;
      _expression = r.value!.toString();
      _justEvaluated = true;
      _hasError = false;
    } else {
      _hasError = true;
      _display = _errLabel(r.error);
      _expressionDisplay = _expression;
      _justEvaluated = false;
    }
    notifyListeners();
  }

  String _expand(String e) {
    e = e.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)C(\d+(?:\.\d+)?)'), (m) => 'nCr(${m[1]},${m[2]})');
    e = e.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)P(\d+(?:\.\d+)?)'), (m) => 'nPr(${m[1]},${m[2]})');
    e = e.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)E([+-]?\d+)'), (m) => '(${m[1]}*pow(10,${m[2]}))');
    e = e.replaceAll('×', '*').replaceAll('÷', '/');
    return e;
  }

  void _memoryAdd() { final r = _engine.evaluate(_expression); if (r.isOk) { _memory = (_memory ?? 0) + r.value!; notifyListeners(); } }
  void _memorySub() { final r = _engine.evaluate(_expression); if (r.isOk) { _memory = (_memory ?? 0) - r.value!; notifyListeners(); } }
  void _memoryRecall() { if (_memory != null) { _expression = _memory!.toString(); _display = _fmt(_memory!); _justEvaluated = false; notifyListeners(); } }
  void _memoryClear() { _memory = 0; notifyListeners(); }
  void _memoryStore() { final r = _engine.evaluate(_expression); if (r.isOk) { _memory = r.value!; notifyListeners(); } }

  void _cycleAngleMode() {
    _angleMode = AngleMode.values[(_angleMode.index + 1) % AngleMode.values.length];
    _engine.angleMode = _angleMode;
    _prefs.setInt('angle_mode', _angleMode.index);
  }

  void toggleScientificMode() {
    _isScientificMode = !_isScientificMode;
    _prefs.setBool('sci_mode', _isScientificMode);
    notifyListeners();
  }

  void _addHistory(String expr, String result) {
    _history.insert(0, HistoryEntry(expression: expr, result: result, timestamp: DateTime.now()));
    if (_history.length > _maxHistory) _history = _history.sublist(0, _maxHistory);
    _saveHistory();
  }

  void clearHistory() { _history.clear(); _saveHistory(); notifyListeners(); }

  void useHistoryEntry(HistoryEntry entry) {
    _expression = entry.result; _display = entry.result; _expressionDisplay = ''; _justEvaluated = true;
    notifyListeners();
  }

  void _loadHistory() {
    final raw = _prefs.getString(_historyKey);
    if (raw != null) { try { final l = jsonDecode(raw) as List; _history = l.map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>)).toList(); } catch (_) { _history = []; } }
  }

  void _saveHistory() { _prefs.setString(_historyKey, jsonEncode(_history.map((e) => e.toJson()).toList())); }

  String _trigFnName(String label) {
    const m = { 'sin': 'sin', 'cos': 'cos', 'tan': 'tan', 'sin⁻¹': 'asin', 'cos⁻¹': 'acos', 'tan⁻¹': 'atan', 'sinh': 'sinh', 'cosh': 'cosh', 'tanh': 'tanh', 'sinh⁻¹': 'asinh', 'cosh⁻¹': 'acosh', 'tanh⁻¹': 'atanh' };
    return m[label] ?? label.toLowerCase();
  }

  String _fmt(double val) {
    if (val.isInfinite) return val > 0 ? '∞' : '-∞';
    if (val.isNaN) return 'Error';
    if (val == val.truncateToDouble() && val.abs() < 1e15) return val.toInt().toString();
    if (val.abs() >= 1e15 || (val.abs() < 1e-9 && val != 0)) return val.toStringAsExponential(6);
    String s = val.toStringAsFixed(10);
    s = s.replaceAll(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  String _errLabel(CalcError e) {
    switch (e) {
      case CalcError.divisionByZero: return 'Div by 0';
      case CalcError.domainError: return 'Domain Err';
      case CalcError.overflow: return 'Overflow';
      case CalcError.invalidExpression: return 'Syntax Err';
      case CalcError.none: return '';
    }
  }

  String _opSym(String op) => op;
}
