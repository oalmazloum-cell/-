import 'package:hisabi/features/customers/domain/customer.dart';
import 'package:hisabi/features/items/domain/shop_item.dart';
import 'package:hisabi/features/voice/domain/voice_parser.dart';

Customer customer(String id, String name, {String nickname = ''}) => Customer(
  id: id,
  name: name,
  nickname: nickname,
  phone: '',
  publicToken: 'token-$id',
  balance: 0,
  totalPurchases: 0,
  totalPaid: 0,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

ShopItem item(
  String id,
  String name,
  String unit,
  double price, [
  List<String> aliases = const [],
]) => ShopItem(id: id, name: name, aliases: aliases, unit: unit, price: price);

final testCustomers = [
  customer('ahmad', 'أحمد سالم'),
  customer('khaled', 'خالد عودة', nickname: 'أبو محمد'),
  customer('samir', 'سمير النجار'),
  customer('ali', 'علي حسن'),
  customer('umyousef', 'أم يوسف'),
  customer('mahmoud', 'محمود شعبان'),
  customer('ibrahim', 'إبراهيم'),
];

final testItems = [
  item('kofta', 'كفتة', 'وقية', 12),
  item('chicken', 'دجاج', 'حبة', 25, ['جاجة', 'فرخة']),
  item('tomato', 'بندورة', 'كيلو', 3, ['طماطم']),
  item('cucumber', 'خيار', 'كيلو', 4),
  item('bread', 'خبز', 'ربطة', 5),
  item('sugar', 'سكر', 'كيلو', 4),
  item('oil', 'زيت زيتون', 'لتر', 30),
  item('milk', 'حليب', 'علبة', 6),
  item('rice', 'رز', 'كيلو', 7, ['أرز']),
  item('egg', 'بيض', 'حبة', 1),
];

VoiceParser testParser({List<Customer>? customers}) =>
    VoiceParser(customers: customers ?? testCustomers, items: testItems);
