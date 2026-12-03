/// Static demo data used only until real storage is added (phase 2).
class DemoAccount {
  const DemoAccount({
    required this.name,
    required this.nickname,
    required this.balance,
    required this.lastActivity,
    required this.isDebt,
  });

  final String name;
  final String nickname;
  final double balance;
  final String lastActivity;

  /// Whether the last operation was a debt (true) or a payment (false).
  final bool isDebt;
}

const demoAccounts = <DemoAccount>[
  DemoAccount(
    name: 'أحمد سالم',
    nickname: 'أبو محمد',
    balance: 320,
    lastActivity: 'اليوم · 10:24 ص',
    isDebt: true,
  ),
  DemoAccount(
    name: 'محمود عيسى',
    nickname: 'الحلاق',
    balance: 145.5,
    lastActivity: 'اليوم · 9:02 ص',
    isDebt: false,
  ),
  DemoAccount(
    name: 'سمير النجار',
    nickname: 'أبو خليل',
    balance: 890,
    lastActivity: 'أمس · 7:45 م',
    isDebt: true,
  ),
  DemoAccount(
    name: 'خالد حمدان',
    nickname: '',
    balance: 60,
    lastActivity: 'أمس · 1:10 م',
    isDebt: false,
  ),
  DemoAccount(
    name: 'يوسف أبو شمالة',
    nickname: 'أبو العبد',
    balance: 1250,
    lastActivity: 'الإثنين · 6:30 م',
    isDebt: true,
  ),
];
