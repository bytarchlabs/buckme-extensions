// AI Tools, the app's AI extras screen rebuilt as an extension.
//
// This is the UI of `lib/screens/ai_tools_screen.dart` (Savings coach,
// Budget Snap, smart receipt parsing) re-created in interpreted Dart. It
// renders the same three cards with the same layout and colors. It is a
// demo build: the buttons produce sample data instead of calling the real
// AI service, which is not reachable from the sandbox.
//
// What is different from the app screen:
// - no ImagePicker / OCR: the "snap" and "parse" actions fill in sample
//   receipt text and a parsed result;
// - no AiService / NotificationService: the coach returns a sample tip;
// - no AppData: "Add as expense" is not wired (no transactions permission
//   in this build);
// - AppTheme is not bridged, so the app colors are inlined as constants.

import 'package:flutter/material.dart';

import 'ext_api.dart';

void main() {}

Widget build(BuildContext context) => const AiToolsScreen();

// The app's theme colors (lib/theme/app_theme.dart), inlined. AppTheme is
// not available to extensions.
const Color kPrimary = Color(0xFF9333EA);
const Color kBg = Color(0xFF000000);
const Color kCard = Color(0xFF1A1025);
const Color kTextDark = Color(0xFFF2F2F7);
const Color kTextMuted = Color(0xFF98989D);
const Color kSavings = Color(0xFF34C759);
const Color kWarning = Color(0xFFFF9500);

class AiToolsScreen extends StatefulWidget {
  const AiToolsScreen({super.key});

  @override
  State<AiToolsScreen> createState() => _AiToolsScreenState();
}

class _AiToolsScreenState extends State<AiToolsScreen> {
  final TextEditingController _snapText = TextEditingController();
  bool _busy = false;
  String? _coachTip;
  String? _snapPlan;
  Map<String, dynamic>? _receipt;
  String? _ocrText;
  String? _error;

  @override
  void dispose() {
    _snapText.dispose();
    super.dispose();
  }

  Future<void> _coach() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {
      _coachTip = 'Sample tip: you spent the most on food this week. '
          'Cooking twice at home could save about \$24 by Sunday.';
      _busy = false;
    });
    await hostNotify(
        title: 'Your weekly BuckMe tip',
        body: _coachTip!.length > 180
            ? '${_coachTip!.substring(0, 180)}…'
            : _coachTip!);
  }

  Future<void> _snap() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    const priceTag = 'Rice 2kg — \$6.49\nBeans 1kg — \$4.25\nTotal: \$10.74';
    _snapText.text = priceTag;
    setState(() {
      _snapPlan = 'Sample plan: buy the rice now and the beans next week; '
          'setting aside \$5.50 per week covers both by Friday. '
          'Skipping one soda run covers the difference.';
      _busy = false;
    });
  }

  Future<void> _parseReceipt() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    const ocr = 'BELIZE FRESH MART\n'
        '2x rice 2kg     12.98\n'
        '1x beans 1kg     4.25\n'
        'TOTAL           17.23\n'
        '2026-12-23 14:05';
    setState(() {
      _ocrText = ocr;
      _receipt = {
        'merchant': 'Belize Fresh Mart',
        'total': 17.23,
        'category': 'food',
        'items': [
          {'name': 'rice 2kg', 'price': 12.98},
          {'name': 'beans 1kg', 'price': 4.25},
        ],
      };
      _busy = false;
    });
  }

  double? get _parsedTotal {
    final r = _receipt;
    if (r == null) return null;
    final a = r['total'];
    if (a is num) return a.toDouble();
    if (a is String) return double.tryParse(a.replaceAll('\$', ''));
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Row(
            children: [
              SizedBox(width: 4),
              Text('AI Tools',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: kTextDark)),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Sample build: demo data, no live model',
              style: TextStyle(color: kTextMuted, fontSize: 12)),
          const SizedBox(height: 16),

          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: const Color(0x33FF5252),
                  borderRadius: BorderRadius.circular(10)),
              child: Text(_error!,
                  style: const TextStyle(
                      color: Colors.redAccent, fontSize: 12)),
            ),
            const SizedBox(height: 12),
          ],
          if (_busy)
            const Center(
                child: CircularProgressIndicator(color: kPrimary)),

          // ---- coach ----
          _card(
            icon: Icons.lightbulb_outline,
            color: kWarning,
            title: 'Savings coach',
            subtitle: 'A weekly nudge based on your spending',
            action: TextButton.icon(
              onPressed: _busy ? null : _coach,
              icon: const Icon(Icons.auto_awesome, size: 16),
              label: const Text("Get this week's tip"),
            ),
            child: _coachTip == null
                ? null
                : Text(_coachTip!,
                    style: const TextStyle(
                        color: kTextDark, fontSize: 13, height: 1.5)),
          ),
          const SizedBox(height: 14),

          // ---- budget snap ----
          _card(
            icon: Icons.photo_camera,
            color: kPrimary,
            title: 'Budget Snap',
            subtitle: 'Photograph a price tag → get a savings plan',
            action: TextButton.icon(
              onPressed: _busy ? null : _snap,
              icon: const Icon(Icons.camera_alt, size: 16),
              label: const Text('Snap a price'),
            ),
            child: _snapPlan == null
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_snapText.text,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: kTextMuted, fontSize: 11)),
                      const SizedBox(height: 8),
                      Text(_snapPlan!,
                          style: const TextStyle(
                              color: kTextDark, fontSize: 13, height: 1.5)),
                    ],
                  ),
          ),
          const SizedBox(height: 14),

          // ---- smart receipt parsing ----
          _card(
            icon: Icons.document_scanner,
            color: kSavings,
            title: 'Smart receipt parsing',
            subtitle: 'Pull merchant, total & line items with AI',
            action: TextButton.icon(
              onPressed: _busy ? null : _parseReceipt,
              icon: const Icon(Icons.document_scanner_outlined, size: 16),
              label: const Text('Parse a receipt'),
            ),
            child: _receipt == null
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_parsedTotal != null)
                        Text('Total: \$${_parsedTotal!.toStringAsFixed(2)}',
                            style: const TextStyle(
                                color: kSavings,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                      Text('Merchant: ${_receipt!['merchant'] ?? '?'}',
                          style: const TextStyle(
                              color: kTextDark, fontSize: 13)),
                      Text('Category: ${_receipt!['category'] ?? 'other'}',
                          style: const TextStyle(
                              color: kTextMuted, fontSize: 12)),
                      if (_receipt!['items'] is List) ...[
                        const SizedBox(height: 6),
                        ...(_receipt!['items'] as List)
                            .take(8)
                            .map((item) => Text(
                                  '• ${item is Map ? item['name'] ?? 'item' : item}',
                                  style: const TextStyle(
                                      color: kTextMuted, fontSize: 12),
                                )),
                      ],
                      if (_ocrText != null) ...[
                        const SizedBox(height: 8),
                        ExpansionTile(
                          title: const Text('Raw OCR text',
                              style: TextStyle(
                                  color: kTextMuted, fontSize: 12)),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(_ocrText!,
                                  style: const TextStyle(
                                      color: kTextMuted, fontSize: 11)),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: null,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add as expense (demo)'),
                        style: ElevatedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 10)),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _card({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required Widget action,
    Widget? child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: kCard, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: kTextDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 15)),
                    Text(subtitle,
                        style: const TextStyle(
                            color: kTextMuted, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          if (child != null) ...[
            const SizedBox(height: 14),
            child,
          ],
          const SizedBox(height: 4),
          Align(alignment: Alignment.centerRight, child: action),
        ],
      ),
    );
  }
}
