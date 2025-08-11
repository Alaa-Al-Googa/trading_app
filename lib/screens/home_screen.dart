import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forex/models/currency_pair.dart';
import 'package:forex/models/trade.dart';
import 'package:forex/screens/page/market_page.dart';
import 'package:forex/screens/page/notifications_page.dart';
import 'package:forex/screens/page/portfolio_page.dart';
import 'package:forex/screens/page/settings_page.dart';
import 'package:forex/screens/page/trading_page.dart';
import 'package:forex/services/forex_api_service.dart';
import 'package:forex/core/utils/widgets/portfolio.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  Portfolio portfolio = Portfolio();
  List<CurrencyPair> currencyPairs = [];
  Timer? _priceUpdateTimer;
  bool isLoading = true;
  late AnimationController _notificationController;

  @override
  void initState() {
    super.initState();
    _notificationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _initializeCurrencyPairs();
    _startRealTimeUpdates();
  }

  @override
  void dispose() {
    _priceUpdateTimer?.cancel();
    _notificationController.dispose();
    super.dispose();
  }

  void _initializeCurrencyPairs() {
    currencyPairs = [
      CurrencyPair(
        symbol: 'USD/ILS',
        name: 'دولار/شيكل',
        base: 'USD',
        quote: 'ILS',
        price: 3.5284,
        previousPrice: 3.5200,
        change: 0.0084,
        changePercent: 0.24,
        high24h: 3.5300,
        low24h: 3.5100,
        priceHistory: [3.5200, 3.5230, 3.5255, 3.5284],
      ),
      CurrencyPair(
        symbol: 'EUR/USD',
        name: 'يورو/دولار',
        base: 'EUR',
        quote: 'USD',
        price: 1.0847,
        previousPrice: 1.0847,
        change: 0,
        changePercent: 0,
        high24h: 1.0847,
        low24h: 1.0847,
        priceHistory: [1.0847],
      ),
      CurrencyPair(
        symbol: 'GBP/USD',
        name: 'جنيه/دولار',
        base: 'GBP',
        quote: 'USD',
        price: 1.2654,
        previousPrice: 1.2654,
        change: 0,
        changePercent: 0,
        high24h: 1.2654,
        low24h: 1.2654,
        priceHistory: [1.2654],
      ),
      CurrencyPair(
        symbol: 'USD/JPY',
        name: 'دولار/ين',
        base: 'USD',
        quote: 'JPY',
        price: 149.85,
        previousPrice: 149.85,
        change: 0,
        changePercent: 0,
        high24h: 149.85,
        low24h: 149.85,
        priceHistory: [149.85],
      ),
      CurrencyPair(
        symbol: 'USD/CHF',
        name: 'دولار/فرنك',
        base: 'USD',
        quote: 'CHF',
        price: 0.8923,
        previousPrice: 0.8923,
        change: 0,
        changePercent: 0,
        high24h: 0.8923,
        low24h: 0.8923,
        priceHistory: [0.8923],
      ),
      CurrencyPair(
        symbol: 'AUD/USD',
        name: 'أسترالي/دولار',
        base: 'AUD',
        quote: 'USD',
        price: 0.6789,
        previousPrice: 0.6789,
        change: 0,
        changePercent: 0,
        high24h: 0.6789,
        low24h: 0.6789,
        priceHistory: [0.6789],
      ),
      CurrencyPair(
        symbol: 'USD/CAD',
        name: 'دولار/كندي',
        base: 'USD',
        quote: 'CAD',
        price: 1.3456,
        previousPrice: 1.3456,
        change: 0,
        changePercent: 0,
        high24h: 1.3456,
        low24h: 1.3456,
        priceHistory: [1.3456],
      ),
    ];
    setState(() {
      isLoading = false;
    });
  }

  void _startRealTimeUpdates() {
    _priceUpdateTimer = Timer.periodic(Duration(seconds: 5), (timer) async {
      await _updatePricesFromAPI();
    });
  }

  Future<void> _updatePricesFromAPI() async {
    try {
      Map<String, dynamic> apiData = await ForexApiService.getRealTimeRates();
      Map<String, double> rates = Map<String, double>.from(apiData['rates']);

      setState(() {
        for (var pair in currencyPairs) {
          double newPrice;

          if (pair.base == 'USD') {
            // USD/XXX
            newPrice = rates[pair.quote] ?? pair.price;
          } else if (pair.quote == 'USD') {
            // XXX/USD
            newPrice = 1 / (rates[pair.base] ?? (1 / pair.price));
          } else {
            // XXX/YYY
            double baseRate = rates[pair.base] ?? 1.0;
            double quoteRate = rates[pair.quote] ?? 1.0;
            newPrice = quoteRate / baseRate;
          }

          // إضافة تقلب صغير للأسعار لمحاكاة السوق الحقيقي
          double volatility = (Random().nextDouble() - 0.5) * 0.001;
          newPrice = newPrice * (1 + volatility);

          if ((newPrice - pair.price).abs() > 0.0001) {
            pair.updatePrice(newPrice);

            // فحص الصفقات المفتوحة وإرسال تنبيهات
            _checkOpenTrades(pair);
          }
        }
      });
    } catch (e) {
      print('خطأ في تحديث الأسعار: $e');
    }
  }

  void _checkOpenTrades(CurrencyPair pair) {
    List<Trade> openTrades = portfolio.getOpenTrades();
    for (Trade trade in openTrades) {
      if (trade.pair == pair.symbol) {
        double currentPnL = _calculateTradeProfit(trade, pair.price);

        // تنبيه عند الربح/الخسارة الكبيرة
        if (currentPnL.abs() > trade.amount * 0.1) {
          _showPnLNotification(trade, currentPnL);
        }
      }
    }
  }

  double _calculateTradeProfit(Trade trade, double currentPrice) {
    double priceDiff = currentPrice - trade.price;
    if (trade.type == 'SELL') {
      priceDiff = -priceDiff;
    }
    return priceDiff * trade.amount;
  }

  void _showPnLNotification(Trade trade, double pnl) {
    String message = pnl > 0 ? 'ربح' : 'خسارة';
    portfolio.addNotification(
      'صفقة ${trade.pair}: $message \$${pnl.abs().toStringAsFixed(2)}',
    );

    // تأثير بصري للتنبيه
    _notificationController.forward().then((_) {
      _notificationController.reverse();
    });

    HapticFeedback.lightImpact();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Color(0xFF1E2328),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF0B90B)),
              ),
              SizedBox(height: 20),
              Text(
                'جاري تحميل البيانات...',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    List<Widget> _pages = [
      MarketPage(currencyPairs: currencyPairs, portfolio: portfolio),
      TradingPage(
        currencyPairs: currencyPairs,
        portfolio: portfolio,
        onTradeExecuted: _onTradeExecuted,
      ),
      PortfolioPage(
        portfolio: portfolio,
        currencyPairs: currencyPairs,
        onCloseTrade: _closeTrade,
      ),
      NotificationsPage(portfolio: portfolio),
      SettingsPage(),
    ];

    return Scaffold(
      backgroundColor: Color(0xFF1E2328),
      body: AnimatedSwitcher(
        duration: Duration(milliseconds: 300),
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Color(0xFF2B2F36),
          selectedItemColor: Color(0xFFF0B90B),
          unselectedItemColor: Colors.grey,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold),
          items: [
            BottomNavigationBarItem(
              icon: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                padding: EdgeInsets.all(_selectedIndex == 0 ? 8 : 4),
                decoration: BoxDecoration(
                  color: _selectedIndex == 0
                      ? Color(0xFFF0B90B).withOpacity(0.1)
                      : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.trending_up),
              ),
              label: 'السوق',
            ),
            BottomNavigationBarItem(
              icon: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                padding: EdgeInsets.all(_selectedIndex == 1 ? 8 : 4),
                decoration: BoxDecoration(
                  color: _selectedIndex == 1
                      ? Color(0xFFF0B90B).withOpacity(0.1)
                      : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.swap_horiz),
              ),
              label: 'التداول',
            ),
            BottomNavigationBarItem(
              icon: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                padding: EdgeInsets.all(_selectedIndex == 2 ? 8 : 4),
                decoration: BoxDecoration(
                  color: _selectedIndex == 2
                      ? Color(0xFFF0B90B).withOpacity(0.1)
                      : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.account_balance_wallet),
              ),
              label: 'المحفظة',
            ),
            BottomNavigationBarItem(
              icon: Stack(
                children: [
                  AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    padding: EdgeInsets.all(_selectedIndex == 3 ? 8 : 4),
                    decoration: BoxDecoration(
                      color: _selectedIndex == 3
                          ? Color(0xFFF0B90B).withOpacity(0.1)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.notifications),
                  ),
                  if (portfolio.notifications.isNotEmpty)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: AnimatedBuilder(
                        animation: _notificationController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: 1.0 + _notificationController.value * 0.3,
                            child: Container(
                              padding: EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              constraints: BoxConstraints(
                                minWidth: 12,
                                minHeight: 12,
                              ),
                              child: Text(
                                '${portfolio.notifications.length > 9 ? '9+' : portfolio.notifications.length}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
              label: 'التنبيهات',
            ),
            BottomNavigationBarItem(
              icon: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                padding: EdgeInsets.all(_selectedIndex == 4 ? 8 : 4),
                decoration: BoxDecoration(
                  color: _selectedIndex == 4
                      ? Color(0xFFF0B90B).withOpacity(0.1)
                      : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.settings),
              ),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }

  void _onTradeExecuted() {
    setState(() {});
    HapticFeedback.mediumImpact();
  }

  void _closeTrade(String tradeId) {
    // العثور على الصفقة والزوج المناسب
    Trade? trade = portfolio.trades.firstWhere((t) => t.id == tradeId);
    CurrencyPair? pair = currencyPairs.firstWhere(
      (p) => p.symbol == trade.pair,
    );

    portfolio.closeTrade(tradeId, pair.price);
    setState(() {});
    HapticFeedback.heavyImpact();
  }
}
