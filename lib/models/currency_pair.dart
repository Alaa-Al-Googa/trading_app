class CurrencyPair {
  final String symbol;
  final String name;
  final String base;
  final String quote;
  double price;
  double previousPrice;
  double change;
  double changePercent;
  double high24h;
  double low24h;
  List<double> priceHistory;

  CurrencyPair({
    required this.symbol,
    required this.name,
    required this.base,
    required this.quote,
    required this.price,
    required this.previousPrice,
    required this.change,
    required this.changePercent,
    required this.high24h,
    required this.low24h,
    required this.priceHistory,
  });

  void updatePrice(double newPrice) {
    previousPrice = price;
    price = newPrice;
    change = newPrice - previousPrice;
    changePercent = (change / previousPrice) * 100;

    // تحديث أعلى وأقل سعر
    if (newPrice > high24h) high24h = newPrice;
    if (newPrice < low24h) low24h = newPrice;

    // إضافة إلى التاريخ
    priceHistory.add(newPrice);
    if (priceHistory.length > 50) {
      priceHistory.removeAt(0);
    }
  }
}
