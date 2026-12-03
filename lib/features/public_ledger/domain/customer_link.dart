import '../../../core/config/app_config.dart';
import '../../../core/utils/number_parse.dart';

/// The customer's read-only page: `https://…web.app/c/<publicToken>`.
String customerLinkUrl(String publicToken) =>
    '${AppConfig.customerWebBaseUrl}/c/$publicToken';

/// A phone number in WhatsApp's international form (digits only), or null
/// when it cannot be read.
///
/// Local numbers: 059/056 are Palestinian (+970), other 05x numbers are
/// Israeli (+972), as commonly used in Gaza.
String? whatsAppPhone(String phone) {
  var d = toWesternDigits(phone).replaceAll(RegExp(r'[^0-9+]'), '');
  if (d.startsWith('+')) d = d.substring(1);
  if (d.startsWith('00')) d = d.substring(2);
  d = d.replaceAll('+', '');
  if (d.startsWith('970') || d.startsWith('972')) {
    return d.length >= 11 ? d : null;
  }
  if (d.startsWith('0') && d.length == 10 && d[1] == '5') {
    final prefix = d.startsWith('059') || d.startsWith('056') ? '970' : '972';
    return '$prefix${d.substring(1)}';
  }
  if (d.length == 9 && d.startsWith('5')) {
    final prefix = d.startsWith('59') || d.startsWith('56') ? '970' : '972';
    return '$prefix$d';
  }
  return null;
}

/// The message sent with the link.
String customerLinkMessage({
  required String customerName,
  required String url,
}) =>
    'مرحباً $customerName،\n'
    'هذا رابط حسابك في ${AppConfig.shopName}، تقدر تشوف فيه '
    'المشتريات والدفعات والمتبقي عليك في أي وقت:\n$url';

/// WhatsApp chat with [phone] (or a contact picker when unknown) and the
/// message ready to send.
Uri whatsAppUri({required String? phone, required String message}) => Uri(
  scheme: 'https',
  host: 'wa.me',
  path: phone == null ? '/' : '/$phone',
  queryParameters: {'text': message},
);
