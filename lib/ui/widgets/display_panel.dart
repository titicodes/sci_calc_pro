import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/calculator_provider.dart';

class DisplayPanel extends StatefulWidget {
  final bool isDark;
  const DisplayPanel({super.key, required this.isDark});

  @override
  State<DisplayPanel> createState() => _DisplayPanelState();
}

class _DisplayPanelState extends State<DisplayPanel>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;
  String _lastDisplay = '';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _triggerPulse() {
    _pulseController.forward().then((_) => _pulseController.reverse());
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CalculatorProvider>(
      builder: (context, calc, _) {
        if (calc.display != _lastDisplay) {
          _lastDisplay = calc.display;
          _triggerPulse();
        }

        final displayFontSize = _computeFontSize(calc.display);
        final bgColor = widget.isDark
            ? const Color(0xFF13131E)
            : const Color(0xFFFFFFFF);
        final exprColor = widget.isDark
            ? const Color(0xFF5C5C7A)
            : const Color(0xFF9898B8);
        final mainColor = calc.hasError
            ? const Color(0xFFFF4D6A)
            : (widget.isDark ? const Color(0xFFF0F0FF) : const Color(0xFF0D0D1A));

        return GestureDetector(
          onLongPress: () {
            Clipboard.setData(ClipboardData(text: calc.display));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Copied to clipboard'),
                duration: Duration(seconds: 1),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.isDark
                    ? const Color(0xFF222235)
                    : const Color(0xFFDDDDEE),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.isDark
                      ? Colors.black.withOpacity(0.4)
                      : Colors.black.withOpacity(0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Expression display
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    calc.expressionDisplay,
                    key: ValueKey(calc.expressionDisplay),
                    style: TextStyle(
                      fontSize: 14,
                      color: exprColor,
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.end,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 8),
                // Main display
                ScaleTransition(
                  scale: _pulseAnim,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.1),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: Text(
                      calc.display,
                      key: ValueKey(calc.display),
                      style: TextStyle(
                        fontSize: displayFontSize,
                        fontWeight: FontWeight.w300,
                        color: mainColor,
                        letterSpacing: -1,
                        height: 1.1,
                        fontFamily: 'Outfit',
                      ),
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  double _computeFontSize(String text) {
    if (text.length <= 6) return 60;
    if (text.length <= 9) return 50;
    if (text.length <= 12) return 40;
    if (text.length <= 16) return 32;
    return 24;
  }
}
