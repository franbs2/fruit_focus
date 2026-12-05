import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fruit_focus/l10n/app_strings.dart';
import 'package:fruit_focus/landing/landing_page.dart';
import 'package:fruit_focus/main.dart';
import 'package:fruit_focus/models/focus_record.dart';
import 'package:fruit_focus/models/fruit_type.dart';
import 'package:fruit_focus/models/session_type.dart';
import 'package:fruit_focus/models/widget_size.dart';
import 'package:fruit_focus/providers/pomodoro_provider.dart';
import 'package:fruit_focus/services/notification_service.dart';
import 'package:fruit_focus/services/stats_service.dart';
import 'package:fruit_focus/services/window_service.dart';
import 'package:fruit_focus/widgets/config_screen.dart';
import 'package:fruit_focus/widgets/floating_widget_screen.dart';
import 'package:fruit_focus/widgets/sliced_fruit_painter.dart';
import 'package:fruit_focus/widgets/stats_tab.dart';

class FakeWindowService extends WindowService {
  bool inFloatingMode = false;
  bool isVisible = true;
  WidgetSize? lastFloatingSize;
  int enterFloatingCount = 0;
  int enterNormalCount = 0;
  final List<String> events = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<void> hide() async {
    isVisible = false;
    events.add('hide');
  }

  @override
  Future<void> show() async {
    isVisible = true;
    events.add('show');
  }

  @override
  Future<void> resizeToFloatingMode({
    WidgetSize widgetSize = WidgetSize.medium,
  }) async {
    inFloatingMode = true;
    lastFloatingSize = widgetSize;
    enterFloatingCount++;
    events.add('resizeFloating');
  }

  @override
  Future<void> resizeToNormalMode() async {
    inFloatingMode = false;
    enterNormalCount++;
    events.add('resizeNormal');
  }

  @override
  Future<void> startDragging() async {}

  @override
  Future<void> close() async {}
}

class FakeNotificationService extends NotificationService {
  const FakeNotificationService();

