import 'dart:math' as math;

enum AngleMode { deg, rad, grad }

enum CalcError {
  divisionByZero,
  domainError,
  overflow,
  invalidExpression,
  none,
}

class CalcResult {
  final double? value;
  final CalcError error;
  final String? errorMessage;

  const CalcResult.ok(this.value)
      : error = CalcError.none,
        errorMessage = null;

  const CalcResult.err(this.error, this.errorMessage) : value = null;

  bool get isOk => error == CalcError.none;
}

class MathEngine {
  AngleMode angleMode;

  MathEngine({this.angleMode = AngleMode.deg});

  double _toRad(double angle) {
    switch (angleMode) {
      case AngleMode.rad:
        return angle;
      case AngleMode.deg:
        return angle * math.pi / 180.0;
      case AngleMode.grad:
        return angle * math.pi / 200.0;
    }
  }

  double _fromRad(double rad) {
    switch (angleMode) {
      case AngleMode.rad:
        return rad;
      case AngleMode.deg:
        return rad * 180.0 / math.pi;
      case AngleMode.grad:
        return rad * 200.0 / math.pi;
    }
  }

  CalcResult evaluate(String expression) {
    try {
      final preprocessed = _preprocess(expression);
      final result = _evalExpr(preprocessed);
      if (result.isInfinite) {
        return const CalcResult.err(CalcError.overflow, 'Overflow');
      }
      if (result.isNaN) {
        return const CalcResult.err(CalcError.domainError, 'Domain Error');
      }
      return CalcResult.ok(result);
    } on DivisionByZeroException {
      return const CalcResult.err(CalcError.divisionByZero, 'Division by Zero');
    } on DomainException catch (e) {
      return CalcResult.err(CalcError.domainError, e.message);
    } catch (e) {
      return CalcResult.err(
          CalcError.invalidExpression, 'Invalid Expression');
    }
  }

  String _preprocess(String expr) {
    return expr
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('\u00d7', '*')
        .replaceAll('\u00f7', '/')
        .replaceAll('π', '${math.pi}')
        .replaceAll('e', '${math.e}')
        .replaceAll('^', '**')
        .trim();
  }

  /// Recursive descent parser
  double _evalExpr(String expr) {
    final tokens = _tokenize(expr);
    final parser = _Parser(tokens, this);
    return parser.parse();
  }

  List<_Token> _tokenize(String expr) {
    final tokens = <_Token>[];
    int i = 0;
    while (i < expr.length) {
      final ch = expr[i];

      if (ch == ' ') {
        i++;
        continue;
      }

      // Number
      if (_isDigit(ch) || (ch == '.' && i + 1 < expr.length && _isDigit(expr[i + 1]))) {
        int start = i;
        while (i < expr.length && (_isDigit(expr[i]) || expr[i] == '.')) {
          i++;
        }
        // Scientific notation
        if (i < expr.length && (expr[i] == 'E' || expr[i] == 'e')) {
          i++;
          if (i < expr.length && (expr[i] == '+' || expr[i] == '-')) i++;
          while (i < expr.length && _isDigit(expr[i])) i++;
        }
        tokens.add(_Token(_TokenType.number, expr.substring(start, i)));
        continue;
      }

      // Identifier (function name or constant)
      if (_isAlpha(ch)) {
        int start = i;
        while (i < expr.length && (_isAlpha(expr[i]) || _isDigit(expr[i]))) {
          i++;
        }
        tokens.add(_Token(_TokenType.identifier, expr.substring(start, i)));
        continue;
      }

      // Operators and punctuation
      if (ch == '*' && i + 1 < expr.length && expr[i + 1] == '*') {
        tokens.add(const _Token(_TokenType.power, '**'));
        i += 2;
        continue;
      }

      switch (ch) {
        case '+':
          tokens.add(const _Token(_TokenType.plus, '+'));
        case '-':
          tokens.add(const _Token(_TokenType.minus, '-'));
        case '*':
          tokens.add(const _Token(_TokenType.multiply, '*'));
        case '/':
          tokens.add(const _Token(_TokenType.divide, '/'));
        case '%':
          tokens.add(const _Token(_TokenType.modulo, '%'));
        case '(':
          tokens.add(const _Token(_TokenType.lparen, '('));
        case ')':
          tokens.add(const _Token(_TokenType.rparen, ')'));
        case '!':
          tokens.add(const _Token(_TokenType.factorial, '!'));
        default:
          throw Exception('Unknown character: $ch');
      }
      i++;
    }
    tokens.add(const _Token(_TokenType.eof, ''));
    return tokens;
  }

