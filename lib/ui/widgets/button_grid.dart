import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/calculator_provider.dart';
import 'calc_button.dart';

class ButtonGrid extends StatelessWidget {
  final bool isDark;
  const ButtonGrid({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final calc = context.watch<CalculatorProvider>();

    return calc.isScientificMode
        ? _ScientificGrid(isDark: isDark)
        : _StandardGrid(isDark: isDark);
  }
}

// ── Standard Grid ─────────────────────────────────────────────────────────────

class _StandardGrid extends StatelessWidget {
  final bool isDark;
  const _StandardGrid({required this.isDark});

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['C', '+/-', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '-'],
      ['1', '2', '3', '+'],
      ['ANS', '0', '.', '='],
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
      child: Column(
        children: rows.map((row) {
          return Expanded(
            child: Row(
              children: row.map((label) {
                return Expanded(
                  child: CalcButton(
                    label: label,
                    isDark: isDark,
                    type: _buttonType(label),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  CalcButtonType _buttonType(String label) {
    if (label == '=') return CalcButtonType.equals;
    if (['÷', '×', '-', '+'].contains(label)) return CalcButtonType.operator;
    if (['C', '+/-', '%'].contains(label)) return CalcButtonType.function;
    if (label == 'ANS') return CalcButtonType.function;
    return CalcButtonType.number;
  }
}

// ── Scientific Grid ───────────────────────────────────────────────────────────

class _ScientificGrid extends StatelessWidget {
  final bool isDark;
  const _ScientificGrid({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final calc = context.watch<CalculatorProvider>();
    final inv = calc.isInverseMode;
    final hyp = calc.isHypMode;

    // Scientific rows
    final sciRow1 = ['INV', 'HYP', calc.angleModeLabel, '⌫', 'C'];
    final sciRow2 = [
      inv ? 'sin⁻¹' : (hyp ? 'sinh' : 'sin'),
      inv ? 'cos⁻¹' : (hyp ? 'cosh' : 'cos'),
      inv ? 'tan⁻¹' : (hyp ? 'tanh' : 'tan'),
      '(',
      ')',
    ];
    final sciRow3 = [
      inv ? '10ˣ' : 'log',
      inv ? 'eˣ' : 'ln',
      'x²',
      inv ? '²√x' : 'xʸ',
      '÷',
    ];
    final sciRow4 = ['nCr', 'nPr', '7', '8', '9'];
    final sciRow5 = ['n!', '1/x', '4', '5', '6'];
    final sciRow6 = ['π', 'e', '1', '2', '3'];
    final sciRow7 = ['MS', 'MR', 'ANS', '0', '.'];
    final sciRow8 = ['×', '-', '+', '=', ''];

    // Compact 5-column layout
    final rows = [sciRow1, sciRow2, sciRow3, sciRow4, sciRow5, sciRow6, sciRow7, sciRow8];

    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
      child: Column(
        children: rows.asMap().entries.map((entry) {
          final row = entry.value;
          return Expanded(
            child: Row(
              children: row.map((label) {
                if (label.isEmpty) return const Expanded(child: SizedBox());
                return Expanded(
                  flex: label == '=' ? 2 : 1,
                  child: CalcButton(
                    label: label,
                    isDark: isDark,
                    type: _sciButtonType(label, calc),
                    compact: true,
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  CalcButtonType _sciButtonType(String label, CalculatorProvider calc) {
    if (label == '=') return CalcButtonType.equals;
    if (['÷', '×', '-', '+'].contains(label)) return CalcButtonType.operator;
    if (label == 'C' || label == '⌫') return CalcButtonType.clear;
    if (['INV', 'HYP'].contains(label)) {
      final isActive = (label == 'INV' && calc.isInverseMode) ||
          (label == 'HYP' && calc.isHypMode);
      return isActive ? CalcButtonType.activeToggle : CalcButtonType.toggle;
    }
    if (RegExp(r'^\d$').hasMatch(label) || label == '.') {
      return CalcButtonType.number;
    }
    return CalcButtonType.function;
  }
}