  @override
  Future<void> notifyPhaseCompleted({
    required SessionType completedPhase,
    required int durationMinutes,
    required String taskName,
    required bool soundEnabled,
    AppLocale locale = AppLocale.pt,
  }) async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Selects fruit in Frutas tab, configures Timer, transitions without flicker, shows hover timer, and cancels',
      (tester) async {
    tester.view.physicalSize = const Size(460, 520);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakeWindow = FakeWindowService();
    await tester.pumpWidget(
      FruitFocusApp(
        windowService: fakeWindow,
        statsService: StatsService(),
        notificationService: const FakeNotificationService(),
      ),
    );
    await tester.pump();

    expect(find.byType(ConfigScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.volume_up_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);

    // Switch to the dedicated Frutas tab (6x4 grid for 24 fruits).
    await tester.tap(find.text('Frutas'));
    await tester.pump();
    expect(find.text('Abacate'), findsOneWidget);
    expect(find.text('Banana'), findsOneWidget);

    await tester.tap(find.text('Kiwi'));
    await tester.pump();
    expect(find.text('Fruta ativa: Kiwi'), findsOneWidget);

    // Switch back to Timer tab to configure duration, size, and start.
    await tester.tap(find.text('Timer'));
    await tester.pump();

    await tester.tap(find.text('G'));
    await tester.enterText(find.byType(TextField), 'Revisar PR');
    await tester.tap(find.text('15 min').first);
    await tester.pump();

    await tester.tap(find.text('Iniciar Foco'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pump();

    expect(fakeWindow.inFloatingMode, isTrue);
    expect(fakeWindow.isVisible, isTrue);
    expect(fakeWindow.events, ['hide', 'resizeFloating', 'show']);
    expect(fakeWindow.lastFloatingSize, WidgetSize.large);
    expect(find.byType(FloatingWidgetScreen), findsOneWidget);
    expect(find.text('Revisar PR'), findsOneWidget);

    final initialOpacity = tester.widget<AnimatedOpacity>(
      find.ancestor(
        of: find.text('15:00'),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(initialOpacity.opacity, 0.0);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.byType(FloatingWidgetScreen)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    final hoverOpacity = tester.widget<AnimatedOpacity>(
      find.ancestor(
        of: find.text('15:00'),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(hoverOpacity.opacity, 1.0);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pump();

    expect(fakeWindow.inFloatingMode, isFalse);
    expect(fakeWindow.isVisible, isTrue);
    expect(find.byType(ConfigScreen), findsOneWidget);
  });

  testWidgets(
      'StatsTab shows category distribution bar, history, and clears cleanly via Provider',
      (tester) async {
    tester.view.physicalSize = const Size(460, 520);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final record = FocusRecord(
      taskName: 'Escrever testes',
      durationMinutes: 25,
      fruitName: 'strawberry',
      category: 'Projetos',
      completedAt: DateTime.now(),
    );
    SharedPreferences.setMockInitialValues({
      'completed_pomodoros': 3,
      'total_focused_minutes': 85,
      'focus_history': jsonEncode([record.toJson()]),
    });

    await tester.pumpWidget(
      FruitFocusApp(
        windowService: FakeWindowService(),
        statsService: StatsService(),
        notificationService: const FakeNotificationService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Estatísticas'));
    await tester.pumpAndSettle();

    expect(find.byType(StatsTab), findsOneWidget);
    expect(find.text('DISTRIBUIÇÃO POR CATEGORIA'), findsOneWidget);
    expect(find.text('Projetos (25m)'), findsOneWidget);
    expect(find.text('Escrever testes'), findsOneWidget);

    await tester.tap(find.text('Limpar'));
    await tester.pumpAndSettle();

    expect(find.text('Limpar histórico?'), findsOneWidget);
    await tester.tap(find.text('Limpar').last);
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma tarefa concluída ainda'), findsOneWidget);
  });

  testWidgets(
      'PomodoroProvider blocks concurrent transitions while isTransitioning',
      (tester) async {
    final fakeWindow = FakeWindowService();
    final provider = PomodoroProvider(
      windowService: fakeWindow,
      statsService: StatsService(),
      notificationService: const FakeNotificationService(),
    );
    await provider.init();

    final first = provider.startFocus();
    expect(provider.isTransitioning, isTrue);

    await provider.startFocus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await first;

    expect(provider.isTransitioning, isFalse);
    expect(provider.isFloatingMode, isTrue);
    expect(fakeWindow.enterFloatingCount, 1);

    provider.dispose();
  });

  testWidgets('FloatingWidgetScreen renders inside ChangeNotifierProvider',
      (tester) async {
    tester.view.physicalSize = const Size(260, 290);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = PomodoroProvider(
      windowService: FakeWindowService(),
      statsService: StatsService(),
      notificationService: const FakeNotificationService(),
    );
    await provider.init();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: Scaffold(
            backgroundColor: Colors.transparent,
            body: FloatingWidgetScreen(),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(FloatingWidgetScreen), findsOneWidget);
  });

  testWidgets('All 24 FruitType values render cleanly with SlicedFruitPainter',
      (tester) async {
    expect(FruitType.values.length, 24);
    for (final fruit in FruitType.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 190,
                height: 190,
                child: CustomPaint(
                  painter: SlicedFruitPainter(fruit: fruit, progress: 0.75),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }
  });

  testWidgets('FruitFocusWebApp renders LandingPage with interactive fruit preview',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: LandingPage(initialLocale: AppLocale.pt),
      ),
    );
    await tester.pump();

    expect(
      find.text('Um timer Pomodoro leve, visual e sem distrações para o seu desktop Linux.'),
      findsOneWidget,
    );
    expect(find.text('Escolha o sabor do seu foco'), findsOneWidget);
    expect(find.text('Como Instalar no Linux'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pump();
    expect(find.text('Pick the flavor of your focus'), findsOneWidget);
    expect(find.text('How to Install on Linux'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
  });

  testWidgets('ConfigScreen switches between Claro/Escuro and PT/EN',
      (tester) async {
    tester.view.physicalSize = const Size(460, 520);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FruitFocusApp(
        windowService: FakeWindowService(),
        statsService: StatsService(),
        notificationService: const FakeNotificationService(),
      ),
    );
    await tester.pump();

    expect(find.text('Iniciar Foco'), findsOneWidget);
    await tester.tap(find.text('Claro'));
    await tester.tap(find.text('EN'));
    await tester.pump();

    expect(find.text('Start Focus'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
  });
}
