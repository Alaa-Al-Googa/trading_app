import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forex/models/currency_pair.dart';
import 'package:forex/models/trade.dart';
import 'package:forex/core/utils/widgets/portfolio.dart';

class TradingPage extends StatefulWidget {
  final List<CurrencyPair> currencyPairs;
  final Portfolio portfolio;
  final VoidCallback onTradeExecuted;

  TradingPage({
    required this.currencyPairs,
    required this.portfolio,
    required this.onTradeExecuted,
  });

  @override
  _TradingPageState createState() => _TradingPageState();
}

class _TradingPageState extends State<TradingPage>
    with TickerProviderStateMixin {
  CurrencyPair? selectedPair;
  TextEditingController amountController = TextEditingController();
  TextEditingController stopLossController = TextEditingController();
  TextEditingController takeProfitController = TextEditingController();
  bool isBuyOrder = true;
  bool showAdvanced = false;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1E2328),
      appBar: AppBar(
        centerTitle: true,
        title: Text('التداول', style: TextStyle(color: Colors.white)),
        backgroundColor: Color(0xFF2B2F36),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {});
              HapticFeedback.lightImpact();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // معلومات الحساب
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2B2F36), Color(0xFF1E2328)],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildAccountStat(
                        'الرصيد',
                        '${widget.portfolio.balance.toStringAsFixed(2)}',
                        Icons.account_balance_wallet,
                      ),
                      _buildAccountStat(
                        'الهامش المتاح',
                        '${(widget.portfolio.balance * 0.8).toStringAsFixed(2)}',
                        Icons.trending_up,
                      ),
                    ],
                  ),
                  SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildAccountStat(
                        'الصفقات المفتوحة',
                        '${widget.portfolio.getOpenTrades().length}',
                        Icons.open_in_new,
                      ),
                      _buildAccountStat(
                        'الربح/الخسارة',
                        '${widget.portfolio.getTotalProfit().toStringAsFixed(2)}',
                        Icons.trending_up,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),

            // اختيار زوج العملة
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF2B2F36),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.currency_exchange, color: Color(0xFFF0B90B)),
                      SizedBox(width: 8),
                      Text(
                        'اختر زوج العملة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Color(0xFF1E2328),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButton<CurrencyPair>(
                      value: selectedPair,
                      hint: Text(
                        'اختر الزوج',
                        style: TextStyle(color: Colors.grey),
                      ),
                      dropdownColor: Color(0xFF2B2F36),
                      isExpanded: true,
                      underline: SizedBox(),
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white,
                      ),
                      items: widget.currencyPairs.map((pair) {
                        return DropdownMenuItem(
                          value: pair,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${pair.symbol}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${pair.price.toStringAsFixed(4)}',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    Text(
                                      '${pair.changePercent >= 0 ? '+' : ''}${pair.changePercent.toStringAsFixed(2)}%',
                                      style: TextStyle(
                                        color: pair.changePercent >= 0
                                            ? Colors.green
                                            : Colors.red,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (pair) {
                        setState(() {
                          selectedPair = pair;
                        });
                        HapticFeedback.selectionClick();
                      },
                    ),
                  ),
                  if (selectedPair != null) ...[
                    SizedBox(height: 12),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(0xFF1E2328),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            'السعر: ${selectedPair!.price.toStringAsFixed(4)}',
                            style: TextStyle(color: Colors.white),
                          ),
                          Text(
                            'التغيير: ${selectedPair!.changePercent >= 0 ? '+' : ''}${selectedPair!.changePercent.toStringAsFixed(2)}%',
                            style: TextStyle(
                              color: selectedPair!.changePercent >= 0
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 20),

            // نوع الأمر
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF2B2F36),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.swap_horiz, color: Color(0xFFF0B90B)),
                      SizedBox(width: 8),
                      Text(
                        'نوع الأمر',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return GestureDetector(
                              onTap: () {
                                setState(() => isBuyOrder = true);
                                HapticFeedback.selectionClick();
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 15),
                                decoration: BoxDecoration(
                                  gradient: isBuyOrder
                                      ? LinearGradient(
                                          colors: [
                                            Colors.green,
                                            Colors.green.shade700,
                                          ],
                                        )
                                      : null,
                                  color: isBuyOrder ? null : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.green,
                                    width: 2,
                                  ),
                                  boxShadow: isBuyOrder
                                      ? [
                                          BoxShadow(
                                            color: Colors.green.withOpacity(
                                              0.3 +
                                                  _pulseController.value * 0.2,
                                            ),
                                            blurRadius: 10,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.trending_up,
                                        color: Colors.white,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'شراء',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return GestureDetector(
                              onTap: () {
                                setState(() => isBuyOrder = false);
                                HapticFeedback.selectionClick();
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 15),
                                decoration: BoxDecoration(
                                  gradient: !isBuyOrder
                                      ? LinearGradient(
                                          colors: [
                                            Colors.red,
                                            Colors.red.shade700,
                                          ],
                                        )
                                      : null,
                                  color: !isBuyOrder
                                      ? null
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.red,
                                    width: 2,
                                  ),
                                  boxShadow: !isBuyOrder
                                      ? [
                                          BoxShadow(
                                            color: Colors.red.withOpacity(
                                              0.3 +
                                                  _pulseController.value * 0.2,
                                            ),
                                            blurRadius: 10,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.trending_down,
                                        color: Colors.white,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'بيع',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),

            // المبلغ وإعدادات متقدمة
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF2B2F36),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.attach_money, color: Color(0xFFF0B90B)),
                      SizedBox(width: 8),
                      Text(
                        'تفاصيل الصفقة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    style: TextStyle(color: Colors.white),
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'المبلغ',
                      labelStyle: TextStyle(color: Colors.grey[400]),
                      hintText: 'أدخل المبلغ',
                      hintStyle: TextStyle(color: Colors.grey),
                      prefixIcon: Icon(
                        Icons.monetization_on,
                        color: Color(0xFFF0B90B),
                      ),
                      filled: true,
                      fillColor: Color(0xFF1E2328),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  // إعدادات متقدمة
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        showAdvanced = !showAdvanced;
                      });
                    },
                    child: Row(
                      children: [
                        Icon(Icons.settings, color: Color(0xFFF0B90B)),
                        SizedBox(width: 8),
                        Text(
                          'إعدادات متقدمة',
                          style: TextStyle(color: Colors.white),
                        ),
                        Spacer(),
                        Icon(
                          showAdvanced
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),

                  AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    height: showAdvanced ? null : 0,
                    child: showAdvanced
                        ? Column(
                            children: [
                              SizedBox(height: 16),
                              TextField(
                                controller: stopLossController,
                                style: TextStyle(color: Colors.white),
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'وقف الخسارة',
                                  labelStyle: TextStyle(
                                    color: Colors.grey[400],
                                  ),
                                  hintText: 'السعر لوقف الخسارة',
                                  hintStyle: TextStyle(color: Colors.grey),
                                  prefixIcon: Icon(
                                    Icons.stop,
                                    color: Colors.red,
                                  ),
                                  filled: true,
                                  fillColor: Color(0xFF1E2328),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              SizedBox(height: 12),
                              TextField(
                                controller: takeProfitController,
                                style: TextStyle(color: Colors.white),
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'جني الأرباح',
                                  labelStyle: TextStyle(
                                    color: Colors.grey[400],
                                  ),
                                  hintText: 'السعر لجني الأرباح',
                                  hintStyle: TextStyle(color: Colors.grey),
                                  prefixIcon: Icon(
                                    Icons.trending_up,
                                    color: Colors.green,
                                  ),
                                  filled: true,
                                  fillColor: Color(0xFF1E2328),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : SizedBox(),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // زر التداول
            Container(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed:
                    selectedPair != null && amountController.text.isNotEmpty
                    ? _executeTrade
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isBuyOrder ? Colors.green : Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 10,
                  shadowColor: (isBuyOrder ? Colors.green : Colors.red)
                      .withOpacity(0.3),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isBuyOrder ? Icons.trending_up : Icons.trending_down,
                      color: Colors.white,
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Text(
                      isBuyOrder ? 'تنفيذ أمر الشراء' : 'تنفيذ أمر البيع',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // معاينة الصفقة
            if (selectedPair != null && amountController.text.isNotEmpty)
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF2B2F36),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Color(0xFFF0B90B).withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'معاينة الصفقة',
                      style: TextStyle(
                        color: Color(0xFFF0B90B),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'الزوج:',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                        Text(
                          selectedPair!.symbol,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'النوع:',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                        Text(
                          isBuyOrder ? 'شراء' : 'بيع',
                          style: TextStyle(
                            color: isBuyOrder ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'المبلغ:',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                        Text(
                          '\${amountController.text}',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'السعر:',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                        Text(
                          selectedPair!.price.toStringAsFixed(4),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountStat(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Color(0xFFF0B90B), size: 20),
        SizedBox(height: 4),
        Text(title, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        SizedBox(height: 2),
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

  void _executeTrade() {
    if (selectedPair == null || amountController.text.isEmpty) return;

    double amount = double.tryParse(amountController.text) ?? 0;
    if (amount <= 0 || amount > widget.portfolio.balance) {
      _showErrorDialog('المبلغ غير صحيح أو يتجاوز الرصيد المتاح');
      return;
    }

    String tradeId = DateTime.now().millisecondsSinceEpoch.toString();
    Trade trade = Trade(
      id: tradeId,
      pair: selectedPair!.symbol,
      type: isBuyOrder ? 'BUY' : 'SELL',
      amount: amount,
      price: selectedPair!.price,
      time: DateTime.now(),
    );

    widget.portfolio.addTrade(trade);
    widget.onTradeExecuted();

    // مسح الحقول
    amountController.clear();
    stopLossController.clear();
    takeProfitController.clear();

    _showSuccessDialog();
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF2B2F36),
        title: Text('خطأ', style: TextStyle(color: Colors.red)),
        content: Text(message, style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('موافق', style: TextStyle(color: Color(0xFFF0B90B))),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF2B2F36),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('تم بنجاح', style: TextStyle(color: Colors.green)),
          ],
        ),
        content: Text(
          'تم تنفيذ الصفقة بنجاح',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('موافق', style: TextStyle(color: Color(0xFFF0B90B))),
          ),
        ],
      ),
    );
  }
}
