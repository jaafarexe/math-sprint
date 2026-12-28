import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/app_settings.dart';
import 'package:math_sprint/domain/models/math_question.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';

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

    final deck = Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: p.keypadBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(
          top: BorderSide(
            color: p.useLiquidGlass ? p.glassHighlight : p.cardBorder,
            width: 1,
          ),
        ),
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
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: p.useLiquidGlass
          ? ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(30),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: deck,
              ),
            )
          : deck,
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
    final p = context.palette;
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
          duration: Duration(milliseconds: _pressed ? 45 : 140),
          curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _pressed
                      ? widget.bgColor.withValues(alpha: 0.65)
                      : Color.lerp(
                          widget.bgColor,
                          Colors.white,
                          p.isDark ? 0.08 : 0.25,
                        )!,
                  _pressed
                      ? widget.bgColor.withValues(alpha: 0.65)
                      : widget.bgColor,
                ],
              ),
              border: Border.all(
                color: p.isDark
                    ? Colors.white.withValues(alpha: _pressed ? 0.28 : 0.12)
                    : Colors.white.withValues(alpha: 0.85),
                width: 1,
              ),
              boxShadow: _pressed || p.isOled
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: p.isDark ? 0.22 : 0.055,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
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
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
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
