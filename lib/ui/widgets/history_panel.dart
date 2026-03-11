import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/calculator_provider.dart';
import '../../models/history_entry.dart';

class HistoryPanel extends StatelessWidget {
  final bool isDark;
  final VoidCallback onClose;

  const HistoryPanel({
    super.key,
    required this.isDark,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final calc = context.watch<CalculatorProvider>();
    final history = calc.history;

    final bgColor = isDark ? const Color(0xFF0D0D14) : const Color(0xFFF0F0F8);
    final cardColor =
        isDark ? const Color(0xFF1C1C2A) : const Color(0xFFFFFFFF);
    final borderColor =
        isDark ? const Color(0xFF272738) : const Color(0xFFE0E0EE);
    final textPrimary =
        isDark ? const Color(0xFFF0F0FF) : const Color(0xFF0D0D1A);
    final textSecondary =
        isDark ? const Color(0xFF5C5C7A) : const Color(0xFF888898);

    return Container(
      color: bgColor,
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
            child: Row(
              children: [
                Text(
                  'History',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                    fontFamily: 'Outfit',
                  ),
                ),
                const Spacer(),
                if (history.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: cardColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          title: Text(
                            'Clear History',
                            style: TextStyle(
                              color: textPrimary,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          content: Text(
                            'Are you sure you want to clear all history?',
                            style: TextStyle(
                              color: textSecondary,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                calc.clearHistory();
                                Navigator.pop(context);
                              },
                              child: const Text(
                                'Clear',
                                style: TextStyle(color: Color(0xFFFF4D6A)),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text(
                      'Clear',
                      style: TextStyle(
                        color: Color(0xFFFF4D6A),
                        fontSize: 13,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // List
          Expanded(
            child: history.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.history_outlined,
                          size: 48,
                          color: textSecondary.withOpacity(0.4),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No history yet',
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 15,
                            fontFamily: 'Outfit',
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final entry = history[index];
                      return _HistoryCard(
                        entry: entry,
                        isDark: isDark,
                        cardColor: cardColor,
                        borderColor: borderColor,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        onTap: () {
                          calc.useHistoryEntry(entry);
                          onClose();
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final HistoryEntry entry;
  final bool isDark;
  final Color cardColor;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onTap;

  const _HistoryCard({
    required this.entry,
    required this.isDark,
    required this.cardColor,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              entry.expression,
              style: TextStyle(
                fontSize: 13,
                color: textSecondary,
                fontFamily: 'Outfit',
              ),
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '= ${entry.result}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: textPrimary,
                    fontFamily: 'Outfit',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              _formatTime(entry.timestamp),
              style: TextStyle(
                fontSize: 10,
                color: textSecondary.withOpacity(0.6),
                fontFamily: 'Outfit',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