  bool _isDigit(String ch) => ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57;
  bool _isAlpha(String ch) {
    final c = ch.codeUnitAt(0);
    return (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c == 95;
  }

  // Functions exposed to parser
  double callFunction(String name, List<double> args) {
    switch (name.toLowerCase()) {
      // Trig
      case 'sin':
        _requireArgs(name, args, 1);
        return math.sin(_toRad(args[0]));
      case 'cos':
        _requireArgs(name, args, 1);
        return math.cos(_toRad(args[0]));
      case 'tan':
        _requireArgs(name, args, 1);
        final rad = _toRad(args[0]);
        if ((rad - math.pi / 2).abs() % math.pi < 1e-10) {
          throw const DomainException('tan undefined at this angle');
        }
        return math.tan(rad);
      case 'asin':
      case 'arcsin':
        _requireArgs(name, args, 1);
        if (args[0].abs() > 1) throw const DomainException('asin domain: [-1,1]');
        return _fromRad(math.asin(args[0]));
      case 'acos':
      case 'arccos':
        _requireArgs(name, args, 1);
        if (args[0].abs() > 1) throw const DomainException('acos domain: [-1,1]');
        return _fromRad(math.acos(args[0]));
      case 'atan':
      case 'arctan':
        _requireArgs(name, args, 1);
        return _fromRad(math.atan(args[0]));
      case 'atan2':
        _requireArgs(name, args, 2);
        return _fromRad(math.atan2(args[0], args[1]));
      // Hyperbolic
      case 'sinh':
        _requireArgs(name, args, 1);
        return (math.exp(args[0]) - math.exp(-args[0])) / 2;
      case 'cosh':
        _requireArgs(name, args, 1);
        return (math.exp(args[0]) + math.exp(-args[0])) / 2;
      case 'tanh':
        _requireArgs(name, args, 1);
        return (math.exp(args[0]) - math.exp(-args[0])) /
            (math.exp(args[0]) + math.exp(-args[0]));
      case 'asinh':
        _requireArgs(name, args, 1);
        return math.log(args[0] + math.sqrt(args[0] * args[0] + 1));
      case 'acosh':
        _requireArgs(name, args, 1);
        if (args[0] < 1) throw const DomainException('acosh domain: [1,∞)');
        return math.log(args[0] + math.sqrt(args[0] * args[0] - 1));
      case 'atanh':
        _requireArgs(name, args, 1);
        if (args[0].abs() >= 1) throw const DomainException('atanh domain: (-1,1)');
        return 0.5 * math.log((1 + args[0]) / (1 - args[0]));
      // Logarithms
      case 'log':
      case 'log10':
        _requireArgs(name, args, 1);
        if (args[0] <= 0) throw const DomainException('log domain: x > 0');
        return math.log(args[0]) / math.ln10;
      case 'ln':
      case 'log_e':
        _requireArgs(name, args, 1);
        if (args[0] <= 0) throw const DomainException('ln domain: x > 0');
        return math.log(args[0]);
      case 'log2':
        _requireArgs(name, args, 1);
        if (args[0] <= 0) throw const DomainException('log2 domain: x > 0');
        return math.log(args[0]) / math.ln2;
      case 'logb':
        _requireArgs(name, args, 2); // logb(x, base)
        if (args[0] <= 0) throw const DomainException('log domain: x > 0');
        if (args[1] <= 0 || args[1] == 1) throw const DomainException('Invalid base');
        return math.log(args[0]) / math.log(args[1]);
      // Powers & roots
      case 'sqrt':
        _requireArgs(name, args, 1);
        if (args[0] < 0) throw const DomainException('sqrt domain: x >= 0');
        return math.sqrt(args[0]);
      case 'cbrt':
        _requireArgs(name, args, 1);
        return args[0] < 0
            ? -math.pow(-args[0], 1 / 3).toDouble()
            : math.pow(args[0], 1 / 3).toDouble();
      case 'pow':
        _requireArgs(name, args, 2);
        return math.pow(args[0], args[1]).toDouble();
      case 'exp':
        _requireArgs(name, args, 1);
        return math.exp(args[0]);
      case 'exp2':
        _requireArgs(name, args, 1);
        return math.pow(2, args[0]).toDouble();
      // Rounding
      case 'abs':
        _requireArgs(name, args, 1);
        return args[0].abs();
      case 'ceil':
        _requireArgs(name, args, 1);
        return args[0].ceilToDouble();
      case 'floor':
        _requireArgs(name, args, 1);
        return args[0].floorToDouble();
      case 'round':
        _requireArgs(name, args, 1);
        return args[0].roundToDouble();
      case 'trunc':
        _requireArgs(name, args, 1);
        return args[0].truncateToDouble();
      case 'frac':
        _requireArgs(name, args, 1);
        return args[0] - args[0].truncateToDouble();
      // Min/Max
      case 'min':
        if (args.isEmpty) throw Exception('min requires arguments');
        return args.reduce(math.min);
      case 'max':
        if (args.isEmpty) throw Exception('max requires arguments');
        return args.reduce(math.max);
      // Statistics helpers
      case 'gcd':
        _requireArgs(name, args, 2);
        return _gcd(args[0].toInt(), args[1].toInt()).toDouble();
      case 'lcm':
        _requireArgs(name, args, 2);
        final a = args[0].toInt().abs();
        final b = args[1].toInt().abs();
        return (a * b / _gcd(a, b)).toDouble();
      case 'nCr':
      case 'ncr':
        _requireArgs(name, args, 2);
        return _nCr(args[0].toInt(), args[1].toInt()).toDouble();
      case 'nPr':
      case 'npr':
        _requireArgs(name, args, 2);
        return _nPr(args[0].toInt(), args[1].toInt()).toDouble();
      // Conversion helpers
      case 'deg2rad':
        _requireArgs(name, args, 1);
        return args[0] * math.pi / 180;
      case 'rad2deg':
        _requireArgs(name, args, 1);
        return args[0] * 180 / math.pi;
      default:
        throw Exception('Unknown function: $name');
    }
  }

  void _requireArgs(String fn, List<double> args, int n) {
    if (args.length != n) {
      throw Exception('$fn requires $n argument(s), got ${args.length}');
    }
  }

  int _gcd(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final t = b;
      b = a % b;
      a = t;
    }
    return a;
  }

