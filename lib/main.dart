import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ClothingErpApp());
}

class ClothingErpApp extends StatelessWidget {
  const ClothingErpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دنيا المحاسبة - الملابس الجاهزة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B4F72)),
        useMaterial3: true,
      ),
      home: const HomeDashboardScreen(),
    );
  }
}

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  static final List<_SetupModule> _modules = [
    const _SetupModule('العملات وأسعار الصرف', 'محلية، دولار، سعودي، سعر الصرف', Icons.currency_exchange),
    const _SetupModule('المخازن والمعارض', 'تعريف المخازن وربط الفروع', Icons.warehouse),
    const _SetupModule('الصناديق النقدية', 'الصندوق الرئيسي وصناديق الورديات', Icons.point_of_sale),
    const _SetupModule('البنوك والصرافون', 'حسابات بنكية، محافظ، وشبكات حوالات', Icons.account_balance),
    const _SetupModule('العملاء', 'قطاعي، جملة، حدود ائتمانية', Icons.people),
    const _SetupModule('الموردون', 'محليون ومستوردون، أرصدة وفواتير', Icons.local_shipping),
    const _SetupModule('الموظفون والعقود', 'راتب ثابت، عمولة، هجين، دوام جزئي', Icons.badge),
    const _SetupModule('دليل الأصناف', 'المجموعات، المقاسات، الألوان، الباركود', Icons.checkroom),
    const _SetupModule('نقاط البيع (POS)', 'ربط المعرض والصندوق والطباعة', Icons.storefront),
  ];

  @override
  Widget build(BuildContext context) {
    final sampleRate = Decimal.parse('1.00');

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('نظام الملابس الجاهزة — التهيئة المباشرة'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.verified_user),
                title: const Text('قاعدة عمل بدون معالج بداية'),
                subtitle: Text('دقة مالية Decimal مفعّلة (معامل الأساس: $sampleRate)'),
              ),
            ),
            const SizedBox(height: 12),
            ..._modules.map(
              (m) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(m.icon),
                  title: Text(m.title),
                  subtitle: Text(m.subtitle),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('شاشة ${m.title} جاهزة للربط بقاعدة Drift')),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetupModule {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SetupModule(this.title, this.subtitle, this.icon);
}
