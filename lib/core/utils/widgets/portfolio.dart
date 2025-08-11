import 'package:forex/models/trade.dart';

class Portfolio {
  double balance = 10000.0;
  double equity = 10000.0;
  List<Trade> trades = [];
  List<String> notifications = [];

  void addTrade(Trade trade) {
    trades.add(trade);
    addNotification('تم فتح صفقة ${trade.type} جديدة لـ ${trade.pair}');
  }

  void closeTrade(String tradeId, double closePrice) {
    Trade? trade = trades.firstWhere((t) => t.id == tradeId);
    trade.closeTrade(closePrice);
    balance += trade.profit!;
    equity = balance + getUnrealizedPnL();
    addNotification(
      'تم إغلاق صفقة ${trade.pair} بربح/خسارة: \$${trade.profit!.toStringAsFixed(2)}',
    );
  }

  double getTotalProfit() {
    return trades
        .where((t) => t.profit != null)
        .fold(0, (sum, t) => sum + t.profit!);
  }

  double getUnrealizedPnL() {
    // حساب الربح/الخسارة للصفقات المفتوحة
    return trades.where((t) => t.status == 'open').fold(0, (sum, t) {
      // هذا يحتاج إلى السعر الحالي للحساب الدقيق
      return sum;
    });
  }

  List<Trade> getOpenTrades() {
    return trades.where((t) => t.status == 'open').toList();
  }

  List<Trade> getClosedTrades() {
    return trades.where((t) => t.status == 'closed').toList();
  }

  void addNotification(String message) {
    notifications.insert(
      0,
      '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')} - $message',
    );
    if (notifications.length > 20) {
      notifications.removeLast();
    }
  }
}
