

class Budget {
  final int year;
  final int month; 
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
