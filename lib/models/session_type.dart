/// Active timer phase in the Pomodoro cycle.
enum SessionType {
  focus,
  shortBreak,
  longBreak;

  bool get isBreak => this != SessionType.focus;
}
