import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/layout/content_width.dart';
import '../../../core/widgets/app_card.dart';

class AdminAccessDenied extends StatelessWidget {
  const AdminAccessDenied({
    super.key,
    required this.requiredRole,
    this.details,
  });

  final String requiredRole;
  final String? details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final danger = AppColors.danger(isDark);
    final muted = AppColors.mutedText(isDark);

    return SingleChildScrollView(
      child: ContentWidth(
        maxWidth: 520,
        child: AppCard(
          backgroundColor: AppColors.elevatedSurface(isDark),
          borderColor: danger.withAlpha(isDark ? 120 : 90),
          showShadow: false,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.gpp_bad_outlined, size: 46, color: danger),
              const SizedBox(height: 12),
              Text(
                'Access Denied',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                details ??
                    'This administration area requires server-verified "$requiredRole" permissions. Administrative privileges cannot be granted from the client app.',
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
