/// Injectable clock so time-dependent code is testable.
typedef Clock = DateTime Function();

DateTime systemClock() => DateTime.now();
