import 'package:material_ui/material_ui.dart';

String formatReportDate(DateTime date) =>
    '${date.day} ${_monthName(date.month)} ${date.year}';

IconData categoryIcon(String category) {
  switch (category) {
    case 'ID Card':
      return Icons.badge_outlined;
    case 'Wallet':
      return Icons.account_balance_wallet_outlined;
    case 'Books':
      return Icons.menu_book_outlined;
    case 'Mobile':
      return Icons.phone_android;
    case 'Keys':
      return Icons.key_outlined;
    case 'Bottle':
      return Icons.local_drink;
    case 'Bag':
      return Icons.backpack_outlined;
    default:
      return Icons.inventory_2_outlined;
  }
}

String _monthName(int month) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];
  return months[month - 1];
}
