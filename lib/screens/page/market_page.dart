// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:forex/core/utils/widgets/portfolio.dart';
// import 'package:forex/models/currency_pair.dart';
// import 'package:forex/services/forex_api_service.dart';

// class MarketPage extends StatefulWidget {
//   final Portfolio portfolio;

//   MarketPage({
//     required this.portfolio,
//     required List<CurrencyPair> currencyPairs,
//   });

//   @override
//   _MarketPageState createState() => _MarketPageState();
// }

// class _MarketPageState extends State<MarketPage> {
//   String searchQuery = '';
//   Timer? _timer;
//   List<CurrencyPair> currencyPairs = [];
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadInitialData();
//     _startUpdating();
//   }

//   void _loadInitialData() async {
//     _loadNewData();
//   }

//   void _startUpdating() {
//     _timer = Timer.periodic(Duration(seconds: 30), (timer) {
//       _loadNewData();
//     });
//   }

//   void _loadNewData() async {
//     try {
//       final apiData = await ForexApiService.getRealTimeRates();

//       if (apiData != null && apiData['rates'] != null) {
//         final rates = apiData['rates'] as Map<String, dynamic>;

//         List<CurrencyPair> newPairs = [];
//         rates.forEach((currency, rate) {
//           if (currency != 'USD') {
//             // تحقق من صحة البيانات قبل الإنشاء
//             final priceValue = _parsePrice(rate);
//             if (priceValue > 0) {
//               final previousPrice = _getPreviousPrice('USD/$currency');
//               final change = previousPrice != null
//                   ? priceValue - previousPrice
//                   : 0.0;
//               final changePercent = previousPrice != null && previousPrice > 0
//                   ? (change / previousPrice) * 100
//                   : 0.0;

//               newPairs.add(
//                 CurrencyPair(
//                   symbol: 'USD/$currency',
//                   name: _getCurrencyName(currency),
//                   base: 'USD',
//                   quote: currency,
//                   price: priceValue,
//                   previousPrice: previousPrice ?? 0.0,
//                   change: change,
//                   changePercent: changePercent,
//                   high24h: priceValue * 1.02,
//                   low24h: priceValue * 0.98,
//                   priceHistory: [],
//                 ),
//               );
//             }
//           }
//         });

//         // لا نحتاج _calculateChanges لأننا حسبناها بالأعلى

//         if (mounted) {
//           setState(() {
//             currencyPairs = newPairs;
//             isLoading = false;
//           });
//         }

//         print('تم تحديث ${currencyPairs.length} زوج عملة');
//       }
//     } catch (e) {
//       print('خطأ في جلب البيانات: $e');
//       if (mounted) {
//         setState(() {
//           isLoading = false;
//         });
//       }

//       // عرض رسالة خطأ للمستخدم
//       if (mounted && currencyPairs.isEmpty) {
//         _showErrorDialog();
//       }
//     }
//   }

//   double _parsePrice(dynamic rate) {
//     try {
//       if (rate is num) {
//         return rate.toDouble();
//       } else if (rate is String) {
//         return double.parse(rate);
//       }
//       return 0.0;
//     } catch (e) {
//       return 0.0;
//     }
//   }

//   double? _getPreviousPrice(String symbol) {
//     try {
//       final existingPair = currencyPairs.firstWhere(
//         (pair) => pair.symbol == symbol,
//       );
//       return existingPair.price;
//     } catch (e) {
//       return null;
//     }
//   }

//   String _getCurrencyName(String currency) {
//     final currencyNames = {
//       'EUR': 'اليورو',
//       'GBP': 'الجنيه الإسترليني',
//       'JPY': 'الين الياباني',
//       'CHF': 'الفرنك السويسري',
//       'CAD': 'الدولار الكندي',
//       'AUD': 'الدولار الأسترالي',
//       'NZD': 'الدولار النيوزيلندي',
//       'CNY': 'اليوان الصيني',
//       'INR': 'الروبية الهندية',
//       'KRW': 'الون الكوري',
//       'SGD': 'الدولار السنغافوري',
//       'HKD': 'دولار هونغ كونغ',
//     };

//     return currencyNames[currency] ?? 'الدولار الأمريكي مقابل $currency';
//   }

