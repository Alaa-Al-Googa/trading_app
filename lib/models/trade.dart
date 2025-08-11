class Trade {
  final String id;
  final String pair;
  final String type;
  final double amount;
  final double price;
  final DateTime time;
  double? exitPrice;
  DateTime? exitTime;
  double? profit;
  String status; // 'open', 'closed', 'pending'

  Trade({
    required this.id,
    required this.pair,
    required this.type,
    required this.amount,
    required this.price,
    required this.time,
    this.exitPrice,
    this.exitTime,
    this.profit,
    this.status = 'open',
  });

  void closeTrade(double closePrice) {
    exitPrice = closePrice;
    exitTime = DateTime.now();
    status = 'closed';

    double priceDiff = closePrice - price;
    if (type == 'SELL') {
      priceDiff = -priceDiff;
    }
    profit = priceDiff * amount;
  }
}
