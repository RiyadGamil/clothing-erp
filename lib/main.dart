import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'database/app_database.dart';
import 'screens/module_records_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  runApp(ClothingErpApp(db: db));
}

class ClothingErpApp extends StatelessWidget {
  final AppDatabase db;
  const ClothingErpApp({super.key, required this.db});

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
      home: HomeDashboardScreen(db: db),
    );
  }
}

class HomeDashboardScreen extends StatelessWidget {
  final AppDatabase db;
  const HomeDashboardScreen({super.key, required this.db});

  static const List<_SetupModule> _modules = [
    _SetupModule('currencies', 'العملات وأسعار الصرف', 'محلية، دولار، سعودي، سعر الصرف', Icons.currency_exchange),
    _SetupModule('warehouses', 'المخازن والمعارض', 'تعريف المخازن وربط الفروع', Icons.warehouse),
    _SetupModule('cashboxes', 'الصناديق النقدية', 'الصندوق الرئيسي وصناديق الورديات', Icons.point_of_sale),
    _SetupModule('banks_exchangers', 'البنوك والصرافون', 'حسابات بنكية، محافظ، وشبكات حوالات', Icons.account_balance),
    _SetupModule('customers', 'العملاء', 'قطاعي، جملة، حدود ائتمانية', Icons.people),
    _SetupModule('suppliers', 'الموردون', 'محليون ومستوردون، أرصدة وفواتير', Icons.local_shipping),
    _SetupModule('employees_contracts', 'الموظفون والعقود', 'راتب ثابت، عمولة، هجين، دوام جزئي', Icons.badge),
    _SetupModule('products', 'دليل الأصناف', 'المجموعات، المقاسات، الألوان، الباركود', Icons.checkroom),
    _SetupModule('pos_terminals', 'نقاط البيع (POS)', 'ربط المعرض والصندوق والطباعة', Icons.storefront),
  ];

  @override
  Widget build(BuildContext context) {
    final sampleRate = Decimal.parse('1.00');
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('نظام الملابس الجاهزة — التهيئة المباشرة')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.verified_user),
                title: const Text('قاعدة بيانات Drift مفعّلة'),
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ModuleRecordsScreen(
                          db: db,
                          moduleKey: m.key,
                          title: m.title,
                        ),
                      ),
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
  final String key;
  final String title;
  final String subtitle;
  final IconData icon;
  const _SetupModule(this.key, this.title, this.subtitle, this.icon);
}
