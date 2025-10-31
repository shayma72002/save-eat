import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutSaveEatPage extends StatelessWidget {
  final String appName;
  final String version;
  final String contactEmail;

  const AboutSaveEatPage({
    Key? key,
    this.appName = 'SaveEat',
    this.version = '1.0.0',
    this.contactEmail = 'info@saveeat.app',
  }) : super(key: key);

  Future<void> _sendEmail(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: contactEmail,
      queryParameters: {'subject': 'ملاحظات عن $appName'},
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يمكن فتح تطبيق البريد الآن')),
      );
    }
  }

  Future<void> _openPrivacy(BuildContext context) async {
    final uri = Uri.parse('https://www.saveeat.app/privacy');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('لا يمكن فتح الرابط الآن')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.green, Color(0xFF66BB6A)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 36,
                        backgroundColor: Colors.white,
                        child: Text(
                          'SE',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'SaveEat',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'هدف التطبيق: الحدّ من هدر الطعام — يمكنك البحث باسم أي مكوّن للحصول على وصفات تناسبه، كما يمكنك حفظ وصفاتك المفضّلة للرجوع إليها لاحقًا.',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'مزايا التطبيق',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.right,
                        ),
                        const SizedBox(height: 8),
                        _featureTile(
                          'البحث حسب صنف الطعام',
                          'ابحث باسم المكوّن (مثل: التونة، الدجاج، أو البطاطا) ليعرض لك التطبيق وصفات تناسبه.',
                        ),
                        _featureTile(
                          'حفظ الوصفات',
                          'سجّل وصفاتك المفضلة عشان ترجعلها بسهولة.',
                        ),
                        _featureTile(
                          'واجهة بسيطة وسريعة',
                          'تصميم خفيف وسهل الاستخدام لكل الأعمار.',
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(Icons.info_outline, color: Colors.green),
                  title: const Text('إصدار التطبيق'),
                  subtitle: Text(version),
                ),

                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(
                    Icons.person_outline,
                    color: Colors.green,
                  ),
                  title: const Text('المطور'),
                  subtitle: const Text('فريق SaveEat'),
                ),

                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(
                    Icons.email_outlined,
                    color: Colors.green,
                  ),
                  title: const Text('تواصل معنا'),
                  subtitle: Text(contactEmail),
                  trailing: TextButton(
                    onPressed: () => _sendEmail(context),
                    child: const Text('راسلنا'),
                  ),
                ),

                const SizedBox(height: 8),

                ElevatedButton.icon(
                  onPressed: () => _openPrivacy(context),
                  icon: const Icon(Icons.privacy_tip_outlined),
                  label: const Text('سياسة الخصوصية'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final uri = Uri.parse(
                            'https://play.google.com/store/apps/details?id=com.saveeat.app',
                          );
                          if (await canLaunchUrl(uri)) await launchUrl(uri);
                        },
                        icon: const Icon(
                          Icons.star_border,
                          color: Colors.green,
                        ),
                        label: const Text(
                          'قيّم التطبيق',
                          style: TextStyle(color: Colors.green),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.green),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final uri = Uri.parse(
                            'https://www.saveeat.app/share',
                          );
                          if (await canLaunchUrl(uri)) await launchUrl(uri);
                        },
                        icon: const Icon(Icons.share, color: Colors.green),
                        label: const Text(
                          'شارك التطبيق',
                          style: TextStyle(color: Colors.green),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.green),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Center(
                  child: Text(
                    'شكراً لاستخدامك $appName — معًا لنُقلّل هدر الطعام! 💚',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.textTheme.bodySmall?.color),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _featureTile(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline, size: 20, color: Colors.green),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
