import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notificationsEnabled = true;
  bool soundEnabled = true;
  bool hapticEnabled = true;
  String selectedLanguage = 'العربية';
  String selectedTheme = 'داكن';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1E2328),
      appBar: AppBar(
        centerTitle: true,
        title: Text('الإعدادات', style: TextStyle(color: Colors.white)),
        backgroundColor: Color(0xFF2B2F36),
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          _buildSettingsSection('التنبيهات', [
            _buildSwitchTile(
              Icons.notifications,
              'تفعيل التنبيهات',
              'استقبال إشعارات حول التداول',
              notificationsEnabled,
              (value) => setState(() => notificationsEnabled = value),
            ),
            _buildSwitchTile(
              Icons.volume_up,
              'الأصوات',
              'تشغيل الأصوات للتنبيهات',
              soundEnabled,
              (value) => setState(() => soundEnabled = value),
            ),
            _buildSwitchTile(
              Icons.vibration,
              'الاهتزاز',
              'تفعيل الاهتزاز للتنبيهات',
              hapticEnabled,
              (value) => setState(() => hapticEnabled = value),
            ),
          ]),

          _buildSettingsSection('المظهر', [
            _buildSelectTile(
              Icons.language,
              'اللغة',
              selectedLanguage,
              ['العربية', 'English'],
              (value) => setState(() => selectedLanguage = value),
            ),
            _buildSelectTile(
              Icons.palette,
              'المظهر',
              selectedTheme,
              ['داكن', 'فاتح', 'تلقائي'],
              (value) => setState(() => selectedTheme = value),
            ),
          ]),

          _buildSettingsSection('الحساب', [
            _buildSettingTile(
              Icons.person,
              'الملف الشخصي',
              'إدارة معلومات الحساب',
            ),
            _buildSettingTile(
              Icons.security,
              'الأمان',
              'إعدادات الحماية والخصوصية',
            ),
            _buildSettingTile(
              Icons.backup,
              'النسخ الاحتياطي',
              'حفظ واستعادة البيانات',
            ),
          ]),

          _buildSettingsSection('التداول', [
            _buildSettingTile(
              Icons.speed,
              'سرعة التحديث',
              'تغيير معدل تحديث الأسعار',
            ),
            _buildSettingTile(
              Icons.show_chart,
              'المؤشرات الفنية',
              'إضافة مؤشرات للتحليل',
            ),
            _buildSettingTile(
              Icons.warning,
              'إدارة المخاطر',
              'إعدادات وقف الخسارة',
            ),
          ]),

          _buildSettingsSection('الدعم', [
            _buildSettingTile(
              Icons.help,
              'المساعدة',
              'الحصول على المساعدة والدعم',
            ),
            _buildSettingTile(
              Icons.contact_support,
              'اتصل بنا',
              'التواصل مع فريق الدعم',
            ),
            _buildSettingTile(
              Icons.bug_report,
              'الإبلاغ عن مشكلة',
              'إرسال تقرير عن خطأ',
            ),
          ]),

          _buildSettingsSection('حول', [
            _buildSettingTile(Icons.info, 'حول التطبيق', 'معلومات حول الإصدار'),
            _buildSettingTile(
              Icons.privacy_tip,
              'سياسة الخصوصية',
              'اقرأ سياسة الخصوصية',
            ),
            _buildSettingTile(
              Icons.gavel,
              'الشروط والأحكام',
              'شروط استخدام التطبيق',
            ),
          ]),

          SizedBox(height: 20),

          // زر تسجيل الخروج
          Container(
            margin: EdgeInsets.symmetric(horizontal: 20),
            child: ElevatedButton.icon(
              onPressed: _showLogoutDialog,
              icon: Icon(Icons.exit_to_app, color: Colors.white),
              label: Text(
                'تسجيل الخروج',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          SizedBox(height: 20),

          // معلومات الإصدار
          Center(
            child: Column(
              children: [
                Text(
                  'تطبيق تداول العملات',
                  style: TextStyle(color: Colors.grey[400], fontSize: 14),
                ),
                SizedBox(height: 4),
                Text(
                  'الإصدار 1.0.0',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Text(
            title,
            style: TextStyle(
              color: Color(0xFFF0B90B),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Color(0xFF2B2F36),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: children),
        ),
        SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSettingTile(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Color(0xFFF0B90B).withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Color(0xFFF0B90B), size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey[400], fontSize: 12),
      ),
      trailing: Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
      onTap: () {
        HapticFeedback.lightImpact();
        // يمكن إضافة وظائف الإعدادات المختلفة هنا
      },
    );
  }

  Widget _buildSwitchTile(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Color(0xFFF0B90B).withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Color(0xFFF0B90B), size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey[400], fontSize: 12),
      ),
      trailing: Switch(
        value: value,
        onChanged: (newValue) {
          HapticFeedback.lightImpact();
          onChanged(newValue);
        },
        activeColor: Color(0xFFF0B90B),
        activeTrackColor: Color(0xFFF0B90B).withOpacity(0.3),
      ),
    );
  }

  Widget _buildSelectTile(
    IconData icon,
    String title,
    String currentValue,
    List<String> options,
    Function(String) onChanged,
  ) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Color(0xFFF0B90B).withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Color(0xFFF0B90B), size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        currentValue,
        style: TextStyle(color: Colors.grey[400], fontSize: 12),
      ),
      trailing: Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
      onTap: () {
        HapticFeedback.lightImpact();
        _showSelectionDialog(title, currentValue, options, onChanged);
      },
    );
  }

  void _showSelectionDialog(
    String title,
    String currentValue,
    List<String> options,
    Function(String) onChanged,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF2B2F36),
        title: Text(title, style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((option) {
            return RadioListTile<String>(
              title: Text(option, style: TextStyle(color: Colors.white)),
              value: option,
              groupValue: currentValue,
              activeColor: Color(0xFFF0B90B),
              onChanged: (value) {
                if (value != null) {
                  onChanged(value);
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF2B2F36),
        title: Text('تسجيل الخروج', style: TextStyle(color: Colors.white)),
        content: Text(
          'هل أنت متأكد من تسجيل الخروج؟',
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
              // يمكن إضافة منطق تسجيل الخروج هنا
              HapticFeedback.heavyImpact();
            },
            child: Text('تسجيل الخروج', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
