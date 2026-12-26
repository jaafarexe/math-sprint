import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_settings.dart';
import '../../../domain/models/math_question.dart';
import '../theme/app_theme.dart';

class MathKeypad extends StatelessWidget {
  const MathKeypad({
    super.key,
    required this.layout,
    required this.inputType,
    required this.showSubmitButton,
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
    required this.onSubmit,
  });

  final KeypadLayout layout;
  final AnswerInputType inputType;
  final bool showSubmitButton;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final rows = layout == KeypadLayout.phone
        ? const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ]
        : const [
            ['7', '8', '9'],
            ['4', '5', '6'],
            ['1', '2', '3'],
          ];

    final specialKey = switch (inputType) {
      AnswerInputType.fraction => '/',
      AnswerInputType.decimal => '.',
      AnswerInputType.integer => 'C',
    };

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        decoration: BoxDecoration(
          color: p.keypadBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final row in rows) ...[
                Row(
                  children: [
                    for (var i = 0; i < row.length; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: _InstantKey(
                          label: row[i],
                          bgColor: p.keypadKeyBg,
                          fgColor: p.textPrimary,
                          onTrigger: () => onDigit(row[i]),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: _InstantKey(
                      label: specialKey,
                      bgColor: p.accentSoft,
                      fgColor: p.accent,
                      fontSize: specialKey == '/' ? 26 : 24,
                      onTrigger: () {
                        if (specialKey == 'C') {
                          onClear();
                        } else {
                          onDigit(specialKey);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _InstantKey(
                      label: '0',
                      bgColor: p.keypadKeyBg,
                      fgColor: p.textPrimary,
                      onTrigger: () => onDigit('0'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _InstantKey(
                      icon: Icons.backspace_outlined,
                      bgColor: p.accentSoft,
                      fgColor: p.accent,
                      onTrigger: onBackspace,
                      onLongPress: onClear,
                    ),
                  ),
                ],
              ),
              if (showSubmitButton) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: _InstantKey(
                    icon: Icons.check_rounded,
                    label: 'OK',
                    bgColor: p.accent,
                    fgColor: p.onAccent,
                    height: 50,
                    fontSize: 18,
                    onTrigger: onSubmit,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InstantKey extends StatefulWidget {
  const _InstantKey({
    this.label,
    this.icon,
    required this.bgColor,
    required this.fgColor,
    required this.onTrigger,
    this.onLongPress,
    this.height = 58,
    this.fontSize = 26,
  });

  final String? label;
  final IconData? icon;
  final Color bgColor;
  final Color fgColor;
  final VoidCallback onTrigger;
  final VoidCallback? onLongPress;
  final double height;
  final double fontSize;

  @override
  State<_InstantKey> createState() => _InstantKeyState();
}

class _InstantKeyState extends State<_InstantKey> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) {
        setState(() => _pressed = true);
        widget.onTrigger();
      },
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: GestureDetector(
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1.0,
          duration: const Duration(milliseconds: 55),
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: _pressed
                  ? widget.bgColor.withValues(alpha: 0.78)
                  : widget.bgColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: _pressed
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Center(
              child: widget.icon != null && widget.label == null
                  ? Icon(widget.icon, color: widget.fgColor, size: 24)
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(widget.icon, color: widget.fgColor, size: 20),
                          const SizedBox(width: 6),
                        ],
                        if (widget.label != null)
                          Text(
                            widget.label!,
                            style: TextStyle(
                              fontSize: widget.fontSize,
                              fontWeight: FontWeight.w600,
                              color: widget.fgColor,
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
