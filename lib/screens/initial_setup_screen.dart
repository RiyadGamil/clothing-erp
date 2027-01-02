import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';

import '../database/app_database.dart';

class InitialSetupScreen extends StatefulWidget {
  final AppDatabase db;
  final VoidCallback onCompleted;

  const InitialSetupScreen({
    super.key,
    required this.db,
    required this.onCompleted,
  });

  @override
  State<InitialSetupScreen> createState() => _InitialSetupScreenState();
}

class _InitialSetupScreenState extends State<InitialSetupScreen> {
  int _step = 0;
  bool _saving = false;

  // الخطوة 1: هوية المنشأة
  final _nameArCtrl = TextEditingController();
  final _nameEnCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _taxCtrl = TextEditingController();
  int _fiscalStartMonth = 1;

  // الخطوة 2: العملات وأسعار الصرف
  String _functionalCurrency = 'YER';
  final _customFuncCtrl = TextEditingController();
  final _sarRateCtrl = TextEditingController(text: '1.0000');
  final _usdRateCtrl = TextEditingController(text: '1.0000');
  final _yerRateCtrl = TextEditingController(text: '1.0000');

  // الخطوة 3: المخزن، الصندوق، البنك، والأرصدة الافتتاحية
  final _warehouseNameCtrl = TextEditingController(text: 'المستودع الرئيسي');
  String _warehouseChartCode = '1221';
  final _warehouseStockValCtrl = TextEditingController(text: '0.00');

  final _cashNameCtrl = TextEditingController(text: 'الصندوق الرئيسي');
  String _cashChartCode = '1211';
  final _cashOpenCtrl = TextEditingController(text: '0.00');

  final _bankNameCtrl = TextEditingController(text: 'الحساب البنكي الرئيسي');
  String _bankChartCode = '12131';
  final _bankOpenCtrl = TextEditingController(text: '0.00');

  final _capitalOpenCtrl = TextEditingController(text: '0.00');

  @override
  void initState() {
    super.initState();
    _prefillFromExisting();
  }

