import 'package:flutter/material.dart';
import 'package:forex/core/utils/widgets/portfolio.dart';

class NotificationsPage extends StatelessWidget {
  final Portfolio portfolio;

  NotificationsPage({required this.portfolio});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1E2328),
      appBar: AppBar(
        centerTitle: true,
        title: Text('التنبيهات', style: TextStyle(color: Colors.white)),
        backgroundColor: Color(0xFF2B2F36),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.clear_all, color: Colors.white),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: Color(0xFF2B2F36),
                  title: Text(
                    'مسح التنبيهات',
                    style: TextStyle(color: Colors.white),
                  ),
                  content: Text(
                    'هل تريد مسح جميع التنبيهات؟',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'إلغاء',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        portfolio.notifications.clear();
                        Navigator.pop(context);
                      },
                      child: Text('مسح', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: portfolio.notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off,
                    size: 80,
                    color: Colors.grey[600],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'لا يوجد تنبيهات',
                    style: TextStyle(color: Colors.grey[400], fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'ستظهر التنبيهات هنا عند حدوثها',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: portfolio.notifications.length,
              itemBuilder: (context, index) {
                String notification = portfolio.notifications[index];
                bool isImportant =
                    notification.contains('ربح') ||
                    notification.contains('خسارة');

                return Container(
                  margin: EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Color(0xFF2B2F36),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isImportant
                          ? Color(0xFFF0B90B).withOpacity(0.3)
                          : Colors.transparent,
                      width: 1,
                    ),
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isImportant
                            ? Color(0xFFF0B90B).withOpacity(0.2)
                            : Colors.blue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        isImportant ? Icons.monetization_on : Icons.info,
                        color: isImportant ? Color(0xFFF0B90B) : Colors.blue,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      notification,
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: Colors.grey,
                      size: 16,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
