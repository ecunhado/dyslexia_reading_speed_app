import 'package:material_ui/material_ui.dart';

import '../../theme/brand.dart';
import '../ui_scale.dart';

/// Upper-case title with a light and a bold part, like the website's
/// "ONDE **ESTAMOS**" headings.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, required this.color});

  final (String, String) title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final k = UiScale.of(context);
    final (light, bold) = title;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${light.toUpperCase()} ',
            style: const TextStyle(fontWeight: FontWeight.w300),
          ),
          TextSpan(text: bold.toUpperCase()),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: displayStyle(
        13 * k,
        weight: FontWeight.w700,
        color: color,
        letterSpacing: 1.5 * k,
        height: 1.25,
      ),
    );
  }
}
