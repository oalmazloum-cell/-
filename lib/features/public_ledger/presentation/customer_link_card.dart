import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../customers/domain/customer.dart';
import '../application/public_link_providers.dart';
import '../domain/customer_link.dart';

/// "رابط حساب الزبون": send it on WhatsApp or replace it with a new one.
class CustomerLinkCard extends ConsumerWidget {
  const CustomerLinkCard({super.key, required this.customer});

  final Customer customer;

  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = whatsAppUri(
      phone: whatsAppPhone(customer.phone),
      message: customerLinkMessage(
        customerName: customer.name,
        url: customerLinkUrl(customer.publicToken),
      ),
    );
    final ok = await ref.read(linkLauncherProvider)(uri);
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('تعذّر فتح واتساب على هذا الجوال')),
      );
    }
  }

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: 'تغيير الرابط؟',
      message:
          'الرابط القديم سيتوقف عن العمل فوراً، ولازم ترسل الرابط الجديد '
          'للزبون.',
      confirmLabel: 'تغيير الرابط',
      confirmColor: AppColors.orange,
    );
    if (!confirmed) return;
    await ref.read(publicLinkServiceProvider).changeLink(customer.id);
    messenger.showSnackBar(
      const SnackBar(content: Text('تم تغيير الرابط، أرسل الرابط الجديد')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.medium),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.link_rounded, color: AppColors.purple),
              const SizedBox(width: 8),
              Text('رابط حساب الزبون', style: textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'صفحة للقراءة فقط يشوف فيها الزبون مشترياته ودفعاته والمتبقي عليه.',
            style: textTheme.bodySmall?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _send(context, ref),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: AppColors.background,
                  ),
                  icon: const Icon(Icons.send_outlined),
                  label: const Text('إرسال الرابط'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _change(context, ref),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(kMinTapSize, 52),
                    foregroundColor: AppColors.orange,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.medium),
                    ),
                  ),
                  icon: const Icon(Icons.autorenew_rounded),
                  label: const Text('تغيير الرابط'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
