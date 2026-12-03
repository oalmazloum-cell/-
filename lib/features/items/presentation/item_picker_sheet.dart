import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/picker_sheet.dart';
import '../application/item_providers.dart';
import '../application/item_search.dart';
import '../domain/shop_item.dart';
import 'widgets/item_tile.dart';

/// Lets the user search and pick an item.
Future<ShopItem?> pickItem(BuildContext context) =>
    showPickerSheet<ShopItem>(context, const _ItemPicker());

class _ItemPicker extends ConsumerStatefulWidget {
  const _ItemPicker();

  @override
  ConsumerState<_ItemPicker> createState() => _ItemPickerState();
}

class _ItemPickerState extends ConsumerState<_ItemPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(itemsProvider).value ?? const [];
    final list = searchItems(all, _query);
    return PickerSheet(
      title: 'اختر صنفاً',
      searchHint: 'ابحث باسم الصنف',
      onSearch: (q) => setState(() => _query = q),
      body: list.isEmpty
          ? EmptyState(
              icon: Icons.inventory_2_outlined,
              title: all.isEmpty
                  ? 'لا يوجد أصناف بعد'
                  : 'لا يوجد صنف بهذا الاسم',
              subtitle: all.isEmpty ? 'أضف الأصناف من شاشة الأصناف' : null,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => ItemTile(
                item: list[i],
                onTap: () => Navigator.of(context).pop(list[i]),
              ),
            ),
    );
  }
}
