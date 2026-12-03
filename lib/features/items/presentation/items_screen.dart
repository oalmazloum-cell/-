import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/search_field.dart';
import '../application/item_providers.dart';
import '../domain/shop_item.dart';
import 'item_form_screen.dart';
import 'widgets/item_tile.dart';

/// Items list with search, add and edit.
class ItemsScreen extends ConsumerWidget {
  const ItemsScreen({super.key});

  void _openForm(BuildContext context, [ShopItem? item]) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => ItemFormScreen(item: item)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(filteredItemsProvider);
    final hasQuery = ref.watch(itemQueryProvider).trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('الأصناف')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        backgroundColor: AppColors.yellow,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.add_rounded),
        label: const Text('صنف جديد'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
            child: SearchField(
              hint: 'ابحث باسم الصنف أو اسمه الآخر',
              onChanged: ref.read(itemQueryProvider.notifier).set,
            ),
          ),
          Expanded(
            child: items.when(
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
                          title: 'لا يوجد صنف بهذا الاسم',
                        )
                      : const EmptyState(
                          icon: Icons.inventory_2_outlined,
                          title: 'لا يوجد أصناف بعد',
                          subtitle: 'اضغط "صنف جديد" لإضافة أول صنف',
                          color: AppColors.yellow,
                        );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => ItemTile(
                    item: list[i],
                    onTap: () => _openForm(context, list[i]),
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
