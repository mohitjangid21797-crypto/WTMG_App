import 'package:material_ui/material_ui.dart';
import '../core/constants/app_strings.dart';
import '../core/navigation/app_navigation.dart';
import '../core/navigation/route_names.dart';
import '../state/app_state.dart';
import 'app_routes.dart';
import 'app_theme.dart';

class WtmgApp extends StatefulWidget {
  const WtmgApp({super.key});

  @override
  State<WtmgApp> createState() => _WtmgAppState();
}

class _WtmgAppState extends State<WtmgApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      appState: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          return MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            navigatorKey: AppNavigation.navigatorKey,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _appState.themeMode,
            initialRoute: RouteNames.home,
            onGenerateRoute: AppRoutes.onGenerateRoute,
          );
        },
      ),
    );
  }
}
