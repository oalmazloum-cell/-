import 'package:material_ui/material_ui.dart';

import '../../features/customers/presentation/customer_detail_screen.dart';
import '../../features/customers/presentation/customers_screen.dart';
import '../../features/debts/presentation/new_debt_screen.dart';
import '../../features/items/presentation/items_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/payments/presentation/payment_screen.dart';
import '../../features/voice/presentation/voice_screen.dart';

/// Named routes of the app.
abstract final class AppRoutes {
  static const newDebt = '/debts/new';
  static const payment = '/payments/new';
  static const customers = '/customers';
  static const items = '/items';
  static const voice = '/voice';
  static const notifications = '/notifications';

  /// Argument: the customer id (String).
  static const customerDetail = '/customers/detail';

  static final Map<String, WidgetBuilder> table = {
    newDebt: (c) => NewDebtScreen(initialCustomerId: _argument(c)),
    payment: (c) => PaymentScreen(initialCustomerId: _argument(c)),
    customerDetail: (c) => CustomerDetailScreen(customerId: _argument(c)!),
    customers: (_) => const CustomersScreen(),
    items: (_) => const ItemsScreen(),
    voice: (_) => const VoiceScreen(),
    notifications: (_) => const NotificationsScreen(),
  };

  static String? _argument(BuildContext context) =>
      ModalRoute.of(context)?.settings.arguments as String?;
}
