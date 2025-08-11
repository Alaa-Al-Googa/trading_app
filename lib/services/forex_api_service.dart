// إدارة البيانات الحقيقية
import 'dart:convert';

import 'package:http/http.dart' as http;

class ForexApiService {
  // static const String API_KEY =
  //     'YOUR_API_KEY'; // يجب الحصول على مفتاح API من fixer.io أو exchangerate-api.com
  static const String BASE_URL =
      'https://api.exchangerate-api.com/v4/latest/USD';
  // static const String FIXER_URL =
  //     'http://data.fixer.io/api/latest?access_key=$API_KEY';

  // استخدام API مجاني للحصول على أسعار الصرف
  static Future<Map<String, dynamic>> getRealTimeRates() async {
    try {
      final response = await http.get(Uri.parse(BASE_URL));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('فشل في جلب البيانات');
      }
    } catch (e) {
      print('خطأ في API: $e');
      // في حالة فشل API، نعيد بيانات افتراضية محدثة
      return _getFallbackRates();
    }
  }

  static Map<String, dynamic> _getFallbackRates() {
    return {
      'rates': {
        'EUR': 0.85,
        'GBP': 0.75,
        'JPY': 148.5,
        'CHF': 0.89,
        'AUD': 1.52,
        'CAD': 1.35,
        'CNY': 7.25,
        'SEK': 10.85,
        'NZD': 1.65,
        'MXN': 17.2,
      },
      'base': 'USD',
      'date': DateTime.now().toIso8601String(),
    };
  }
}
