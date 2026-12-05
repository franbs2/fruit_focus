import 'dart:io';

import '../l10n/app_strings.dart';
import '../models/session_type.dart';

/// Handles native Linux desktop notifications (`notify-send`) and soft
/// system completion sounds.
class NotificationService {
  const NotificationService();

  Future<void> notifyPhaseCompleted({
    required SessionType completedPhase,
    required int durationMinutes,
    required String taskName,
    required bool soundEnabled,
    AppLocale locale = AppLocale.pt,
  }) async {
    final s = AppStrings(locale);
    final isFocus = completedPhase == SessionType.focus;
    final trimmedTask = taskName.trim();
    final taskLabel = trimmedTask.isEmpty ? s.untitledFocus : trimmedTask;

    final title = isFocus ? s.focusDoneTitle : s.breakDoneTitle;
    final message =
        isFocus ? s.focusDoneBody(durationMinutes, taskLabel) : s.breakDoneBody;

    await _sendDesktopNotification(title, message);
    if (soundEnabled) {
      await _playSoftSound();
    }
  }

  Future<void> _sendDesktopNotification(String title, String message) async {
    if (!Platform.isLinux) return;
    try {
      await Process.run(
        'notify-send',
        ['-a', 'Fruit Focus', title, message],
        runInShell: true,
      );
    } catch (_) {
      // Silently ignore if notify-send is unavailable in this environment.
    }
  }

  Future<void> _playSoftSound() async {
    if (!Platform.isLinux) return;
    try {
      final result = await Process.run(
        'paplay',
        ['/usr/share/sounds/freedesktop/stereo/complete.oga'],
        runInShell: true,
      );
      if (result.exitCode != 0) {
        await Process.run(
          'canberra-gtk-play',
          ['-i', 'complete'],
          runInShell: true,
        );
      }
    } catch (_) {
      // Silently ignore if audio utilities are unavailable.
    }
  }
}
