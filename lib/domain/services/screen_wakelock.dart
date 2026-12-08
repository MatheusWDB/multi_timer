abstract interface class ScreenWakelock {
  Future<void> enable();
  Future<void> disable();
}
