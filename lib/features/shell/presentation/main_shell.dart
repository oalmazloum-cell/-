import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_routes.dart';
import '../../home/presentation/home_screen.dart';
import '../../reports/presentation/reports_screen.dart';
import 'shell_tab_provider.dart';
import 'widgets/app_bottom_bar.dart';

/// Root scaffold holding the tabs and the bottom bar.
class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(shellTabProvider);
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: tab.index,
        children: const [HomeScreen(), ReportsScreen()],
      ),
      bottomNavigationBar: AppBottomBar(
        current: tab,
        onSelect: ref.read(shellTabProvider.notifier).select,
        onMic: () => Navigator.of(context).pushNamed(AppRoutes.voice),
      ),
    );
  }
}
