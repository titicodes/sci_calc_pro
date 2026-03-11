import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/calculator_provider.dart';

enum CalcButtonType {
  number,
  operator,
  function,
  equals,
  clear,
  toggle,
  activeToggle,
}

class CalcButton extends StatefulWidget {
  final String label;
  final bool isDark;
  final CalcButtonType type;
  final bool compact;

  const CalcButton({
    super.key,
    required this.label,
    required this.isDark,
    this.type = CalcButtonType.number,
    this.compact = false,
  });

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnim;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.91).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _handleTapDown(_) {
    setState(() => _isPressed = true);
    _pressController.forward();
  }

  void _handleTapUp(_) {
    setState(() => _isPressed = false);
    _pressController.reverse();
    context.read<CalculatorProvider>().onButton(widget.label);
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _pressController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _getColors();

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          margin: EdgeInsets.all(widget.compact ? 3 : 4),
          decoration: BoxDecoration(
            color: colors.bg,
            borderRadius: BorderRadius.circular(widget.compact ? 12 : 16),
            border: Border.all(
              color: colors.border,
              width: 1,
            ),
            boxShadow: widget.type == CalcButtonType.equals
                ? [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : widget.isDark
                    ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.07),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
          ),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 120),
              style: TextStyle(
                fontSize: _computeFontSize(),
                fontWeight: _fontWeight(),
                color: colors.text,
                letterSpacing: widget.type == CalcButtonType.function ? 0 : -0.5,
                height: 1,
                fontFamily: 'Outfit',
              ),
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _computeFontSize() {
    final len = widget.label.length;
    if (widget.compact) {
      if (len <= 1) return 18;
      if (len <= 3) return 14;
      return 11;
    }
    if (len <= 1) return 24;
    if (len <= 3) return 20;
    return 16;
  }

  FontWeight _fontWeight() {
    switch (widget.type) {
      case CalcButtonType.equals:
        return FontWeight.w700;
      case CalcButtonType.operator:
        return FontWeight.w500;
      case CalcButtonType.number:
        return FontWeight.w400;
      default:
        return FontWeight.w500;
    }
  }

  _ButtonColors _getColors() {
    if (widget.isDark) {
      return _darkColors();
    } else {
      return _lightColors();
    }
  }

  _ButtonColors _darkColors() {
    switch (widget.type) {
      case CalcButtonType.equals:
        return _ButtonColors(
          bg: const Color(0xFF6C63FF),
          text: Colors.white,
          border: const Color(0xFF8B84FF),
        );
      case CalcButtonType.operator:
        return _ButtonColors(
          bg: const Color(0xFF1E1E2E),
          text: const Color(0xFF6C63FF),
          border: const Color(0xFF2E2E42),
        );
      case CalcButtonType.clear:
        return _ButtonColors(
          bg: const Color(0xFF1E1E2E),
          text: const Color(0xFFFF4D6A),
          border: const Color(0xFF2E2E42),
        );
      case CalcButtonType.function:
        return _ButtonColors(
          bg: const Color(0xFF181824),
          text: const Color(0xFF00D2FF),
          border: const Color(0xFF252535),
        );
      case CalcButtonType.toggle:
        return _ButtonColors(
          bg: const Color(0xFF181824),
          text: const Color(0xFF9898B0),
          border: const Color(0xFF252535),
        );
      case CalcButtonType.activeToggle:
        return _ButtonColors(
          bg: const Color(0xFF6C63FF).withOpacity(0.2),
          text: const Color(0xFF6C63FF),
          border: const Color(0xFF6C63FF).withOpacity(0.4),
        );
      case CalcButtonType.number:
        return _ButtonColors(
          bg: const Color(0xFF1C1C2A),
          text: const Color(0xFFF0F0FF),
          border: const Color(0xFF272738),
        );
    }
  }

  _ButtonColors _lightColors() {
    switch (widget.type) {
      case CalcButtonType.equals:
        return _ButtonColors(
          bg: const Color(0xFF6C63FF),
          text: Colors.white,
          border: const Color(0xFF8B84FF),
        );
      case CalcButtonType.operator:
        return _ButtonColors(
          bg: const Color(0xFFECECF8),
          text: const Color(0xFF6C63FF),
          border: const Color(0xFFDDDDEE),
        );
      case CalcButtonType.clear:
        return _ButtonColors(
          bg: const Color(0xFFECECF8),
          text: const Color(0xFFFF4D6A),
          border: const Color(0xFFDDDDEE),
        );
      case CalcButtonType.function:
        return _ButtonColors(
          bg: const Color(0xFFE8F6FF),
          text: const Color(0xFF0099CC),
          border: const Color(0xFFCCEEFF),
        );
      case CalcButtonType.toggle:
        return _ButtonColors(
          bg: const Color(0xFFEEEEF5),
          text: const Color(0xFF888899),
          border: const Color(0xFFDDDDEE),
        );
      case CalcButtonType.activeToggle:
        return _ButtonColors(
          bg: const Color(0xFF6C63FF).withOpacity(0.12),
          text: const Color(0xFF6C63FF),
          border: const Color(0xFF6C63FF).withOpacity(0.3),
        );
      case CalcButtonType.number:
        return _ButtonColors(
          bg: const Color(0xFFFFFFFF),
          text: const Color(0xFF1A1A2A),
          border: const Color(0xFFE0E0EE),
        );
    }
  }
}

class _ButtonColors {
  final Color bg;
  final Color text;
  final Color border;

  _ButtonColors({required this.bg, required this.text, required this.border});
}