//   void _showErrorDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: Color(0xFF2B2F36),
//         title: Text('خطأ في التحميل', style: TextStyle(color: Colors.white)),
//         content: Text(
//           'حدث خطأ أثناء تحميل البيانات. يرجى المحاولة مرة أخرى.',
//           style: TextStyle(color: Colors.grey[300]),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//               setState(() {
//                 isLoading = true;
//               });
//               _loadNewData();
//             },
//             child: Text('إعادة المحاولة', style: TextStyle(color: Colors.blue)),
//           ),
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: Text('إلغاء', style: TextStyle(color: Colors.grey)),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     // شاشة التحميل الأولية
//     if (isLoading && currencyPairs.isEmpty) {
//       return Scaffold(
//         backgroundColor: Color(0xFF1E2328),
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               CircularProgressIndicator(color: Colors.blue),
//               SizedBox(height: 16),
//               Text(
//                 'جاري تحميل البيانات...',
//                 style: TextStyle(color: Colors.white, fontSize: 16),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     // فلترة العملات
//     List<CurrencyPair> filteredPairs = currencyPairs
//         .where(
//           (pair) =>
//               pair.symbol.toLowerCase().contains(searchQuery.toLowerCase()) ||
//               pair.name.toLowerCase().contains(searchQuery.toLowerCase()),
//         )
//         .toList();

