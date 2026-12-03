/// "على N زبائن" with correct Arabic number agreement.
String indebtedCustomersLabel(int count) {
  if (count <= 0) return 'لا توجد ديون';
  if (count == 1) return 'على زبون واحد';
  if (count == 2) return 'على زبونين';
  if (count <= 10) return 'على $count زبائن';
  return 'على $count زبوناً';
}