  Future<void> _prefillFromExisting() async {
    final s = await widget.db.watchSettings().first;
    final whs = await widget.db.watchWarehouses().first;
    final curs = await widget.db.watchCurrencies().first;
    if (!mounted) return;
    if (s != null) {
      _nameArCtrl.text = s.storeNameAr;
      _nameEnCtrl.text = s.storeNameEn;
      _addressCtrl.text = s.addressAr;
      _phoneCtrl.text = s.phone;
      _taxCtrl.text = s.taxNumber;
      _fiscalStartMonth = s.fiscalYearStartMonth;
      _functionalCurrency = s.functionalCurrencyCode.isNotEmpty
          ? s.functionalCurrencyCode
          : 'YER';
    }
    if (whs.isNotEmpty) {
      _warehouseNameCtrl.text = whs.first.name;
      _warehouseChartCode = whs.first.inventoryChartCode;
    }
    for (final c in curs) {
      if (c.code == 'SAR') _sarRateCtrl.text = c.rateDecimal;
      if (c.code == 'USD') _usdRateCtrl.text = c.rateDecimal;
      if (c.code == 'YER') _yerRateCtrl.text = c.rateDecimal;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _nameArCtrl.dispose();
    _nameEnCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _taxCtrl.dispose();
    _customFuncCtrl.dispose();
    _sarRateCtrl.dispose();
    _usdRateCtrl.dispose();
    _yerRateCtrl.dispose();
    _warehouseNameCtrl.dispose();
    _warehouseStockValCtrl.dispose();
    _cashNameCtrl.dispose();
    _cashOpenCtrl.dispose();
    _bankNameCtrl.dispose();
    _bankOpenCtrl.dispose();
    _capitalOpenCtrl.dispose();
    super.dispose();
  }

  String get _effectiveFunctionalCurrency {
    final custom = _customFuncCtrl.text.trim().toUpperCase();
    return custom.isNotEmpty ? custom : _functionalCurrency;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          title: const Text('التهيئة الأولى للنظام المحاسبي'),
        ),
        body: Stepper(
          currentStep: _step,
          onStepContinue: _saving ? null : _onContinue,
          onStepCancel: _step == 0 || _saving
              ? null
              : () => setState(() => _step -= 1),
          controlsBuilder: (ctx, details) => Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  child: Text(_step == 2 ? (_saving ? 'جاري الحفظ...' : 'اعتماد وبدء العمل') : 'التالي'),
                ),
                if (_step > 0) ...[
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: details.onStepCancel,
                    child: const Text('السابق'),
                  ),
                ],
              ],
            ),
          ),
          steps: [
            Step(
              title: const Text('هوية المنشأة'),
              isActive: _step >= 0,
              content: Column(
                children: [
                  TextField(controller: _nameArCtrl, decoration: const InputDecoration(labelText: 'اسم الشركة / المحل (عربي) *')),
                  TextField(controller: _nameEnCtrl, decoration: const InputDecoration(labelText: 'الاسم الإنجليزي (اختياري)')),
                  TextField(controller: _addressCtrl, decoration: const InputDecoration(labelText: 'العنوان')),
                  TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
                  TextField(controller: _taxCtrl, decoration: const InputDecoration(labelText: 'الرقم الضريبي')),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _fiscalStartMonth,
                    decoration: const InputDecoration(labelText: 'شهر بداية السنة المالية'),
                    items: List.generate(
                      12,
                      (i) => DropdownMenuItem(value: i + 1, child: Text('شهر ${i + 1}')),
                    ),
                    onChanged: (v) => setState(() => _fiscalStartMonth = v ?? 1),
                  ),
                ],
              ),
            ),
            Step(
              title: const Text('العملة الوظيفية وأسعار الصرف'),
              isActive: _step >= 1,
              content: Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: _functionalCurrency,
                    decoration: const InputDecoration(labelText: 'العملة الوظيفية (قالب سريع)'),
                    items: const [
                      DropdownMenuItem(value: 'YER', child: Text('YER — ريال يمني')),
                      DropdownMenuItem(value: 'SAR', child: Text('SAR — ريال سعودي')),
                      DropdownMenuItem(value: 'USD', child: Text('USD — دولار أمريكي')),
                    ],
                    onChanged: (v) => setState(() => _functionalCurrency = v ?? 'YER'),
                  ),
                  TextField(
                    controller: _customFuncCtrl,
                    decoration: const InputDecoration(
                      labelText: 'أو أدخل رمز عملة وظيفية مخصص (اختياري)',
                      hintText: 'مثال: AED أو EUR',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text('أسعار الصرف مقابل العملة الوظيفية:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  TextField(
                    controller: _yerRateCtrl,
                    enabled: _effectiveFunctionalCurrency != 'YER',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: _effectiveFunctionalCurrency == 'YER' ? 'YER (العملة الوظيفية = 1.0000)' : 'سعر صرف YER',
                    ),
                  ),
                  TextField(
                    controller: _sarRateCtrl,
                    enabled: _effectiveFunctionalCurrency != 'SAR',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: _effectiveFunctionalCurrency == 'SAR' ? 'SAR (العملة الوظيفية = 1.0000)' : 'سعر صرف SAR',
                    ),
                  ),
                  TextField(
                    controller: _usdRateCtrl,
                    enabled: _effectiveFunctionalCurrency != 'USD',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: _effectiveFunctionalCurrency == 'USD' ? 'USD (العملة الوظيفية = 1.0000)' : 'سعر صرف USD',
                    ),
                  ),
                ],
              ),
            ),
            Step(
              title: const Text('المخزن، الصندوق، البنك، والأرصدة الافتتاحية'),
              isActive: _step >= 2,
              content: StreamBuilder<List<ChartAccount>>(
                stream: widget.db.watchChartAccounts(includeInactive: false),
                builder: (context, snap) {
                  final postable = (snap.data ?? const []).where((a) => !a.isGroup).toList();
                  final invAccounts = postable.where((a) => a.moduleKey == 'inventory' || a.code.startsWith('122')).toList();
                  final cashBankAccounts = postable.where((a) => a.moduleKey == 'cash_banks' || a.code.startsWith('121')).toList();

                  return Column(
                    children: [
                      TextField(controller: _warehouseNameCtrl, decoration: const InputDecoration(labelText: 'اسم المخزن الرئيسي *')),
                      DropdownButtonFormField<String>(
                        value: invAccounts.any((a) => a.code == _warehouseChartCode)
                            ? _warehouseChartCode
                            : (invAccounts.isNotEmpty ? invAccounts.first.code : null),
                        decoration: const InputDecoration(labelText: 'حساب المخزون في الشجرة'),
                        items: invAccounts
                            .map((a) => DropdownMenuItem(value: a.code, child: Text('${a.code} — ${a.nameAr}')))
                            .toList(),
                        onChanged: (v) => setState(() => _warehouseChartCode = v ?? '1221'),
                      ),
                      TextField(
                        controller: _warehouseStockValCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'قيمة المخزون الافتتاحي (اختياري)'),
                      ),
                      const Divider(),
                      TextField(controller: _cashNameCtrl, decoration: const InputDecoration(labelText: 'اسم الصندوق / الخزينة')),
                      DropdownButtonFormField<String>(
                        value: cashBankAccounts.any((a) => a.code == _cashChartCode)
                            ? _cashChartCode
                            : (cashBankAccounts.isNotEmpty ? cashBankAccounts.first.code : null),
                        decoration: const InputDecoration(labelText: 'حساب الصندوق في الشجرة'),
                        items: cashBankAccounts
                            .map((a) => DropdownMenuItem(value: a.code, child: Text('${a.code} — ${a.nameAr}')))
                            .toList(),
                        onChanged: (v) => setState(() => _cashChartCode = v ?? '1211'),
                      ),
                      TextField(
                        controller: _cashOpenCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'رصيد الصندوق الافتتاحي'),
                      ),
                      const Divider(),
                      TextField(controller: _bankNameCtrl, decoration: const InputDecoration(labelText: 'اسم البنك / المحفظة')),
                      DropdownButtonFormField<String>(
                        value: cashBankAccounts.any((a) => a.code == _bankChartCode)
                            ? _bankChartCode
                            : (cashBankAccounts.isNotEmpty ? cashBankAccounts.first.code : null),
                        decoration: const InputDecoration(labelText: 'حساب البنك في الشجرة'),
                        items: cashBankAccounts
                            .map((a) => DropdownMenuItem(value: a.code, child: Text('${a.code} — ${a.nameAr}')))
                            .toList(),
                        onChanged: (v) => setState(() => _bankChartCode = v ?? '12131'),
                      ),
                      TextField(
                        controller: _bankOpenCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'رصيد البنك الافتتاحي'),
                      ),
                      const Divider(),
                      TextField(
                        controller: _capitalOpenCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'رأس المال الافتتاحي (يجب أن يساوي مجموع الأرصدة الافتتاحية إن وُجدت)',
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onContinue() async {
    if (_step == 0) {
      if (_nameArCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('يرجى إدخال اسم الشركة أو المحل أولاً')),
        );
        return;
      }
      setState(() => _step = 1);
      return;
    }
    if (_step == 1) {
      setState(() => _step = 2);
      return;
    }

    final whVal = Decimal.tryParse(_warehouseStockValCtrl.text.trim()) ?? Decimal.zero;
    final cashVal = Decimal.tryParse(_cashOpenCtrl.text.trim()) ?? Decimal.zero;
    final bankVal = Decimal.tryParse(_bankOpenCtrl.text.trim()) ?? Decimal.zero;
    final capVal = Decimal.tryParse(_capitalOpenCtrl.text.trim()) ?? Decimal.zero;
    final assetsSum = whVal + cashVal + bankVal;

    if (assetsSum > Decimal.zero && capVal > Decimal.zero && assetsSum != capVal) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('القيد الافتتاحي غير متوازن: الأصول ($assetsSum) ≠ رأس المال ($capVal)'),
        ),
      );
      return;
    }

    final funcCode = _effectiveFunctionalCurrency;
    final currencyRates = <CurrenciesCompanion>[
      CurrenciesCompanion.insert(
        code: 'YER',
        name: 'ريال يمني',
        symbol: 'ر.ي',
        rateDecimal: drift.Value(funcCode == 'YER' ? '1.0000' : _yerRateCtrl.text.trim()),
        isDefault: drift.Value(funcCode == 'YER'),
      ),
      CurrenciesCompanion.insert(
        code: 'SAR',
        name: 'ريال سعودي',
        symbol: 'ر.س',
        rateDecimal: drift.Value(funcCode == 'SAR' ? '1.0000' : _sarRateCtrl.text.trim()),
        isDefault: drift.Value(funcCode == 'SAR'),
      ),
      CurrenciesCompanion.insert(
        code: 'USD',
        name: 'دولار أمريكي',
        symbol: '\$',
        rateDecimal: drift.Value(funcCode == 'USD' ? '1.0000' : _usdRateCtrl.text.trim()),
        isDefault: drift.Value(funcCode == 'USD'),
      ),
    ];
    if (!const {'YER', 'SAR', 'USD'}.contains(funcCode)) {
      currencyRates.add(
        CurrenciesCompanion.insert(
          code: funcCode,
          name: funcCode,
          symbol: funcCode,
          rateDecimal: const drift.Value('1.0000'),
          isDefault: const drift.Value(true),
        ),
      );
    }

    setState(() => _saving = true);
    try {
      await widget.db.completeInitialSetup(
        storeNameAr: _nameArCtrl.text,
        storeNameEn: _nameEnCtrl.text,
        addressAr: _addressCtrl.text,
        phone: _phoneCtrl.text,
        taxNumber: _taxCtrl.text,
        fiscalYearStartMonth: _fiscalStartMonth,
        functionalCurrencyCode: funcCode,
        currencyRates: currencyRates,
        warehouseName: _warehouseNameCtrl.text,
        warehouseChartCode: _warehouseChartCode,
        warehouseOpeningStockValue: whVal,
        cashAccountName: _cashNameCtrl.text,
        cashChartCode: _cashChartCode,
        cashOpeningBalance: cashVal,
        bankAccountName: _bankNameCtrl.text,
        bankChartCode: _bankChartCode,
        bankOpeningBalance: bankVal,
        capitalOpeningBalance: capVal,
      );
      if (!mounted) return;
      widget.onCompleted();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر إتمام التهيئة: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