//     return Scaffold(
//       backgroundColor: Color(0xFF1E2328),
//       body: CustomScrollView(
//         slivers: [
//           SliverAppBar(
//             floating: false,
//             pinned: true,
//             backgroundColor: Color(0xFF2B2F36),
//             flexibleSpace: FlexibleSpaceBar(
//               centerTitle: true,
//               title: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text('السوق', style: TextStyle(color: Colors.white)),
//                   SizedBox(width: 8),
//                   if (isLoading)
//                     SizedBox(
//                       width: 12,
//                       height: 12,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: Colors.blue,
//                       ),
//                     ),
//                 ],
//               ),
//               background: Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [Color(0xFF2B2F36), Color(0xFF1E2328)],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: EdgeInsets.all(16),
//               child: TextField(
//                 style: TextStyle(color: Colors.white),
//                 decoration: InputDecoration(
//                   hintText: 'البحث عن العملات...',
//                   hintStyle: TextStyle(color: Colors.grey[400]),
//                   prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
//                   filled: true,
//                   fillColor: Color(0xFF2B2F36),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide.none,
//                   ),
//                 ),
//                 onChanged: (value) {
//                   setState(() {
//                     searchQuery = value;
//                   });
//                 },
//               ),
//             ),
//           ),
//           // عرض رسالة إذا لم توجد نتائج
//           if (filteredPairs.isEmpty && !isLoading)
//             SliverToBoxAdapter(
//               child: Center(
//                 child: Padding(
//                   padding: EdgeInsets.all(32),
//                   child: Column(
//                     children: [
//                       Icon(Icons.search_off, color: Colors.grey, size: 64),
//                       SizedBox(height: 16),
//                       Text(
//                         searchQuery.isEmpty
//                             ? 'لا توجد بيانات متاحة'
//                             : 'لم يتم العثور على نتائج للبحث "$searchQuery"',
//                         style: TextStyle(color: Colors.grey, fontSize: 16),
//                         textAlign: TextAlign.center,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           // قائمة العملات
//           SliverList(
//             delegate: SliverChildBuilderDelegate((context, index) {
//               final pair = filteredPairs[index];
//               return AnimatedContainer(
//                 duration: Duration(milliseconds: 300),
//                 margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: Color(0xFF2B2F36),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color: pair.change > 0
//                         ? Colors.green.withOpacity(0.3)
//                         : pair.change < 0
//                         ? Colors.red.withOpacity(0.3)
//                         : Colors.transparent,
//                     width: 1,
//                   ),
//                 ),
//                 child: ListTile(
//                   contentPadding: EdgeInsets.all(16),
//                   leading: Container(
//                     width: 50,
//                     height: 50,
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: pair.changePercent >= 0
//                             ? [Colors.green.withOpacity(0.8), Colors.green]
//                             : [Colors.red.withOpacity(0.8), Colors.red],
//                       ),
//                       borderRadius: BorderRadius.circular(25),
//                     ),
//                     child: Center(
//                       child: Text(
//                         pair.quote.length >= 2
//                             ? pair.quote.substring(0, 2)
//                             : pair.quote,
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 14,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                   title: Row(
//                     children: [
//                       Text(
//                         pair.symbol,
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                       SizedBox(width: 8),
//                       if (pair.change != 0)
//                         Icon(
//                           pair.change > 0
//                               ? Icons.trending_up
//                               : Icons.trending_down,
//                           color: pair.change > 0 ? Colors.green : Colors.red,
//                           size: 16,
//                         ),
//                     ],
//                   ),
//                   subtitle: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         pair.name,
//                         style: TextStyle(color: Colors.grey[400], fontSize: 12),
//                       ),
//                       SizedBox(height: 4),
//                       Row(
//                         children: [
//                           Text(
//                             'عالي: ${pair.high24h.toStringAsFixed(4)}',
//                             style: TextStyle(color: Colors.green, fontSize: 10),
//                           ),
//                           SizedBox(width: 8),
//                           Text(
//                             'منخفض: ${pair.low24h.toStringAsFixed(4)}',
//                             style: TextStyle(color: Colors.red, fontSize: 10),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                   trailing: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       Text(
//                         pair.price.toStringAsFixed(4),
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                       SizedBox(height: 4),
//                       Container(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 2,
//                         ),
//                         decoration: BoxDecoration(
//                           color: pair.changePercent >= 0
//                               ? Colors.green.withOpacity(0.2)
//                               : Colors.red.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Text(
//                           '${pair.changePercent >= 0 ? '+' : ''}${pair.changePercent.toStringAsFixed(2)}%',
//                           style: TextStyle(
//                             color: pair.changePercent >= 0
//                                 ? Colors.green
//                                 : Colors.red,
//                             fontSize: 12,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   onTap: () {
//                     _showPairDetails(context, pair);
//                   },
//                 ),
//               );
//             }, childCount: filteredPairs.length),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showPairDetails(BuildContext context, CurrencyPair pair) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Color(0xFF2B2F36),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) => Container(
//         padding: EdgeInsets.all(20),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               pair.symbol,
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             SizedBox(height: 10),
//             Text(
//               pair.name,
//               style: TextStyle(color: Colors.grey[400], fontSize: 16),
//             ),
//             SizedBox(height: 20),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildDetailStat('السعر الحالي', pair.price.toStringAsFixed(4)),
//                 _buildDetailStat(
//                   'التغيير',
//                   '${pair.change >= 0 ? '+' : ''}${pair.change.toStringAsFixed(4)}',
//                 ),
//                 _buildDetailStat(
//                   'النسبة المئوية',
//                   '${pair.changePercent >= 0 ? '+' : ''}${pair.changePercent.toStringAsFixed(2)}%',
//                 ),
//               ],
//             ),
//             SizedBox(height: 20),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildDetailStat(
//                   'أعلى سعر (24ساعة)',
//                   pair.high24h.toStringAsFixed(4),
//                 ),
//                 _buildDetailStat(
//                   'أقل سعر (24ساعة)',
//                   pair.low24h.toStringAsFixed(4),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDetailStat(String title, String value) {
//     return Column(
//       children: [
//         Text(title, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
//         SizedBox(height: 4),
//         Text(
//           value,
//           style: TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 14,
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:forex/models/currency_pair.dart';
import 'package:forex/core/utils/widgets/portfolio.dart';
import 'package:forex/services/forex_api_service.dart';

class MarketPage extends StatefulWidget {
  final List<CurrencyPair> currencyPairs;
  final Portfolio portfolio;

  MarketPage({required this.currencyPairs, required this.portfolio});

  @override
  _MarketPageState createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  String searchQuery = '';

  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _startUpdating(); // يبدأ يحدث البيانات كل 30 ثانية
  }

  void _startUpdating() {
    _timer = Timer.periodic(Duration(seconds: 30), (timer) {
      _loadNewData(); // جيب بيانات جديدة
    });
  }

  void _loadNewData() async {
    final newRates = await ForexApiService.getRealTimeRates();
    setState(() {
      // حدث البيانات هنا
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // أوقف التايمر عند إغلاق الصفحة
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<CurrencyPair> filteredPairs = widget.currencyPairs
        .where(
          (pair) =>
              pair.symbol.toLowerCase().contains(searchQuery.toLowerCase()) ||
              pair.name.contains(searchQuery),
        )
        .toList();

    return Scaffold(
      backgroundColor: Color(0xFF1E2328),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            //expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: Color(0xFF2B2F36),
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: Text('السوق', style: TextStyle(color: Colors.white)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2B2F36), Color(0xFF1E2328)],
                  ),
                ),
                // child: Column(
                //   mainAxisAlignment: MainAxisAlignment.center,
                //   children: [
                //     SizedBox(height: 40),
                //     Row(
                //       mainAxisAlignment: MainAxisAlignment.spaceAround,
                //       children: [
                //         _buildMarketStat(
                //           'الرصيد',
                //           '\$${widget.portfolio.balance.toStringAsFixed(2)}',
                //           Colors.blue,
                //         ),
                //         _buildMarketStat(
                //           'الإجمالي',
                //           '\$${widget.portfolio.equity.toStringAsFixed(2)}',
                //           Colors.green,
                //         ),
                //         _buildMarketStat(
                //           'الصفقات المفتوحة',
                //           '${widget.portfolio.getOpenTrades().length}',
                //           Colors.orange,
                //         ),
                //       ],
                //     ),
                //   ],
                // ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: TextField(
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'البحث عن العملات...',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                  filled: true,
                  fillColor: Color(0xFF2B2F36),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              CurrencyPair pair = filteredPairs[index];
              return AnimatedContainer(
                duration: Duration(milliseconds: 300),
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(0xFF2B2F36),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: pair.change > 0
                        ? Colors.green.withOpacity(0.3)
                        : pair.change < 0
                        ? Colors.red.withOpacity(0.3)
                        : Colors.transparent,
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
                        colors: pair.changePercent >= 0
                            ? [Colors.green.withOpacity(0.8), Colors.green]
                            : [Colors.red.withOpacity(0.8), Colors.red],
                      ),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Center(
                      child: Text(
                        pair.symbol.split('/')[0].substring(0, 2),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  title: Row(
                    children: [
                      Text(
                        pair.symbol,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(width: 8),
                      if (pair.change != 0)
                        Icon(
                          pair.change > 0
                              ? Icons.trending_up
                              : Icons.trending_down,
                          color: pair.change > 0 ? Colors.green : Colors.red,
                          size: 16,
                        ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pair.name,
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            'عالي: ${pair.high24h.toStringAsFixed(4)}',
                            style: TextStyle(color: Colors.green, fontSize: 10),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'منخفض: ${pair.low24h.toStringAsFixed(4)}',
                            style: TextStyle(color: Colors.red, fontSize: 10),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        pair.price.toStringAsFixed(4),
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 4),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: pair.changePercent >= 0
                              ? Colors.green.withOpacity(0.2)
                              : Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${pair.changePercent >= 0 ? '+' : ''}${pair.changePercent.toStringAsFixed(2)}%',
                          style: TextStyle(
                            color: pair.changePercent >= 0
                                ? Colors.green
                                : Colors.red,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    _showPairDetails(context, pair);
                  },
                ),
              );
            }, childCount: filteredPairs.length),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketStat(String title, String value, Color color) {
    return Column(
      children: [
        Text(title, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  void _showPairDetails(BuildContext context, CurrencyPair pair) {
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
              pair.symbol,
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              pair.name,
              style: TextStyle(color: Colors.grey[400], fontSize: 16),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDetailStat('السعر الحالي', pair.price.toStringAsFixed(4)),
                _buildDetailStat(
                  'التغيير',
                  '${pair.change >= 0 ? '+' : ''}${pair.change.toStringAsFixed(4)}',
                ),
                _buildDetailStat(
                  'النسبة المئوية',
                  '${pair.changePercent >= 0 ? '+' : ''}${pair.changePercent.toStringAsFixed(2)}%',
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDetailStat(
                  'أعلى سعر (24ساعة)',
                  pair.high24h.toStringAsFixed(4),
                ),
                _buildDetailStat(
                  'أقل سعر (24ساعة)',
                  pair.low24h.toStringAsFixed(4),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailStat(String title, String value) {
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
}
