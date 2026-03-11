import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/calculator_provider.dart';
import '../../providers/theme_provider.dart';
import '../widgets/display_panel.dart';
import '../widgets/button_grid.dart';
import '../widgets/history_panel.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen>
    with TickerProviderStateMixin {
  bool _showHistory = false;
  late AnimationController _historyController;
  late Animation<double> _historyAnimation;

  @override
  void initState() {
    super.initState();
    _historyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _historyAnimation = CurvedAnimation(
      parent: _historyController,
      curve: Curves.easeOutCubic,
    );

    // Status bar style
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
  }

  @override
  void dispose() {
    _historyController.dispose();
    super.dispose();
  }

  void _toggleHistory() {
    setState(() => _showHistory = !_showHistory);
    if (_showHistory) {
      _historyController.forward();
    } else {
      _historyController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final calc = context.watch<CalculatorProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0D0D14)
          : const Color(0xFFF0F0F8),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ────────────────────────────────────────────────────────
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _buildTopChip(calc.angleModeLabel, () => calc.onButton(calc.angleModeLabel), isDark),
                  const SizedBox(width: 8),
                  if (calc.hasMemory)
                    _buildTopChip('M', () => calc.onButton('MR'), isDark,
                        color: const Color(0xFF6C63FF)),
                  const Spacer(),
                  // Sci mode toggle
                  _buildIconButton(
                    icon: calc.isScientificMode
                        ? Icons.calculate
                        : Icons.functions,
                    tooltip: 'Toggle Scientific Mode',
                    onTap: calc.toggleScientificMode,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 4),
                  // History button
                  _buildIconButton(
                    icon: _showHistory ? Icons.close : Icons.history,
                    tooltip: 'History',
                    onTap: _toggleHistory,
                    isDark: isDark,
                    isActive: _showHistory,
                  ),
                  const SizedBox(width: 4),
                  // Theme toggle
                  _buildIconButton(
                    icon: isDark ? Icons.light_mode : Icons.dark_mode,
                    tooltip: 'Toggle theme',
                    onTap: themeProvider.toggleTheme,
                    isDark: isDark,
                  ),
                ],
              ),
            ),

            // ── Display ────────────────────────────────────────────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: _showHistory ? 0 : null,
              child: DisplayPanel(isDark: isDark),
            ),

            // ── History / Button grid ──────────────────────────────────────────
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _showHistory
                    ? HistoryPanel(
                        key: const ValueKey('history'),
                        isDark: isDark,
                        onClose: _toggleHistory,
                      )
                    : ButtonGrid(
                        key: const ValueKey('buttons'),
                        isDark: isDark,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopChip(String label, VoidCallback onTap, bool isDark,
      {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: (color ?? (isDark ? const Color(0xFF1C1C2A) : const Color(0xFFE0E0EE))),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color?.withOpacity(0.5) ??
                (isDark
                    ? const Color(0xFF333345)
                    : const Color(0xFFCCCCDD)),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color ?? (isDark ? const Color(0xFF9898B0) : const Color(0xFF555570)),
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    required bool isDark,
    bool isActive = false,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isActive
                ? const Color(0xFF6C63FF).withOpacity(0.2)
                : (isDark
                    ? const Color(0xFF1C1C2A)
                    : const Color(0xFFE4E4EF)),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive
                  ? const Color(0xFF6C63FF).withOpacity(0.6)
                  : (isDark
                      ? const Color(0xFF333345)
                      : const Color(0xFFCCCCDD)),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: isActive
                ? const Color(0xFF6C63FF)
                : (isDark ? const Color(0xFF9898B0) : const Color(0xFF555570)),
          ),
        ),
      ),
    );
  }
}
