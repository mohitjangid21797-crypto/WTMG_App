import 'package:material_ui/material_ui.dart';
import '../core/constants/app_strings.dart';
import '../core/navigation/app_navigation.dart';
import '../core/navigation/route_names.dart';
import '../core/storage/session_storage.dart';
import '../data/services/wtmg_api_client.dart';
import '../state/app_state.dart';
import 'app_routes.dart';
import 'app_theme.dart';

class WtmgApp extends StatefulWidget {
  const WtmgApp({
    super.key,
    this.appState,
    this.sessionStorage,
    this.apiClient,
    this.bootstrapOnStart = true,
  });

  final AppState? appState;
  final SessionStorage? sessionStorage;
  final WtmgApiClient? apiClient;
  final bool bootstrapOnStart;

  @override
  State<WtmgApp> createState() => _WtmgAppState();
}

class _WtmgAppState extends State<WtmgApp> {
  late final AppState _appState;
  late final bool _ownsAppState;

  @override
  void initState() {
    super.initState();
    if (widget.appState != null) {
      _appState = widget.appState!;
      _ownsAppState = false;
    } else {
      _appState = AppState(
        sessionStorage: widget.sessionStorage,
        apiClient: widget.apiClient,
      );
      _ownsAppState = true;
    }
    if (widget.bootstrapOnStart) {
      _appState.bootstrapSession();
    }
  }

  @override
  void dispose() {
    if (_ownsAppState) {
      _appState.dispose();
    }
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
