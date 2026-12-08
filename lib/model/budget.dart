// Monthly budget limit set by the user (year, month, and money amount).

class Budget {
  final int year;
  final int month; // 1 to 12
  final double amount;

  Budget(this.year, this.month, this.amount) {
    if (month < 1 || month > 12) {
      throw ArgumentError('Month must be 1 to 12');
    }
    if (amount <= 0) {
      throw ArgumentError('Budget must be more than 0');
    }
  }
}