  double _nCr(int n, int r) {
    if (r < 0 || r > n) return 0;
    if (r == 0 || r == n) return 1;
    r = r < n - r ? r : n - r;
    double result = 1;
    for (int i = 0; i < r; i++) {
      result = result * (n - i) / (i + 1);
    }
    return result;
  }

  double _nPr(int n, int r) {
    if (r < 0 || r > n) return 0;
    double result = 1;
    for (int i = 0; i < r; i++) {
      result *= (n - i);
    }
    return result;
  }

  double factorial(double n) {
    if (n < 0) throw const DomainException('Factorial: n >= 0 required');
    if (n != n.floorToDouble()) throw const DomainException('Factorial: integer required');
    if (n > 170) throw const DomainException('Factorial overflow');
    if (n == 0 || n == 1) return 1;
    double result = 1;
    for (int i = 2; i <= n.toInt(); i++) {
      result *= i;
    }
    return result;
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Token model
// ──────────────────────────────────────────────────────────────────────────────

enum _TokenType {
  number,
  identifier,
  plus,
  minus,
  multiply,
  divide,
  modulo,
  power,
  lparen,
  rparen,
  factorial,
  eof,
}

class _Token {
  final _TokenType type;
  final String value;

  const _Token(this.type, this.value);

  @override
  String toString() => 'Token($type, $value)';
}

// ──────────────────────────────────────────────────────────────────────────────
// Recursive descent parser
// ──────────────────────────────────────────────────────────────────────────────

class _Parser {
  final List<_Token> _tokens;
  final MathEngine _engine;
  int _pos = 0;

  _Parser(this._tokens, this._engine);

  _Token get _current => _tokens[_pos];

  _Token _consume() {
    final t = _tokens[_pos];
    if (_pos < _tokens.length - 1) _pos++;
    return t;
  }

  double parse() {
    final result = _parseAddSub();
    if (_current.type != _TokenType.eof) {
      throw Exception('Unexpected token: ${_current.value}');
    }
    return result;
  }

  // Addition / Subtraction
  double _parseAddSub() {
    double left = _parseMulDiv();
    while (_current.type == _TokenType.plus ||
        _current.type == _TokenType.minus) {
      final op = _consume().type;
      final right = _parseMulDiv();
      left = op == _TokenType.plus ? left + right : left - right;
    }
    return left;
  }

  // Multiplication / Division / Modulo
  double _parseMulDiv() {
    double left = _parsePower();
    while (_current.type == _TokenType.multiply ||
        _current.type == _TokenType.divide ||
        _current.type == _TokenType.modulo) {
      final op = _consume().type;
      final right = _parsePower();
      if (op == _TokenType.divide) {
        if (right == 0) throw DivisionByZeroException();
        left = left / right;
      } else if (op == _TokenType.modulo) {
        if (right == 0) throw DivisionByZeroException();
        left = left % right;
      } else {
        left = left * right;
      }
    }
    return left;
  }

  // Power (right associative)
  double _parsePower() {
    double base = _parseUnary();
    if (_current.type == _TokenType.power) {
      _consume();
      final exp = _parsePower(); // right associative
      return math.pow(base, exp).toDouble();
    }
    return base;
  }

  // Unary + / -
  double _parseUnary() {
    if (_current.type == _TokenType.minus) {
      _consume();
      return -_parsePostfix();
    }
    if (_current.type == _TokenType.plus) {
      _consume();
      return _parsePostfix();
    }
    return _parsePostfix();
  }

  // Postfix: factorial
  double _parsePostfix() {
    double val = _parsePrimary();
    while (_current.type == _TokenType.factorial) {
      _consume();
      val = _engine.factorial(val);
    }
    return val;
  }

  // Primary: numbers, identifiers, parentheses
  double _parsePrimary() {
    final token = _current;

    if (token.type == _TokenType.number) {
      _consume();
      return double.parse(token.value);
    }

    if (token.type == _TokenType.identifier) {
      _consume();
      // Check if followed by '(' — function call
      if (_current.type == _TokenType.lparen) {
        _consume(); // consume '('
        final args = <double>[];
        if (_current.type != _TokenType.rparen) {
          args.add(_parseAddSub());
          while (_current.type == _TokenType.multiply &&
              _tokens[_pos + 1].type != _TokenType.eof) {
            // comma via '*' workaround — handle actual comma if present
            break;
          }
          // Handle comma-separated args — we tokenize ',' as a special case
          // Since we don't have comma token, we check for the pattern
        }
        if (_current.type != _TokenType.rparen) {
          throw Exception('Expected ) after function arguments');
        }
        _consume(); // consume ')'
        return _engine.callFunction(token.value, args);
      }

      // Constants
      switch (token.value.toLowerCase()) {
        case 'pi':
          return math.pi;
        case 'e':
          return math.e;
        case 'phi':
          return (1 + math.sqrt(5)) / 2;
        case 'inf':
        case 'infinity':
          return double.infinity;
        default:
          throw Exception('Unknown identifier: ${token.value}');
      }
    }

    if (token.type == _TokenType.lparen) {
      _consume();
      final val = _parseAddSub();
      if (_current.type != _TokenType.rparen) {
        throw Exception('Expected closing parenthesis');
      }
      _consume();
      return val;
    }

    throw Exception('Unexpected token: ${token.value} (${token.type})');
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Exceptions
// ──────────────────────────────────────────────────────────────────────────────

class DivisionByZeroException implements Exception {
  const DivisionByZeroException();
}

class DomainException implements Exception {
  final String message;
  const DomainException(this.message);
}
