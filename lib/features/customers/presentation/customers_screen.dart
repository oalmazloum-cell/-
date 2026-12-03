import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/search_field.dart';
import '../application/customer_providers.dart';
import 'customer_form_screen.dart';
import 'widgets/customer_tile.dart';

/// Customers list with search, add and edit.
class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  void _openForm(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const CustomerFormScreen()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(filteredCustomersProvider);
    final hasQuery = ref.watch(customerQueryProvider).trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('الزبائن')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        backgroundColor: AppColors.purple,
        foregroundColor: AppColors.textPrimary,
        icon: const Icon(Icons.person_add_alt_outlined),
        label: const Text('زبون جديد'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
            child: SearchField(
              hint: 'ابحث بالاسم أو اللقب أو الرقم',
              onChanged: ref.read(customerQueryProvider.notifier).set,
            ),
          ),
          Expanded(
            child: customers.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'حدث خطأ',
                subtitle: '$e',
                color: AppColors.red,
              ),
              data: (list) {
                if (list.isEmpty) {
                  return hasQuery
                      ? const EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'لا يوجد زبون بهذا الاسم',
                        )
                      : const EmptyState(
                          icon: Icons.people_outline_rounded,
                          title: 'لا يوجد زبائن بعد',
                          subtitle: 'اضغط "زبون جديد" لإضافة أول زبون',
                          color: AppColors.purple,
                        );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => CustomerTile(
                    customer: list[i],
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.customerDetail,
                      arguments: list[i].id,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
