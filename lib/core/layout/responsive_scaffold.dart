import 'package:material_ui/material_ui.dart';

class ResponsiveScaffold extends StatelessWidget {
  const ResponsiveScaffold({
    super.key,
    required this.phoneBody,
    this.tabletBody,
    this.breakpoint = 760,
  });

  final Widget phoneBody;
  final Widget? tabletBody;
  final double breakpoint;

  static bool isTablet(BuildContext context, {double breakpoint = 760}) {
    return MediaQuery.sizeOf(context).width >= breakpoint;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= breakpoint && tabletBody != null) {
          return tabletBody!;
        }
        return phoneBody;
      },
    );
  }
}
