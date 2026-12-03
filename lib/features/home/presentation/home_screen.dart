import 'package:material_ui/material_ui.dart';

import 'widgets/home_header.dart';
import 'widgets/quick_actions.dart';
import 'widgets/recent_accounts_list.dart';
import 'widgets/total_debts_card.dart';

/// Main dashboard tab.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 120),
        children: const [
          HomeHeader(),
          SizedBox(height: 20),
          TotalDebtsCard(),
          SizedBox(height: 18),
          QuickActions(),
          SizedBox(height: 22),
          RecentAccountsList(),
        ],
      ),
    );
  }
}
