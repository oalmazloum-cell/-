import '../../../core/text/arabic_normalizer.dart';
import '../domain/customer.dart';

/// Filters customers by name, nickname or phone using Arabic normalization.
/// Every word of the query must match.
List<Customer> searchCustomers(List<Customer> customers, String query) {
  final words = normalizeArabic(query).split(' ').where((w) => w.isNotEmpty);
  if (words.isEmpty) return customers;
  return customers.where((c) {
    final haystack = normalizeArabic('${c.name} ${c.nickname} ${c.phone}');
    return words.every(haystack.contains);
  }).toList();
}

/// Sorts by most recently updated first.
List<Customer> sortByRecent(List<Customer> customers) =>
    [...customers]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
