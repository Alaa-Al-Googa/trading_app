import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forex/models/currency_pair.dart';
import 'package:forex/models/trade.dart';
import 'package:forex/core/utils/widgets/portfolio.dart';

class PortfolioPage extends StatefulWidget {
  final Portfolio portfolio;
  final List<CurrencyPair> currencyPairs;
  final Function(String) onCloseTrade;

  PortfolioPage({
    required this.portfolio,
    required this.currencyPairs,
    required this.onCloseTrade,
  });

  @override
  _PortfolioPageState createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1E2328),
      appBar: AppBar(
        centerTitle: true,
        title: Text('المحفظة', style: TextStyle(color: Colors.white)),
        backgroundColor: Color(0xFF2B2F36),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Color(0xFFF0B90B),
          labelColor: Color(0xFFF0B90B),
          unselectedLabelColor: Colors.grey,
          tabs: [
            Tab(text: 'الصفقات المفتوحة'),
            Tab(text: 'تاريخ الصفقات'),
          ],
        ),
      ),
      body: Column(
        children: [
          // إحصائيات المحفظة
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2B2F36), Color(0xFF1E2328)],
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildPortfolioStat(
                      'الرصيد الحالي',
                      '${widget.portfolio.balance.toStringAsFixed(2)}',
                      Icons.account_balance_wallet,
                      Colors.blue,
                    ),
                    _buildPortfolioStat(
                      'القيمة الإجمالية',
                      '${widget.portfolio.equity.toStringAsFixed(2)}',
                      Icons.trending_up,
                      Colors.green,
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildPortfolioStat(
                      'إجمالي الربح/الخسارة',
                      '${widget.portfolio.getTotalProfit().toStringAsFixed(2)}',
                      Icons.show_chart,
                      widget.portfolio.getTotalProfit() >= 0
                          ? Colors.green
                          : Colors.red,
                    ),
                    _buildPortfolioStat(
                      'عدد الصفقات',
                      '${widget.portfolio.trades.length}',
                      Icons.list,
                      Colors.orange,
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildPortfolioStat(
                      'الصفقات المفتوحة',
                      '${widget.portfolio.getOpenTrades().length}',
                      Icons.open_in_new,
                      Colors.cyan,
                    ),
                    _buildPortfolioStat(
                      'الصفقات المربحة',
                      '${widget.portfolio.getClosedTrades().where((t) => t.profit != null && t.profit! > 0).length}',
                      Icons.trending_up,
                      Colors.green,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // التبويبات
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildOpenTradesTab(), _buildClosedTradesTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortfolioStat(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(color: Colors.grey[400], fontSize: 11),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildOpenTradesTab() {
    List<Trade> openTrades = widget.portfolio.getOpenTrades();

    if (openTrades.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 80, color: Colors.grey[600]),
            SizedBox(height: 16),
            Text(
              'لا يوجد صفقات مفتوحة',
              style: TextStyle(color: Colors.grey[400], fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              'ابدأ التداول من صفحة التداول',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: openTrades.length,
      itemBuilder: (context, index) {
        Trade trade = openTrades[index];
        CurrencyPair? pair = widget.currencyPairs.firstWhere(
          (p) => p.symbol == trade.pair,
        );
        double currentPnL = _calculateCurrentPnL(trade, pair.price);

        return Container(
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Color(0xFF2B2F36),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: currentPnL >= 0
                  ? Colors.green.withOpacity(0.3)
                  : Colors.red.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: ExpansionTile(
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: trade.type == 'BUY'
                      ? [Colors.green.withOpacity(0.8), Colors.green]
                      : [Colors.red.withOpacity(0.8), Colors.red],
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(
                trade.type == 'BUY' ? Icons.trending_up : Icons.trending_down,
                color: Colors.white,
                size: 24,
              ),
            ),
            title: Row(
              children: [
                Text(
                  '${trade.pair} - ${trade.type}',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: currentPnL >= 0
                        ? Colors.green.withOpacity(0.2)
                        : Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${currentPnL >= 0 ? '+' : ''}\${currentPnL.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: currentPnL >= 0 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(
                  'المبلغ: \${trade.amount}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
                Text(
                  'سعر الدخول: ${trade.price.toStringAsFixed(4)}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
                Text(
                  'السعر الحالي: ${pair.price.toStringAsFixed(4)}',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildTradeDetail(
                          'وقت الفتح',
                          '${trade.time.hour}:${trade.time.minute.toString().padLeft(2, '0')}',
                        ),
                        _buildTradeDetail('النوع', trade.type),
                        _buildTradeDetail('الحالة', 'مفتوحة'),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _closeTrade(trade.id),
                            icon: Icon(Icons.close, color: Colors.white),
                            label: Text(
                              'إغلاق الصفقة',
                              style: TextStyle(color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _modifyTrade(trade),
                            icon: Icon(Icons.edit, color: Colors.white),
                            label: Text(
                              'تعديل',
                              style: TextStyle(color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildClosedTradesTab() {
    List<Trade> closedTrades = widget.portfolio
        .getClosedTrades()
        .reversed
        .toList();

    if (closedTrades.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 80, color: Colors.grey[600]),
            SizedBox(height: 16),
            Text(
              'لا يوجد صفقات مغلقة',
              style: TextStyle(color: Colors.grey[400], fontSize: 18),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: closedTrades.length,
      itemBuilder: (context, index) {
        Trade trade = closedTrades[index];

        return Container(
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Color(0xFF2B2F36),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: trade.profit! >= 0
                  ? Colors.green.withOpacity(0.3)
                  : Colors.red.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: trade.profit! >= 0
                      ? [Colors.green.withOpacity(0.8), Colors.green]
                      : [Colors.red.withOpacity(0.8), Colors.red],
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(
                trade.profit! >= 0 ? Icons.trending_up : Icons.trending_down,
                color: Colors.white,
                size: 24,
              ),
            ),
            title: Row(
              children: [
                Text(
                  '${trade.pair} - ${trade.type}',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: trade.profit! >= 0
                        ? Colors.green.withOpacity(0.2)
                        : Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${trade.profit! >= 0 ? '+' : ''}\${trade.profit!.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: trade.profit! >= 0 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'المبلغ: \${trade.amount}',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                    Text(
                      'الفتح: ${trade.price.toStringAsFixed(4)}',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'الإغلاق: ${trade.exitPrice?.toStringAsFixed(4) ?? 'N/A'}',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                    Text(
                      'المدة: ${_calculateTradeDuration(trade)}',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTradeDetail(String title, String value) {
    return Column(
      children: [
        Text(title, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  double _calculateCurrentPnL(Trade trade, double currentPrice) {
    double priceDiff = currentPrice - trade.price;
    if (trade.type == 'SELL') {
      priceDiff = -priceDiff;
    }
    return priceDiff * trade.amount;
  }

  String _calculateTradeDuration(Trade trade) {
    if (trade.exitTime == null) return 'مفتوحة';

    Duration duration = trade.exitTime!.difference(trade.time);
    if (duration.inDays > 0) {
      return '${duration.inDays}د';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}س';
    } else {
      return '${duration.inMinutes}ق';
    }
  }

  void _closeTrade(String tradeId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF2B2F36),
        title: Text('إغلاق الصفقة', style: TextStyle(color: Colors.white)),
        content: Text(
          'هل أنت متأكد من إغلاق هذه الصفقة؟',
          style: TextStyle(color: Colors.grey[400]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onCloseTrade(tradeId);
              HapticFeedback.heavyImpact();
            },
            child: Text('إغلاق', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _modifyTrade(Trade trade) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFF2B2F36),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'تعديل الصفقة',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            Text(
              'سيتم إضافة ميزات تعديل الصفقة في التحديث القادم',
              style: TextStyle(color: Colors.grey[400]),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('موافق'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFF0B90B),
                foregroundColor: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
