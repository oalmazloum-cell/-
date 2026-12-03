import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tabs reachable from the bottom bar (the mic is an action, not a tab).
enum ShellTab { home, reports }

class ShellTabNotifier extends Notifier<ShellTab> {
  @override
  ShellTab build() => ShellTab.home;

  void select(ShellTab tab) => state = tab;
}

final shellTabProvider = NotifierProvider<ShellTabNotifier, ShellTab>(
  ShellTabNotifier.new,
);
