import 'package:flutter/material.dart';

import 'database/app_database.dart';
import 'screens/chart_and_warehouse_screens.dart';
import 'screens/initial_setup_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  runApp(AccountingApp(db: db));
}

class AccountingApp extends StatelessWidget {
  final AppDatabase db;
  const AccountingApp({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'نظام محاسبي متكامل',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: StreamBuilder<AppSetting?>(
        stream: db.watchSettings(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final settings = snap.data;
          final setupDone = settings?.isSetupCompleted ?? false;

          if (!setupDone) {
            return InitialSetupScreen(
              db: db,
              onCompleted: () {
                // watchSettings يحدّث الواجهة تلقائياً بعد حفظ isSetupCompleted = true
              },
            );
          }

          return HomeHubScreen(db: db, settings: settings!);
        },
      ),
    );
  }
}

class HomeHubScreen extends StatelessWidget {
  final AppDatabase db;
  final AppSetting settings;

  const HomeHubScreen({
    super.key,
    required this.db,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: Text(
            settings.storeNameAr.isNotEmpty
                ? settings.storeNameAr
                : 'نظام محاسبي متكامل',
          ),
        ),
        body: GridView.count(
          padding: const EdgeInsets.all(16),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            _HubCard(
              icon: Icons.account_tree,
              title: 'شجرة الحسابات',
              subtitle: 'إضافة حسابات واختيار بالرقم',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChartOfAccountsManagementScreen(db: db),
                ),
              ),
            ),
            _HubCard(
              icon: Icons.warehouse,
              title: 'المخازن والأصناف',
              subtitle: 'أرصدة المخازن والتحويل',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WarehouseStockLinkScreen(db: db),
                ),
              ),
            ),
            _HubCard(
              icon: Icons.tune,
              title: 'مراجعة التهيئة الأولى',
              subtitle: 'العملة: ${settings.functionalCurrencyCode}',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => InitialSetupScreen(
                    db: db,
                    onCompleted: () => Navigator.pop(context),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HubCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HubCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: const Color(0xFF1565C0)),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
