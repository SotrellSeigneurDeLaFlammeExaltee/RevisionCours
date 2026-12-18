import 'package:material_ui/material_ui.dart';

/// A number that counts up to [value], for rewards.
class CountUp extends StatelessWidget {
  const CountUp(
    this.value, {
    this.prefix = '',
    this.suffix = '',
    this.from = 0,
    this.style,
    super.key,
  });

  final int value;
  final int from;
  final String prefix;
  final String suffix;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: from.toDouble(), end: value.toDouble()),
    duration: const Duration(milliseconds: 1100),
    curve: Curves.easeOutCubic,
    builder: (context, v, _) =>
        Text('$prefix${v.round()}$suffix', style: style),
  );
}
