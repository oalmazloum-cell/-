import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/picker_sheet.dart';
import '../application/customer_providers.dart';
import '../application/customer_search.dart';
import '../domain/customer.dart';
import 'customer_form_screen.dart';
import 'widgets/customer_tile.dart';

/// Lets the user search and pick a customer (or add a new one).
Future<Customer?> pickCustomer(BuildContext context) =>
    showPickerSheet<Customer>(context, const _CustomerPicker());

class _CustomerPicker extends ConsumerStatefulWidget {
  const _CustomerPicker();

  @override
  ConsumerState<_CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends ConsumerState<_CustomerPicker> {
  String _query = '';

  Future<void> _addNew() async {
    final navigator = Navigator.of(context);
    final created = await navigator.push<Customer>(
      MaterialPageRoute(builder: (_) => const CustomerFormScreen()),
    );
    if (created != null) navigator.pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(customersProvider).value ?? const [];
    final list = searchCustomers(all, _query);
    return PickerSheet(
      title: 'اختر الزبون',
      searchHint: 'ابحث بالاسم أو اللقب',
      onSearch: (q) => setState(() => _query = q),
      action: TextButton.icon(
        onPressed: _addNew,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.purple,
          minimumSize: const Size(kMinTapSize, kMinTapSize),
        ),
        icon: const Icon(Icons.person_add_alt_outlined),
        label: const Text('زبون جديد'),
      ),
      body: list.isEmpty
          ? const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'لا يوجد زبون بهذا الاسم',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => CustomerTile(
                customer: list[i],
                onTap: () => Navigator.of(context).pop(list[i]),
              ),
            ),
    );
  }
}
