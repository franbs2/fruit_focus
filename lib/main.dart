import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/pomodoro_provider.dart';
import 'services/notification_service.dart';
import 'services/stats_service.dart';
import 'services/window_service.dart';
import 'widgets/config_screen.dart';
import 'widgets/floating_widget_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final windowService = WindowService();
  await windowService.initialize();
  runApp(FruitFocusApp(windowService: windowService));
}

class FruitFocusApp extends StatelessWidget {
  const FruitFocusApp({
    super.key,
    this.windowService,
    this.statsService,
    this.notificationService,
  });

  final WindowService? windowService;
  final StatsService? statsService;
  final NotificationService? notificationService;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PomodoroProvider(
        windowService: windowService,
        statsService: statsService,
        notificationService: notificationService,
      )..init(),
      child: MaterialApp(
        title: 'Fruit Focus',
        debugShowCheckedModeBanner: false,
        color: Colors.transparent,
        theme: ThemeData.dark(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: Colors.transparent,
          canvasColor: Colors.transparent,
        ),
        home: const _FruitFocusRoot(),
      ),
    );
  }
}

class _FruitFocusRoot extends StatelessWidget {
  const _FruitFocusRoot();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Selector<PomodoroProvider,
          ({bool isFloatingMode, bool isTransitioning})>(
        selector: (_, p) => (
          isFloatingMode: p.isFloatingMode,
          isTransitioning: p.isTransitioning,
        ),
        builder: (_, state, _) {
          if (state.isTransitioning) {
            return const Scaffold(
              backgroundColor: Colors.transparent,
              body: ColoredBox(
                color: Colors.transparent,
                child: SizedBox.expand(),
              ),
            );
          }
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: state.isFloatingMode
                ? const FloatingWidgetScreen()
                : const ConfigScreen(),
          );
        },
      ),
    );
  }
}
