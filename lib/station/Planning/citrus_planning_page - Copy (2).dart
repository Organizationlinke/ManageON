
// // // // // // // import 'package:flutter/material.dart';
// // // // // // // import 'package:flutter/services.dart';
// // // // // // // import 'package:intl/intl.dart' show DateFormat, NumberFormat;
// // // // // // // import 'package:supabase_flutter/supabase_flutter.dart';

// // // // // // // class CitrusPlanningPage extends StatefulWidget {
// // // // // // //   const CitrusPlanningPage({super.key});

// // // // // // //   @override
// // // // // // //   State<CitrusPlanningPage> createState() => _CitrusPlanningPageState();
// // // // // // // }

// // // // // // // class _CitrusPlanningPageState extends State<CitrusPlanningPage>
// // // // // // //     with SingleTickerProviderStateMixin {
// // // // // // //   final SupabaseClient db = Supabase.instance.client;
// // // // // // //   late final TabController _tabs;

// // // // // // //   bool _loading = false;
// // // // // // //   bool _saving = false;
// // // // // // //   String? _error;

// // // // // // //   DateTime _from = DateTime.now();
// // // // // // //   DateTime _to = DateTime.now().add(const Duration(days: 7));

// // // // // // //   List<Map<String, dynamic>> _orders = []; // Accepted actual orders used by planning engine
// // // // // // //   List<Map<String, dynamic>> _displayOrders = []; // All eligible view8 orders shown in Orders tab
// // // // // // //   List<Map<String, dynamic>> _items = [];
// // // // // // //   List<Map<String, dynamic>> _grades = [];
// // // // // // //   List<Map<String, dynamic>> _plans = [];
// // // // // // //   final Set<String> _selectedOrderKeys = {};
// // // // // // //   String? _selectedPlanId;
// // // // // // //   List<Map<String, dynamic>> _selectedPlanSegments = [];
// // // // // // //   bool _planDetailsLoading = false;
// // // // // // //   List<Map<String, dynamic>> _weekdayShifts = [];
// // // // // // //   List<Map<String, dynamic>> _dailyShifts = [];

// // // // // // //   final Map<String, double> _rawEdits = {};
// // // // // // //   final Map<String, double> _line1EffEdits = {};
// // // // // // //   final Map<String, double> _line2EffEdits = {};
// // // // // // //   final TextEditingController _planName =
// // // // // // //       TextEditingController(text: 'خطة تشغيل');
// // // // // // //   int _changeover = 30;
// // // // // // //   int _pickLead = 1;
// // // // // // //   double _dailyOperatingHours = 9;
// // // // // // //   int _forwardPlanningDays = 3;
// // // // // // //   double _selectedPlanDailyHours = 0;
// // // // // // //   String _ordersItemFilter = '__all__';
// // // // // // //   String _ordersStatusFilter = '__all__';
// // // // // // //   String _previewItemFilter = '__all__';

// // // // // // //   @override
// // // // // // //   void initState() {
// // // // // // //     super.initState();
// // // // // // //     _tabs = TabController(length: 5, vsync: this);
// // // // // // //     _load();
// // // // // // //   }

// // // // // // //   @override
// // // // // // //   void dispose() {
// // // // // // //     _tabs.dispose();
// // // // // // //     _planName.dispose();
// // // // // // //     super.dispose();
// // // // // // //   }

// // // // // // //   String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
// // // // // // //   double _n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
// // // // // // //   String _fmt(dynamic v, [int decimals = 2]) =>
// // // // // // //       NumberFormat('#,##0.${'0' * decimals}').format(_n(v));

// // // // // // //   /// The report uses Planning_Orders.workflow_status as the lifecycle source.
// // // // // // //   /// Weekly planning rows keep their explicit 'خطة' status from view8.
// // // // // // //   String _orderStatus(Map<String, dynamic> row) {
// // // // // // //     final viewStatus = '${row['status'] ?? ''}'.trim();
// // // // // // //     final actualOrder = row['ActualOrder'];
// // // // // // //     final isWeeklyPlan = actualOrder == 0 ||
// // // // // // //         actualOrder == false ||
// // // // // // //         '$actualOrder'.trim() == '0' ||
// // // // // // //         viewStatus == 'خطة';
// // // // // // //     if (isWeeklyPlan) return viewStatus;

// // // // // // //     final workflowStatus = '${row['workflow_status'] ?? ''}'.trim();
// // // // // // //     return workflowStatus.isNotEmpty ? workflowStatus : 'انتظار';
// // // // // // //   }

// // // // // // //   void _toast(String message) {
// // // // // // //     if (!mounted) return;
// // // // // // //     ScaffoldMessenger.of(context)
// // // // // // //         .showSnackBar(SnackBar(content: Text(message)));
// // // // // // //   }

// // // // // // //   Future<void> _load() async {
// // // // // // //     setState(() {
// // // // // // //       _loading = true;
// // // // // // //       _error = null;
// // // // // // //     });
// // // // // // //     try {
// // // // // // //       final res = await Future.wait([
// // // // // // //         db
// // // // // // //             .from('view8')
// // // // // // //             .select(
// // // // // // //               'Serial,SubID,ShippingDate,CustomerName,Items,Class,PalletsCount,balance,AcceptedForOperation,status,workflow_status,ActualOrder',
// // // // // // //             )
// // // // // // //             .order('ShippingDate'),
// // // // // // //         db.from('citrus_item_capacity').select().eq('active', true),
// // // // // // //         db.from('citrus_item_grade_yields').select(),
// // // // // // //         db
// // // // // // //             .from('citrus_plans')
// // // // // // //             .select()
// // // // // // //             .order('created_at', ascending: false)
// // // // // // //             .limit(50),
// // // // // // //         db
// // // // // // //             .from('citrus_planning_settings')
// // // // // // //             .select()
// // // // // // //             .eq('setting_id', true)
// // // // // // //             .maybeSingle(),
// // // // // // //         db.from('citrus_weekday_shifts').select(),
// // // // // // //         db
// // // // // // //             .from('citrus_daily_shifts')
// // // // // // //             .select()
// // // // // // //             .gte('work_date', _iso(_from))
// // // // // // //             .lte('work_date', _iso(_to)),
// // // // // // //       ]);

// // // // // // //       final viewRows = List<Map<String, dynamic>>.from(res[0] as List);
// // // // // // //       final orderIds = viewRows.map((r) => r['SubID']).where((v) => v != null).toSet().toList();
// // // // // // //       final adjustedRows = orderIds.isEmpty
// // // // // // //           ? <dynamic>[]
// // // // // // //           : await db.from('Planning_Orders')
// // // // // // //               .select('order_id, adjusted_shipping_date')
// // // // // // //               .inFilter('order_id', orderIds);
// // // // // // //       final adjustedDateById = <String, String>{};
// // // // // // //       for (final item in adjustedRows) {
// // // // // // //         final value = item['adjusted_shipping_date'];
// // // // // // //         if (value != null && '$value'.trim().isNotEmpty) {
// // // // // // //           adjustedDateById['${item['order_id']}'] = '$value'.substring(0, 10);
// // // // // // //         }
// // // // // // //       }
// // // // // // //       for (final row in viewRows) {
// // // // // // //         final isPlan = _orderStatus(row) == 'خطة';
// // // // // // //         final originalDate = '${row['ShippingDate'] ?? ''}';
// // // // // // //         final adjustedDate = adjustedDateById['${row['SubID']}'];
// // // // // // //         row['planning_shipping_date'] = (!isPlan && adjustedDate != null)
// // // // // // //             ? adjustedDate
// // // // // // //             : (originalDate.isEmpty ? null : originalDate.substring(0, 10));
// // // // // // //       }
// // // // // // //       final eligibleRows = viewRows.where((r) {
// // // // // // //         final status = _orderStatus(r);
// // // // // // //         final effectiveDate = DateTime.tryParse('${r['planning_shipping_date'] ?? ''}');
// // // // // // //         final inRange = effectiveDate != null &&
// // // // // // //             !effectiveDate.isBefore(DateTime(_from.year, _from.month, _from.day)) &&
// // // // // // //             !effectiveDate.isAfter(DateTime(_to.year, _to.month, _to.day));
// // // // // // //         return inRange && const {'خطة', 'انتظار', 'تحت التشغيل'}.contains(status);
// // // // // // //       }).toList();

// // // // // // //       // Reject a complete non-plan order when its total required-production
// // // // // // //       // balance is negative. Repeated view8 rows for the same item are counted
// // // // // // //       // once (maximum balance), matching the order-group pallet calculation.
// // // // // // //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// // // // // // //       for (final row in eligibleRows) {
// // // // // // //         orderGroups.putIfAbsent(_orderSelectionKey(row), () => []).add(row);
// // // // // // //       }
// // // // // // //       final rejectedOrderKeys = <String>{};
// // // // // // //       for (final entry in orderGroups.entries) {
// // // // // // //         final rows = entry.value;
// // // // // // //         if (rows.isEmpty || rows.every((r) => _orderStatus(r) == 'خطة')) {
// // // // // // //           continue;
// // // // // // //         }
// // // // // // //         final itemGroups = <String, List<Map<String, dynamic>>>{};
// // // // // // //         for (final row in rows) {
// // // // // // //           itemGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // // // //         }
// // // // // // //         final totalRequired = itemGroups.values.fold<double>(0, (sum, group) {
// // // // // // //           final values = group.map((r) => _n(r['balance']));
// // // // // // //           return sum + (values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b));
// // // // // // //         });
// // // // // // //         if (totalRequired < 0) rejectedOrderKeys.add(entry.key);
// // // // // // //       }
// // // // // // //       _displayOrders = eligibleRows
// // // // // // //           .where((r) => !rejectedOrderKeys.contains(_orderSelectionKey(r)))
// // // // // // //           .toList();

// // // // // // //       // Planning input is controlled by the user's row selections.
// // // // // // //       final availableKeys = _displayOrders.map(_orderSelectionKey).toSet();
// // // // // // //       _selectedOrderKeys.removeWhere((key) => !availableKeys.contains(key));
// // // // // // //       _orders = _selectedRows();
// // // // // // //       _items = List<Map<String, dynamic>>.from(res[1] as List);
// // // // // // //       _grades = List<Map<String, dynamic>>.from(res[2] as List);
// // // // // // //       // Seed missing item and Grade 1 master keys from the actual order rows.
// // // // // // //       // Existing capacities and percentages are never overwritten.
// // // // // // //       await _syncMasterKeysFromView8();
// // // // // // //       _plans = List<Map<String, dynamic>>.from(res[3] as List);
// // // // // // //       if (_plans.isNotEmpty) {
// // // // // // //         final latestId = '${_plans.first['plan_id']}';
// // // // // // //         if (_selectedPlanId == null ||
// // // // // // //             !_plans.any((p) => '${p['plan_id']}' == _selectedPlanId)) {
// // // // // // //           _selectedPlanId = latestId;
// // // // // // //         }
// // // // // // //         await _loadPlanDetails(_selectedPlanId!);
// // // // // // //       } else {
// // // // // // //         _selectedPlanId = null;
// // // // // // //         _selectedPlanSegments = [];
// // // // // // //       }
// // // // // // //       _weekdayShifts = List<Map<String, dynamic>>.from(res[5] as List);
// // // // // // //       _dailyShifts = List<Map<String, dynamic>>.from(res[6] as List);
// // // // // // //       final settings = res[4] as Map<String, dynamic>?;
// // // // // // //       if (settings != null) {
// // // // // // //         _changeover = (settings['changeover_minutes'] as num?)?.toInt() ?? 30;
// // // // // // //         _pickLead = (settings['pick_lead_days'] as num?)?.toInt() ?? 1;
// // // // // // //         _dailyOperatingHours = _n(settings['daily_operating_hours'] ?? 9);
// // // // // // //         _forwardPlanningDays =
// // // // // // //             (settings['forward_planning_days'] as num?)?.toInt() ?? 3;
// // // // // // //         _hangarCapacityRaw = _n(settings['hangar_capacity_raw_tons']);
// // // // // // //       }
// // // // // // //     } catch (e) {
// // // // // // //       _error =
// // // // // // //           'تعذر تحميل البيانات. تأكد من view8 وأسماء أعمدته وصلاحيات الجداول.\n$e';
// // // // // // //     } finally {
// // // // // // //       if (mounted) setState(() => _loading = false);
// // // // // // //     }
// // // // // // //   }

// // // // // // //   Future<void> _syncMasterKeysFromView8() async {
// // // // // // //     if (_displayOrders.isEmpty) return;

// // // // // // //     final itemRows = <String, Map<String, dynamic>>{};
// // // // // // //     final gradeRows = <String, Map<String, dynamic>>{};

// // // // // // //     for (final order in _displayOrders) {
// // // // // // //       final sourceValue = '${order['Items'] ?? ''}'.trim();
// // // // // // //       if (sourceValue.isEmpty) continue;
// // // // // // //       final existingItem = _item(sourceValue);
// // // // // // //       final sourceItem =
// // // // // // //           existingItem == null ? sourceValue : '${existingItem['item_code']}';

// // // // // // //       // Reuse an existing master item by code OR name; create only if absent.
// // // // // // //       if (existingItem == null)
// // // // // // //         itemRows.putIfAbsent(
// // // // // // //             sourceItem,
// // // // // // //             () => {
// // // // // // //                   'item_code': sourceItem,
// // // // // // //                   'item_name': sourceValue,
// // // // // // //                   'line1_raw_tph': 0,
// // // // // // //                   'line2_raw_tph': 0,
// // // // // // //                   'pallet_weight_kg': 0,
// // // // // // //                   'line1_efficiency_pct': 100,
// // // // // // //                   'line2_efficiency_pct': 100,
// // // // // // //                   'active': true,
// // // // // // //                   'notes':
// // // // // // //                       'Auto-created from view8; capacity requires configuration.',
// // // // // // //                 });

// // // // // // //       const grade = 'G1';
// // // // // // //       const gradeKeySuffix = '|G1';
// // // // // // //       final gradeKey = '$sourceItem$gradeKeySuffix';
// // // // // // //       gradeRows.putIfAbsent(
// // // // // // //           gradeKey,
// // // // // // //           () => {
// // // // // // //                 'item_code': sourceItem,
// // // // // // //                 'grade_code': grade,
// // // // // // //                 'grade_name': 'الدرجة الأولى',
// // // // // // //                 'yield_pct': 0,
// // // // // // //               });
// // // // // // //     }

// // // // // // //     if (itemRows.isNotEmpty) {
// // // // // // //       await db.from('citrus_item_capacity').upsert(
// // // // // // //             itemRows.values.toList(),
// // // // // // //             onConflict: 'item_code',
// // // // // // //             ignoreDuplicates: true,
// // // // // // //           );
// // // // // // //     }

// // // // // // //     if (gradeRows.isNotEmpty) {
// // // // // // //       await db.from('citrus_item_grade_yields').upsert(
// // // // // // //             gradeRows.values.toList(),
// // // // // // //             onConflict: 'item_code,grade_code',
// // // // // // //             ignoreDuplicates: true,
// // // // // // //           );
// // // // // // //     }

// // // // // // //     // Reload canonical master rows, including any pre-existing configured data.
// // // // // // //     final refreshed = await Future.wait([
// // // // // // //       db.from('citrus_item_capacity').select().eq('active', true),
// // // // // // //       db.from('citrus_item_grade_yields').select(),
// // // // // // //     ]);
// // // // // // //     _items = List<Map<String, dynamic>>.from(refreshed[0] as List);
// // // // // // //     _grades = List<Map<String, dynamic>>.from(refreshed[1] as List);
// // // // // // //   }

// // // // // // //   String _norm(String? value) =>
// // // // // // //       (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

// // // // // // //   Map<String, dynamic>? _item(String codeOrName) {
// // // // // // //     final key = _norm(codeOrName);
// // // // // // //     for (final x in _items) {
// // // // // // //       if (_norm('${x['item_code']}') == key ||
// // // // // // //           _norm('${x['item_name']}') == key) {
// // // // // // //         return x;
// // // // // // //       }
// // // // // // //     }
// // // // // // //     return null;
// // // // // // //   }

// // // // // // //   /// Resolve the order's Items value (which may be item_code OR item_name)
// // // // // // //   /// to the canonical master item_code used by all planning tables.
// // // // // // //   String _canonicalItemCode(dynamic orderItemValue) {
// // // // // // //     final item = _item('${orderItemValue ?? ''}');
// // // // // // //     return item == null
// // // // // // //         ? '${orderItemValue ?? ''}'.trim()
// // // // // // //         : '${item['item_code']}';
// // // // // // //   }

// // // // // // //   String _gradeCode(dynamic value) {
// // // // // // //     final raw = '${value ?? ''}'
// // // // // // //         .trim()
// // // // // // //         .toLowerCase()
// // // // // // //         .replaceAll('_', '')
// // // // // // //         .replaceAll('-', '')
// // // // // // //         .replaceAll(' ', '');
// // // // // // //     // Normalize the actual labels commonly returned by view8, e.g. class1.
// // // // // // //     if (raw == 'g1' ||
// // // // // // //         raw == '1' ||
// // // // // // //         raw == 'class1' ||
// // // // // // //         raw.contains('اول') ||
// // // // // // //         raw.contains('first')) return 'G1';
// // // // // // //     if (raw == 'g2' ||
// // // // // // //         raw == '2' ||
// // // // // // //         raw == 'class2' ||
// // // // // // //         raw.contains('ثان') ||
// // // // // // //         raw.contains('second')) return 'G2';
// // // // // // //     if (raw == 'g3' ||
// // // // // // //         raw == '3' ||
// // // // // // //         raw == 'class3' ||
// // // // // // //         raw.contains('ثال') ||
// // // // // // //         raw.contains('third')) return 'G3';
// // // // // // //     if (raw == 'reject' ||
// // // // // // //         raw == 'classreject' ||
// // // // // // //         raw.contains('رفض') ||
// // // // // // //         raw.contains('مرفوض')) return 'REJECT';
// // // // // // //     return raw.isEmpty ? 'G1' : raw;
// // // // // // //   }

// // // // // // //   double _gradePct(String itemCode, String gradeCode) {
// // // // // // //     for (final g in _grades) {
// // // // // // //       if ('${g['item_code']}' == itemCode && '${g['grade_code']}' == gradeCode)
// // // // // // //         return _n(g['yield_pct']);
// // // // // // //     }
// // // // // // //     return 0;
// // // // // // //   }

// // // // // // //   String _orderGroupKey(Map<String, dynamic> o) =>
// // // // // // //       '${o['SubID'] ?? o['Serial'] ?? ''}|${_canonicalItemCode(o['Items'])}';

// // // // // // //   // For weekly-plan orders use the order quantity. For all other statuses,
// // // // // // //   // use the remaining required-production balance (never the original order qty).
// // // // // // //   // Repeated view8 rows are counted once using the maximum value in the group.
// // // // // // //   double _groupPallets(List<Map<String, dynamic>> rows) {
// // // // // // //     if (rows.isEmpty) return 0;
// // // // // // //     final isPlan = rows.every((row) => _orderStatus(row) == 'خطة');
// // // // // // //     var maximum = double.negativeInfinity;
// // // // // // //     for (final row in rows) {
// // // // // // //       final value = isPlan ? _n(row['PalletsCount']) : _n(row['balance']);
// // // // // // //       if (value > maximum) maximum = value;
// // // // // // //     }
// // // // // // //     return maximum.isFinite ? maximum : 0;
// // // // // // //   }

// // // // // // //   double _orderGroupProductTons(List<Map<String, dynamic>> rows) {
// // // // // // //     if (rows.isEmpty) return 0;
// // // // // // //     final item = _item(_canonicalItemCode(rows.first['Items']));
// // // // // // //     final palletWeightKg = _n(item?['pallet_weight_kg']);
// // // // // // //     return _groupPallets(rows) * palletWeightKg / 1000;
// // // // // // //   }

// // // // // // //   double _orderGrade1Tons(Map<String, dynamic> order) {
// // // // // // //     final key = _orderGroupKey(order);
// // // // // // //     final rows = _orders
// // // // // // //         .where((row) =>
// // // // // // //             _orderGroupKey(row) == key && _gradeCode(row['Class']) == 'G1')
// // // // // // //         .toList();
// // // // // // //     return _orderGroupProductTons(rows.isEmpty ? [order] : rows);
// // // // // // //   }

// // // // // // //   /// Sum each distinct order group once, then convert G1 product tons to raw tons.
// // // // // // //   double _grade1DemandForRows(List<Map<String, dynamic>> rows) {
// // // // // // //     final groups = <String, List<Map<String, dynamic>>>{};
// // // // // // //     for (final row in rows.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // // // // // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // // // //     }
// // // // // // //     return groups.values
// // // // // // //         .fold<double>(0, (sum, group) => sum + _orderGroupProductTons(group));
// // // // // // //   }

// // // // // // //   double _rawNeedForOrder(List<Map<String, dynamic>> rows) {
// // // // // // //     if (rows.isEmpty) return 0;
// // // // // // //     final item = _canonicalItemCode(rows.first['Items']);
// // // // // // //     final grade1Yield = _gradePct(item, 'G1');
// // // // // // //     if (grade1Yield <= 0) return 0;
// // // // // // //     return _grade1DemandForRows(rows) / (grade1Yield / 100);
// // // // // // //   }

// // // // // // //   double _lineEfficiency(String itemCode, int line) {
// // // // // // //     final item = _item(itemCode);
// // // // // // //     if (item == null) return 0;
// // // // // // //     return line == 1
// // // // // // //         ? (_line1EffEdits[itemCode] ?? _n(item['line1_efficiency_pct']))
// // // // // // //         : (_line2EffEdits[itemCode] ?? _n(item['line2_efficiency_pct']));
// // // // // // //   }

// // // // // // //   double _effectiveCapacity(Map<String, dynamic> item) {
// // // // // // //     final code = '${item['item_code']}';
// // // // // // //     return _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100 +
// // // // // // //         _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// // // // // // //   }

// // // // // // //   int _minutesForDate(DateTime date) {
// // // // // // //     final key = _iso(date);
// // // // // // //     // A date-specific record can mark a day as non-working. Working-day
// // // // // // //     // duration itself is controlled by the manually entered daily hours.
// // // // // // //     for (final row in _dailyShifts) {
// // // // // // //       if ('${row['work_date']}'.substring(0, 10) == key &&
// // // // // // //           row['is_working_day'] != true) return 0;
// // // // // // //     }
// // // // // // //     final weekday = date.weekday % 7; // Sunday=0, Friday=5
// // // // // // //     for (final row in _weekdayShifts) {
// // // // // // //       if (_n(row['weekday']).toInt() == weekday &&
// // // // // // //           row['is_working_day'] != true) return 0;
// // // // // // //     }
// // // // // // //     return (_dailyOperatingHours * 60).round();
// // // // // // //   }

// // // // // // //   int _timeMinutes(String value) {
// // // // // // //     final parts = value.split(':');
// // // // // // //     if (parts.length < 2) return 0;
// // // // // // //     return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
// // // // // // //   }

// // // // // // //   DateTime _nextWorkDate(DateTime date) {
// // // // // // //     var next = date.add(const Duration(days: 1));
// // // // // // //     var guard = 0;
// // // // // // //     while (_minutesForDate(next) <= 0 && guard < 370) {
// // // // // // //       next = next.add(const Duration(days: 1));
// // // // // // //       guard++;
// // // // // // //     }
// // // // // // //     return next;
// // // // // // //   }

// // // // // // //   // ======================================================================
// // // // // // //   //  محرك الجدولة المحسّن — كله داخل هذا الـ State (بدون أي كلاس خارجي)
// // // // // // //   //
// // // // // // //   //  المرحلة 1 (قواعد يومية ذكية):
// // // // // // //   //   • الصنف الأول = الأقرب موعد شحن، وعند التساوي يُفضَّل استمرار آخر صنف.
// // // // // // //   //   • الصنف الثاني لا يُختار إلا إذا كان عاجلاً أو مكسبه ≥ ضعف وقت التغيير.
// // // // // // //   //   • ملء الهادر: لو بقي وقت يُقدَّم إنتاج أوردرات من نفس الصنف الجاري
// // // // // // //   //     (بدون تغيير صنف) بحد أقصى سعة الهنجر وعدد أيام تقديم محدد.
// // // // // // //   //   • فحص التأخير: كل مقطع يُقارن بموعد شحنه، والتأخير يظهر في التنبيه.
// // // // // // //   //   • الأيام تُبنى بـ DateTime(y, m, d+1) لتجنّب خطأ التوقيت الصيفي.
// // // // // // //   //
// // // // // // //   //  المرحلة 2 (بحث محلي):
// // // // // // //   //   • بعد بناء الخطة الجشعة، تُجرَّب بدائل (الصنف الأول/الثاني) لكل يوم،
// // // // // // //   //     وتُحتفظ النسخة الأفضل حسب الدرجة:
// // // // // // //   //       درجة = تأخير + غير مجدول + تقديم زائد + هادر داخلي + دقائق تغيير.
// // // // // // //   //
// // // // // // //   //  المرحلة 3 (حل رياضي MILP) تحتاج Solver خارجي، لذلك غير مضمّنة هنا؛
// // // // // // //   //  البحث المحلي أعلاه هو البديل الذي يعمل داخل التطبيق.
// // // // // // //   // ======================================================================
// // // // // // //   double _hangarCapacityRaw = 0; // طن خام — 0 تعني بدون حد
// // // // // // //   double _planLateRaw = 0; // خام مجدول بعد موعد شحنه (من آخر خطة مقترحة)
// // // // // // //   String _planSummary = ''; // ملخص التحسين لآخر خطة مقترحة

// // // // // // //   List<Map<String, dynamic>> _makeProposal() {
// // // // // // //     // ---------------- معاملات الضبط (عدّلها حسب واقع التشغيل) ----------------
// // // // // // //     const eps = 0.0001;
// // // // // // //     // لا تغيّر الصنف إلا إذا كان الإنتاج المكتسب ≥ هذا المعامل × وقت التغيير.
// // // // // // //     const secondItemMinGainFactor = 2.0;
// // // // // // //     // true = احسب تغيير صنف عند بداية اليوم إن اختلف عن آخر صنف أمس.
// // // // // // //     const chargeChangeoverAcrossDays = false;
// // // // // // //     // أقصى تقديم للإنتاج خارج نافذة _forwardPlanningDays (لملء الهادر).
// // // // // // //     const extraPullAheadDays = 3;
// // // // // // //     // موعد الاستحقاق = تاريخ الشحن − هذه القيمة (ضع _pickLead إن لزم).
// // // // // // //     const dueOffsetDays = 0;
// // // // // // //     const searchBudgetMs = 1500;
// // // // // // //     const maxSearchPasses = 4;
// // // // // // //     const latePenaltyPerTonDay = 1000.0;
// // // // // // //     const unplannedPenaltyPerTonDay = 1000.0;
// // // // // // //     const earlyPenaltyPerTonDay = 0.05;

// // // // // // //     _planLateRaw = 0;
// // // // // // //     _planSummary = '';

// // // // // // //     final d0 = DateTime(_from.year, _from.month, _from.day);
// // // // // // //     final lastDate = DateTime(_to.year, _to.month, _to.day);
// // // // // // //     int dayNum(DateTime d) => DateTime.utc(d.year, d.month, d.day)
// // // // // // //         .difference(DateTime.utc(d0.year, d0.month, d0.day))
// // // // // // //         .inDays;

// // // // // // //     // ---------------- أيام الخطة ----------------
// // // // // // //     final days = <DateTime>[];
// // // // // // //     for (var d = d0;
// // // // // // //         !d.isAfter(lastDate) && days.length < 400;
// // // // // // //         d = DateTime(d.year, d.month, d.day + 1)) {
// // // // // // //       days.add(d);
// // // // // // //     }
// // // // // // //     if (days.isEmpty) return [];
// // // // // // //     final dayMinutes = days.map(_minutesForDate).toList();

// // // // // // //     // ---------------- بناء الوظائف (وظيفة لكل أوردر/صنف) ----------------
// // // // // // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // // // // // //     for (final order in _orders) {
// // // // // // //       if (_gradeCode(order['Class']) != 'G1') continue;
// // // // // // //       grouped
// // // // // // //           .putIfAbsent(_canonicalItemCode(order['Items']), () => [])
// // // // // // //           .add(order);
// // // // // // //     }

// // // // // // //     final jCode = <String>[];
// // // // // // //     final jItem = <Map<String, dynamic>>[];
// // // // // // //     final jOrders = <List<Map<String, dynamic>>>[];
// // // // // // //     final jGroups = <Map<String, List<Map<String, dynamic>>>>[];
// // // // // // //     final jRawNeed = <double>[];
// // // // // // //     final jRem0 = <double>[];
// // // // // // //     final jDue = <int>[]; // رقم اليوم (0 = أول يوم في الخطة)
// // // // // // //     final jKey = <String>[];
// // // // // // //     final capacityOf = <String, double>{};

// // // // // // //     for (final entry in grouped.entries) {
// // // // // // //       final itemCode = entry.key;
// // // // // // //       final item = _item(itemCode);
// // // // // // //       if (item == null) continue;
// // // // // // //       final capacity = _effectiveCapacity(item);
// // // // // // //       if (capacity <= 0) continue;

// // // // // // //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// // // // // // //       for (final row in entry.value) {
// // // // // // //         orderGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // // // //       }

// // // // // // //       var totalRawNeed = 0.0;
// // // // // // //       final startIdx = jCode.length;
// // // // // // //       for (final group in orderGroups.values) {
// // // // // // //         final rawNeed = _rawNeedForOrder(group);
// // // // // // //         if (rawNeed <= 0) continue;
// // // // // // //         totalRawNeed += rawNeed;
// // // // // // //         final head = group.first;
// // // // // // //         final shipValue = head['planning_shipping_date'] ?? head['ShippingDate'];
// // // // // // //         final ship = DateTime.tryParse('$shipValue') ?? lastDate;
// // // // // // //         jCode.add(itemCode);
// // // // // // //         jItem.add(item);
// // // // // // //         jOrders.add(group);
// // // // // // //         jGroups.add(<String, List<Map<String, dynamic>>>{
// // // // // // //           _orderGroupKey(head): group,
// // // // // // //         });
// // // // // // //         jRawNeed.add(rawNeed);
// // // // // // //         jRem0.add(rawNeed);
// // // // // // //         jDue.add(dayNum(ship) - dueOffsetDays);
// // // // // // //         jKey.add('${head['SubID'] ?? head['Serial'] ?? ''}');
// // // // // // //       }

// // // // // // //       // تعديل الخام اليدوي لكل صنف (يُوزَّع نسبياً على أوردرات الصنف).
// // // // // // //       final adjustedTotal = (_rawEdits[itemCode] ?? totalRawNeed)
// // // // // // //           .clamp(0, totalRawNeed)
// // // // // // //           .toDouble();
// // // // // // //       final factor = totalRawNeed <= 0 ? 0.0 : adjustedTotal / totalRawNeed;
// // // // // // //       for (var j = startIdx; j < jCode.length; j++) {
// // // // // // //         jRem0[j] = jRawNeed[j] * factor;
// // // // // // //       }
// // // // // // //       capacityOf[itemCode] = capacity;
// // // // // // //     }
// // // // // // //     if (jCode.isEmpty) return [];

// // // // // // //     final jobsByItem = <String, List<int>>{};
// // // // // // //     for (var j = 0; j < jCode.length; j++) {
// // // // // // //       jobsByItem.putIfAbsent(jCode[j], () => []).add(j);
// // // // // // //     }
// // // // // // //     for (final list in jobsByItem.values) {
// // // // // // //       list.sort((a, b) {
// // // // // // //         final c = jDue[a].compareTo(jDue[b]);
// // // // // // //         return c != 0 ? c : jKey[a].compareTo(jKey[b]);
// // // // // // //       });
// // // // // // //     }
// // // // // // //     final itemCodes = jobsByItem.keys.toList()..sort();
// // // // // // //     final minDueAll = <String, int>{
// // // // // // //       for (final c in itemCodes) c: jDue[jobsByItem[c]!.first],
// // // // // // //     };
// // // // // // //     final pullCap =
// // // // // // //         _hangarCapacityRaw > 0 ? _hangarCapacityRaw : double.infinity;

// // // // // // //     // ====================== المحاكي: يبني خطة كاملة ويقيّمها ======================
// // // // // // //     // overrides: رقم اليوم -> [الصنف الأول] أو [الأول, الثاني]
// // // // // // //     // record=false أثناء البحث (أسرع)، وtrue عند بناء الخطة النهائية.
// // // // // // //     Map<String, dynamic> simulate(Map<int, List<String>> overrides,
// // // // // // //         {bool record = false}) {
// // // // // // //       final rem = List<double>.from(jRem0);
// // // // // // //       final segs = <Map<String, dynamic>>[];
// // // // // // //       final idleByDay =
// // // // // // //           List<double>.generate(days.length, (i) => dayMinutes[i].toDouble());
// // // // // // //       var seq = 1;
// // // // // // //       var latePen = 0.0;
// // // // // // //       var lateRaw = 0.0;
// // // // // // //       var earlyPen = 0.0;
// // // // // // //       var changeoverMin = 0.0;
// // // // // // //       var firstProdDay = -1;
// // // // // // //       var lastProdDay = -1;
// // // // // // //       String? prevLast;
// // // // // // //       var minutesLeft = 0.0;
// // // // // // //       String? lastToday;
// // // // // // //       var producedToday = false;

// // // // // // //       bool hasDemand(String code, int limit) {
// // // // // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // // // // //           if (jDue[j] > limit) break;
// // // // // // //           if (rem[j] > eps) return true;
// // // // // // //         }
// // // // // // //         return false;
// // // // // // //       }

// // // // // // //       double demandMinutes(String code, int limit) {
// // // // // // //         final cap = capacityOf[code] ?? 0;
// // // // // // //         if (cap <= 0) return 0;
// // // // // // //         var sum = 0.0;
// // // // // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // // // // //           if (jDue[j] > limit) break;
// // // // // // //           if (rem[j] > eps) sum += rem[j] / cap * 60.0;
// // // // // // //         }
// // // // // // //         return sum;
// // // // // // //       }

// // // // // // //       int earliestDue(String code, int limit) {
// // // // // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // // // // //           if (jDue[j] > limit) break;
// // // // // // //           if (rem[j] > eps) return jDue[j];
// // // // // // //         }
// // // // // // //         return 1 << 30;
// // // // // // //       }

// // // // // // //       // أفضلية الوظيفة a على b: أقرب موعد، ثم استمرار آخر صنف، ثم الكود.
// // // // // // //       bool better(int a, int b) {
// // // // // // //         if (jDue[a] != jDue[b]) return jDue[a] < jDue[b];
// // // // // // //         final pa = jCode[a] == prevLast;
// // // // // // //         final pb = jCode[b] == prevLast;
// // // // // // //         if (pa != pb) return pa;
// // // // // // //         final c = jCode[a].compareTo(jCode[b]);
// // // // // // //         if (c != 0) return c < 0;
// // // // // // //         return jKey[a].compareTo(jKey[b]) < 0;
// // // // // // //       }

// // // // // // //       // يشغّل أوردرات صنف بترتيب الاستحقاق حتى نفاد الوقت/الطلب/السقف.
// // // // // // //       double runItem(
// // // // // // //           int di, String code, int limit, int chBefore, double rawCap) {
// // // // // // //         final cap = capacityOf[code] ?? 0;
// // // // // // //         if (cap <= 0) return 0;
// // // // // // //         var produced = 0.0;
// // // // // // //         var firstSeg = true;
// // // // // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // // // // //           if (minutesLeft <= eps || produced >= rawCap - eps) break;
// // // // // // //           if (jDue[j] > limit) break;
// // // // // // //           if (rem[j] <= eps) continue;
// // // // // // //           final availRaw = cap * minutesLeft / 60.0;
// // // // // // //           var seg = rem[j] < availRaw ? rem[j] : availRaw;
// // // // // // //           if (seg > rawCap - produced) seg = rawCap - produced;
// // // // // // //           if (seg <= eps) continue;
// // // // // // //           final hours = seg / cap;

// // // // // // //           final lateDays = di - jDue[j];
// // // // // // //           if (lateDays > 0) {
// // // // // // //             latePen += seg * lateDays;
// // // // // // //             lateRaw += seg;
// // // // // // //           } else {
// // // // // // //             final ahead = -lateDays - _forwardPlanningDays;
// // // // // // //             if (ahead > 0) earlyPen += seg * ahead;
// // // // // // //           }

// // // // // // //           if (record) {
// // // // // // //             segs.add({
// // // // // // //               'date': _iso(days[di]),
// // // // // // //               'sequence': seq++,
// // // // // // //               'item': jItem[j],
// // // // // // //               'item_code': code,
// // // // // // //               'orders': jOrders[j],
// // // // // // //               'order_groups': jGroups[j],
// // // // // // //               'raw_need': jRawNeed[j],
// // // // // // //               'raw': seg,
// // // // // // //               'hours': hours,
// // // // // // //               'capacity': cap,
// // // // // // //               'shortage': 0.0,
// // // // // // //               'changeover_before_minutes': firstSeg ? chBefore : 0,
// // // // // // //               'due_day_offset': lateDays, // موجب = متأخر
// // // // // // //             });
// // // // // // //           }
// // // // // // //           rem[j] -= seg;
// // // // // // //           if (rem[j] < eps) rem[j] = 0;
// // // // // // //           minutesLeft -= hours * 60.0;
// // // // // // //           if (minutesLeft < eps) minutesLeft = 0;
// // // // // // //           produced += seg;
// // // // // // //           firstSeg = false;
// // // // // // //           lastToday = code;
// // // // // // //           producedToday = true;
// // // // // // //         }
// // // // // // //         return produced;
// // // // // // //       }

// // // // // // //       for (var di = 0; di < days.length; di++) {
// // // // // // //         if (dayMinutes[di] <= 0) continue;
// // // // // // //         minutesLeft = dayMinutes[di].toDouble();
// // // // // // //         lastToday = null;
// // // // // // //         producedToday = false;
// // // // // // //         final windowIdx = di + _forwardPlanningDays;
// // // // // // //         final pullIdx = windowIdx + extraPullAheadDays;

// // // // // // //         // ---- اختيار الصنف الأول ----
// // // // // // //         String? first;
// // // // // // //         String? overrideSecond;
// // // // // // //         var usedOverride = false;
// // // // // // //         final ov = overrides[di];
// // // // // // //         if (ov != null && ov.isNotEmpty && hasDemand(ov[0], pullIdx)) {
// // // // // // //           first = ov[0];
// // // // // // //           overrideSecond = ov.length > 1 && ov[1] != ov[0] ? ov[1] : null;
// // // // // // //           usedOverride = true;
// // // // // // //         }
// // // // // // //         if (first == null) {
// // // // // // //           var bestJob = -1;
// // // // // // //           for (final limit in [windowIdx, pullIdx]) {
// // // // // // //             for (var j = 0; j < jCode.length; j++) {
// // // // // // //               if (rem[j] <= eps || jDue[j] > limit) continue;
// // // // // // //               if (bestJob < 0 || better(j, bestJob)) bestJob = j;
// // // // // // //             }
// // // // // // //             if (bestJob >= 0) break;
// // // // // // //           }
// // // // // // //           if (bestJob < 0) continue; // لا طلب متاح اليوم
// // // // // // //           first = jCode[bestJob];
// // // // // // //         }

// // // // // // //         // ---- (1) الصنف الأول ----
// // // // // // //         var startCh = 0;
// // // // // // //         if (chargeChangeoverAcrossDays &&
// // // // // // //             prevLast != null &&
// // // // // // //             prevLast != first &&
// // // // // // //             minutesLeft > _changeover + eps) {
// // // // // // //           startCh = _changeover;
// // // // // // //           minutesLeft -= startCh;
// // // // // // //           changeoverMin += startCh;
// // // // // // //         }
// // // // // // //         final inWindow = hasDemand(first, windowIdx);
// // // // // // //         runItem(di, first, inWindow ? windowIdx : pullIdx, startCh,
// // // // // // //             inWindow ? double.infinity : pullCap);

// // // // // // //         // ---- (2) الصنف الثاني (واحد فقط، وبعد تغيير واحد) ----
// // // // // // //         if (minutesLeft > eps && lastToday != null) {
// // // // // // //           final running = lastToday!;
// // // // // // //           final usable = minutesLeft - _changeover;
// // // // // // //           String? sec;
// // // // // // //           var secLimit = windowIdx;
// // // // // // //           if (usedOverride) {
// // // // // // //             if (overrideSecond != null && overrideSecond != running) {
// // // // // // //               if (hasDemand(overrideSecond, windowIdx)) {
// // // // // // //                 sec = overrideSecond;
// // // // // // //               } else if (hasDemand(overrideSecond, pullIdx)) {
// // // // // // //                 sec = overrideSecond;
// // // // // // //                 secLimit = pullIdx;
// // // // // // //               }
// // // // // // //               if (usable <= eps) sec = null;
// // // // // // //             }
// // // // // // //           } else if (usable > eps) {
// // // // // // //             var bDue = 0;
// // // // // // //             var bGain = 0.0;
// // // // // // //             for (final c in itemCodes) {
// // // // // // //               if (c == running || !hasDemand(c, windowIdx)) continue;
// // // // // // //               final dem = demandMinutes(c, windowIdx);
// // // // // // //               final gain = dem < usable ? dem : usable;
// // // // // // //               final due = earliestDue(c, windowIdx);
// // // // // // //               final ok =
// // // // // // //                   due <= di || gain >= secondItemMinGainFactor * _changeover;
// // // // // // //               if (!ok) continue;
// // // // // // //               if (sec == null ||
// // // // // // //                   due < bDue ||
// // // // // // //                   (due == bDue && gain > bGain + eps)) {
// // // // // // //                 sec = c;
// // // // // // //                 bDue = due;
// // // // // // //                 bGain = gain;
// // // // // // //               }
// // // // // // //             }
// // // // // // //           }
// // // // // // //           if (sec != null) {
// // // // // // //             minutesLeft -= _changeover;
// // // // // // //             changeoverMin += _changeover;
// // // // // // //             runItem(di, sec, secLimit, _changeover,
// // // // // // //                 secLimit == windowIdx ? double.infinity : pullCap);
// // // // // // //           }
// // // // // // //         }

// // // // // // //         // ---- (3) ملء الهادر بتقديم أوردرات من نفس الصنف الجاري ----
// // // // // // //         if (minutesLeft > eps && lastToday != null) {
// // // // // // //           runItem(di, lastToday!, pullIdx, 0, pullCap);
// // // // // // //         }

// // // // // // //         if (producedToday) {
// // // // // // //           idleByDay[di] = minutesLeft;
// // // // // // //           if (firstProdDay < 0) firstProdDay = di;
// // // // // // //           lastProdDay = di;
// // // // // // //           prevLast = lastToday;
// // // // // // //         }
// // // // // // //       }

// // // // // // //       // ---- التقييم ----
// // // // // // //       var idleMin = 0.0; // الهادر الداخلي فقط (بين أول وآخر يوم إنتاج)
// // // // // // //       if (firstProdDay >= 0) {
// // // // // // //         for (var d = firstProdDay; d <= lastProdDay; d++) {
// // // // // // //           if (dayMinutes[d] > 0) idleMin += idleByDay[d];
// // // // // // //         }
// // // // // // //       }
// // // // // // //       var unplannedRaw = 0.0;
// // // // // // //       var unplannedPen = 0.0;
// // // // // // //       for (var j = 0; j < rem.length; j++) {
// // // // // // //         if (rem[j] > eps) {
// // // // // // //           unplannedRaw += rem[j];
// // // // // // //           final dl = days.length - jDue[j];
// // // // // // //           unplannedPen += rem[j] * (dl < 1 ? 1 : dl);
// // // // // // //         }
// // // // // // //       }
// // // // // // //       final score = latePen * latePenaltyPerTonDay +
// // // // // // //           unplannedPen * unplannedPenaltyPerTonDay +
// // // // // // //           earlyPen * earlyPenaltyPerTonDay +
// // // // // // //           idleMin +
// // // // // // //           changeoverMin;
// // // // // // //       return <String, dynamic>{
// // // // // // //         'score': score,
// // // // // // //         'segs': segs,
// // // // // // //         'lateRaw': lateRaw,
// // // // // // //         'unplannedRaw': unplannedRaw,
// // // // // // //         'idleMin': idleMin,
// // // // // // //         'changeoverMin': changeoverMin,
// // // // // // //       };
// // // // // // //     }

// // // // // // //     // ====================== البحث المحلي ======================
// // // // // // //     final baseline = simulate(<int, List<String>>{});
// // // // // // //     var best = baseline;
// // // // // // //     var bestOv = <int, List<String>>{};
// // // // // // //     final sw = Stopwatch()..start();
// // // // // // //     var improved = true;
// // // // // // //     var pass = 0;
// // // // // // //     while (improved &&
// // // // // // //         pass < maxSearchPasses &&
// // // // // // //         sw.elapsedMilliseconds < searchBudgetMs) {
// // // // // // //       improved = false;
// // // // // // //       pass++;
// // // // // // //       for (var di = 0; di < days.length; di++) {
// // // // // // //         if (dayMinutes[di] <= 0) continue;
// // // // // // //         if (sw.elapsedMilliseconds >= searchBudgetMs) break;
// // // // // // //         final limit = di + _forwardPlanningDays + extraPullAheadDays;
// // // // // // //         final relevant = itemCodes.where((c) => minDueAll[c]! <= limit).toList()
// // // // // // //           ..sort((a, b) => minDueAll[a]!.compareTo(minDueAll[b]!));
// // // // // // //         final top = relevant.length > 8 ? relevant.sublist(0, 8) : relevant;
// // // // // // //         final alts = <List<String>?>[null];
// // // // // // //         for (final a in top) {
// // // // // // //           alts.add([a]);
// // // // // // //           for (final b in top) {
// // // // // // //             if (b != a) alts.add([a, b]);
// // // // // // //           }
// // // // // // //         }
// // // // // // //         for (final alt in alts) {
// // // // // // //           final trial = Map<int, List<String>>.from(bestOv);
// // // // // // //           if (alt == null) {
// // // // // // //             if (!trial.containsKey(di)) continue;
// // // // // // //             trial.remove(di);
// // // // // // //           } else {
// // // // // // //             trial[di] = alt;
// // // // // // //           }
// // // // // // //           final r = simulate(trial);
// // // // // // //           if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
// // // // // // //             best = r;
// // // // // // //             bestOv = trial;
// // // // // // //             improved = true;
// // // // // // //           }
// // // // // // //         }
// // // // // // //       }
// // // // // // //     }

// // // // // // //     // ====================== الخطة النهائية ======================
// // // // // // //     final finalRes = simulate(bestOv, record: true);
// // // // // // //     _planLateRaw = finalRes['lateRaw'] as double;
// // // // // // //     String hrs(double minutes) => (minutes / 60.0).toStringAsFixed(1);
// // // // // // //     final wasteBefore =
// // // // // // //         (baseline['idleMin'] as double) + (baseline['changeoverMin'] as double);
// // // // // // //     final wasteAfter = (finalRes['idleMin'] as double) +
// // // // // // //         (finalRes['changeoverMin'] as double);
// // // // // // //     _planSummary = 'الهادر + تغيير الصنف: ${hrs(wasteAfter)} ساعة '
// // // // // // //         '(قبل البحث المحلي: ${hrs(wasteBefore)} ساعة)';
// // // // // // //     return finalRes['segs'] as List<Map<String, dynamic>>;
// // // // // // //   }

// // // // // // //   double _selectedRawDemand() {
// // // // // // //     final groups = <String, List<Map<String, dynamic>>>{};
// // // // // // //     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // // // // // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // // // //     }
// // // // // // //     return groups.values.fold<double>(0, (sum, group) => sum + _rawNeedForOrder(group));
// // // // // // //   }

// // // // // // //   Future<void> _createPlan() async {
// // // // // // //     _orders = _selectedRows();
// // // // // // //     if (_orders.isEmpty) {
// // // // // // //       _toast('لا توجد أوردرات مقبولة في الفترة المحددة.');
// // // // // // //       return;
// // // // // // //     }
// // // // // // //     final issues = <String, int>{};
// // // // // // //     final grade1Orders =
// // // // // // //         _orders.where((o) => _gradeCode(o['Class']) == 'G1').toList();
// // // // // // //     if (grade1Orders.isEmpty) {
// // // // // // //       _toast('لا توجد أوردرات للدرجة الأولى G1 في الفترة المحددة.');
// // // // // // //       return;
// // // // // // //     }
// // // // // // //     for (final o in grade1Orders) {
// // // // // // //       final code = _canonicalItemCode(o['Items']);
// // // // // // //       if (_item(code) == null) {
// // // // // // //         issues['الصنف غير معرف: $code'] =
// // // // // // //             (issues['الصنف غير معرف: $code'] ?? 0) + 1;
// // // // // // //       } else if (_effectiveCapacity(_item(code)!) <= 0) {
// // // // // // //         issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] =
// // // // // // //             (issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] ?? 0) + 1;
// // // // // // //       } else if (_gradePct(code, 'G1') <= 0) {
// // // // // // //         issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] =
// // // // // // //             (issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] ??
// // // // // // //                     0) +
// // // // // // //                 1;
// // // // // // //       } else if (_n(_item(code)?['pallet_weight_kg']) <= 0 ||
// // // // // // //           _groupPallets([o]) <= 0) {
// // // // // // //         issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] =
// // // // // // //             (issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] ??
// // // // // // //                     0) +
// // // // // // //                 1;
// // // // // // //       }
// // // // // // //     }
// // // // // // //     if (issues.isNotEmpty) {
// // // // // // //       final details =
// // // // // // //           issues.entries.map((e) => '• ${e.key}: ${e.value} صف').join('\n');
// // // // // // //       await showDialog<void>(
// // // // // // //         context: context,
// // // // // // //         builder: (ctx) => AlertDialog(
// // // // // // //           title: const Text('لا يمكن إنشاء الخطة — بيانات ناقصة'),
// // // // // // //           content: SingleChildScrollView(child: Text(details)),
// // // // // // //           actions: [
// // // // // // //             TextButton(
// // // // // // //                 onPressed: () => Navigator.pop(ctx),
// // // // // // //                 child: const Text('إغلاق')),
// // // // // // //           ],
// // // // // // //         ),
// // // // // // //       );
// // // // // // //       return;
// // // // // // //     }

// // // // // // //     final proposal = _makeProposal();
// // // // // // //     if (proposal.isEmpty) {
// // // // // // //       _toast('لا توجد طاقة معرفة أو كميات قابلة للتخطيط.');
// // // // // // //       return;
// // // // // // //     }

// // // // // // //     final requiredRaw = _selectedRawDemand();
// // // // // // //     final plannedRaw = proposal.fold<double>(0, (sum, s) => sum + _n(s['raw']));
// // // // // // //     final unplannedRaw = (requiredRaw - plannedRaw).clamp(0, double.infinity);
// // // // // // //     if (unplannedRaw > 0.05 || _planLateRaw > 0.05) {
// // // // // // //       final proceed = await showDialog<bool>(
// // // // // // //         context: context,
// // // // // // //         builder: (ctx) => AlertDialog(
// // // // // // //           title: const Text('تنبيه على الخطة المقترحة'),
// // // // // // //           content: Text(
// // // // // // //             'الخام المطلوب: ${_fmt(requiredRaw)} طن\n'
// // // // // // //             'الخام المجدول: ${_fmt(plannedRaw)} طن\n'
// // // // // // //             'الخام غير المجدول: ${_fmt(unplannedRaw)} طن\n'
// // // // // // //             'الخام المجدول بعد موعد شحنه: ${_fmt(_planLateRaw)} طن\n\n'
// // // // // // //             '$_planSummary\n\n'
// // // // // // //             'قد يكون السبب محدودية ساعات التشغيل أو الطاقة أو مدة تغيير الأصناف أو عدد أيام الخطة. هل تريد حفظ الخطة المتاحة؟'),
// // // // // // //           actions: [
// // // // // // //             TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('مراجعة الخطة')),
// // // // // // //             FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ الخطة المتاحة')),
// // // // // // //           ],
// // // // // // //         ),
// // // // // // //       );
// // // // // // //       if (proceed != true) return;
// // // // // // //     }

// // // // // // //     setState(() => _saving = true);
// // // // // // //     try {
// // // // // // //       final p = await db
// // // // // // //           .from('citrus_plans')
// // // // // // //           .insert({
// // // // // // //             'plan_name': _planName.text.trim().isEmpty
// // // // // // //                 ? 'خطة تشغيل'
// // // // // // //                 : _planName.text.trim(),
// // // // // // //             'date_from': _iso(_from),
// // // // // // //             'date_to': _iso(_to),
// // // // // // //             'status': 'proposed',
// // // // // // //             'planning_mode': 'shipping_date',
// // // // // // //           })
// // // // // // //           .select()
// // // // // // //           .single();
// // // // // // //       final planId = p['plan_id'];

// // // // // // //       final settings = await db
// // // // // // //           .from('citrus_planning_settings')
// // // // // // //           .select()
// // // // // // //           .eq('setting_id', true)
// // // // // // //           .single();
// // // // // // //       final weekdays = await db.from('citrus_weekday_shifts').select();
// // // // // // //       final daily = await db
// // // // // // //           .from('citrus_daily_shifts')
// // // // // // //           .select()
// // // // // // //           .gte('work_date', _iso(_from))
// // // // // // //           .lte('work_date', _iso(_to));
// // // // // // //       await db.from('citrus_plan_settings_snapshot').insert({
// // // // // // //         'plan_id': planId,
// // // // // // //         'changeover_minutes': settings['changeover_minutes'],
// // // // // // //         'pick_lead_days': settings['pick_lead_days'],
// // // // // // //         'forward_planning_days': _forwardPlanningDays,
// // // // // // //         'daily_operating_hours':
// // // // // // //             settings['daily_operating_hours'] ?? _dailyOperatingHours,
// // // // // // //         'hangar_capacity_raw_tons': settings['hangar_capacity_raw_tons'],
// // // // // // //         'weekday_shifts': weekdays,
// // // // // // //         'daily_shifts': daily,
// // // // // // //       });

// // // // // // //       for (final item in _items) {
// // // // // // //         final code = '${item['item_code']}';
// // // // // // //         final gradeRows = _grades
// // // // // // //             .where((g) =>
// // // // // // //                 '${g['item_code']}' == code && '${g['grade_code']}' == 'G1')
// // // // // // //             .toList();
// // // // // // //         await db.from('citrus_plan_item_snapshots').insert({
// // // // // // //           'plan_id': planId,
// // // // // // //           'item_code': code,
// // // // // // //           'item_name': item['item_name'],
// // // // // // //           'line1_raw_tph': item['line1_raw_tph'],
// // // // // // //           'line2_raw_tph': item['line2_raw_tph'],
// // // // // // //           'pallet_weight_kg': item['pallet_weight_kg'],
// // // // // // //           'line1_efficiency_pct': _lineEfficiency(code, 1),
// // // // // // //           'line2_efficiency_pct': _lineEfficiency(code, 2),
// // // // // // //           'grade_yields': gradeRows,
// // // // // // //           'size_yields': <Map<String, dynamic>>[],
// // // // // // //         });
// // // // // // //       }

// // // // // // //       for (final s in proposal) {
// // // // // // //         final item = s['item'] as Map<String, dynamic>;
// // // // // // //         final raw = _n(s['raw']);
// // // // // // //         final code = '${s['item_code']}';
// // // // // // //         final g1 = _gradePct(code, 'G1');
// // // // // // //         final segment = await db
// // // // // // //             .from('citrus_plan_segments')
// // // // // // //             .insert({
// // // // // // //               'plan_id': planId,
// // // // // // //               'work_date': s['date'],
// // // // // // //               'sequence_no': s['sequence'],
// // // // // // //               'item_code': code,
// // // // // // //               'planned_raw_tons': raw,
// // // // // // //               'projected_grade1_tons': raw * g1 / 100,
// // // // // // //               'projected_grade2_tons': 0,
// // // // // // //               'projected_grade3_tons': 0,
// // // // // // //               'projected_reject_tons': 0,
// // // // // // //               'changeover_before_minutes': s['changeover_before_minutes'] ?? 0,
// // // // // // //             })
// // // // // // //             .select()
// // // // // // //             .single();

// // // // // // //         final sid = segment['segment_id'];
// // // // // // //         final r1 = _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100;
// // // // // // //         final r2 = _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// // // // // // //         final total = r1 + r2;
// // // // // // //         await db.from('citrus_plan_segment_lines').insert([
// // // // // // //           {
// // // // // // //             'segment_id': sid,
// // // // // // //             'line_no': 1,
// // // // // // //             'is_running': r1 > 0,
// // // // // // //             'raw_tph': item['line1_raw_tph'],
// // // // // // //             'efficiency_pct': _lineEfficiency(code, 1),
// // // // // // //             'planned_raw_tons': total == 0 ? 0 : raw * r1 / total
// // // // // // //           },
// // // // // // //           {
// // // // // // //             'segment_id': sid,
// // // // // // //             'line_no': 2,
// // // // // // //             'is_running': r2 > 0,
// // // // // // //             'raw_tph': item['line2_raw_tph'],
// // // // // // //             'efficiency_pct': _lineEfficiency(code, 2),
// // // // // // //             'planned_raw_tons': total == 0 ? 0 : raw * r2 / total
// // // // // // //           },
// // // // // // //         ]);

// // // // // // //         final groups =
// // // // // // //             s['order_groups'] as Map<String, List<Map<String, dynamic>>>;
// // // // // // //         final segmentShare =
// // // // // // //             _n(s['raw_need']) <= 0 ? 0.0 : raw / _n(s['raw_need']);
// // // // // // //         for (final group in groups.values) {
// // // // // // //           if (group.isEmpty) continue;
// // // // // // //           final o = group.first;
// // // // // // //           final pallets = _groupPallets(group);
// // // // // // //           final product = _orderGroupProductTons(group);
// // // // // // //           final allocatedProduct = product * segmentShare;
// // // // // // //           final allocatedRaw = g1 <= 0 ? 0.0 : allocatedProduct / (g1 / 100);
// // // // // // //           await db.from('citrus_plan_order_allocations').insert({
// // // // // // //             'segment_id': sid,
// // // // // // //             'source_sub_id': o['SubID'],
// // // // // // //             'source_serial': o['Serial'],
// // // // // // //             'customer_name': o['CustomerName'],
// // // // // // //             'shipping_date': (o['planning_shipping_date'] ?? o['ShippingDate']) == null
// // // // // // //                 ? null
// // // // // // //                 : '${o['planning_shipping_date'] ?? o['ShippingDate']}'.substring(0, 10),
// // // // // // //             'item_code': code,
// // // // // // //             'grade_code': 'G1',
// // // // // // //             'pack_code': null,
// // // // // // //             'size_code': null,
// // // // // // //             'required_pallets': pallets * segmentShare,
// // // // // // //             'required_product_tons': allocatedProduct,
// // // // // // //             'allocated_product_tons': allocatedProduct,
// // // // // // //             'allocated_raw_tons': allocatedRaw,
// // // // // // //             'priority': 2,
// // // // // // //             'source_snapshot': {
// // // // // // //               'rows': group,
// // // // // // //               'pallets': pallets,
// // // // // // //               'pallet_weight_kg': _n(item['pallet_weight_kg'])
// // // // // // //             },
// // // // // // //           });
// // // // // // //         }
// // // // // // //       }
// // // // // // //       await _load();
// // // // // // //       await _loadPlanDetails('$planId', openPreview: true);
// // // // // // //       _toast('تم إنشاء الخطة وحفظ تفاصيلها والأوردرات المختارة.\n$_planSummary');
// // // // // // //     } catch (e) {
// // // // // // //       _toast('حدث خطأ أثناء إنشاء الخطة: $e');
// // // // // // //     } finally {
// // // // // // //       if (mounted) setState(() => _saving = false);
// // // // // // //     }
// // // // // // //   }

// // // // // // //   Future<void> _approve(String id) async {
// // // // // // //     try {
// // // // // // //       await db.rpc('citrus_approve_plan', params: {'p_plan_id': id});
// // // // // // //       await _load();
// // // // // // //       _toast('تم اعتماد الخطة.');
// // // // // // //     } catch (e) {
// // // // // // //       _toast('تعذر اعتماد الخطة: $e');
// // // // // // //     }
// // // // // // //   }

// // // // // // //   Future<double?> _numberDialog(String title, String value) async {
// // // // // // //     final c = TextEditingController(text: value);
// // // // // // //     return showDialog<double>(
// // // // // // //       context: context,
// // // // // // //       builder: (ctx) => AlertDialog(
// // // // // // //         title: Text(title),
// // // // // // //         content: TextField(
// // // // // // //             controller: c,
// // // // // // //             keyboardType: const TextInputType.numberWithOptions(decimal: true),
// // // // // // //             decoration: const InputDecoration(border: OutlineInputBorder())),
// // // // // // //         actions: [
// // // // // // //           TextButton(
// // // // // // //               onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
// // // // // // //           FilledButton(
// // // // // // //               onPressed: () => Navigator.pop(ctx, double.tryParse(c.text)),
// // // // // // //               child: const Text('حفظ')),
// // // // // // //         ],
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Future<void> _editItem(Map<String, dynamic> item) async {
// // // // // // //     final code = '${item['item_code']}';
// // // // // // //     final c1 = TextEditingController(text: '${item['line1_raw_tph']}');
// // // // // // //     final c2 = TextEditingController(text: '${item['line2_raw_tph']}');
// // // // // // //     final e1 = TextEditingController(text: '${item['line1_efficiency_pct']}');
// // // // // // //     final e2 = TextEditingController(text: '${item['line2_efficiency_pct']}');
// // // // // // //     final palletWeight =
// // // // // // //         TextEditingController(text: '${item['pallet_weight_kg'] ?? 0}');
// // // // // // //     final ok = await showDialog<bool>(
// // // // // // //       context: context,
// // // // // // //       builder: (ctx) => AlertDialog(
// // // // // // //         title: Text('طاقة ${item['item_name']} — طن خام/ساعة'),
// // // // // // //         content: SingleChildScrollView(
// // // // // // //             child: Column(mainAxisSize: MainAxisSize.min, children: [
// // // // // // //           TextField(
// // // // // // //               controller: c1,
// // // // // // //               keyboardType: TextInputType.number,
// // // // // // //               decoration: const InputDecoration(labelText: 'طاقة الخط الأول')),
// // // // // // //           TextField(
// // // // // // //               controller: e1,
// // // // // // //               keyboardType: TextInputType.number,
// // // // // // //               decoration:
// // // // // // //                   const InputDecoration(labelText: 'كفاءة الخط الأول %')),
// // // // // // //           TextField(
// // // // // // //               controller: c2,
// // // // // // //               keyboardType: TextInputType.number,
// // // // // // //               decoration: const InputDecoration(labelText: 'طاقة الخط الثاني')),
// // // // // // //           TextField(
// // // // // // //               controller: e2,
// // // // // // //               keyboardType: TextInputType.number,
// // // // // // //               decoration:
// // // // // // //                   const InputDecoration(labelText: 'كفاءة الخط الثاني %')),
// // // // // // //           TextField(
// // // // // // //               controller: palletWeight,
// // // // // // //               keyboardType:
// // // // // // //                   const TextInputType.numberWithOptions(decimal: true),
// // // // // // //               decoration:
// // // // // // //                   const InputDecoration(labelText: 'وزن البالتة بالكيلو جرام')),
// // // // // // //         ])),
// // // // // // //         actions: [
// // // // // // //           TextButton(
// // // // // // //               onPressed: () => Navigator.pop(ctx, false),
// // // // // // //               child: const Text('إلغاء')),
// // // // // // //           FilledButton(
// // // // // // //               onPressed: () => Navigator.pop(ctx, true),
// // // // // // //               child: const Text('حفظ')),
// // // // // // //         ],
// // // // // // //       ),
// // // // // // //     );
// // // // // // //     if (ok != true) return;
// // // // // // //     try {
// // // // // // //       if (double.tryParse(palletWeight.text) == null ||
// // // // // // //           double.parse(palletWeight.text) <= 0) {
// // // // // // //         _toast('يجب إدخال وزن بالتة أكبر من صفر.');
// // // // // // //         return;
// // // // // // //       }
// // // // // // //       await db.from('citrus_item_capacity').update({
// // // // // // //         'line1_raw_tph': double.parse(c1.text),
// // // // // // //         'line1_efficiency_pct': double.parse(e1.text),
// // // // // // //         'line2_raw_tph': double.parse(c2.text),
// // // // // // //         'line2_efficiency_pct': double.parse(e2.text),
// // // // // // //         'pallet_weight_kg': double.parse(palletWeight.text),
// // // // // // //       }).eq('item_code', code);
// // // // // // //       await _load();
// // // // // // //     } catch (e) {
// // // // // // //       _toast('تعذر حفظ الطاقة: $e');
// // // // // // //     }
// // // // // // //   }

// // // // // // //   Future<void> _editGrade1Yield(Map<String, dynamic> item) async {
// // // // // // //     final code = '${item['item_code']}';
// // // // // // //     final current = _gradePct(code, 'G1');
// // // // // // //     final value = await _numberDialog(
// // // // // // //       'نسبة الدرجة الأولى للصنف ${item['item_name']} (%)',
// // // // // // //       current.toString(),
// // // // // // //     );
// // // // // // //     if (value == null) return;
// // // // // // //     if (value <= 0 || value > 100) {
// // // // // // //       _toast('يجب أن تكون نسبة الدرجة الأولى أكبر من صفر ولا تتجاوز 100%.');
// // // // // // //       return;
// // // // // // //     }
// // // // // // //     try {
// // // // // // //       await db.from('citrus_item_grade_yields').upsert({
// // // // // // //         'item_code': code,
// // // // // // //         'grade_code': 'G1',
// // // // // // //         'grade_name': 'الدرجة الأولى',
// // // // // // //         'yield_pct': value,
// // // // // // //       }, onConflict: 'item_code,grade_code');
// // // // // // //       await _load();
// // // // // // //     } catch (e) {
// // // // // // //       _toast('تعذر حفظ نسبة الدرجة الأولى: $e');
// // // // // // //     }
// // // // // // //   }

// // // // // // //   Future<void> _datePick(bool isFrom) async {
// // // // // // //     final picked = await showDatePicker(
// // // // // // //         context: context,
// // // // // // //         initialDate: isFrom ? _from : _to,
// // // // // // //         firstDate: DateTime(2020),
// // // // // // //         lastDate: DateTime(2035));
// // // // // // //     if (picked == null) return;
// // // // // // //     setState(() {
// // // // // // //       if (isFrom) {
// // // // // // //         _from = picked;
// // // // // // //         if (_to.isBefore(_from)) _to = _from;
// // // // // // //       } else {
// // // // // // //         _to = picked;
// // // // // // //         if (_to.isBefore(_from)) _from = _to;
// // // // // // //       }
// // // // // // //     });
// // // // // // //     await _load();
// // // // // // //   }

// // // // // // //   Future<void> _copyTableToExcel(String title, List<String> headers,
// // // // // // //       List<List<String>> rows, List<String> totals) async {
// // // // // // //     final buffer = StringBuffer();
// // // // // // //     buffer.writeln(title);
// // // // // // //     buffer.writeln(headers.join('\t'));
// // // // // // //     for (final row in rows) {
// // // // // // //       buffer.writeln(row.join('\t'));
// // // // // // //     }
// // // // // // //     buffer.writeln(totals.join('\t'));
// // // // // // //     await Clipboard.setData(ClipboardData(text: buffer.toString()));
// // // // // // //     _toast('تم نسخ الجدول مع الإجمالي. يمكنك لصقه مباشرة في Excel.');
// // // // // // //   }

// // // // // // //   Widget _tableToolbar(String title, VoidCallback onCopy) {
// // // // // // //     return Padding(
// // // // // // //       padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
// // // // // // //       child: Row(children: [
// // // // // // //         Expanded(
// // // // // // //             child: Text(title,
// // // // // // //                 style: const TextStyle(
// // // // // // //                     fontSize: 14, fontWeight: FontWeight.bold))),
// // // // // // //         OutlinedButton.icon(
// // // // // // //           onPressed: onCopy,
// // // // // // //           icon: const Icon(Icons.copy, size: 15),
// // // // // // //           label: const Text('Excel', style: TextStyle(fontSize: 11)),
// // // // // // //           style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 8), visualDensity: VisualDensity.compact),
// // // // // // //         ),
// // // // // // //       ]),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _totalCell(String text, {bool numeric = false}) => Padding(
// // // // // // //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
// // // // // // //         child: Text(text,
// // // // // // //             textAlign: numeric ? TextAlign.end : TextAlign.start,
// // // // // // //             style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // // //       );

// // // // // // //   Future<void> _deletePlan(String id, String name, String status) async {
// // // // // // //     final confirmed = await showDialog<bool>(
// // // // // // //       context: context,
// // // // // // //       builder: (ctx) => AlertDialog(
// // // // // // //         title: const Text('تأكيد حذف الخطة'),
// // // // // // //         content: Text(
// // // // // // //             'هل تريد حذف "$name"؟\\nحالة الخطة: $status\\n\\nسيتم حذف تفاصيل الخطة وتوزيعاتها ونسخ إعداداتها، ولن يتم حذف الأوردرات الأصلية أو الإنتاج الفعلي.'),
// // // // // // //         actions: [
// // // // // // //           TextButton(
// // // // // // //               onPressed: () => Navigator.pop(ctx, false),
// // // // // // //               child: const Text('إلغاء')),
// // // // // // //           FilledButton.tonal(
// // // // // // //               style: FilledButton.styleFrom(foregroundColor: Colors.red),
// // // // // // //               onPressed: () => Navigator.pop(ctx, true),
// // // // // // //               child: const Text('حذف نهائي')),
// // // // // // //         ],
// // // // // // //       ),
// // // // // // //     );
// // // // // // //     if (confirmed != true) return;
// // // // // // //     try {
// // // // // // //       await db.rpc('citrus_delete_plan', params: {'p_plan_id': id});
// // // // // // //       await _load();
// // // // // // //       _toast('تم حذف الخطة وتفاصيلها التابعة.');
// // // // // // //     } catch (e) {
// // // // // // //       _toast('تعذر حذف الخطة: $e\\nتأكد من تنفيذ تحديث SQL المرفق.');
// // // // // // //     }
// // // // // // //   }

// // // // // // //   String _orderSelectionKey(Map<String, dynamic> row) {
// // // // // // //     final serial = '${row['Serial'] ?? ''}'.trim();
// // // // // // //     return serial.isNotEmpty ? 'SER:$serial' : 'SUB:${row['SubID'] ?? ''}';
// // // // // // //   }

// // // // // // //   List<Map<String, dynamic>> _selectedRows() => _displayOrders
// // // // // // //       .where((row) => _selectedOrderKeys.contains(_orderSelectionKey(row)))
// // // // // // //       .toList();

// // // // // // //   void _toggleOrderSelection(String key, bool selected) {
// // // // // // //     setState(() {
// // // // // // //       if (selected) {
// // // // // // //         _selectedOrderKeys.add(key);
// // // // // // //       } else {
// // // // // // //         _selectedOrderKeys.remove(key);
// // // // // // //       }
// // // // // // //       _orders = _selectedRows();
// // // // // // //     });
// // // // // // //   }

// // // // // // //   Future<void> _loadPlanDetails(String planId, {bool openPreview = false}) async {
// // // // // // //     setState(() {
// // // // // // //       _selectedPlanId = planId;
// // // // // // //       _planDetailsLoading = true;
// // // // // // //     });
// // // // // // //     try {
// // // // // // //       final rows = await db
// // // // // // //           .from('citrus_plan_segments')
// // // // // // //           .select('*, citrus_plan_segment_lines(*), citrus_plan_order_allocations(*)')
// // // // // // //           .eq('plan_id', planId)
// // // // // // //           .order('work_date')
// // // // // // //           .order('sequence_no');
// // // // // // //       final snapshot = await db
// // // // // // //           .from('citrus_plan_settings_snapshot')
// // // // // // //           .select('daily_operating_hours, forward_planning_days')
// // // // // // //           .eq('plan_id', planId)
// // // // // // //           .maybeSingle();
// // // // // // //       if (!mounted) return;
// // // // // // //       setState(() {
// // // // // // //         _selectedPlanDailyHours = _n(snapshot?['daily_operating_hours'] ?? _dailyOperatingHours);
// // // // // // //         _selectedPlanSegments = List<Map<String, dynamic>>.from(rows);
// // // // // // //         _planDetailsLoading = false;
// // // // // // //       });
// // // // // // //       if (openPreview) _tabs.animateTo(4);
// // // // // // //     } catch (e) {
// // // // // // //       if (!mounted) return;
// // // // // // //       setState(() => _planDetailsLoading = false);
// // // // // // //       _toast('تعذر تحميل تفاصيل الخطة: $e');
// // // // // // //     }
// // // // // // //   }

// // // // // // //   List<Map<String, dynamic>> _filteredOrders() {
// // // // // // //     return _displayOrders.where((o) {
// // // // // // //       final status = _orderStatus(o);
// // // // // // //       final matchesStatus =
// // // // // // //           _ordersStatusFilter == '__all__' || status == _ordersStatusFilter;
// // // // // // //       final matchesItem = _ordersItemFilter == '__all__' ||
// // // // // // //           _canonicalItemCode(o['Items']) == _ordersItemFilter;
// // // // // // //       return matchesStatus && matchesItem;
// // // // // // //     }).toList();
// // // // // // //   }

// // // // // // //   /// Aggregate Grade 1 demand once per SubID/item group, then roll it up
// // // // // // //   /// to one visible row per Serial.
// // // // // // //   Map<String, double> _serialGrade1Totals(
// // // // // // //       List<Map<String, dynamic>> serialRows) {
// // // // // // //     final groups = <String, List<Map<String, dynamic>>>{};
// // // // // // //     for (final row in serialRows) {
// // // // // // //       if (_gradeCode(row['Class']) != 'G1') continue;
// // // // // // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // // // //     }

// // // // // // //     var pallets = 0.0;
// // // // // // //     var productTons = 0.0;
// // // // // // //     var rawTons = 0.0;

// // // // // // //     for (final group in groups.values) {
// // // // // // //       if (group.isEmpty) continue;
// // // // // // //       final itemCode = _canonicalItemCode(group.first['Items']);
// // // // // // //       final groupPallets = _groupPallets(group);
// // // // // // //       final groupProductTons = _orderGroupProductTons(group);
// // // // // // //       final yieldPct = _gradePct(itemCode, 'G1');

// // // // // // //       pallets += groupPallets;
// // // // // // //       productTons += groupProductTons;
// // // // // // //       if (yieldPct > 0) rawTons += groupProductTons / (yieldPct / 100);
// // // // // // //     }

// // // // // // //     return {
// // // // // // //       'pallets': pallets,
// // // // // // //       'product_tons': productTons,
// // // // // // //       'raw_tons': rawTons,
// // // // // // //     };
// // // // // // //   }

// // // // // // //   List<Map<String, dynamic>> _ordersGroupedBySerial() {
// // // // // // //     // One visible row per order AND item. Selection remains order-wide, so
// // // // // // //     // selecting either item row selects the complete customer order.
// // // // // // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // // // // // //     for (final row in _filteredOrders()) {
// // // // // // //       final serial = '${row['Serial'] ?? ''}'.trim();
// // // // // // //       final orderKey = serial.isEmpty ? 'SUB:${row['SubID'] ?? ''}' : serial;
// // // // // // //       final itemCode = _canonicalItemCode(row['Items']);
// // // // // // //       grouped.putIfAbsent('$orderKey|$itemCode', () => []).add(row);
// // // // // // //     }

// // // // // // //     return grouped.entries.map((entry) {
// // // // // // //       final rows = entry.value;
// // // // // // //       final first = rows.first;
// // // // // // //       final totals = _serialGrade1Totals(rows);
// // // // // // //       return <String, dynamic>{
// // // // // // //         'selection_key': _orderSelectionKey(first),
// // // // // // //         'selected': _selectedOrderKeys.contains(_orderSelectionKey(first)),
// // // // // // //         'Serial': first['Serial'] ?? first['SubID'] ?? '',
// // // // // // //         'CustomerName': first['CustomerName'] ?? '',
// // // // // // //         'ShippingDate': first['planning_shipping_date'] ?? first['ShippingDate'] ?? '',
// // // // // // //         'Items': _item(_canonicalItemCode(first['Items']))?['item_name'] ?? first['Items'] ?? '',
// // // // // // //         'status': _orderStatus(first),
// // // // // // //         'pallets': totals['pallets']!,
// // // // // // //         'product_tons': totals['product_tons']!,
// // // // // // //         'raw_tons': totals['raw_tons']!,
// // // // // // //       };
// // // // // // //     }).toList()
// // // // // // //       ..sort((a, b) {
// // // // // // //         final serialCompare = '${a['Serial']}'.compareTo('${b['Serial']}');
// // // // // // //         if (serialCompare != 0) return serialCompare;
// // // // // // //         return '${a['Items']}'.compareTo('${b['Items']}');
// // // // // // //       });
// // // // // // //   }

// // // // // // //   List<Map<String, dynamic>> _capacityAnalysisRows() {
// // // // // // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // // // // // //     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // // // // // //       final code = _canonicalItemCode(row['Items']);
// // // // // // //       final date = '${row['planning_shipping_date'] ?? row['ShippingDate'] ?? ''}'.substring(0, 10);
// // // // // // //       grouped.putIfAbsent('$date|$code', () => []).add(row);
// // // // // // //     }

// // // // // // //     final demandRows = <Map<String, dynamic>>[];
// // // // // // //     for (final entry in grouped.entries) {
// // // // // // //       final rows = entry.value;
// // // // // // //       if (rows.isEmpty) continue;
// // // // // // //       final itemCode = _canonicalItemCode(rows.first['Items']);
// // // // // // //       final item = _item(itemCode);
// // // // // // //       final capacity = item == null ? 0.0 : _effectiveCapacity(item);
// // // // // // //       final raw = _rawNeedForOrder(rows);
// // // // // // //       final date = DateTime.tryParse('${rows.first['planning_shipping_date'] ?? rows.first['ShippingDate']}');
// // // // // // //       if (date == null || raw <= 0) continue;
// // // // // // //       final activeLines = item == null ? 0 :
// // // // // // //           (_n(item['line1_raw_tph']) * _lineEfficiency(itemCode, 1) > 0 ? 1 : 0) +
// // // // // // //           (_n(item['line2_raw_tph']) * _lineEfficiency(itemCode, 2) > 0 ? 1 : 0);
// // // // // // //       demandRows.add({
// // // // // // //         'date': date,
// // // // // // //         'date_text': _iso(date),
// // // // // // //         'item_code': itemCode,
// // // // // // //         'item_name': item?['item_name'] ?? itemCode,
// // // // // // //         'raw': raw,
// // // // // // //         'lines': activeLines,
// // // // // // //         'capacity': capacity,
// // // // // // //         'hours': capacity <= 0 ? 0.0 : raw / capacity,
// // // // // // //       });
// // // // // // //     }

// // // // // // //     demandRows.sort((a, b) {
// // // // // // //       final byDate = (a['date'] as DateTime).compareTo(b['date'] as DateTime);
// // // // // // //       return byDate != 0 ? byDate : '${a['item_code']}'.compareTo('${b['item_code']}');
// // // // // // //     });

// // // // // // //     var cumulativeRequired = 0.0;
// // // // // // //     DateTime? lastDate;
// // // // // // //     var cumulativeAvailable = 0.0;
// // // // // // //     for (final row in demandRows) {
// // // // // // //       cumulativeRequired += _n(row['hours']);
// // // // // // //       final date = row['date'] as DateTime;
// // // // // // //       if (lastDate == null || date.isAfter(lastDate)) {
// // // // // // //         var cursor = lastDate == null
// // // // // // //             ? DateTime(_from.year, _from.month, _from.day)
// // // // // // //             : lastDate.add(const Duration(days: 1));
// // // // // // //         while (!cursor.isAfter(date)) {
// // // // // // //           if (_minutesForDate(cursor) > 0) cumulativeAvailable += _dailyOperatingHours;
// // // // // // //           cursor = cursor.add(const Duration(days: 1));
// // // // // // //         }
// // // // // // //         lastDate = date;
// // // // // // //       }
// // // // // // //       row['cumulative_required'] = cumulativeRequired;
// // // // // // //       row['cumulative_available'] = cumulativeAvailable;
// // // // // // //       row['net_available'] = cumulativeAvailable - cumulativeRequired;
// // // // // // //     }
// // // // // // //     return demandRows;
// // // // // // //   }

// // // // // // //   Widget _capacityAnalysisTab() {
// // // // // // //     final rows = _capacityAnalysisRows();
// // // // // // //     final totalRaw = rows.fold<double>(0, (sum, r) => sum + _n(r['raw']));
// // // // // // //     final totalHours = rows.fold<double>(0, (sum, r) => sum + _n(r['hours']));
// // // // // // //     final critical = rows.where((r) => _n(r['net_available']) < -0.0001).length;
// // // // // // //     const headers = [
// // // // // // //       'تاريخ الشحن', 'الصنف', 'خام مطلوب (طن)', 'عدد الخطوط',
// // // // // // //       'إجمالي الطاقة (طن/ساعة)', 'الساعات المطلوبة',
// // // // // // //       'الساعات المطلوبة تراكمي', 'الساعات المتاحة تراكمي',
// // // // // // //       'صافي الساعات المتاحة',
// // // // // // //     ];
// // // // // // //     final copyRows = rows.map((r) => [
// // // // // // //       '${r['date_text']}', '${r['item_name']}', _fmt(r['raw']),
// // // // // // //       '${r['lines']}', _fmt(r['capacity']), _fmt(r['hours']),
// // // // // // //       _fmt(r['cumulative_required']), _fmt(r['cumulative_available']),
// // // // // // //       _fmt(r['net_available']),
// // // // // // //     ]).toList();
// // // // // // //     return Column(children: [
// // // // // // //       Padding(
// // // // // // //         padding: const EdgeInsets.all(8),
// // // // // // //         child: Wrap(spacing: 14, runSpacing: 6, children: [
// // // // // // //           Text('إجمالي الخام: ${_fmt(totalRaw)} طن', style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // // //           Text('إجمالي ساعات الإنتاج: ${_fmt(totalHours)} ساعة', style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // // //           Text('عدد نقاط العجز التراكمي: $critical', style: TextStyle(fontWeight: FontWeight.bold, color: critical > 0 ? Colors.red : Colors.green)),
// // // // // // //         ]),
// // // // // // //       ),
// // // // // // //       _tableToolbar('تحليل الطاقة حسب تاريخ الشحن والصنف', () => _copyTableToExcel(
// // // // // // //         'تحليل الطاقة', headers, copyRows,
// // // // // // //         ['الإجمالي', '', _fmt(totalRaw), '', '', _fmt(totalHours), '', '', ''],
// // // // // // //       )),
// // // // // // //       Expanded(
// // // // // // //         child: rows.isEmpty
// // // // // // //             ? const Center(child: Text('حدد الأوردرات أولاً لعرض تحليل الطاقة.'))
// // // // // // //             : Scrollbar(child: SingleChildScrollView(
// // // // // // //                 scrollDirection: Axis.vertical,
// // // // // // //                 child: SingleChildScrollView(
// // // // // // //                   scrollDirection: Axis.horizontal,
// // // // // // //                   child: DataTable(
// // // // // // //                     headingRowColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.surfaceContainerHighest),
// // // // // // //                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// // // // // // //                     rows: rows.map((r) {
// // // // // // //                       final deficit = _n(r['net_available']) < -0.0001;
// // // // // // //                       return DataRow(
// // // // // // //                         color: deficit ? const WidgetStatePropertyAll(Color(0x1FFF0000)) : null,
// // // // // // //                         cells: [
// // // // // // //                           DataCell(Text('${r['date_text']}')),
// // // // // // //                           DataCell(Text('${r['item_name']}')),
// // // // // // //                           DataCell(Text(_fmt(r['raw']))),
// // // // // // //                           DataCell(Text('${r['lines']}')),
// // // // // // //                           DataCell(Text(_fmt(r['capacity']))),
// // // // // // //                           DataCell(Text(_fmt(r['hours']))),
// // // // // // //                           DataCell(Text(_fmt(r['cumulative_required']))),
// // // // // // //                           DataCell(Text(_fmt(r['cumulative_available']))),
// // // // // // //                           DataCell(Text(_fmt(r['net_available']), style: TextStyle(color: deficit ? Colors.red : null, fontWeight: FontWeight.bold))),
// // // // // // //                         ],
// // // // // // //                       );
// // // // // // //                     }).toList(),
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //               )),
// // // // // // //       ),
// // // // // // //       Padding(
// // // // // // //         padding: const EdgeInsets.all(8),
// // // // // // //         child: const Text('القيمة السالبة في صافي الساعات تعني أن الطلب التراكمي حتى تاريخ الشحن أكبر من ساعات التشغيل المتاحة حتى هذا التاريخ. هذا تحليل ضغط الطاقة وليس توزيع خطة التشغيل اليومية.'),
// // // // // // //       ),
// // // // // // //     ]);
// // // // // // //   }

// // // // // // //   Widget _itemFilter(String value, ValueChanged<String?> onChanged) {
// // // // // // //     final options = _items
// // // // // // //         .where((i) => _displayOrders.any((o) =>
// // // // // // //             _canonicalItemCode(o['Items']) == '${i['item_code']}' &&
// // // // // // //             _gradeCode(o['Class']) == 'G1'))
// // // // // // //         .toList();
// // // // // // //     final valid = options.any((i) => '${i['item_code']}' == value);
// // // // // // //     return SizedBox(
// // // // // // //       height: 38,
// // // // // // //       child: DropdownButtonFormField<String>(
// // // // // // //         value: value == '__all__' || !valid ? '__all__' : value,
// // // // // // //         isExpanded: true,
// // // // // // //         decoration: const InputDecoration(
// // // // // // //             hintText: 'كل الأصناف',
// // // // // // //             border: OutlineInputBorder(),
// // // // // // //             isDense: true,
// // // // // // //             contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
// // // // // // //             prefixIcon: Icon(Icons.filter_alt_outlined, size: 17)),
// // // // // // //         items: [
// // // // // // //           const DropdownMenuItem(value: '__all__', child: Text('كل الأصناف')),
// // // // // // //           ...options.map((i) => DropdownMenuItem(
// // // // // // //               value: '${i['item_code']}', child: Text('${i['item_name']}'))),
// // // // // // //         ],
// // // // // // //         onChanged: onChanged,
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _compactDateButton(String label, DateTime date, VoidCallback onTap) {
// // // // // // //     return OutlinedButton(
// // // // // // //       onPressed: onTap,
// // // // // // //       style: OutlinedButton.styleFrom(
// // // // // // //         minimumSize: const Size(0, 38),
// // // // // // //         padding: const EdgeInsets.symmetric(horizontal: 8),
// // // // // // //         visualDensity: VisualDensity.compact,
// // // // // // //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
// // // // // // //       ),
// // // // // // //       child: Text('$label ${_iso(date)}', style: const TextStyle(fontSize: 11)),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _ordersTab() {
// // // // // // //     final visibleOrders = _ordersGroupedBySerial();
// // // // // // //     final totalPallets = visibleOrders.fold<double>(
// // // // // // //         0, (sum, o) => sum + _n(o['pallets']));
// // // // // // //     final totalGrade1 = visibleOrders.fold<double>(
// // // // // // //         0, (sum, o) => sum + _n(o['product_tons']));
// // // // // // //     final totalRaw = visibleOrders.fold<double>(
// // // // // // //         0, (sum, o) => sum + _n(o['raw_tons']));
// // // // // // //     final visibleSelectionKeys = visibleOrders
// // // // // // //         .map((o) => '${o['selection_key']}')
// // // // // // //         .toSet();
// // // // // // //     final selectedCount = visibleOrders
// // // // // // //         .where((o) => o['selected'] == true)
// // // // // // //         .map((o) => '${o['selection_key']}')
// // // // // // //         .toSet()
// // // // // // //         .length;
// // // // // // //     final allVisibleSelected =
// // // // // // //         visibleSelectionKeys.isNotEmpty && selectedCount == visibleSelectionKeys.length;

// // // // // // //     const headers = [
// // // // // // //       'تحديد',
// // // // // // //       'رقم الأوردر',
// // // // // // //       'العميل',
// // // // // // //       'الصنف',
// // // // // // //       'الحالة',
// // // // // // //       'تاريخ الشحن',
// // // // // // //       'مطلوب درجة أولى (بالتات)',
// // // // // // //       'مطلوب درجة أولى (طن)',
// // // // // // //       'خام مطلوب (طن)',
// // // // // // //     ];

// // // // // // //     final copyRows = visibleOrders.map((o) => [
// // // // // // //       o['selected'] == true ? 'محدد' : 'غير محدد',
// // // // // // //       '${o['Serial']}',
// // // // // // //       '${o['CustomerName']}',
// // // // // // //       '${o['Items']}',
// // // // // // //       '${o['status']}',
// // // // // // //       '${o['planning_shipping_date'] ?? o['ShippingDate']}',
// // // // // // //       _fmt(o['pallets']),
// // // // // // //       _fmt(o['product_tons']),
// // // // // // //       _fmt(o['raw_tons']),
// // // // // // //     ]).toList();

// // // // // // //     return Column(children: [
// // // // // // //       // Compact plan controls: dates and plan name share one line.
// // // // // // //       Padding(
// // // // // // //         padding: const EdgeInsets.fromLTRB(8, 5, 8, 2),
// // // // // // //         child: Row(children: [
// // // // // // //           Expanded(
// // // // // // //             flex: 3,
// // // // // // //             child: TextField(
// // // // // // //               controller: _planName,
// // // // // // //               style: const TextStyle(fontSize: 13),
// // // // // // //               decoration: const InputDecoration(
// // // // // // //                 labelText: 'اسم الخطة', isDense: true,
// // // // // // //                 contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
// // // // // // //                 border: OutlineInputBorder(),
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //           const SizedBox(width: 6),
// // // // // // //           _compactDateButton('من', _from, () => _datePick(true)),
// // // // // // //           const SizedBox(width: 5),
// // // // // // //           _compactDateButton('إلى', _to, () => _datePick(false)),
// // // // // // //         ]),
// // // // // // //       ),
// // // // // // //       // Status and item filters share a single compact row.
// // // // // // //       Padding(
// // // // // // //         padding: const EdgeInsets.fromLTRB(8, 3, 8, 1),
// // // // // // //         child: Row(children: [
// // // // // // //           const Text('الحالة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
// // // // // // //           const SizedBox(width: 5),
// // // // // // //           ...[
// // // // // // //             ('__all__', 'الكل'), ('خطة', 'خطة'),
// // // // // // //             ('انتظار', 'انتظار'), ('تحت التشغيل', 'تشغيل'),
// // // // // // //           ].map((entry) => Padding(
// // // // // // //             padding: const EdgeInsetsDirectional.only(end: 4),
// // // // // // //             child: ChoiceChip(
// // // // // // //               label: Text(entry.$2, style: const TextStyle(fontSize: 11)),
// // // // // // //               visualDensity: VisualDensity.compact,
// // // // // // //               materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
// // // // // // //               padding: const EdgeInsets.symmetric(horizontal: 5),
// // // // // // //               labelPadding: EdgeInsets.zero,
// // // // // // //               selected: _ordersStatusFilter == entry.$1,
// // // // // // //               onSelected: (_) => setState(() => _ordersStatusFilter = entry.$1),
// // // // // // //             ),
// // // // // // //           )),
// // // // // // //           const SizedBox(width: 5),
// // // // // // //           Expanded(child: _itemFilter(_ordersItemFilter,
// // // // // // //               (v) => setState(() => _ordersItemFilter = v ?? '__all__'))),
// // // // // // //         ]),
// // // // // // //       ),
// // // // // // //       _tableToolbar(
// // // // // // //         'الأوردرات (${visibleOrders.length}) — المحدد: $selectedCount',
// // // // // // //         () => _copyTableToExcel('الأوردرات', headers, copyRows,
// // // // // // //           ['الإجمالي', '', '', '', '', '', _fmt(totalPallets), _fmt(totalGrade1), _fmt(totalRaw)]),
// // // // // // //       ),
// // // // // // //       Expanded(
// // // // // // //         child: visibleOrders.isEmpty
// // // // // // //             ? const Center(
// // // // // // //                 child: Text('لا توجد أوردرات تطابق فلاتر العرض المحددة.'))
// // // // // // //             : Scrollbar(
// // // // // // //                 child: SingleChildScrollView(
// // // // // // //                   scrollDirection: Axis.vertical,
// // // // // // //                   child: SingleChildScrollView(
// // // // // // //                     scrollDirection: Axis.horizontal,
// // // // // // //                     child: DataTable(
// // // // // // //                       headingRowHeight: 38,
// // // // // // //                       dataRowMinHeight: 34,
// // // // // // //                       dataRowMaxHeight: 42,
// // // // // // //                       horizontalMargin: 10,
// // // // // // //                       columnSpacing: 18,
// // // // // // //                       headingRowColor: WidgetStatePropertyAll(
// // // // // // //                           Theme.of(context).colorScheme.surfaceContainerHighest),
// // // // // // //                       columns: [
// // // // // // //                         DataColumn(
// // // // // // //                           label: Checkbox(
// // // // // // //                             value: allVisibleSelected
// // // // // // //                                 ? true
// // // // // // //                                 : selectedCount > 0
// // // // // // //                                     ? null
// // // // // // //                                     : false,
// // // // // // //                             tristate: true,
// // // // // // //                             onChanged: (v) {
// // // // // // //                               final keys = visibleOrders
// // // // // // //                                   .map((o) => '${o['selection_key']}')
// // // // // // //                                   .toSet();
// // // // // // //                               setState(() {
// // // // // // //                                 if (v == true) {
// // // // // // //                                   _selectedOrderKeys.addAll(keys);
// // // // // // //                                 } else {
// // // // // // //                                   _selectedOrderKeys.removeAll(keys);
// // // // // // //                                 }
// // // // // // //                                 _orders = _selectedRows();
// // // // // // //                               });
// // // // // // //                             },
// // // // // // //                           ),
// // // // // // //                         ),
// // // // // // //                         ...headers.skip(1).map((h) => DataColumn(label: Text(h))),
// // // // // // //                       ],
// // // // // // //                       rows: [
// // // // // // //                         ...visibleOrders.map((o) => DataRow(cells: [
// // // // // // //                               DataCell(Checkbox(
// // // // // // //                                 value: o['selected'] == true,
// // // // // // //                                 onChanged: (v) => _toggleOrderSelection(
// // // // // // //                                     '${o['selection_key']}', v == true),
// // // // // // //                               )),
// // // // // // //                               DataCell(Text('${o['Serial']}')),
// // // // // // //                               DataCell(Text('${o['CustomerName']}')),
// // // // // // //                               DataCell(Text('${o['Items']}')),
// // // // // // //                               DataCell(Text('${o['status']}')),
// // // // // // //                               DataCell(Text('${o['planning_shipping_date'] ?? o['ShippingDate']}')),
// // // // // // //                               DataCell(Text(_fmt(o['pallets']))),
// // // // // // //                               DataCell(Text(_fmt(o['product_tons']))),
// // // // // // //                               DataCell(Text(_fmt(o['raw_tons']))),
// // // // // // //                             ])),
// // // // // // //                         DataRow(
// // // // // // //                           color: WidgetStatePropertyAll(
// // // // // // //                               Theme.of(context).colorScheme.surfaceContainerHighest),
// // // // // // //                           cells: [
// // // // // // //                             const DataCell(Text('')),
// // // // // // //                             const DataCell(Text('الإجمالي',
// // // // // // //                                 style: TextStyle(fontWeight: FontWeight.bold))),
// // // // // // //                             const DataCell(Text('')),
// // // // // // //                             const DataCell(Text('')),
// // // // // // //                             const DataCell(Text('')),
// // // // // // //                             const DataCell(Text('')),
// // // // // // //                             DataCell(Text(_fmt(totalPallets))),
// // // // // // //                             DataCell(Text(_fmt(totalGrade1))),
// // // // // // //                             DataCell(Text(_fmt(totalRaw))),
// // // // // // //                           ],
// // // // // // //                         ),
// // // // // // //                       ],
// // // // // // //                     ),
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //               ),
// // // // // // //       ),
// // // // // // //       Container(
// // // // // // //         width: double.infinity,
// // // // // // //         decoration: BoxDecoration(
// // // // // // //           color: Theme.of(context).colorScheme.surfaceContainerHighest,
// // // // // // //           border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
// // // // // // //         ),
// // // // // // //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
// // // // // // //         child: Wrap(
// // // // // // //           alignment: WrapAlignment.spaceBetween,
// // // // // // //           spacing: 20,
// // // // // // //           runSpacing: 6,
// // // // // // //           children: [
// // // // // // //             const Text('إجمالي النتائج المعروضة',
// // // // // // //                 style: TextStyle(fontWeight: FontWeight.bold)),
// // // // // // //             Text('بالتات: ${_fmt(totalPallets)}',
// // // // // // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // // //             Text('الدرجة الأولى: ${_fmt(totalGrade1)} طن',
// // // // // // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // // //             Text('الخام المطلوب: ${_fmt(totalRaw)} طن',
// // // // // // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // // //           ],
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //       Padding(
// // // // // // //         padding: const EdgeInsets.fromLTRB(8, 4, 8, 5),
// // // // // // //         child: SizedBox(
// // // // // // //           width: double.infinity,
// // // // // // //           height: 36,
// // // // // // //           child: FilledButton.icon(
// // // // // // //             onPressed: _saving ? null : _createPlan,
// // // // // // //             icon: _saving
// // // // // // //                 ? const SizedBox(
// // // // // // //                     width: 18,
// // // // // // //                     height: 18,
// // // // // // //                     child: CircularProgressIndicator(strokeWidth: 2))
// // // // // // //                 : const Icon(Icons.auto_awesome),
// // // // // // //             label: const Text('إنشاء خطة مقترحة', style: TextStyle(fontSize: 12)),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //     ]);
// // // // // // //   }

// // // // // // //   Widget _settingsTab() {
// // // // // // //     return ListView(padding: const EdgeInsets.all(10), children: [
// // // // // // //       ListTile(
// // // // // // //         title: const Text('ساعات التشغيل اليومية'),
// // // // // // //         subtitle: Text(
// // // // // // //             '${_fmt(_dailyOperatingHours, 2)} ساعة يومياً — تُستخدم في حساب الطاقة المتاحة لكل يوم عمل'),
// // // // // // //         trailing: IconButton(
// // // // // // //             icon: const Icon(Icons.edit),
// // // // // // //             onPressed: () async {
// // // // // // //               final v = await _numberDialog(
// // // // // // //                   'عدد ساعات التشغيل اليومية', _dailyOperatingHours.toString());
// // // // // // //               if (v == null) return;
// // // // // // //               if (v <= 0 || v > 24) {
// // // // // // //                 _toast('أدخل عدداً أكبر من صفر ولا يتجاوز 24 ساعة.');
// // // // // // //                 return;
// // // // // // //               }
// // // // // // //               try {
// // // // // // //                 await db.from('citrus_planning_settings').update({
// // // // // // //                   'daily_operating_hours': v,
// // // // // // //                 }).eq('setting_id', true);
// // // // // // //                 setState(() => _dailyOperatingHours = v);
// // // // // // //                 _toast('تم حفظ ساعات التشغيل اليومية.');
// // // // // // //               } catch (e) {
// // // // // // //                 _toast('تعذر حفظ ساعات التشغيل. نفّذ تحديث SQL أولاً: $e');
// // // // // // //               }
// // // // // // //             }),
// // // // // // //       ),
// // // // // // //       ListTile(
// // // // // // //         title: const Text('عدد أيام أمامية'),
// // // // // // //         subtitle: Text('$_forwardPlanningDays يوم — يسمح باستخدام فائض اليوم لتقديم أوردرات قريبة دون تجاوز أولوية مواعيد الشحن الأقرب'),
// // // // // // //         trailing: IconButton(
// // // // // // //           icon: const Icon(Icons.edit),
// // // // // // //           onPressed: () async {
// // // // // // //             final value = await _numberDialog('عدد أيام أمامية', '$_forwardPlanningDays');
// // // // // // //             if (value == null) return;
// // // // // // //             if (value < 0 || value > 60) {
// // // // // // //               _toast('أدخل قيمة من صفر إلى 60 يوماً.');
// // // // // // //               return;
// // // // // // //             }
// // // // // // //             try {
// // // // // // //               await db.from('citrus_planning_settings').update({
// // // // // // //                 'forward_planning_days': value.round(),
// // // // // // //               }).eq('setting_id', true);
// // // // // // //               setState(() => _forwardPlanningDays = value.round());
// // // // // // //               _toast('تم حفظ عدد الأيام الأمامية.');
// // // // // // //             } catch (e) {
// // // // // // //               _toast('تعذر حفظ الإعداد. نفّذ تحديث SQL المرفق أولاً: $e');
// // // // // // //             }
// // // // // // //           },
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //       ListTile(
// // // // // // //           title: const Text('مدة تغيير الصنف'),
// // // // // // //           subtitle: Text('$_changeover دقيقة — يتوقف الخطان معاً'),
// // // // // // //           trailing: IconButton(
// // // // // // //               icon: const Icon(Icons.edit),
// // // // // // //               onPressed: () async {
// // // // // // //                 final v = await _numberDialog(
// // // // // // //                     'مدة تغيير الصنف بالدقائق', '$_changeover');
// // // // // // //                 if (v == null) return;
// // // // // // //                 await db.from('citrus_planning_settings').update(
// // // // // // //                     {'changeover_minutes': v.round()}).eq('setting_id', true);
// // // // // // //                 setState(() => _changeover = v.round());
// // // // // // //               })),
// // // // // // //       ListTile(
// // // // // // //           title: const Text('القطف قبل التشغيل'),
// // // // // // //           subtitle: Text('$_pickLead يوم'),
// // // // // // //           trailing: IconButton(
// // // // // // //               icon: const Icon(Icons.edit),
// // // // // // //               onPressed: () async {
// // // // // // //                 final v =
// // // // // // //                     await _numberDialog('عدد أيام القطف المسبق', '$_pickLead');
// // // // // // //                 if (v == null) return;
// // // // // // //                 await db.from('citrus_planning_settings').update(
// // // // // // //                     {'pick_lead_days': v.round()}).eq('setting_id', true);
// // // // // // //                 setState(() => _pickLead = v.round());
// // // // // // //               })),
// // // // // // //       const Divider(),
// // // // // // //       const Text('طاقة الأصناف — طن خام/ساعة لكل خط',
// // // // // // //           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// // // // // // //       ..._items.map((item) => Card(
// // // // // // //               child: ListTile(
// // // // // // //             title: Text('${item['item_name']}'),
// // // // // // //             subtitle: Text('الخط 1: ${_fmt(item['line1_raw_tph'], 1)}'
// // // // // // //                 ' • كفاءة ${_fmt(item['line1_efficiency_pct'], 1)}%'
// // // // // // //                 '\nالخط 2: ${_fmt(item['line2_raw_tph'], 1)}'
// // // // // // //                 ' • كفاءة ${_fmt(item['line2_efficiency_pct'], 1)}%'
// // // // // // //                 '\nوزن البالتة: ${_fmt(item['pallet_weight_kg'], 1)} كجم'),
// // // // // // //             trailing: IconButton(
// // // // // // //                 icon: const Icon(Icons.edit), onPressed: () => _editItem(item)),
// // // // // // //           ))),
// // // // // // //       const Divider(),
// // // // // // //       const Text('نسبة إنتاج الدرجة الأولى فقط',
// // // // // // //           style: TextStyle(fontWeight: FontWeight.bold)),
// // // // // // //       ..._items.map((item) {
// // // // // // //         final code = '${item['item_code']}';
// // // // // // //         return ListTile(
// // // // // // //           dense: true,
// // // // // // //           title: Text('${item['item_name']}'),
// // // // // // //           subtitle: const Text('نسبة الدرجة الأولى من الخام'),
// // // // // // //           trailing: Row(mainAxisSize: MainAxisSize.min, children: [
// // // // // // //             Text('${_fmt(_gradePct(code, 'G1'), 2)}%'),
// // // // // // //             IconButton(
// // // // // // //                 icon: const Icon(Icons.edit),
// // // // // // //                 onPressed: () => _editGrade1Yield(item)),
// // // // // // //           ]),
// // // // // // //         );
// // // // // // //       }),
// // // // // // //       const Padding(
// // // // // // //         padding: EdgeInsets.all(12),
// // // // // // //         child: Text(
// // // // // // //             'لا تدخل العبوات أو الأحجام في هذه المرحلة. يتم التخطيط بالطن الخام والطن المتوقع من الدرجة الأولى فقط.'),
// // // // // // //       ),
// // // // // // //     ]);
// // // // // // //   }

// // // // // // //   Widget _plansTab() {
// // // // // // //     return ListView(
// // // // // // //       padding: const EdgeInsets.all(10),
// // // // // // //       children: _plans.map((p) {
// // // // // // //         final id = '${p['plan_id']}';
// // // // // // //         final status = '${p['status']}';
// // // // // // //         final name = '${p['plan_name']}';
// // // // // // //         final selected = _selectedPlanId == id;
// // // // // // //         return Card(
// // // // // // //           color: selected
// // // // // // //               ? Theme.of(context).colorScheme.primaryContainer
// // // // // // //               : null,
// // // // // // //           child: ListTile(
// // // // // // //             onTap: () => _loadPlanDetails(id, openPreview: true),
// // // // // // //             title: Text('$name — إصدار ${p['version_no']}'),
// // // // // // //             subtitle: Text('${p['date_from']} إلى ${p['date_to']} • $status'),
// // // // // // //             leading: Icon(
// // // // // // //               status == 'approved' ? Icons.verified : Icons.event_note,
// // // // // // //               color: status == 'approved' ? Colors.green : null,
// // // // // // //             ),
// // // // // // //             trailing: PopupMenuButton<String>(
// // // // // // //               onSelected: (v) {
// // // // // // //                 if (v == 'view') _loadPlanDetails(id, openPreview: true);
// // // // // // //                 if (v == 'approve') _approve(id);
// // // // // // //                 if (v == 'delete') _deletePlan(id, name, status);
// // // // // // //               },
// // // // // // //               itemBuilder: (_) => [
// // // // // // //                 const PopupMenuItem(value: 'view', child: Text('عرض الخطة')),
// // // // // // //                 if (status != 'approved')
// // // // // // //                   const PopupMenuItem(
// // // // // // //                       value: 'approve', child: Text('اعتماد الخطة')),
// // // // // // //                 const PopupMenuItem(
// // // // // // //                   value: 'delete',
// // // // // // //                   child: Row(children: [
// // // // // // //                     Icon(Icons.delete_outline, color: Colors.red),
// // // // // // //                     SizedBox(width: 8),
// // // // // // //                     Text('حذف الخطة', style: TextStyle(color: Colors.red)),
// // // // // // //                   ]),
// // // // // // //                 ),
// // // // // // //               ],
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //         );
// // // // // // //       }).toList(),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _previewTab() {
// // // // // // //     final selectedPlan = _plans.cast<Map<String, dynamic>?>().firstWhere(
// // // // // // //       (p) => p != null && '${p['plan_id']}' == (_selectedPlanId ?? ''),
// // // // // // //       orElse: () => _plans.isEmpty ? null : _plans.first,
// // // // // // //     );

// // // // // // //     final segments = _selectedPlanSegments;
// // // // // // //     final groupedSegments = <String, List<Map<String, dynamic>>>{};
// // // // // // //     for (final segment in segments) {
// // // // // // //       final key = '${segment['work_date']}|${segment['item_code']}';
// // // // // // //       groupedSegments.putIfAbsent(key, () => []).add(segment);
// // // // // // //     }
// // // // // // //     final previewRows = groupedSegments.values.map((parts) {
// // // // // // //       final first = parts.first;
// // // // // // //       final allocations = <dynamic>[];
// // // // // // //       final lineTotals = <int, Map<String, dynamic>>{};
// // // // // // //       var raw = 0.0;
// // // // // // //       var grade1 = 0.0;
// // // // // // //       var productionHours = 0.0;
// // // // // // //       var changeoverMinutes = 0;
// // // // // // //       for (final part in parts) {
// // // // // // //         raw += _n(part['planned_raw_tons']);
// // // // // // //         grade1 += _n(part['projected_grade1_tons']);
// // // // // // //         changeoverMinutes += _n(part['changeover_before_minutes']).round();
// // // // // // //         allocations.addAll(part['citrus_plan_order_allocations'] as List? ?? []);
// // // // // // //         final partLines = (part['citrus_plan_segment_lines'] as List? ?? []);
// // // // // // //         var partCapacity = 0.0;
// // // // // // //         for (final line in partLines) {
// // // // // // //           partCapacity += _n(line['raw_tph']) * _n(line['efficiency_pct']) / 100;
// // // // // // //         }
// // // // // // //         if (partCapacity > 0) productionHours += _n(part['planned_raw_tons']) / partCapacity;
// // // // // // //         for (final line in partLines) {
// // // // // // //           final no = _n(line['line_no']).toInt();
// // // // // // //           final total = lineTotals.putIfAbsent(no, () => {
// // // // // // //             'line_no': no,
// // // // // // //             'is_running': false,
// // // // // // //             'planned_raw_tons': 0.0,
// // // // // // //           });
// // // // // // //           total['is_running'] = total['is_running'] == true || line['is_running'] == true;
// // // // // // //           total['planned_raw_tons'] = _n(total['planned_raw_tons']) + _n(line['planned_raw_tons']);
// // // // // // //         }
// // // // // // //       }
// // // // // // //       final uniqueOrders = allocations
// // // // // // //           .map((a) => '${a['source_sub_id'] ?? a['source_serial'] ?? ''}')
// // // // // // //           .where((v) => v.isNotEmpty)
// // // // // // //           .toSet();
// // // // // // //       final lines = lineTotals.values.toList()..sort((a, b) => _n(a['line_no']).compareTo(_n(b['line_no'])));
// // // // // // //       return <String, dynamic>{
// // // // // // //         'work_date': first['work_date'],
// // // // // // //         'sequence_no': parts.map((p) => _n(p['sequence_no']).toInt()).reduce((a, b) => a < b ? a : b),
// // // // // // //         'item_code': first['item_code'],
// // // // // // //         'raw': raw,
// // // // // // //         'grade1': grade1,
// // // // // // //         'production_hours': productionHours,
// // // // // // //         'order_count': uniqueOrders.length,
// // // // // // //         'segment_count': parts.length,
// // // // // // //         'changeover_minutes': changeoverMinutes,
// // // // // // //         'lines': lines,
// // // // // // //       };
// // // // // // //     }).toList()
// // // // // // //       ..sort((a, b) {
// // // // // // //         final dateCompare = '${a['work_date']}'.compareTo('${b['work_date']}');
// // // // // // //         if (dateCompare != 0) return dateCompare;
// // // // // // //         return _n(a['sequence_no']).compareTo(_n(b['sequence_no']));
// // // // // // //       });
// // // // // // //     final dailyProductionHours = <String, double>{};
// // // // // // //     final dailyChangeoverMinutes = <String, int>{};
// // // // // // //     for (final row in previewRows) {
// // // // // // //       final key = '${row['work_date']}';
// // // // // // //       dailyProductionHours[key] =
// // // // // // //           (dailyProductionHours[key] ?? 0) + _n(row['production_hours']);
// // // // // // //       dailyChangeoverMinutes[key] =
// // // // // // //           (dailyChangeoverMinutes[key] ?? 0) + _n(row['changeover_minutes']).round();
// // // // // // //     }
// // // // // // //     for (final row in previewRows) {
// // // // // // //       final key = '${row['work_date']}';
// // // // // // //       final dayHours = dailyProductionHours[key] ?? 0;
// // // // // // //       final changeoverHours = (dailyChangeoverMinutes[key] ?? 0) / 60.0;
// // // // // // //       row['daily_production_hours'] = dayHours;
// // // // // // //       row['daily_changeover_hours'] = changeoverHours;
// // // // // // //       // Shift utilization counts both productive running time and the
// // // // // // //       // necessary changeover time. With two items, a 30-minute changeover
// // // // // // //       // is planned time, not idle waste.
// // // // // // //       final planHours = _selectedPlanDailyHours > 0
// // // // // // //           ? _selectedPlanDailyHours
// // // // // // //           : _dailyOperatingHours;
// // // // // // //       row['daily_utilization_pct'] = planHours <= 0
// // // // // // //           ? 0
// // // // // // //           : ((dayHours + changeoverHours) / planHours * 100).clamp(0, 100);
// // // // // // //       row['daily_productive_pct'] =
// // // // // // //           planHours <= 0 ? 0 : (dayHours / planHours * 100).clamp(0, 100);
// // // // // // //       row['idle_hours'] =
// // // // // // //           (planHours - dayHours - changeoverHours).clamp(0.0, planHours);
// // // // // // //     }
// // // // // // //     final totalRaw = previewRows.fold<double>(0, (sum, row) => sum + _n(row['raw']));
// // // // // // //     final totalGrade1 = previewRows.fold<double>(0, (sum, row) => sum + _n(row['grade1']));
// // // // // // //     final headers = [
// // // // // // //       'التاريخ', 'الترتيب', 'الصنف', 'خام مخطط (طن)',
// // // // // // //       'درجة أولى متوقعة (طن)', 'ساعات إنتاج الصنف', 'استغلال اليوم %', 'إنتاج فعلي %',
// // // // // // //       'الهادر (ساعة)', 'عدد الأوردرات', 'عدد المقاطع', 'تغيير صنف (دقيقة)', 'الخطوط',
// // // // // // //     ];
// // // // // // //     final copyRows = previewRows.map((row) {
// // // // // // //       final lines = row['lines'] as List<Map<String, dynamic>>;
// // // // // // //       return [
// // // // // // //         '${row['work_date']}', '${row['sequence_no']}',
// // // // // // //         '${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}',
// // // // // // //         _fmt(row['raw']), _fmt(row['grade1']), _fmt(row['production_hours']),
// // // // // // //         _fmt(row['daily_utilization_pct']), _fmt(row['daily_productive_pct']),
// // // // // // //         _fmt(row['idle_hours']),
// // // // // // //         '${row['order_count']}', '${row['segment_count']}', '${row['changeover_minutes']}',
// // // // // // //         lines.map((l) => 'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)').join(' / '),
// // // // // // //       ];
// // // // // // //     }).toList();

// // // // // // //     return Column(
// // // // // // //       children: [
// // // // // // //         Padding(
// // // // // // //           padding: const EdgeInsets.all(8),
// // // // // // //           child: Row(
// // // // // // //             children: [
// // // // // // //               Expanded(
// // // // // // //                 child: Text(
// // // // // // //                   selectedPlan == null
// // // // // // //                       ? 'لا توجد خطة محفوظة للمعاينة'
// // // // // // //                       : 'معاينة: ${selectedPlan['plan_name']} • ${selectedPlan['date_from']} إلى ${selectedPlan['date_to']}',
// // // // // // //                   style: const TextStyle(fontWeight: FontWeight.bold),
// // // // // // //                 ),
// // // // // // //               ),
// // // // // // //               if (_plans.isNotEmpty)
// // // // // // //                 DropdownButton<String>(
// // // // // // //                   value: _plans.any((p) => '${p['plan_id']}' == _selectedPlanId)
// // // // // // //                       ? _selectedPlanId
// // // // // // //                       : '${_plans.first['plan_id']}',
// // // // // // //                   hint: const Text('اختر خطة'),
// // // // // // //                   items: _plans.map((p) => DropdownMenuItem<String>(
// // // // // // //                     value: '${p['plan_id']}',
// // // // // // //                     child: Text('${p['plan_name']}'),
// // // // // // //                   )).toList(),
// // // // // // //                   onChanged: (id) {
// // // // // // //                     if (id != null) _loadPlanDetails(id);
// // // // // // //                   },
// // // // // // //                 ),
// // // // // // //             ],
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //         if (_planDetailsLoading)
// // // // // // //           const Expanded(child: Center(child: CircularProgressIndicator()))
// // // // // // //         else if (selectedPlan == null)
// // // // // // //           const Expanded(child: Center(child: Text('أنشئ خطة أولاً لعرضها هنا.')))
// // // // // // //         else if (segments.isEmpty)
// // // // // // //           const Expanded(child: Center(child: Text('لا توجد تفاصيل محفوظة لهذه الخطة.')))
// // // // // // //         else ...[
// // // // // // //           _tableToolbar(
// // // // // // //             'تفاصيل الخطة المجمعة (${previewRows.length} يوم/صنف)',
// // // // // // //             () => _copyTableToExcel('معاينة الخطة', headers, copyRows, [
// // // // // // //               'الإجمالي', '', '', _fmt(totalRaw), _fmt(totalGrade1), '', '', '', '', '', '', '', ''
// // // // // // //             ]),
// // // // // // //           ),
// // // // // // //           Expanded(
// // // // // // //             child: Scrollbar(
// // // // // // //               child: SingleChildScrollView(
// // // // // // //                 scrollDirection: Axis.vertical,
// // // // // // //                 child: SingleChildScrollView(
// // // // // // //                   scrollDirection: Axis.horizontal,
// // // // // // //                   child: DataTable(
// // // // // // //                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// // // // // // //                     rows: previewRows.map((row) {
// // // // // // //                       final lines = row['lines'] as List<Map<String, dynamic>>;
// // // // // // //                       final utilization = _n(row['daily_utilization_pct']);
// // // // // // //                       return DataRow(
// // // // // // //                         color: utilization < 98 || utilization > 101
// // // // // // //                             ? const WidgetStatePropertyAll(Color(0x1FFF0000))
// // // // // // //                             : null,
// // // // // // //                         cells: [
// // // // // // //                         DataCell(Text('${row['work_date']}')),
// // // // // // //                         DataCell(Text('${row['sequence_no']}')),
// // // // // // //                         DataCell(Text('${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}')),
// // // // // // //                         DataCell(Text(_fmt(row['raw']))),
// // // // // // //                         DataCell(Text(_fmt(row['grade1']))),
// // // // // // //                         DataCell(Text(_fmt(row['production_hours']))),
// // // // // // //                         DataCell(Text('${_fmt(row['daily_utilization_pct'])}%')),
// // // // // // //                         DataCell(Text('${_fmt(row['daily_productive_pct'])}%')),
// // // // // // //                         DataCell(Text(_fmt(row['idle_hours']))),
// // // // // // //                         DataCell(Text('${row['order_count']}')),
// // // // // // //                         DataCell(Text('${row['segment_count']}')),
// // // // // // //                         DataCell(Text('${row['changeover_minutes']}')),
// // // // // // //                         DataCell(Text(lines.map((l) =>
// // // // // // //                           'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)'
// // // // // // //                         ).join(' / '))),
// // // // // // //                       ]);
// // // // // // //                     }).toList(),
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //           Container(
// // // // // // //             width: double.infinity,
// // // // // // //             padding: const EdgeInsets.all(10),
// // // // // // //             color: Theme.of(context).colorScheme.surfaceContainerHighest,
// // // // // // //             child: Wrap(
// // // // // // //               alignment: WrapAlignment.spaceBetween,
// // // // // // //               children: [
// // // // // // //                 Text('إجمالي الخام: ${_fmt(totalRaw)} طن',
// // // // // // //                     style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // // //                 Text('إجمالي الدرجة الأولى: ${_fmt(totalGrade1)} طن',
// // // // // // //                     style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // // //                 const Text('استغلال الوردية = (ساعات الإنتاج + وقت تغيير الصنف) ÷ ساعات التشغيل اليومية. الهادر هو الوقت غير المستغل بعد خصم تغيير الصنف.',
// // // // // // //                     style: TextStyle(fontSize: 11)),
// // // // // // //               ],
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //         ],
// // // // // // //       ],
// // // // // // //     );
// // // // // // //   }

// // // // // // //   @override
// // // // // // //   Widget build(BuildContext context) {
// // // // // // //     return Directionality(
// // // // // // //       textDirection: TextDirection.rtl,
// // // // // // //       child: Scaffold(
// // // // // // //         appBar: AppBar(
// // // // // // //           toolbarHeight: 46,
// // // // // // //           title: const Text('تخطيط إنتاج الموالح', style: TextStyle(fontSize: 16)),
// // // // // // //           actions: [
// // // // // // //             IconButton(onPressed: _load, icon: const Icon(Icons.refresh))
// // // // // // //           ],
// // // // // // //           bottom: PreferredSize(
// // // // // // //             preferredSize: const Size.fromHeight(38),
// // // // // // //             child: SizedBox(height: 38, child: TabBar(
// // // // // // //               controller: _tabs, isScrollable: true,
// // // // // // //               labelPadding: const EdgeInsets.symmetric(horizontal: 12),
// // // // // // //               indicatorSize: TabBarIndicatorSize.label,
// // // // // // //               tabs: const [
// // // // // // //                 Tab(height: 36, text: 'الأوردرات'),
// // // // // // //                 Tab(height: 36, text: 'تحليل الطاقة'),
// // // // // // //                 Tab(height: 36, text: 'الإعدادات'),
// // // // // // //                 Tab(height: 36, text: 'الخطط'),
// // // // // // //                 Tab(height: 36, text: 'المعاينة'),
// // // // // // //               ],
// // // // // // //             )),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //         body: _loading
// // // // // // //             ? const Center(child: CircularProgressIndicator())
// // // // // // //             : _error != null
// // // // // // //                 ? Center(
// // // // // // //                     child: Padding(
// // // // // // //                         padding: const EdgeInsets.all(16),
// // // // // // //                         child: Text(_error!, textAlign: TextAlign.center)))
// // // // // // //                 : TabBarView(controller: _tabs, children: [
// // // // // // //                     _ordersTab(),
// // // // // // //                     _capacityAnalysisTab(),
// // // // // // //                     _settingsTab(),
// // // // // // //                     _plansTab(),
// // // // // // //                     _previewTab(),
// // // // // // //                   ]),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }
// // // // // // // }


// // // // // // import 'package:flutter/material.dart';
// // // // // // import 'package:flutter/services.dart';
// // // // // // import 'package:intl/intl.dart' show DateFormat, NumberFormat;
// // // // // // import 'package:supabase_flutter/supabase_flutter.dart';

// // // // // // class CitrusPlanningPage extends StatefulWidget {
// // // // // //   const CitrusPlanningPage({super.key});

// // // // // //   @override
// // // // // //   State<CitrusPlanningPage> createState() => _CitrusPlanningPageState();
// // // // // // }

// // // // // // class _CitrusPlanningPageState extends State<CitrusPlanningPage>
// // // // // //     with SingleTickerProviderStateMixin {
// // // // // //   final SupabaseClient db = Supabase.instance.client;
// // // // // //   late final TabController _tabs;

// // // // // //   bool _loading = false;
// // // // // //   bool _saving = false;
// // // // // //   String? _error;

// // // // // //   DateTime _from = DateTime.now();
// // // // // //   DateTime _to = DateTime.now().add(const Duration(days: 7));

// // // // // //   List<Map<String, dynamic>> _orders = []; // Accepted actual orders used by planning engine
// // // // // //   List<Map<String, dynamic>> _displayOrders = []; // All eligible view8 orders shown in Orders tab
// // // // // //   List<Map<String, dynamic>> _items = [];
// // // // // //   List<Map<String, dynamic>> _grades = [];
// // // // // //   List<Map<String, dynamic>> _plans = [];
// // // // // //   final Set<String> _selectedOrderKeys = {};
// // // // // //   String? _selectedPlanId;
// // // // // //   List<Map<String, dynamic>> _selectedPlanSegments = [];
// // // // // //   bool _planDetailsLoading = false;
// // // // // //   List<Map<String, dynamic>> _weekdayShifts = [];
// // // // // //   List<Map<String, dynamic>> _dailyShifts = [];

// // // // // //   final Map<String, double> _rawEdits = {};
// // // // // //   final Map<String, double> _line1EffEdits = {};
// // // // // //   final Map<String, double> _line2EffEdits = {};
// // // // // //   final TextEditingController _planName =
// // // // // //       TextEditingController(text: 'خطة تشغيل');
// // // // // //   int _changeover = 30;
// // // // // //   int _pickLead = 1;
// // // // // //   double _dailyOperatingHours = 9;
// // // // // //   int _forwardPlanningDays = 3;
// // // // // //   double _selectedPlanDailyHours = 0;
// // // // // //   String _ordersItemFilter = '__all__';
// // // // // //   String _ordersStatusFilter = '__all__';
// // // // // //   String _previewItemFilter = '__all__';

// // // // // //   @override
// // // // // //   void initState() {
// // // // // //     super.initState();
// // // // // //     _tabs = TabController(length: 5, vsync: this);
// // // // // //     _load();
// // // // // //   }

// // // // // //   @override
// // // // // //   void dispose() {
// // // // // //     _tabs.dispose();
// // // // // //     _planName.dispose();
// // // // // //     super.dispose();
// // // // // //   }

// // // // // //   String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
// // // // // //   double _n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
// // // // // //   String _fmt(dynamic v, [int decimals = 2]) =>
// // // // // //       NumberFormat('#,##0.${'0' * decimals}').format(_n(v));

// // // // // //   /// The report uses Planning_Orders.workflow_status as the lifecycle source.
// // // // // //   /// Weekly planning rows keep their explicit 'خطة' status from view8.
// // // // // //   String _orderStatus(Map<String, dynamic> row) {
// // // // // //     final viewStatus = '${row['status'] ?? ''}'.trim();
// // // // // //     final actualOrder = row['ActualOrder'];
// // // // // //     final isWeeklyPlan = actualOrder == 0 ||
// // // // // //         actualOrder == false ||
// // // // // //         '$actualOrder'.trim() == '0' ||
// // // // // //         viewStatus == 'خطة';
// // // // // //     if (isWeeklyPlan) return viewStatus;

// // // // // //     final workflowStatus = '${row['workflow_status'] ?? ''}'.trim();
// // // // // //     return workflowStatus.isNotEmpty ? workflowStatus : 'انتظار';
// // // // // //   }

// // // // // //   void _toast(String message) {
// // // // // //     if (!mounted) return;
// // // // // //     ScaffoldMessenger.of(context)
// // // // // //         .showSnackBar(SnackBar(content: Text(message)));
// // // // // //   }

// // // // // //   Future<void> _load() async {
// // // // // //     setState(() {
// // // // // //       _loading = true;
// // // // // //       _error = null;
// // // // // //     });
// // // // // //     try {
// // // // // //       final res = await Future.wait([
// // // // // //         db
// // // // // //             .from('view8')
// // // // // //             .select(
// // // // // //               'Serial,SubID,ShippingDate,CustomerName,Items,Class,PalletsCount,balance,AcceptedForOperation,status,workflow_status,ActualOrder',
// // // // // //             )
// // // // // //             .order('ShippingDate'),
// // // // // //         db.from('citrus_item_capacity').select().eq('active', true),
// // // // // //         db.from('citrus_item_grade_yields').select(),
// // // // // //         db
// // // // // //             .from('citrus_plans')
// // // // // //             .select()
// // // // // //             .order('created_at', ascending: false)
// // // // // //             .limit(50),
// // // // // //         db
// // // // // //             .from('citrus_planning_settings')
// // // // // //             .select()
// // // // // //             .eq('setting_id', true)
// // // // // //             .maybeSingle(),
// // // // // //         db.from('citrus_weekday_shifts').select(),
// // // // // //         db
// // // // // //             .from('citrus_daily_shifts')
// // // // // //             .select()
// // // // // //             .gte('work_date', _iso(_from))
// // // // // //             .lte('work_date', _iso(_to)),
// // // // // //       ]);

// // // // // //       final viewRows = List<Map<String, dynamic>>.from(res[0] as List);
// // // // // //       final orderIds = viewRows.map((r) => r['SubID']).where((v) => v != null).toSet().toList();
// // // // // //       final adjustedRows = orderIds.isEmpty
// // // // // //           ? <dynamic>[]
// // // // // //           : await db.from('Planning_Orders')
// // // // // //               .select('order_id, adjusted_shipping_date')
// // // // // //               .inFilter('order_id', orderIds);
// // // // // //       final adjustedDateById = <String, String>{};
// // // // // //       for (final item in adjustedRows) {
// // // // // //         final value = item['adjusted_shipping_date'];
// // // // // //         if (value != null && '$value'.trim().isNotEmpty) {
// // // // // //           adjustedDateById['${item['order_id']}'] = '$value'.substring(0, 10);
// // // // // //         }
// // // // // //       }
// // // // // //       for (final row in viewRows) {
// // // // // //         final isPlan = _orderStatus(row) == 'خطة';
// // // // // //         final originalDate = '${row['ShippingDate'] ?? ''}';
// // // // // //         final adjustedDate = adjustedDateById['${row['SubID']}'];
// // // // // //         row['planning_shipping_date'] = (!isPlan && adjustedDate != null)
// // // // // //             ? adjustedDate
// // // // // //             : (originalDate.isEmpty ? null : originalDate.substring(0, 10));
// // // // // //       }
// // // // // //       final eligibleRows = viewRows.where((r) {
// // // // // //         final status = _orderStatus(r);
// // // // // //         final effectiveDate = DateTime.tryParse('${r['planning_shipping_date'] ?? ''}');
// // // // // //         final inRange = effectiveDate != null &&
// // // // // //             !effectiveDate.isBefore(DateTime(_from.year, _from.month, _from.day)) &&
// // // // // //             !effectiveDate.isAfter(DateTime(_to.year, _to.month, _to.day));
// // // // // //         return inRange && const {'خطة', 'انتظار', 'تحت التشغيل'}.contains(status);
// // // // // //       }).toList();

// // // // // //       // Reject a complete non-plan order when its total required-production
// // // // // //       // balance is negative. Repeated view8 rows for the same item are counted
// // // // // //       // once (maximum balance), matching the order-group pallet calculation.
// // // // // //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// // // // // //       for (final row in eligibleRows) {
// // // // // //         orderGroups.putIfAbsent(_orderSelectionKey(row), () => []).add(row);
// // // // // //       }
// // // // // //       final rejectedOrderKeys = <String>{};
// // // // // //       for (final entry in orderGroups.entries) {
// // // // // //         final rows = entry.value;
// // // // // //         if (rows.isEmpty || rows.every((r) => _orderStatus(r) == 'خطة')) {
// // // // // //           continue;
// // // // // //         }
// // // // // //         final itemGroups = <String, List<Map<String, dynamic>>>{};
// // // // // //         for (final row in rows) {
// // // // // //           itemGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // // //         }
// // // // // //         final totalRequired = itemGroups.values.fold<double>(0, (sum, group) {
// // // // // //           final values = group.map((r) => _n(r['balance']));
// // // // // //           return sum + (values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b));
// // // // // //         });
// // // // // //         if (totalRequired < 0) rejectedOrderKeys.add(entry.key);
// // // // // //       }
// // // // // //       _displayOrders = eligibleRows
// // // // // //           .where((r) => !rejectedOrderKeys.contains(_orderSelectionKey(r)))
// // // // // //           .toList();

// // // // // //       // Planning input is controlled by the user's row selections.
// // // // // //       final availableKeys = _displayOrders.map(_orderSelectionKey).toSet();
// // // // // //       _selectedOrderKeys.removeWhere((key) => !availableKeys.contains(key));
// // // // // //       _orders = _selectedRows();
// // // // // //       _items = List<Map<String, dynamic>>.from(res[1] as List);
// // // // // //       _grades = List<Map<String, dynamic>>.from(res[2] as List);
// // // // // //       // Seed missing item and Grade 1 master keys from the actual order rows.
// // // // // //       // Existing capacities and percentages are never overwritten.
// // // // // //       await _syncMasterKeysFromView8();
// // // // // //       _plans = List<Map<String, dynamic>>.from(res[3] as List);
// // // // // //       if (_plans.isNotEmpty) {
// // // // // //         final latestId = '${_plans.first['plan_id']}';
// // // // // //         if (_selectedPlanId == null ||
// // // // // //             !_plans.any((p) => '${p['plan_id']}' == _selectedPlanId)) {
// // // // // //           _selectedPlanId = latestId;
// // // // // //         }
// // // // // //         await _loadPlanDetails(_selectedPlanId!);
// // // // // //       } else {
// // // // // //         _selectedPlanId = null;
// // // // // //         _selectedPlanSegments = [];
// // // // // //       }
// // // // // //       _weekdayShifts = List<Map<String, dynamic>>.from(res[5] as List);
// // // // // //       _dailyShifts = List<Map<String, dynamic>>.from(res[6] as List);
// // // // // //       final settings = res[4] as Map<String, dynamic>?;
// // // // // //       if (settings != null) {
// // // // // //         _changeover = (settings['changeover_minutes'] as num?)?.toInt() ?? 30;
// // // // // //         _pickLead = (settings['pick_lead_days'] as num?)?.toInt() ?? 1;
// // // // // //         _dailyOperatingHours = _n(settings['daily_operating_hours'] ?? 9);
// // // // // //         _forwardPlanningDays =
// // // // // //             (settings['forward_planning_days'] as num?)?.toInt() ?? 3;
// // // // // //         _hangarCapacityRaw = _n(settings['hangar_capacity_raw_tons']);
// // // // // //       }
// // // // // //     } catch (e) {
// // // // // //       _error =
// // // // // //           'تعذر تحميل البيانات. تأكد من view8 وأسماء أعمدته وصلاحيات الجداول.\n$e';
// // // // // //     } finally {
// // // // // //       if (mounted) setState(() => _loading = false);
// // // // // //     }
// // // // // //   }

// // // // // //   Future<void> _syncMasterKeysFromView8() async {
// // // // // //     if (_displayOrders.isEmpty) return;

// // // // // //     final itemRows = <String, Map<String, dynamic>>{};
// // // // // //     final gradeRows = <String, Map<String, dynamic>>{};

// // // // // //     for (final order in _displayOrders) {
// // // // // //       final sourceValue = '${order['Items'] ?? ''}'.trim();
// // // // // //       if (sourceValue.isEmpty) continue;
// // // // // //       final existingItem = _item(sourceValue);
// // // // // //       final sourceItem =
// // // // // //           existingItem == null ? sourceValue : '${existingItem['item_code']}';

// // // // // //       // Reuse an existing master item by code OR name; create only if absent.
// // // // // //       if (existingItem == null)
// // // // // //         itemRows.putIfAbsent(
// // // // // //             sourceItem,
// // // // // //             () => {
// // // // // //                   'item_code': sourceItem,
// // // // // //                   'item_name': sourceValue,
// // // // // //                   'line1_raw_tph': 0,
// // // // // //                   'line2_raw_tph': 0,
// // // // // //                   'pallet_weight_kg': 0,
// // // // // //                   'line1_efficiency_pct': 100,
// // // // // //                   'line2_efficiency_pct': 100,
// // // // // //                   'active': true,
// // // // // //                   'notes':
// // // // // //                       'Auto-created from view8; capacity requires configuration.',
// // // // // //                 });

// // // // // //       const grade = 'G1';
// // // // // //       const gradeKeySuffix = '|G1';
// // // // // //       final gradeKey = '$sourceItem$gradeKeySuffix';
// // // // // //       gradeRows.putIfAbsent(
// // // // // //           gradeKey,
// // // // // //           () => {
// // // // // //                 'item_code': sourceItem,
// // // // // //                 'grade_code': grade,
// // // // // //                 'grade_name': 'الدرجة الأولى',
// // // // // //                 'yield_pct': 0,
// // // // // //               });
// // // // // //     }

// // // // // //     if (itemRows.isNotEmpty) {
// // // // // //       await db.from('citrus_item_capacity').upsert(
// // // // // //             itemRows.values.toList(),
// // // // // //             onConflict: 'item_code',
// // // // // //             ignoreDuplicates: true,
// // // // // //           );
// // // // // //     }

// // // // // //     if (gradeRows.isNotEmpty) {
// // // // // //       await db.from('citrus_item_grade_yields').upsert(
// // // // // //             gradeRows.values.toList(),
// // // // // //             onConflict: 'item_code,grade_code',
// // // // // //             ignoreDuplicates: true,
// // // // // //           );
// // // // // //     }

// // // // // //     // Reload canonical master rows, including any pre-existing configured data.
// // // // // //     final refreshed = await Future.wait([
// // // // // //       db.from('citrus_item_capacity').select().eq('active', true),
// // // // // //       db.from('citrus_item_grade_yields').select(),
// // // // // //     ]);
// // // // // //     _items = List<Map<String, dynamic>>.from(refreshed[0] as List);
// // // // // //     _grades = List<Map<String, dynamic>>.from(refreshed[1] as List);
// // // // // //   }

// // // // // //   String _norm(String? value) =>
// // // // // //       (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

// // // // // //   Map<String, dynamic>? _item(String codeOrName) {
// // // // // //     final key = _norm(codeOrName);
// // // // // //     for (final x in _items) {
// // // // // //       if (_norm('${x['item_code']}') == key ||
// // // // // //           _norm('${x['item_name']}') == key) {
// // // // // //         return x;
// // // // // //       }
// // // // // //     }
// // // // // //     return null;
// // // // // //   }

// // // // // //   /// Resolve the order's Items value (which may be item_code OR item_name)
// // // // // //   /// to the canonical master item_code used by all planning tables.
// // // // // //   String _canonicalItemCode(dynamic orderItemValue) {
// // // // // //     final item = _item('${orderItemValue ?? ''}');
// // // // // //     return item == null
// // // // // //         ? '${orderItemValue ?? ''}'.trim()
// // // // // //         : '${item['item_code']}';
// // // // // //   }

// // // // // //   String _gradeCode(dynamic value) {
// // // // // //     final raw = '${value ?? ''}'
// // // // // //         .trim()
// // // // // //         .toLowerCase()
// // // // // //         .replaceAll('_', '')
// // // // // //         .replaceAll('-', '')
// // // // // //         .replaceAll(' ', '');
// // // // // //     // Normalize the actual labels commonly returned by view8, e.g. class1.
// // // // // //     if (raw == 'g1' ||
// // // // // //         raw == '1' ||
// // // // // //         raw == 'class1' ||
// // // // // //         raw.contains('اول') ||
// // // // // //         raw.contains('first')) return 'G1';
// // // // // //     if (raw == 'g2' ||
// // // // // //         raw == '2' ||
// // // // // //         raw == 'class2' ||
// // // // // //         raw.contains('ثان') ||
// // // // // //         raw.contains('second')) return 'G2';
// // // // // //     if (raw == 'g3' ||
// // // // // //         raw == '3' ||
// // // // // //         raw == 'class3' ||
// // // // // //         raw.contains('ثال') ||
// // // // // //         raw.contains('third')) return 'G3';
// // // // // //     if (raw == 'reject' ||
// // // // // //         raw == 'classreject' ||
// // // // // //         raw.contains('رفض') ||
// // // // // //         raw.contains('مرفوض')) return 'REJECT';
// // // // // //     return raw.isEmpty ? 'G1' : raw;
// // // // // //   }

// // // // // //   double _gradePct(String itemCode, String gradeCode) {
// // // // // //     for (final g in _grades) {
// // // // // //       if ('${g['item_code']}' == itemCode && '${g['grade_code']}' == gradeCode)
// // // // // //         return _n(g['yield_pct']);
// // // // // //     }
// // // // // //     return 0;
// // // // // //   }

// // // // // //   String _orderGroupKey(Map<String, dynamic> o) =>
// // // // // //       '${o['SubID'] ?? o['Serial'] ?? ''}|${_canonicalItemCode(o['Items'])}';

// // // // // //   // For weekly-plan orders use the order quantity. For all other statuses,
// // // // // //   // use the remaining required-production balance (never the original order qty).
// // // // // //   // Repeated view8 rows are counted once using the maximum value in the group.
// // // // // //   double _groupPallets(List<Map<String, dynamic>> rows) {
// // // // // //     if (rows.isEmpty) return 0;
// // // // // //     final isPlan = rows.every((row) => _orderStatus(row) == 'خطة');
// // // // // //     var maximum = double.negativeInfinity;
// // // // // //     for (final row in rows) {
// // // // // //       final value = isPlan ? _n(row['PalletsCount']) : _n(row['balance']);
// // // // // //       if (value > maximum) maximum = value;
// // // // // //     }
// // // // // //     return maximum.isFinite ? maximum : 0;
// // // // // //   }

// // // // // //   double _orderGroupProductTons(List<Map<String, dynamic>> rows) {
// // // // // //     if (rows.isEmpty) return 0;
// // // // // //     final item = _item(_canonicalItemCode(rows.first['Items']));
// // // // // //     final palletWeightKg = _n(item?['pallet_weight_kg']);
// // // // // //     return _groupPallets(rows) * palletWeightKg / 1000;
// // // // // //   }

// // // // // //   double _orderGrade1Tons(Map<String, dynamic> order) {
// // // // // //     final key = _orderGroupKey(order);
// // // // // //     final rows = _orders
// // // // // //         .where((row) =>
// // // // // //             _orderGroupKey(row) == key && _gradeCode(row['Class']) == 'G1')
// // // // // //         .toList();
// // // // // //     return _orderGroupProductTons(rows.isEmpty ? [order] : rows);
// // // // // //   }

// // // // // //   /// Sum each distinct order group once, then convert G1 product tons to raw tons.
// // // // // //   double _grade1DemandForRows(List<Map<String, dynamic>> rows) {
// // // // // //     final groups = <String, List<Map<String, dynamic>>>{};
// // // // // //     for (final row in rows.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // // // // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // // //     }
// // // // // //     return groups.values
// // // // // //         .fold<double>(0, (sum, group) => sum + _orderGroupProductTons(group));
// // // // // //   }

// // // // // //   double _rawNeedForOrder(List<Map<String, dynamic>> rows) {
// // // // // //     if (rows.isEmpty) return 0;
// // // // // //     final item = _canonicalItemCode(rows.first['Items']);
// // // // // //     final grade1Yield = _gradePct(item, 'G1');
// // // // // //     if (grade1Yield <= 0) return 0;
// // // // // //     return _grade1DemandForRows(rows) / (grade1Yield / 100);
// // // // // //   }

// // // // // //   double _lineEfficiency(String itemCode, int line) {
// // // // // //     final item = _item(itemCode);
// // // // // //     if (item == null) return 0;
// // // // // //     return line == 1
// // // // // //         ? (_line1EffEdits[itemCode] ?? _n(item['line1_efficiency_pct']))
// // // // // //         : (_line2EffEdits[itemCode] ?? _n(item['line2_efficiency_pct']));
// // // // // //   }

// // // // // //   double _effectiveCapacity(Map<String, dynamic> item) {
// // // // // //     final code = '${item['item_code']}';
// // // // // //     return _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100 +
// // // // // //         _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// // // // // //   }

// // // // // //   int _minutesForDate(DateTime date) {
// // // // // //     final key = _iso(date);
// // // // // //     // A date-specific record can mark a day as non-working. Working-day
// // // // // //     // duration itself is controlled by the manually entered daily hours.
// // // // // //     for (final row in _dailyShifts) {
// // // // // //       if ('${row['work_date']}'.substring(0, 10) == key &&
// // // // // //           row['is_working_day'] != true) return 0;
// // // // // //     }
// // // // // //     final weekday = date.weekday % 7; // Sunday=0, Friday=5
// // // // // //     for (final row in _weekdayShifts) {
// // // // // //       if (_n(row['weekday']).toInt() == weekday &&
// // // // // //           row['is_working_day'] != true) return 0;
// // // // // //     }
// // // // // //     return (_dailyOperatingHours * 60).round();
// // // // // //   }

// // // // // //   int _timeMinutes(String value) {
// // // // // //     final parts = value.split(':');
// // // // // //     if (parts.length < 2) return 0;
// // // // // //     return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
// // // // // //   }

// // // // // //   DateTime _nextWorkDate(DateTime date) {
// // // // // //     var next = date.add(const Duration(days: 1));
// // // // // //     var guard = 0;
// // // // // //     while (_minutesForDate(next) <= 0 && guard < 370) {
// // // // // //       next = next.add(const Duration(days: 1));
// // // // // //       guard++;
// // // // // //     }
// // // // // //     return next;
// // // // // //   }

// // // // // //   // ======================================================================
// // // // // //   //  محرك الجدولة المحسّن — كله داخل هذا الـ State (بدون أي كلاس خارجي)
// // // // // //   //
// // // // // //   //  المرحلة 1 (قواعد يومية ذكية):
// // // // // //   //   • الصنف الأول = الأقرب موعد شحن، وعند التساوي يُفضَّل استمرار آخر صنف.
// // // // // //   //   • الصنف الثاني لا يُختار إلا إذا كان عاجلاً أو مكسبه ≥ ضعف وقت التغيير.
// // // // // //   //   • ملء الهادر: لو بقي وقت يُقدَّم إنتاج أوردرات من نفس الصنف الجاري
// // // // // //   //     (بدون تغيير صنف) بحد أقصى سعة الهنجر وعدد أيام تقديم محدد.
// // // // // //   //   • فحص التأخير: كل مقطع يُقارن بموعد شحنه، والتأخير يظهر في التنبيه.
// // // // // //   //   • الأيام تُبنى بـ DateTime(y, m, d+1) لتجنّب خطأ التوقيت الصيفي.
// // // // // //   //
// // // // // //   //  المرحلة 2 (بحث محلي):
// // // // // //   //   • بعد بناء الخطة الجشعة، تُجرَّب بدائل (الصنف الأول/الثاني) لكل يوم،
// // // // // //   //     وتُحتفظ النسخة الأفضل حسب الدرجة:
// // // // // //   //       درجة = تأخير + غير مجدول + تقديم زائد + هادر داخلي + دقائق تغيير.
// // // // // //   //
// // // // // //   //  المرحلة 3 (حل رياضي MILP) تحتاج Solver خارجي، لذلك غير مضمّنة هنا؛
// // // // // //   //  البحث المحلي أعلاه هو البديل الذي يعمل داخل التطبيق.
// // // // // //   // ======================================================================
// // // // // //   double _hangarCapacityRaw = 0; // طن خام — 0 تعني بدون حد
// // // // // //   double _planLateRaw = 0; // خام مجدول بعد موعد شحنه (من آخر خطة مقترحة)
// // // // // //   String _planSummary = ''; // ملخص التحسين لآخر خطة مقترحة

// // // // // //   List<Map<String, dynamic>> _makeProposal() {
// // // // // //     // ---------------- معاملات الضبط (عدّلها حسب واقع التشغيل) ----------------
// // // // // //     const eps = 0.0001;
// // // // // //     // لا تغيّر الصنف إلا إذا كان الإنتاج المكتسب ≥ هذا المعامل × وقت التغيير.
// // // // // //     const secondItemMinGainFactor = 2.0;
// // // // // //     // true = احسب تغيير صنف عند بداية اليوم إن اختلف عن آخر صنف أمس.
// // // // // //     const chargeChangeoverAcrossDays = false;
// // // // // //     // أقصى تقديم للإنتاج خارج نافذة _forwardPlanningDays (لملء الهادر).
// // // // // //     // التخزين المبرّد غير محدود، فلا سقف عملياً (400 = كامل مدى الخطة).
// // // // // //     const extraPullAheadDays = 400;
// // // // // //     // هامش الأمان: يجب أن ينتهي الإنتاج قبل تاريخ الشحن بهذا العدد من الأيام
// // // // // //     // (يُخزَّن في الثلاجات). 1 = يوم كامل احتياطي لمواجهة الأعطال.
// // // // // //     const dueOffsetDays = 1;
// // // // // //     const searchBudgetMs = 1500;
// // // // // //     const maxSearchPasses = 4;
// // // // // //     const latePenaltyPerTonDay = 1000.0;
// // // // // //     const unplannedPenaltyPerTonDay = 1000.0;
// // // // // //     // الإنتاج المبكر مرغوب (تخزين مبرّد) فلا يُعاقَب عليه.
// // // // // //     const earlyPenaltyPerTonDay = 0.0;

// // // // // //     _planLateRaw = 0;
// // // // // //     _planSummary = '';

// // // // // //     final d0 = DateTime(_from.year, _from.month, _from.day);
// // // // // //     final lastDate = DateTime(_to.year, _to.month, _to.day);
// // // // // //     int dayNum(DateTime d) => DateTime.utc(d.year, d.month, d.day)
// // // // // //         .difference(DateTime.utc(d0.year, d0.month, d0.day))
// // // // // //         .inDays;

// // // // // //     // ---------------- أيام الخطة ----------------
// // // // // //     final days = <DateTime>[];
// // // // // //     for (var d = d0;
// // // // // //         !d.isAfter(lastDate) && days.length < 400;
// // // // // //         d = DateTime(d.year, d.month, d.day + 1)) {
// // // // // //       days.add(d);
// // // // // //     }
// // // // // //     if (days.isEmpty) return [];
// // // // // //     final dayMinutes = days.map(_minutesForDate).toList();

// // // // // //     // ---------------- بناء الوظائف (وظيفة لكل أوردر/صنف) ----------------
// // // // // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // // // // //     for (final order in _orders) {
// // // // // //       if (_gradeCode(order['Class']) != 'G1') continue;
// // // // // //       grouped
// // // // // //           .putIfAbsent(_canonicalItemCode(order['Items']), () => [])
// // // // // //           .add(order);
// // // // // //     }

// // // // // //     final jCode = <String>[];
// // // // // //     final jItem = <Map<String, dynamic>>[];
// // // // // //     final jOrders = <List<Map<String, dynamic>>>[];
// // // // // //     final jGroups = <Map<String, List<Map<String, dynamic>>>>[];
// // // // // //     final jRawNeed = <double>[];
// // // // // //     final jRem0 = <double>[];
// // // // // //     final jDue = <int>[]; // رقم اليوم (0 = أول يوم في الخطة)
// // // // // //     final jKey = <String>[];
// // // // // //     final capacityOf = <String, double>{};

// // // // // //     for (final entry in grouped.entries) {
// // // // // //       final itemCode = entry.key;
// // // // // //       final item = _item(itemCode);
// // // // // //       if (item == null) continue;
// // // // // //       final capacity = _effectiveCapacity(item);
// // // // // //       if (capacity <= 0) continue;

// // // // // //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// // // // // //       for (final row in entry.value) {
// // // // // //         orderGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // // //       }

// // // // // //       var totalRawNeed = 0.0;
// // // // // //       final startIdx = jCode.length;
// // // // // //       for (final group in orderGroups.values) {
// // // // // //         final rawNeed = _rawNeedForOrder(group);
// // // // // //         if (rawNeed <= 0) continue;
// // // // // //         totalRawNeed += rawNeed;
// // // // // //         final head = group.first;
// // // // // //         final shipValue = head['planning_shipping_date'] ?? head['ShippingDate'];
// // // // // //         final ship = DateTime.tryParse('$shipValue') ?? lastDate;
// // // // // //         jCode.add(itemCode);
// // // // // //         jItem.add(item);
// // // // // //         jOrders.add(group);
// // // // // //         jGroups.add(<String, List<Map<String, dynamic>>>{
// // // // // //           _orderGroupKey(head): group,
// // // // // //         });
// // // // // //         jRawNeed.add(rawNeed);
// // // // // //         jRem0.add(rawNeed);
// // // // // //         jDue.add(dayNum(ship) - dueOffsetDays);
// // // // // //         jKey.add('${head['SubID'] ?? head['Serial'] ?? ''}');
// // // // // //       }

// // // // // //       // تعديل الخام اليدوي لكل صنف (يُوزَّع نسبياً على أوردرات الصنف).
// // // // // //       final adjustedTotal = (_rawEdits[itemCode] ?? totalRawNeed)
// // // // // //           .clamp(0, totalRawNeed)
// // // // // //           .toDouble();
// // // // // //       final factor = totalRawNeed <= 0 ? 0.0 : adjustedTotal / totalRawNeed;
// // // // // //       for (var j = startIdx; j < jCode.length; j++) {
// // // // // //         jRem0[j] = jRawNeed[j] * factor;
// // // // // //       }
// // // // // //       capacityOf[itemCode] = capacity;
// // // // // //     }
// // // // // //     if (jCode.isEmpty) return [];

// // // // // //     final jobsByItem = <String, List<int>>{};
// // // // // //     for (var j = 0; j < jCode.length; j++) {
// // // // // //       jobsByItem.putIfAbsent(jCode[j], () => []).add(j);
// // // // // //     }
// // // // // //     for (final list in jobsByItem.values) {
// // // // // //       list.sort((a, b) {
// // // // // //         final c = jDue[a].compareTo(jDue[b]);
// // // // // //         return c != 0 ? c : jKey[a].compareTo(jKey[b]);
// // // // // //       });
// // // // // //     }
// // // // // //     final itemCodes = jobsByItem.keys.toList()..sort();
// // // // // //     final minDueAll = <String, int>{
// // // // // //       for (final c in itemCodes) c: jDue[jobsByItem[c]!.first],
// // // // // //     };
// // // // // //     // التخزين غير محدود: لا سقف على الخام المقدَّم إنتاجه (سعة الهنجر مُتجاهلة).
// // // // // //     const pullCap = double.infinity;

// // // // // //     // ====================== المحاكي: يبني خطة كاملة ويقيّمها ======================
// // // // // //     // overrides: رقم اليوم -> [الصنف الأول] أو [الأول, الثاني]
// // // // // //     // record=false أثناء البحث (أسرع)، وtrue عند بناء الخطة النهائية.
// // // // // //     Map<String, dynamic> simulate(Map<int, List<String>> overrides,
// // // // // //         {bool record = false}) {
// // // // // //       final rem = List<double>.from(jRem0);
// // // // // //       final segs = <Map<String, dynamic>>[];
// // // // // //       final idleByDay =
// // // // // //           List<double>.generate(days.length, (i) => dayMinutes[i].toDouble());
// // // // // //       var seq = 1;
// // // // // //       var latePen = 0.0;
// // // // // //       var lateRaw = 0.0;
// // // // // //       var earlyPen = 0.0;
// // // // // //       var changeoverMin = 0.0;
// // // // // //       var firstProdDay = -1;
// // // // // //       var lastProdDay = -1;
// // // // // //       String? prevLast;
// // // // // //       var minutesLeft = 0.0;
// // // // // //       String? lastToday;
// // // // // //       var producedToday = false;

// // // // // //       bool hasDemand(String code, int limit) {
// // // // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // // // //           if (jDue[j] > limit) break;
// // // // // //           if (rem[j] > eps) return true;
// // // // // //         }
// // // // // //         return false;
// // // // // //       }

// // // // // //       double demandMinutes(String code, int limit) {
// // // // // //         final cap = capacityOf[code] ?? 0;
// // // // // //         if (cap <= 0) return 0;
// // // // // //         var sum = 0.0;
// // // // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // // // //           if (jDue[j] > limit) break;
// // // // // //           if (rem[j] > eps) sum += rem[j] / cap * 60.0;
// // // // // //         }
// // // // // //         return sum;
// // // // // //       }

// // // // // //       int earliestDue(String code, int limit) {
// // // // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // // // //           if (jDue[j] > limit) break;
// // // // // //           if (rem[j] > eps) return jDue[j];
// // // // // //         }
// // // // // //         return 1 << 30;
// // // // // //       }

// // // // // //       // أفضلية الوظيفة a على b: أقرب موعد، ثم استمرار آخر صنف، ثم الكود.
// // // // // //       bool better(int a, int b) {
// // // // // //         if (jDue[a] != jDue[b]) return jDue[a] < jDue[b];
// // // // // //         final pa = jCode[a] == prevLast;
// // // // // //         final pb = jCode[b] == prevLast;
// // // // // //         if (pa != pb) return pa;
// // // // // //         final c = jCode[a].compareTo(jCode[b]);
// // // // // //         if (c != 0) return c < 0;
// // // // // //         return jKey[a].compareTo(jKey[b]) < 0;
// // // // // //       }

// // // // // //       // يشغّل أوردرات صنف بترتيب الاستحقاق حتى نفاد الوقت/الطلب/السقف.
// // // // // //       double runItem(
// // // // // //           int di, String code, int limit, int chBefore, double rawCap) {
// // // // // //         final cap = capacityOf[code] ?? 0;
// // // // // //         if (cap <= 0) return 0;
// // // // // //         var produced = 0.0;
// // // // // //         var firstSeg = true;
// // // // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // // // //           if (minutesLeft <= eps || produced >= rawCap - eps) break;
// // // // // //           if (jDue[j] > limit) break;
// // // // // //           if (rem[j] <= eps) continue;
// // // // // //           final availRaw = cap * minutesLeft / 60.0;
// // // // // //           var seg = rem[j] < availRaw ? rem[j] : availRaw;
// // // // // //           if (seg > rawCap - produced) seg = rawCap - produced;
// // // // // //           if (seg <= eps) continue;
// // // // // //           final hours = seg / cap;

// // // // // //           final lateDays = di - jDue[j];
// // // // // //           if (lateDays > 0) {
// // // // // //             latePen += seg * lateDays;
// // // // // //             lateRaw += seg;
// // // // // //           } else {
// // // // // //             final ahead = -lateDays - _forwardPlanningDays;
// // // // // //             if (ahead > 0) earlyPen += seg * ahead;
// // // // // //           }

// // // // // //           if (record) {
// // // // // //             segs.add({
// // // // // //               'date': _iso(days[di]),
// // // // // //               'sequence': seq++,
// // // // // //               'item': jItem[j],
// // // // // //               'item_code': code,
// // // // // //               'orders': jOrders[j],
// // // // // //               'order_groups': jGroups[j],
// // // // // //               'raw_need': jRawNeed[j],
// // // // // //               'raw': seg,
// // // // // //               'hours': hours,
// // // // // //               'capacity': cap,
// // // // // //               'shortage': 0.0,
// // // // // //               'changeover_before_minutes': firstSeg ? chBefore : 0,
// // // // // //               'due_day_offset': lateDays, // موجب = متأخر
// // // // // //             });
// // // // // //           }
// // // // // //           rem[j] -= seg;
// // // // // //           if (rem[j] < eps) rem[j] = 0;
// // // // // //           minutesLeft -= hours * 60.0;
// // // // // //           if (minutesLeft < eps) minutesLeft = 0;
// // // // // //           produced += seg;
// // // // // //           firstSeg = false;
// // // // // //           lastToday = code;
// // // // // //           producedToday = true;
// // // // // //         }
// // // // // //         return produced;
// // // // // //       }

// // // // // //       for (var di = 0; di < days.length; di++) {
// // // // // //         if (dayMinutes[di] <= 0) continue;
// // // // // //         minutesLeft = dayMinutes[di].toDouble();
// // // // // //         lastToday = null;
// // // // // //         producedToday = false;
// // // // // //         final windowIdx = di + _forwardPlanningDays;
// // // // // //         final pullIdx = windowIdx + extraPullAheadDays;

// // // // // //         // ---- اختيار الصنف الأول ----
// // // // // //         String? first;
// // // // // //         String? overrideSecond;
// // // // // //         var usedOverride = false;
// // // // // //         final ov = overrides[di];
// // // // // //         if (ov != null && ov.isNotEmpty && hasDemand(ov[0], pullIdx)) {
// // // // // //           first = ov[0];
// // // // // //           overrideSecond = ov.length > 1 && ov[1] != ov[0] ? ov[1] : null;
// // // // // //           usedOverride = true;
// // // // // //         }
// // // // // //         if (first == null) {
// // // // // //           var bestJob = -1;
// // // // // //           for (final limit in [windowIdx, pullIdx]) {
// // // // // //             for (var j = 0; j < jCode.length; j++) {
// // // // // //               if (rem[j] <= eps || jDue[j] > limit) continue;
// // // // // //               if (bestJob < 0 || better(j, bestJob)) bestJob = j;
// // // // // //             }
// // // // // //             if (bestJob >= 0) break;
// // // // // //           }
// // // // // //           if (bestJob < 0) continue; // لا طلب متاح اليوم
// // // // // //           first = jCode[bestJob];
// // // // // //         }

// // // // // //         // ---- (1) الصنف الأول ----
// // // // // //         var startCh = 0;
// // // // // //         if (chargeChangeoverAcrossDays &&
// // // // // //             prevLast != null &&
// // // // // //             prevLast != first &&
// // // // // //             minutesLeft > _changeover + eps) {
// // // // // //           startCh = _changeover;
// // // // // //           minutesLeft -= startCh;
// // // // // //           changeoverMin += startCh;
// // // // // //         }
// // // // // //         final inWindow = hasDemand(first, windowIdx);
// // // // // //         runItem(di, first, inWindow ? windowIdx : pullIdx, startCh,
// // // // // //             inWindow ? double.infinity : pullCap);

// // // // // //         // ---- (2) الصنف الثاني (واحد فقط، وبعد تغيير واحد) ----
// // // // // //         if (minutesLeft > eps && lastToday != null) {
// // // // // //           final running = lastToday!;
// // // // // //           final usable = minutesLeft - _changeover;
// // // // // //           String? sec;
// // // // // //           var secLimit = windowIdx;
// // // // // //           if (usedOverride) {
// // // // // //             if (overrideSecond != null && overrideSecond != running) {
// // // // // //               if (hasDemand(overrideSecond, windowIdx)) {
// // // // // //                 sec = overrideSecond;
// // // // // //               } else if (hasDemand(overrideSecond, pullIdx)) {
// // // // // //                 sec = overrideSecond;
// // // // // //                 secLimit = pullIdx;
// // // // // //               }
// // // // // //               if (usable <= eps) sec = null;
// // // // // //             }
// // // // // //           } else if (usable > eps) {
// // // // // //             var bDue = 0;
// // // // // //             var bGain = 0.0;
// // // // // //             for (final c in itemCodes) {
// // // // // //               if (c == running || !hasDemand(c, windowIdx)) continue;
// // // // // //               final dem = demandMinutes(c, windowIdx);
// // // // // //               final gain = dem < usable ? dem : usable;
// // // // // //               final due = earliestDue(c, windowIdx);
// // // // // //               final ok =
// // // // // //                   due <= di || gain >= secondItemMinGainFactor * _changeover;
// // // // // //               if (!ok) continue;
// // // // // //               if (sec == null ||
// // // // // //                   due < bDue ||
// // // // // //                   (due == bDue && gain > bGain + eps)) {
// // // // // //                 sec = c;
// // // // // //                 bDue = due;
// // // // // //                 bGain = gain;
// // // // // //               }
// // // // // //             }
// // // // // //           }
// // // // // //           if (sec != null) {
// // // // // //             minutesLeft -= _changeover;
// // // // // //             changeoverMin += _changeover;
// // // // // //             runItem(di, sec, secLimit, _changeover,
// // // // // //                 secLimit == windowIdx ? double.infinity : pullCap);
// // // // // //           }
// // // // // //         }

// // // // // //         // ---- (3) ملء الهادر بتقديم أوردرات من نفس الصنف الجاري ----
// // // // // //         if (minutesLeft > eps && lastToday != null) {
// // // // // //           runItem(di, lastToday!, pullIdx, 0, pullCap);
// // // // // //         }

// // // // // //         if (producedToday) {
// // // // // //           idleByDay[di] = minutesLeft;
// // // // // //           if (firstProdDay < 0) firstProdDay = di;
// // // // // //           lastProdDay = di;
// // // // // //           prevLast = lastToday;
// // // // // //         }
// // // // // //       }

// // // // // //       // ---- التقييم ----
// // // // // //       var idleMin = 0.0; // الهادر الداخلي فقط (بين أول وآخر يوم إنتاج)
// // // // // //       if (firstProdDay >= 0) {
// // // // // //         for (var d = firstProdDay; d <= lastProdDay; d++) {
// // // // // //           if (dayMinutes[d] > 0) idleMin += idleByDay[d];
// // // // // //         }
// // // // // //       }
// // // // // //       var unplannedRaw = 0.0;
// // // // // //       var unplannedPen = 0.0;
// // // // // //       for (var j = 0; j < rem.length; j++) {
// // // // // //         if (rem[j] > eps) {
// // // // // //           unplannedRaw += rem[j];
// // // // // //           final dl = days.length - jDue[j];
// // // // // //           unplannedPen += rem[j] * (dl < 1 ? 1 : dl);
// // // // // //         }
// // // // // //       }
// // // // // //       final score = latePen * latePenaltyPerTonDay +
// // // // // //           unplannedPen * unplannedPenaltyPerTonDay +
// // // // // //           earlyPen * earlyPenaltyPerTonDay +
// // // // // //           idleMin +
// // // // // //           changeoverMin;
// // // // // //       return <String, dynamic>{
// // // // // //         'score': score,
// // // // // //         'segs': segs,
// // // // // //         'lateRaw': lateRaw,
// // // // // //         'unplannedRaw': unplannedRaw,
// // // // // //         'idleMin': idleMin,
// // // // // //         'changeoverMin': changeoverMin,
// // // // // //       };
// // // // // //     }

// // // // // //     // ====================== البحث المحلي ======================
// // // // // //     final baseline = simulate(<int, List<String>>{});
// // // // // //     var best = baseline;
// // // // // //     var bestOv = <int, List<String>>{};
// // // // // //     final sw = Stopwatch()..start();
// // // // // //     var improved = true;
// // // // // //     var pass = 0;
// // // // // //     while (improved &&
// // // // // //         pass < maxSearchPasses &&
// // // // // //         sw.elapsedMilliseconds < searchBudgetMs) {
// // // // // //       improved = false;
// // // // // //       pass++;
// // // // // //       for (var di = 0; di < days.length; di++) {
// // // // // //         if (dayMinutes[di] <= 0) continue;
// // // // // //         if (sw.elapsedMilliseconds >= searchBudgetMs) break;
// // // // // //         final limit = di + _forwardPlanningDays + extraPullAheadDays;
// // // // // //         final relevant = itemCodes.where((c) => minDueAll[c]! <= limit).toList()
// // // // // //           ..sort((a, b) => minDueAll[a]!.compareTo(minDueAll[b]!));
// // // // // //         final top = relevant.length > 8 ? relevant.sublist(0, 8) : relevant;
// // // // // //         final alts = <List<String>?>[null];
// // // // // //         for (final a in top) {
// // // // // //           alts.add([a]);
// // // // // //           for (final b in top) {
// // // // // //             if (b != a) alts.add([a, b]);
// // // // // //           }
// // // // // //         }
// // // // // //         for (final alt in alts) {
// // // // // //           final trial = Map<int, List<String>>.from(bestOv);
// // // // // //           if (alt == null) {
// // // // // //             if (!trial.containsKey(di)) continue;
// // // // // //             trial.remove(di);
// // // // // //           } else {
// // // // // //             trial[di] = alt;
// // // // // //           }
// // // // // //           final r = simulate(trial);
// // // // // //           if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
// // // // // //             best = r;
// // // // // //             bestOv = trial;
// // // // // //             improved = true;
// // // // // //           }
// // // // // //         }
// // // // // //       }
// // // // // //     }

// // // // // //     // ====================== الخطة النهائية ======================
// // // // // //     final finalRes = simulate(bestOv, record: true);
// // // // // //     _planLateRaw = finalRes['lateRaw'] as double;
// // // // // //     String hrs(double minutes) => (minutes / 60.0).toStringAsFixed(1);
// // // // // //     final wasteBefore =
// // // // // //         (baseline['idleMin'] as double) + (baseline['changeoverMin'] as double);
// // // // // //     final wasteAfter = (finalRes['idleMin'] as double) +
// // // // // //         (finalRes['changeoverMin'] as double);
// // // // // //     _planSummary = 'الهادر + تغيير الصنف: ${hrs(wasteAfter)} ساعة '
// // // // // //         '(قبل البحث المحلي: ${hrs(wasteBefore)} ساعة)';
// // // // // //     return finalRes['segs'] as List<Map<String, dynamic>>;
// // // // // //   }

// // // // // //   double _selectedRawDemand() {
// // // // // //     final groups = <String, List<Map<String, dynamic>>>{};
// // // // // //     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // // // // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // // //     }
// // // // // //     return groups.values.fold<double>(0, (sum, group) => sum + _rawNeedForOrder(group));
// // // // // //   }

// // // // // //   Future<void> _createPlan() async {
// // // // // //     _orders = _selectedRows();
// // // // // //     if (_orders.isEmpty) {
// // // // // //       _toast('لا توجد أوردرات مقبولة في الفترة المحددة.');
// // // // // //       return;
// // // // // //     }
// // // // // //     final issues = <String, int>{};
// // // // // //     final grade1Orders =
// // // // // //         _orders.where((o) => _gradeCode(o['Class']) == 'G1').toList();
// // // // // //     if (grade1Orders.isEmpty) {
// // // // // //       _toast('لا توجد أوردرات للدرجة الأولى G1 في الفترة المحددة.');
// // // // // //       return;
// // // // // //     }
// // // // // //     for (final o in grade1Orders) {
// // // // // //       final code = _canonicalItemCode(o['Items']);
// // // // // //       if (_item(code) == null) {
// // // // // //         issues['الصنف غير معرف: $code'] =
// // // // // //             (issues['الصنف غير معرف: $code'] ?? 0) + 1;
// // // // // //       } else if (_effectiveCapacity(_item(code)!) <= 0) {
// // // // // //         issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] =
// // // // // //             (issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] ?? 0) + 1;
// // // // // //       } else if (_gradePct(code, 'G1') <= 0) {
// // // // // //         issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] =
// // // // // //             (issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] ??
// // // // // //                     0) +
// // // // // //                 1;
// // // // // //       } else if (_n(_item(code)?['pallet_weight_kg']) <= 0 ||
// // // // // //           _groupPallets([o]) <= 0) {
// // // // // //         issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] =
// // // // // //             (issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] ??
// // // // // //                     0) +
// // // // // //                 1;
// // // // // //       }
// // // // // //     }
// // // // // //     if (issues.isNotEmpty) {
// // // // // //       final details =
// // // // // //           issues.entries.map((e) => '• ${e.key}: ${e.value} صف').join('\n');
// // // // // //       await showDialog<void>(
// // // // // //         context: context,
// // // // // //         builder: (ctx) => AlertDialog(
// // // // // //           title: const Text('لا يمكن إنشاء الخطة — بيانات ناقصة'),
// // // // // //           content: SingleChildScrollView(child: Text(details)),
// // // // // //           actions: [
// // // // // //             TextButton(
// // // // // //                 onPressed: () => Navigator.pop(ctx),
// // // // // //                 child: const Text('إغلاق')),
// // // // // //           ],
// // // // // //         ),
// // // // // //       );
// // // // // //       return;
// // // // // //     }

// // // // // //     final proposal = _makeProposal();
// // // // // //     if (proposal.isEmpty) {
// // // // // //       _toast('لا توجد طاقة معرفة أو كميات قابلة للتخطيط.');
// // // // // //       return;
// // // // // //     }

// // // // // //     final requiredRaw = _selectedRawDemand();
// // // // // //     final plannedRaw = proposal.fold<double>(0, (sum, s) => sum + _n(s['raw']));
// // // // // //     final unplannedRaw = (requiredRaw - plannedRaw).clamp(0, double.infinity);
// // // // // //     if (unplannedRaw > 0.05 || _planLateRaw > 0.05) {
// // // // // //       final proceed = await showDialog<bool>(
// // // // // //         context: context,
// // // // // //         builder: (ctx) => AlertDialog(
// // // // // //           title: const Text('تنبيه على الخطة المقترحة'),
// // // // // //           content: Text(
// // // // // //             'الخام المطلوب: ${_fmt(requiredRaw)} طن\n'
// // // // // //             'الخام المجدول: ${_fmt(plannedRaw)} طن\n'
// // // // // //             'الخام غير المجدول: ${_fmt(unplannedRaw)} طن\n'
// // // // // //             'الخام المجدول بعد الموعد المطلوب (قبل الشحن بيوم): ${_fmt(_planLateRaw)} طن\n\n'
// // // // // //             '$_planSummary\n\n'
// // // // // //             'قد يكون السبب محدودية ساعات التشغيل أو الطاقة أو مدة تغيير الأصناف أو عدد أيام الخطة. هل تريد حفظ الخطة المتاحة؟'),
// // // // // //           actions: [
// // // // // //             TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('مراجعة الخطة')),
// // // // // //             FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ الخطة المتاحة')),
// // // // // //           ],
// // // // // //         ),
// // // // // //       );
// // // // // //       if (proceed != true) return;
// // // // // //     }

// // // // // //     setState(() => _saving = true);
// // // // // //     try {
// // // // // //       final p = await db
// // // // // //           .from('citrus_plans')
// // // // // //           .insert({
// // // // // //             'plan_name': _planName.text.trim().isEmpty
// // // // // //                 ? 'خطة تشغيل'
// // // // // //                 : _planName.text.trim(),
// // // // // //             'date_from': _iso(_from),
// // // // // //             'date_to': _iso(_to),
// // // // // //             'status': 'proposed',
// // // // // //             'planning_mode': 'shipping_date',
// // // // // //           })
// // // // // //           .select()
// // // // // //           .single();
// // // // // //       final planId = p['plan_id'];

// // // // // //       final settings = await db
// // // // // //           .from('citrus_planning_settings')
// // // // // //           .select()
// // // // // //           .eq('setting_id', true)
// // // // // //           .single();
// // // // // //       final weekdays = await db.from('citrus_weekday_shifts').select();
// // // // // //       final daily = await db
// // // // // //           .from('citrus_daily_shifts')
// // // // // //           .select()
// // // // // //           .gte('work_date', _iso(_from))
// // // // // //           .lte('work_date', _iso(_to));
// // // // // //       await db.from('citrus_plan_settings_snapshot').insert({
// // // // // //         'plan_id': planId,
// // // // // //         'changeover_minutes': settings['changeover_minutes'],
// // // // // //         'pick_lead_days': settings['pick_lead_days'],
// // // // // //         'forward_planning_days': _forwardPlanningDays,
// // // // // //         'daily_operating_hours':
// // // // // //             settings['daily_operating_hours'] ?? _dailyOperatingHours,
// // // // // //         'hangar_capacity_raw_tons': settings['hangar_capacity_raw_tons'],
// // // // // //         'weekday_shifts': weekdays,
// // // // // //         'daily_shifts': daily,
// // // // // //       });

// // // // // //       for (final item in _items) {
// // // // // //         final code = '${item['item_code']}';
// // // // // //         final gradeRows = _grades
// // // // // //             .where((g) =>
// // // // // //                 '${g['item_code']}' == code && '${g['grade_code']}' == 'G1')
// // // // // //             .toList();
// // // // // //         await db.from('citrus_plan_item_snapshots').insert({
// // // // // //           'plan_id': planId,
// // // // // //           'item_code': code,
// // // // // //           'item_name': item['item_name'],
// // // // // //           'line1_raw_tph': item['line1_raw_tph'],
// // // // // //           'line2_raw_tph': item['line2_raw_tph'],
// // // // // //           'pallet_weight_kg': item['pallet_weight_kg'],
// // // // // //           'line1_efficiency_pct': _lineEfficiency(code, 1),
// // // // // //           'line2_efficiency_pct': _lineEfficiency(code, 2),
// // // // // //           'grade_yields': gradeRows,
// // // // // //           'size_yields': <Map<String, dynamic>>[],
// // // // // //         });
// // // // // //       }

// // // // // //       for (final s in proposal) {
// // // // // //         final item = s['item'] as Map<String, dynamic>;
// // // // // //         final raw = _n(s['raw']);
// // // // // //         final code = '${s['item_code']}';
// // // // // //         final g1 = _gradePct(code, 'G1');
// // // // // //         final segment = await db
// // // // // //             .from('citrus_plan_segments')
// // // // // //             .insert({
// // // // // //               'plan_id': planId,
// // // // // //               'work_date': s['date'],
// // // // // //               'sequence_no': s['sequence'],
// // // // // //               'item_code': code,
// // // // // //               'planned_raw_tons': raw,
// // // // // //               'projected_grade1_tons': raw * g1 / 100,
// // // // // //               'projected_grade2_tons': 0,
// // // // // //               'projected_grade3_tons': 0,
// // // // // //               'projected_reject_tons': 0,
// // // // // //               'changeover_before_minutes': s['changeover_before_minutes'] ?? 0,
// // // // // //             })
// // // // // //             .select()
// // // // // //             .single();

// // // // // //         final sid = segment['segment_id'];
// // // // // //         final r1 = _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100;
// // // // // //         final r2 = _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// // // // // //         final total = r1 + r2;
// // // // // //         await db.from('citrus_plan_segment_lines').insert([
// // // // // //           {
// // // // // //             'segment_id': sid,
// // // // // //             'line_no': 1,
// // // // // //             'is_running': r1 > 0,
// // // // // //             'raw_tph': item['line1_raw_tph'],
// // // // // //             'efficiency_pct': _lineEfficiency(code, 1),
// // // // // //             'planned_raw_tons': total == 0 ? 0 : raw * r1 / total
// // // // // //           },
// // // // // //           {
// // // // // //             'segment_id': sid,
// // // // // //             'line_no': 2,
// // // // // //             'is_running': r2 > 0,
// // // // // //             'raw_tph': item['line2_raw_tph'],
// // // // // //             'efficiency_pct': _lineEfficiency(code, 2),
// // // // // //             'planned_raw_tons': total == 0 ? 0 : raw * r2 / total
// // // // // //           },
// // // // // //         ]);

// // // // // //         final groups =
// // // // // //             s['order_groups'] as Map<String, List<Map<String, dynamic>>>;
// // // // // //         final segmentShare =
// // // // // //             _n(s['raw_need']) <= 0 ? 0.0 : raw / _n(s['raw_need']);
// // // // // //         for (final group in groups.values) {
// // // // // //           if (group.isEmpty) continue;
// // // // // //           final o = group.first;
// // // // // //           final pallets = _groupPallets(group);
// // // // // //           final product = _orderGroupProductTons(group);
// // // // // //           final allocatedProduct = product * segmentShare;
// // // // // //           final allocatedRaw = g1 <= 0 ? 0.0 : allocatedProduct / (g1 / 100);
// // // // // //           await db.from('citrus_plan_order_allocations').insert({
// // // // // //             'segment_id': sid,
// // // // // //             'source_sub_id': o['SubID'],
// // // // // //             'source_serial': o['Serial'],
// // // // // //             'customer_name': o['CustomerName'],
// // // // // //             'shipping_date': (o['planning_shipping_date'] ?? o['ShippingDate']) == null
// // // // // //                 ? null
// // // // // //                 : '${o['planning_shipping_date'] ?? o['ShippingDate']}'.substring(0, 10),
// // // // // //             'item_code': code,
// // // // // //             'grade_code': 'G1',
// // // // // //             'pack_code': null,
// // // // // //             'size_code': null,
// // // // // //             'required_pallets': pallets * segmentShare,
// // // // // //             'required_product_tons': allocatedProduct,
// // // // // //             'allocated_product_tons': allocatedProduct,
// // // // // //             'allocated_raw_tons': allocatedRaw,
// // // // // //             'priority': 2,
// // // // // //             'source_snapshot': {
// // // // // //               'rows': group,
// // // // // //               'pallets': pallets,
// // // // // //               'pallet_weight_kg': _n(item['pallet_weight_kg'])
// // // // // //             },
// // // // // //           });
// // // // // //         }
// // // // // //       }
// // // // // //       await _load();
// // // // // //       await _loadPlanDetails('$planId', openPreview: true);
// // // // // //       _toast('تم إنشاء الخطة وحفظ تفاصيلها والأوردرات المختارة.\n$_planSummary');
// // // // // //     } catch (e) {
// // // // // //       _toast('حدث خطأ أثناء إنشاء الخطة: $e');
// // // // // //     } finally {
// // // // // //       if (mounted) setState(() => _saving = false);
// // // // // //     }
// // // // // //   }

// // // // // //   Future<void> _approve(String id) async {
// // // // // //     try {
// // // // // //       await db.rpc('citrus_approve_plan', params: {'p_plan_id': id});
// // // // // //       await _load();
// // // // // //       _toast('تم اعتماد الخطة.');
// // // // // //     } catch (e) {
// // // // // //       _toast('تعذر اعتماد الخطة: $e');
// // // // // //     }
// // // // // //   }

// // // // // //   Future<double?> _numberDialog(String title, String value) async {
// // // // // //     final c = TextEditingController(text: value);
// // // // // //     return showDialog<double>(
// // // // // //       context: context,
// // // // // //       builder: (ctx) => AlertDialog(
// // // // // //         title: Text(title),
// // // // // //         content: TextField(
// // // // // //             controller: c,
// // // // // //             keyboardType: const TextInputType.numberWithOptions(decimal: true),
// // // // // //             decoration: const InputDecoration(border: OutlineInputBorder())),
// // // // // //         actions: [
// // // // // //           TextButton(
// // // // // //               onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
// // // // // //           FilledButton(
// // // // // //               onPressed: () => Navigator.pop(ctx, double.tryParse(c.text)),
// // // // // //               child: const Text('حفظ')),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   Future<void> _editItem(Map<String, dynamic> item) async {
// // // // // //     final code = '${item['item_code']}';
// // // // // //     final c1 = TextEditingController(text: '${item['line1_raw_tph']}');
// // // // // //     final c2 = TextEditingController(text: '${item['line2_raw_tph']}');
// // // // // //     final e1 = TextEditingController(text: '${item['line1_efficiency_pct']}');
// // // // // //     final e2 = TextEditingController(text: '${item['line2_efficiency_pct']}');
// // // // // //     final palletWeight =
// // // // // //         TextEditingController(text: '${item['pallet_weight_kg'] ?? 0}');
// // // // // //     final ok = await showDialog<bool>(
// // // // // //       context: context,
// // // // // //       builder: (ctx) => AlertDialog(
// // // // // //         title: Text('طاقة ${item['item_name']} — طن خام/ساعة'),
// // // // // //         content: SingleChildScrollView(
// // // // // //             child: Column(mainAxisSize: MainAxisSize.min, children: [
// // // // // //           TextField(
// // // // // //               controller: c1,
// // // // // //               keyboardType: TextInputType.number,
// // // // // //               decoration: const InputDecoration(labelText: 'طاقة الخط الأول')),
// // // // // //           TextField(
// // // // // //               controller: e1,
// // // // // //               keyboardType: TextInputType.number,
// // // // // //               decoration:
// // // // // //                   const InputDecoration(labelText: 'كفاءة الخط الأول %')),
// // // // // //           TextField(
// // // // // //               controller: c2,
// // // // // //               keyboardType: TextInputType.number,
// // // // // //               decoration: const InputDecoration(labelText: 'طاقة الخط الثاني')),
// // // // // //           TextField(
// // // // // //               controller: e2,
// // // // // //               keyboardType: TextInputType.number,
// // // // // //               decoration:
// // // // // //                   const InputDecoration(labelText: 'كفاءة الخط الثاني %')),
// // // // // //           TextField(
// // // // // //               controller: palletWeight,
// // // // // //               keyboardType:
// // // // // //                   const TextInputType.numberWithOptions(decimal: true),
// // // // // //               decoration:
// // // // // //                   const InputDecoration(labelText: 'وزن البالتة بالكيلو جرام')),
// // // // // //         ])),
// // // // // //         actions: [
// // // // // //           TextButton(
// // // // // //               onPressed: () => Navigator.pop(ctx, false),
// // // // // //               child: const Text('إلغاء')),
// // // // // //           FilledButton(
// // // // // //               onPressed: () => Navigator.pop(ctx, true),
// // // // // //               child: const Text('حفظ')),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //     if (ok != true) return;
// // // // // //     try {
// // // // // //       if (double.tryParse(palletWeight.text) == null ||
// // // // // //           double.parse(palletWeight.text) <= 0) {
// // // // // //         _toast('يجب إدخال وزن بالتة أكبر من صفر.');
// // // // // //         return;
// // // // // //       }
// // // // // //       await db.from('citrus_item_capacity').update({
// // // // // //         'line1_raw_tph': double.parse(c1.text),
// // // // // //         'line1_efficiency_pct': double.parse(e1.text),
// // // // // //         'line2_raw_tph': double.parse(c2.text),
// // // // // //         'line2_efficiency_pct': double.parse(e2.text),
// // // // // //         'pallet_weight_kg': double.parse(palletWeight.text),
// // // // // //       }).eq('item_code', code);
// // // // // //       await _load();
// // // // // //     } catch (e) {
// // // // // //       _toast('تعذر حفظ الطاقة: $e');
// // // // // //     }
// // // // // //   }

// // // // // //   Future<void> _editGrade1Yield(Map<String, dynamic> item) async {
// // // // // //     final code = '${item['item_code']}';
// // // // // //     final current = _gradePct(code, 'G1');
// // // // // //     final value = await _numberDialog(
// // // // // //       'نسبة الدرجة الأولى للصنف ${item['item_name']} (%)',
// // // // // //       current.toString(),
// // // // // //     );
// // // // // //     if (value == null) return;
// // // // // //     if (value <= 0 || value > 100) {
// // // // // //       _toast('يجب أن تكون نسبة الدرجة الأولى أكبر من صفر ولا تتجاوز 100%.');
// // // // // //       return;
// // // // // //     }
// // // // // //     try {
// // // // // //       await db.from('citrus_item_grade_yields').upsert({
// // // // // //         'item_code': code,
// // // // // //         'grade_code': 'G1',
// // // // // //         'grade_name': 'الدرجة الأولى',
// // // // // //         'yield_pct': value,
// // // // // //       }, onConflict: 'item_code,grade_code');
// // // // // //       await _load();
// // // // // //     } catch (e) {
// // // // // //       _toast('تعذر حفظ نسبة الدرجة الأولى: $e');
// // // // // //     }
// // // // // //   }

// // // // // //   Future<void> _datePick(bool isFrom) async {
// // // // // //     final picked = await showDatePicker(
// // // // // //         context: context,
// // // // // //         initialDate: isFrom ? _from : _to,
// // // // // //         firstDate: DateTime(2020),
// // // // // //         lastDate: DateTime(2035));
// // // // // //     if (picked == null) return;
// // // // // //     setState(() {
// // // // // //       if (isFrom) {
// // // // // //         _from = picked;
// // // // // //         if (_to.isBefore(_from)) _to = _from;
// // // // // //       } else {
// // // // // //         _to = picked;
// // // // // //         if (_to.isBefore(_from)) _from = _to;
// // // // // //       }
// // // // // //     });
// // // // // //     await _load();
// // // // // //   }

// // // // // //   Future<void> _copyTableToExcel(String title, List<String> headers,
// // // // // //       List<List<String>> rows, List<String> totals) async {
// // // // // //     final buffer = StringBuffer();
// // // // // //     buffer.writeln(title);
// // // // // //     buffer.writeln(headers.join('\t'));
// // // // // //     for (final row in rows) {
// // // // // //       buffer.writeln(row.join('\t'));
// // // // // //     }
// // // // // //     buffer.writeln(totals.join('\t'));
// // // // // //     await Clipboard.setData(ClipboardData(text: buffer.toString()));
// // // // // //     _toast('تم نسخ الجدول مع الإجمالي. يمكنك لصقه مباشرة في Excel.');
// // // // // //   }

// // // // // //   Widget _tableToolbar(String title, VoidCallback onCopy) {
// // // // // //     return Padding(
// // // // // //       padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
// // // // // //       child: Row(children: [
// // // // // //         Expanded(
// // // // // //             child: Text(title,
// // // // // //                 style: const TextStyle(
// // // // // //                     fontSize: 14, fontWeight: FontWeight.bold))),
// // // // // //         OutlinedButton.icon(
// // // // // //           onPressed: onCopy,
// // // // // //           icon: const Icon(Icons.copy, size: 15),
// // // // // //           label: const Text('Excel', style: TextStyle(fontSize: 11)),
// // // // // //           style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 8), visualDensity: VisualDensity.compact),
// // // // // //         ),
// // // // // //       ]),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _totalCell(String text, {bool numeric = false}) => Padding(
// // // // // //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
// // // // // //         child: Text(text,
// // // // // //             textAlign: numeric ? TextAlign.end : TextAlign.start,
// // // // // //             style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // //       );

// // // // // //   Future<void> _deletePlan(String id, String name, String status) async {
// // // // // //     final confirmed = await showDialog<bool>(
// // // // // //       context: context,
// // // // // //       builder: (ctx) => AlertDialog(
// // // // // //         title: const Text('تأكيد حذف الخطة'),
// // // // // //         content: Text(
// // // // // //             'هل تريد حذف "$name"؟\\nحالة الخطة: $status\\n\\nسيتم حذف تفاصيل الخطة وتوزيعاتها ونسخ إعداداتها، ولن يتم حذف الأوردرات الأصلية أو الإنتاج الفعلي.'),
// // // // // //         actions: [
// // // // // //           TextButton(
// // // // // //               onPressed: () => Navigator.pop(ctx, false),
// // // // // //               child: const Text('إلغاء')),
// // // // // //           FilledButton.tonal(
// // // // // //               style: FilledButton.styleFrom(foregroundColor: Colors.red),
// // // // // //               onPressed: () => Navigator.pop(ctx, true),
// // // // // //               child: const Text('حذف نهائي')),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //     if (confirmed != true) return;
// // // // // //     try {
// // // // // //       await db.rpc('citrus_delete_plan', params: {'p_plan_id': id});
// // // // // //       await _load();
// // // // // //       _toast('تم حذف الخطة وتفاصيلها التابعة.');
// // // // // //     } catch (e) {
// // // // // //       _toast('تعذر حذف الخطة: $e\\nتأكد من تنفيذ تحديث SQL المرفق.');
// // // // // //     }
// // // // // //   }

// // // // // //   String _orderSelectionKey(Map<String, dynamic> row) {
// // // // // //     final serial = '${row['Serial'] ?? ''}'.trim();
// // // // // //     return serial.isNotEmpty ? 'SER:$serial' : 'SUB:${row['SubID'] ?? ''}';
// // // // // //   }

// // // // // //   List<Map<String, dynamic>> _selectedRows() => _displayOrders
// // // // // //       .where((row) => _selectedOrderKeys.contains(_orderSelectionKey(row)))
// // // // // //       .toList();

// // // // // //   void _toggleOrderSelection(String key, bool selected) {
// // // // // //     setState(() {
// // // // // //       if (selected) {
// // // // // //         _selectedOrderKeys.add(key);
// // // // // //       } else {
// // // // // //         _selectedOrderKeys.remove(key);
// // // // // //       }
// // // // // //       _orders = _selectedRows();
// // // // // //     });
// // // // // //   }

// // // // // //   Future<void> _loadPlanDetails(String planId, {bool openPreview = false}) async {
// // // // // //     setState(() {
// // // // // //       _selectedPlanId = planId;
// // // // // //       _planDetailsLoading = true;
// // // // // //     });
// // // // // //     try {
// // // // // //       final rows = await db
// // // // // //           .from('citrus_plan_segments')
// // // // // //           .select('*, citrus_plan_segment_lines(*), citrus_plan_order_allocations(*)')
// // // // // //           .eq('plan_id', planId)
// // // // // //           .order('work_date')
// // // // // //           .order('sequence_no');
// // // // // //       final snapshot = await db
// // // // // //           .from('citrus_plan_settings_snapshot')
// // // // // //           .select('daily_operating_hours, forward_planning_days')
// // // // // //           .eq('plan_id', planId)
// // // // // //           .maybeSingle();
// // // // // //       if (!mounted) return;
// // // // // //       setState(() {
// // // // // //         _selectedPlanDailyHours = _n(snapshot?['daily_operating_hours'] ?? _dailyOperatingHours);
// // // // // //         _selectedPlanSegments = List<Map<String, dynamic>>.from(rows);
// // // // // //         _planDetailsLoading = false;
// // // // // //       });
// // // // // //       if (openPreview) _tabs.animateTo(4);
// // // // // //     } catch (e) {
// // // // // //       if (!mounted) return;
// // // // // //       setState(() => _planDetailsLoading = false);
// // // // // //       _toast('تعذر تحميل تفاصيل الخطة: $e');
// // // // // //     }
// // // // // //   }

// // // // // //   List<Map<String, dynamic>> _filteredOrders() {
// // // // // //     return _displayOrders.where((o) {
// // // // // //       final status = _orderStatus(o);
// // // // // //       final matchesStatus =
// // // // // //           _ordersStatusFilter == '__all__' || status == _ordersStatusFilter;
// // // // // //       final matchesItem = _ordersItemFilter == '__all__' ||
// // // // // //           _canonicalItemCode(o['Items']) == _ordersItemFilter;
// // // // // //       return matchesStatus && matchesItem;
// // // // // //     }).toList();
// // // // // //   }

// // // // // //   /// Aggregate Grade 1 demand once per SubID/item group, then roll it up
// // // // // //   /// to one visible row per Serial.
// // // // // //   Map<String, double> _serialGrade1Totals(
// // // // // //       List<Map<String, dynamic>> serialRows) {
// // // // // //     final groups = <String, List<Map<String, dynamic>>>{};
// // // // // //     for (final row in serialRows) {
// // // // // //       if (_gradeCode(row['Class']) != 'G1') continue;
// // // // // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // // //     }

// // // // // //     var pallets = 0.0;
// // // // // //     var productTons = 0.0;
// // // // // //     var rawTons = 0.0;

// // // // // //     for (final group in groups.values) {
// // // // // //       if (group.isEmpty) continue;
// // // // // //       final itemCode = _canonicalItemCode(group.first['Items']);
// // // // // //       final groupPallets = _groupPallets(group);
// // // // // //       final groupProductTons = _orderGroupProductTons(group);
// // // // // //       final yieldPct = _gradePct(itemCode, 'G1');

// // // // // //       pallets += groupPallets;
// // // // // //       productTons += groupProductTons;
// // // // // //       if (yieldPct > 0) rawTons += groupProductTons / (yieldPct / 100);
// // // // // //     }

// // // // // //     return {
// // // // // //       'pallets': pallets,
// // // // // //       'product_tons': productTons,
// // // // // //       'raw_tons': rawTons,
// // // // // //     };
// // // // // //   }

// // // // // //   List<Map<String, dynamic>> _ordersGroupedBySerial() {
// // // // // //     // One visible row per order AND item. Selection remains order-wide, so
// // // // // //     // selecting either item row selects the complete customer order.
// // // // // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // // // // //     for (final row in _filteredOrders()) {
// // // // // //       final serial = '${row['Serial'] ?? ''}'.trim();
// // // // // //       final orderKey = serial.isEmpty ? 'SUB:${row['SubID'] ?? ''}' : serial;
// // // // // //       final itemCode = _canonicalItemCode(row['Items']);
// // // // // //       grouped.putIfAbsent('$orderKey|$itemCode', () => []).add(row);
// // // // // //     }

// // // // // //     return grouped.entries.map((entry) {
// // // // // //       final rows = entry.value;
// // // // // //       final first = rows.first;
// // // // // //       final totals = _serialGrade1Totals(rows);
// // // // // //       return <String, dynamic>{
// // // // // //         'selection_key': _orderSelectionKey(first),
// // // // // //         'selected': _selectedOrderKeys.contains(_orderSelectionKey(first)),
// // // // // //         'Serial': first['Serial'] ?? first['SubID'] ?? '',
// // // // // //         'CustomerName': first['CustomerName'] ?? '',
// // // // // //         'ShippingDate': first['planning_shipping_date'] ?? first['ShippingDate'] ?? '',
// // // // // //         'Items': _item(_canonicalItemCode(first['Items']))?['item_name'] ?? first['Items'] ?? '',
// // // // // //         'status': _orderStatus(first),
// // // // // //         'pallets': totals['pallets']!,
// // // // // //         'product_tons': totals['product_tons']!,
// // // // // //         'raw_tons': totals['raw_tons']!,
// // // // // //       };
// // // // // //     }).toList()
// // // // // //       ..sort((a, b) {
// // // // // //         final serialCompare = '${a['Serial']}'.compareTo('${b['Serial']}');
// // // // // //         if (serialCompare != 0) return serialCompare;
// // // // // //         return '${a['Items']}'.compareTo('${b['Items']}');
// // // // // //       });
// // // // // //   }

// // // // // //   List<Map<String, dynamic>> _capacityAnalysisRows() {
// // // // // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // // // // //     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // // // // //       final code = _canonicalItemCode(row['Items']);
// // // // // //       final date = '${row['planning_shipping_date'] ?? row['ShippingDate'] ?? ''}'.substring(0, 10);
// // // // // //       grouped.putIfAbsent('$date|$code', () => []).add(row);
// // // // // //     }

// // // // // //     final demandRows = <Map<String, dynamic>>[];
// // // // // //     for (final entry in grouped.entries) {
// // // // // //       final rows = entry.value;
// // // // // //       if (rows.isEmpty) continue;
// // // // // //       final itemCode = _canonicalItemCode(rows.first['Items']);
// // // // // //       final item = _item(itemCode);
// // // // // //       final capacity = item == null ? 0.0 : _effectiveCapacity(item);
// // // // // //       final raw = _rawNeedForOrder(rows);
// // // // // //       final date = DateTime.tryParse('${rows.first['planning_shipping_date'] ?? rows.first['ShippingDate']}');
// // // // // //       if (date == null || raw <= 0) continue;
// // // // // //       final activeLines = item == null ? 0 :
// // // // // //           (_n(item['line1_raw_tph']) * _lineEfficiency(itemCode, 1) > 0 ? 1 : 0) +
// // // // // //           (_n(item['line2_raw_tph']) * _lineEfficiency(itemCode, 2) > 0 ? 1 : 0);
// // // // // //       demandRows.add({
// // // // // //         'date': date,
// // // // // //         'date_text': _iso(date),
// // // // // //         'item_code': itemCode,
// // // // // //         'item_name': item?['item_name'] ?? itemCode,
// // // // // //         'raw': raw,
// // // // // //         'lines': activeLines,
// // // // // //         'capacity': capacity,
// // // // // //         'hours': capacity <= 0 ? 0.0 : raw / capacity,
// // // // // //       });
// // // // // //     }

// // // // // //     demandRows.sort((a, b) {
// // // // // //       final byDate = (a['date'] as DateTime).compareTo(b['date'] as DateTime);
// // // // // //       return byDate != 0 ? byDate : '${a['item_code']}'.compareTo('${b['item_code']}');
// // // // // //     });

// // // // // //     var cumulativeRequired = 0.0;
// // // // // //     DateTime? lastDate;
// // // // // //     var cumulativeAvailable = 0.0;
// // // // // //     for (final row in demandRows) {
// // // // // //       cumulativeRequired += _n(row['hours']);
// // // // // //       final date = row['date'] as DateTime;
// // // // // //       if (lastDate == null || date.isAfter(lastDate)) {
// // // // // //         var cursor = lastDate == null
// // // // // //             ? DateTime(_from.year, _from.month, _from.day)
// // // // // //             : lastDate.add(const Duration(days: 1));
// // // // // //         while (!cursor.isAfter(date)) {
// // // // // //           if (_minutesForDate(cursor) > 0) cumulativeAvailable += _dailyOperatingHours;
// // // // // //           cursor = cursor.add(const Duration(days: 1));
// // // // // //         }
// // // // // //         lastDate = date;
// // // // // //       }
// // // // // //       row['cumulative_required'] = cumulativeRequired;
// // // // // //       row['cumulative_available'] = cumulativeAvailable;
// // // // // //       row['net_available'] = cumulativeAvailable - cumulativeRequired;
// // // // // //     }
// // // // // //     return demandRows;
// // // // // //   }

// // // // // //   Widget _capacityAnalysisTab() {
// // // // // //     final rows = _capacityAnalysisRows();
// // // // // //     final totalRaw = rows.fold<double>(0, (sum, r) => sum + _n(r['raw']));
// // // // // //     final totalHours = rows.fold<double>(0, (sum, r) => sum + _n(r['hours']));
// // // // // //     final critical = rows.where((r) => _n(r['net_available']) < -0.0001).length;
// // // // // //     const headers = [
// // // // // //       'تاريخ الشحن', 'الصنف', 'خام مطلوب (طن)', 'عدد الخطوط',
// // // // // //       'إجمالي الطاقة (طن/ساعة)', 'الساعات المطلوبة',
// // // // // //       'الساعات المطلوبة تراكمي', 'الساعات المتاحة تراكمي',
// // // // // //       'صافي الساعات المتاحة',
// // // // // //     ];
// // // // // //     final copyRows = rows.map((r) => [
// // // // // //       '${r['date_text']}', '${r['item_name']}', _fmt(r['raw']),
// // // // // //       '${r['lines']}', _fmt(r['capacity']), _fmt(r['hours']),
// // // // // //       _fmt(r['cumulative_required']), _fmt(r['cumulative_available']),
// // // // // //       _fmt(r['net_available']),
// // // // // //     ]).toList();
// // // // // //     return Column(children: [
// // // // // //       Padding(
// // // // // //         padding: const EdgeInsets.all(8),
// // // // // //         child: Wrap(spacing: 14, runSpacing: 6, children: [
// // // // // //           Text('إجمالي الخام: ${_fmt(totalRaw)} طن', style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // //           Text('إجمالي ساعات الإنتاج: ${_fmt(totalHours)} ساعة', style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // //           Text('عدد نقاط العجز التراكمي: $critical', style: TextStyle(fontWeight: FontWeight.bold, color: critical > 0 ? Colors.red : Colors.green)),
// // // // // //         ]),
// // // // // //       ),
// // // // // //       _tableToolbar('تحليل الطاقة حسب تاريخ الشحن والصنف', () => _copyTableToExcel(
// // // // // //         'تحليل الطاقة', headers, copyRows,
// // // // // //         ['الإجمالي', '', _fmt(totalRaw), '', '', _fmt(totalHours), '', '', ''],
// // // // // //       )),
// // // // // //       Expanded(
// // // // // //         child: rows.isEmpty
// // // // // //             ? const Center(child: Text('حدد الأوردرات أولاً لعرض تحليل الطاقة.'))
// // // // // //             : Scrollbar(child: SingleChildScrollView(
// // // // // //                 scrollDirection: Axis.vertical,
// // // // // //                 child: SingleChildScrollView(
// // // // // //                   scrollDirection: Axis.horizontal,
// // // // // //                   child: DataTable(
// // // // // //                     headingRowColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.surfaceContainerHighest),
// // // // // //                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// // // // // //                     rows: rows.map((r) {
// // // // // //                       final deficit = _n(r['net_available']) < -0.0001;
// // // // // //                       return DataRow(
// // // // // //                         color: deficit ? const WidgetStatePropertyAll(Color(0x1FFF0000)) : null,
// // // // // //                         cells: [
// // // // // //                           DataCell(Text('${r['date_text']}')),
// // // // // //                           DataCell(Text('${r['item_name']}')),
// // // // // //                           DataCell(Text(_fmt(r['raw']))),
// // // // // //                           DataCell(Text('${r['lines']}')),
// // // // // //                           DataCell(Text(_fmt(r['capacity']))),
// // // // // //                           DataCell(Text(_fmt(r['hours']))),
// // // // // //                           DataCell(Text(_fmt(r['cumulative_required']))),
// // // // // //                           DataCell(Text(_fmt(r['cumulative_available']))),
// // // // // //                           DataCell(Text(_fmt(r['net_available']), style: TextStyle(color: deficit ? Colors.red : null, fontWeight: FontWeight.bold))),
// // // // // //                         ],
// // // // // //                       );
// // // // // //                     }).toList(),
// // // // // //                   ),
// // // // // //                 ),
// // // // // //               )),
// // // // // //       ),
// // // // // //       Padding(
// // // // // //         padding: const EdgeInsets.all(8),
// // // // // //         child: const Text('القيمة السالبة في صافي الساعات تعني أن الطلب التراكمي حتى تاريخ الشحن أكبر من ساعات التشغيل المتاحة حتى هذا التاريخ. هذا تحليل ضغط الطاقة وليس توزيع خطة التشغيل اليومية.'),
// // // // // //       ),
// // // // // //     ]);
// // // // // //   }

// // // // // //   Widget _itemFilter(String value, ValueChanged<String?> onChanged) {
// // // // // //     final options = _items
// // // // // //         .where((i) => _displayOrders.any((o) =>
// // // // // //             _canonicalItemCode(o['Items']) == '${i['item_code']}' &&
// // // // // //             _gradeCode(o['Class']) == 'G1'))
// // // // // //         .toList();
// // // // // //     final valid = options.any((i) => '${i['item_code']}' == value);
// // // // // //     return SizedBox(
// // // // // //       height: 38,
// // // // // //       child: DropdownButtonFormField<String>(
// // // // // //         value: value == '__all__' || !valid ? '__all__' : value,
// // // // // //         isExpanded: true,
// // // // // //         decoration: const InputDecoration(
// // // // // //             hintText: 'كل الأصناف',
// // // // // //             border: OutlineInputBorder(),
// // // // // //             isDense: true,
// // // // // //             contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
// // // // // //             prefixIcon: Icon(Icons.filter_alt_outlined, size: 17)),
// // // // // //         items: [
// // // // // //           const DropdownMenuItem(value: '__all__', child: Text('كل الأصناف')),
// // // // // //           ...options.map((i) => DropdownMenuItem(
// // // // // //               value: '${i['item_code']}', child: Text('${i['item_name']}'))),
// // // // // //         ],
// // // // // //         onChanged: onChanged,
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _compactDateButton(String label, DateTime date, VoidCallback onTap) {
// // // // // //     return OutlinedButton(
// // // // // //       onPressed: onTap,
// // // // // //       style: OutlinedButton.styleFrom(
// // // // // //         minimumSize: const Size(0, 38),
// // // // // //         padding: const EdgeInsets.symmetric(horizontal: 8),
// // // // // //         visualDensity: VisualDensity.compact,
// // // // // //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
// // // // // //       ),
// // // // // //       child: Text('$label ${_iso(date)}', style: const TextStyle(fontSize: 11)),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _ordersTab() {
// // // // // //     final visibleOrders = _ordersGroupedBySerial();
// // // // // //     final totalPallets = visibleOrders.fold<double>(
// // // // // //         0, (sum, o) => sum + _n(o['pallets']));
// // // // // //     final totalGrade1 = visibleOrders.fold<double>(
// // // // // //         0, (sum, o) => sum + _n(o['product_tons']));
// // // // // //     final totalRaw = visibleOrders.fold<double>(
// // // // // //         0, (sum, o) => sum + _n(o['raw_tons']));
// // // // // //     final visibleSelectionKeys = visibleOrders
// // // // // //         .map((o) => '${o['selection_key']}')
// // // // // //         .toSet();
// // // // // //     final selectedCount = visibleOrders
// // // // // //         .where((o) => o['selected'] == true)
// // // // // //         .map((o) => '${o['selection_key']}')
// // // // // //         .toSet()
// // // // // //         .length;
// // // // // //     final allVisibleSelected =
// // // // // //         visibleSelectionKeys.isNotEmpty && selectedCount == visibleSelectionKeys.length;

// // // // // //     const headers = [
// // // // // //       'تحديد',
// // // // // //       'رقم الأوردر',
// // // // // //       'العميل',
// // // // // //       'الصنف',
// // // // // //       'الحالة',
// // // // // //       'تاريخ الشحن',
// // // // // //       'مطلوب درجة أولى (بالتات)',
// // // // // //       'مطلوب درجة أولى (طن)',
// // // // // //       'خام مطلوب (طن)',
// // // // // //     ];

// // // // // //     final copyRows = visibleOrders.map((o) => [
// // // // // //       o['selected'] == true ? 'محدد' : 'غير محدد',
// // // // // //       '${o['Serial']}',
// // // // // //       '${o['CustomerName']}',
// // // // // //       '${o['Items']}',
// // // // // //       '${o['status']}',
// // // // // //       '${o['planning_shipping_date'] ?? o['ShippingDate']}',
// // // // // //       _fmt(o['pallets']),
// // // // // //       _fmt(o['product_tons']),
// // // // // //       _fmt(o['raw_tons']),
// // // // // //     ]).toList();

// // // // // //     return Column(children: [
// // // // // //       // Compact plan controls: dates and plan name share one line.
// // // // // //       Padding(
// // // // // //         padding: const EdgeInsets.fromLTRB(8, 5, 8, 2),
// // // // // //         child: Row(children: [
// // // // // //           Expanded(
// // // // // //             flex: 3,
// // // // // //             child: TextField(
// // // // // //               controller: _planName,
// // // // // //               style: const TextStyle(fontSize: 13),
// // // // // //               decoration: const InputDecoration(
// // // // // //                 labelText: 'اسم الخطة', isDense: true,
// // // // // //                 contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
// // // // // //                 border: OutlineInputBorder(),
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //           const SizedBox(width: 6),
// // // // // //           _compactDateButton('من', _from, () => _datePick(true)),
// // // // // //           const SizedBox(width: 5),
// // // // // //           _compactDateButton('إلى', _to, () => _datePick(false)),
// // // // // //         ]),
// // // // // //       ),
// // // // // //       // Status and item filters share a single compact row.
// // // // // //       Padding(
// // // // // //         padding: const EdgeInsets.fromLTRB(8, 3, 8, 1),
// // // // // //         child: Row(children: [
// // // // // //           const Text('الحالة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
// // // // // //           const SizedBox(width: 5),
// // // // // //           ...[
// // // // // //             ('__all__', 'الكل'), ('خطة', 'خطة'),
// // // // // //             ('انتظار', 'انتظار'), ('تحت التشغيل', 'تشغيل'),
// // // // // //           ].map((entry) => Padding(
// // // // // //             padding: const EdgeInsetsDirectional.only(end: 4),
// // // // // //             child: ChoiceChip(
// // // // // //               label: Text(entry.$2, style: const TextStyle(fontSize: 11)),
// // // // // //               visualDensity: VisualDensity.compact,
// // // // // //               materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
// // // // // //               padding: const EdgeInsets.symmetric(horizontal: 5),
// // // // // //               labelPadding: EdgeInsets.zero,
// // // // // //               selected: _ordersStatusFilter == entry.$1,
// // // // // //               onSelected: (_) => setState(() => _ordersStatusFilter = entry.$1),
// // // // // //             ),
// // // // // //           )),
// // // // // //           const SizedBox(width: 5),
// // // // // //           Expanded(child: _itemFilter(_ordersItemFilter,
// // // // // //               (v) => setState(() => _ordersItemFilter = v ?? '__all__'))),
// // // // // //         ]),
// // // // // //       ),
// // // // // //       _tableToolbar(
// // // // // //         'الأوردرات (${visibleOrders.length}) — المحدد: $selectedCount',
// // // // // //         () => _copyTableToExcel('الأوردرات', headers, copyRows,
// // // // // //           ['الإجمالي', '', '', '', '', '', _fmt(totalPallets), _fmt(totalGrade1), _fmt(totalRaw)]),
// // // // // //       ),
// // // // // //       Expanded(
// // // // // //         child: visibleOrders.isEmpty
// // // // // //             ? const Center(
// // // // // //                 child: Text('لا توجد أوردرات تطابق فلاتر العرض المحددة.'))
// // // // // //             : Scrollbar(
// // // // // //                 child: SingleChildScrollView(
// // // // // //                   scrollDirection: Axis.vertical,
// // // // // //                   child: SingleChildScrollView(
// // // // // //                     scrollDirection: Axis.horizontal,
// // // // // //                     child: DataTable(
// // // // // //                       headingRowHeight: 38,
// // // // // //                       dataRowMinHeight: 34,
// // // // // //                       dataRowMaxHeight: 42,
// // // // // //                       horizontalMargin: 10,
// // // // // //                       columnSpacing: 18,
// // // // // //                       headingRowColor: WidgetStatePropertyAll(
// // // // // //                           Theme.of(context).colorScheme.surfaceContainerHighest),
// // // // // //                       columns: [
// // // // // //                         DataColumn(
// // // // // //                           label: Checkbox(
// // // // // //                             value: allVisibleSelected
// // // // // //                                 ? true
// // // // // //                                 : selectedCount > 0
// // // // // //                                     ? null
// // // // // //                                     : false,
// // // // // //                             tristate: true,
// // // // // //                             onChanged: (v) {
// // // // // //                               final keys = visibleOrders
// // // // // //                                   .map((o) => '${o['selection_key']}')
// // // // // //                                   .toSet();
// // // // // //                               setState(() {
// // // // // //                                 if (v == true) {
// // // // // //                                   _selectedOrderKeys.addAll(keys);
// // // // // //                                 } else {
// // // // // //                                   _selectedOrderKeys.removeAll(keys);
// // // // // //                                 }
// // // // // //                                 _orders = _selectedRows();
// // // // // //                               });
// // // // // //                             },
// // // // // //                           ),
// // // // // //                         ),
// // // // // //                         ...headers.skip(1).map((h) => DataColumn(label: Text(h))),
// // // // // //                       ],
// // // // // //                       rows: [
// // // // // //                         ...visibleOrders.map((o) => DataRow(cells: [
// // // // // //                               DataCell(Checkbox(
// // // // // //                                 value: o['selected'] == true,
// // // // // //                                 onChanged: (v) => _toggleOrderSelection(
// // // // // //                                     '${o['selection_key']}', v == true),
// // // // // //                               )),
// // // // // //                               DataCell(Text('${o['Serial']}')),
// // // // // //                               DataCell(Text('${o['CustomerName']}')),
// // // // // //                               DataCell(Text('${o['Items']}')),
// // // // // //                               DataCell(Text('${o['status']}')),
// // // // // //                               DataCell(Text('${o['planning_shipping_date'] ?? o['ShippingDate']}')),
// // // // // //                               DataCell(Text(_fmt(o['pallets']))),
// // // // // //                               DataCell(Text(_fmt(o['product_tons']))),
// // // // // //                               DataCell(Text(_fmt(o['raw_tons']))),
// // // // // //                             ])),
// // // // // //                         DataRow(
// // // // // //                           color: WidgetStatePropertyAll(
// // // // // //                               Theme.of(context).colorScheme.surfaceContainerHighest),
// // // // // //                           cells: [
// // // // // //                             const DataCell(Text('')),
// // // // // //                             const DataCell(Text('الإجمالي',
// // // // // //                                 style: TextStyle(fontWeight: FontWeight.bold))),
// // // // // //                             const DataCell(Text('')),
// // // // // //                             const DataCell(Text('')),
// // // // // //                             const DataCell(Text('')),
// // // // // //                             const DataCell(Text('')),
// // // // // //                             DataCell(Text(_fmt(totalPallets))),
// // // // // //                             DataCell(Text(_fmt(totalGrade1))),
// // // // // //                             DataCell(Text(_fmt(totalRaw))),
// // // // // //                           ],
// // // // // //                         ),
// // // // // //                       ],
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                 ),
// // // // // //               ),
// // // // // //       ),
// // // // // //       Container(
// // // // // //         width: double.infinity,
// // // // // //         decoration: BoxDecoration(
// // // // // //           color: Theme.of(context).colorScheme.surfaceContainerHighest,
// // // // // //           border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
// // // // // //         ),
// // // // // //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
// // // // // //         child: Wrap(
// // // // // //           alignment: WrapAlignment.spaceBetween,
// // // // // //           spacing: 20,
// // // // // //           runSpacing: 6,
// // // // // //           children: [
// // // // // //             const Text('إجمالي النتائج المعروضة',
// // // // // //                 style: TextStyle(fontWeight: FontWeight.bold)),
// // // // // //             Text('بالتات: ${_fmt(totalPallets)}',
// // // // // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // //             Text('الدرجة الأولى: ${_fmt(totalGrade1)} طن',
// // // // // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // //             Text('الخام المطلوب: ${_fmt(totalRaw)} طن',
// // // // // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // //           ],
// // // // // //         ),
// // // // // //       ),
// // // // // //       Padding(
// // // // // //         padding: const EdgeInsets.fromLTRB(8, 4, 8, 5),
// // // // // //         child: SizedBox(
// // // // // //           width: double.infinity,
// // // // // //           height: 36,
// // // // // //           child: FilledButton.icon(
// // // // // //             onPressed: _saving ? null : _createPlan,
// // // // // //             icon: _saving
// // // // // //                 ? const SizedBox(
// // // // // //                     width: 18,
// // // // // //                     height: 18,
// // // // // //                     child: CircularProgressIndicator(strokeWidth: 2))
// // // // // //                 : const Icon(Icons.auto_awesome),
// // // // // //             label: const Text('إنشاء خطة مقترحة', style: TextStyle(fontSize: 12)),
// // // // // //           ),
// // // // // //         ),
// // // // // //       ),
// // // // // //     ]);
// // // // // //   }

// // // // // //   Widget _settingsTab() {
// // // // // //     return ListView(padding: const EdgeInsets.all(10), children: [
// // // // // //       ListTile(
// // // // // //         title: const Text('ساعات التشغيل اليومية'),
// // // // // //         subtitle: Text(
// // // // // //             '${_fmt(_dailyOperatingHours, 2)} ساعة يومياً — تُستخدم في حساب الطاقة المتاحة لكل يوم عمل'),
// // // // // //         trailing: IconButton(
// // // // // //             icon: const Icon(Icons.edit),
// // // // // //             onPressed: () async {
// // // // // //               final v = await _numberDialog(
// // // // // //                   'عدد ساعات التشغيل اليومية', _dailyOperatingHours.toString());
// // // // // //               if (v == null) return;
// // // // // //               if (v <= 0 || v > 24) {
// // // // // //                 _toast('أدخل عدداً أكبر من صفر ولا يتجاوز 24 ساعة.');
// // // // // //                 return;
// // // // // //               }
// // // // // //               try {
// // // // // //                 await db.from('citrus_planning_settings').update({
// // // // // //                   'daily_operating_hours': v,
// // // // // //                 }).eq('setting_id', true);
// // // // // //                 setState(() => _dailyOperatingHours = v);
// // // // // //                 _toast('تم حفظ ساعات التشغيل اليومية.');
// // // // // //               } catch (e) {
// // // // // //                 _toast('تعذر حفظ ساعات التشغيل. نفّذ تحديث SQL أولاً: $e');
// // // // // //               }
// // // // // //             }),
// // // // // //       ),
// // // // // //       ListTile(
// // // // // //         title: const Text('عدد أيام أمامية'),
// // // // // //         subtitle: Text('$_forwardPlanningDays يوم — يسمح باستخدام فائض اليوم لتقديم أوردرات قريبة دون تجاوز أولوية مواعيد الشحن الأقرب'),
// // // // // //         trailing: IconButton(
// // // // // //           icon: const Icon(Icons.edit),
// // // // // //           onPressed: () async {
// // // // // //             final value = await _numberDialog('عدد أيام أمامية', '$_forwardPlanningDays');
// // // // // //             if (value == null) return;
// // // // // //             if (value < 0 || value > 60) {
// // // // // //               _toast('أدخل قيمة من صفر إلى 60 يوماً.');
// // // // // //               return;
// // // // // //             }
// // // // // //             try {
// // // // // //               await db.from('citrus_planning_settings').update({
// // // // // //                 'forward_planning_days': value.round(),
// // // // // //               }).eq('setting_id', true);
// // // // // //               setState(() => _forwardPlanningDays = value.round());
// // // // // //               _toast('تم حفظ عدد الأيام الأمامية.');
// // // // // //             } catch (e) {
// // // // // //               _toast('تعذر حفظ الإعداد. نفّذ تحديث SQL المرفق أولاً: $e');
// // // // // //             }
// // // // // //           },
// // // // // //         ),
// // // // // //       ),
// // // // // //       ListTile(
// // // // // //           title: const Text('مدة تغيير الصنف'),
// // // // // //           subtitle: Text('$_changeover دقيقة — يتوقف الخطان معاً'),
// // // // // //           trailing: IconButton(
// // // // // //               icon: const Icon(Icons.edit),
// // // // // //               onPressed: () async {
// // // // // //                 final v = await _numberDialog(
// // // // // //                     'مدة تغيير الصنف بالدقائق', '$_changeover');
// // // // // //                 if (v == null) return;
// // // // // //                 await db.from('citrus_planning_settings').update(
// // // // // //                     {'changeover_minutes': v.round()}).eq('setting_id', true);
// // // // // //                 setState(() => _changeover = v.round());
// // // // // //               })),
// // // // // //       ListTile(
// // // // // //           title: const Text('القطف قبل التشغيل'),
// // // // // //           subtitle: Text('$_pickLead يوم'),
// // // // // //           trailing: IconButton(
// // // // // //               icon: const Icon(Icons.edit),
// // // // // //               onPressed: () async {
// // // // // //                 final v =
// // // // // //                     await _numberDialog('عدد أيام القطف المسبق', '$_pickLead');
// // // // // //                 if (v == null) return;
// // // // // //                 await db.from('citrus_planning_settings').update(
// // // // // //                     {'pick_lead_days': v.round()}).eq('setting_id', true);
// // // // // //                 setState(() => _pickLead = v.round());
// // // // // //               })),
// // // // // //       const Divider(),
// // // // // //       const Text('طاقة الأصناف — طن خام/ساعة لكل خط',
// // // // // //           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// // // // // //       ..._items.map((item) => Card(
// // // // // //               child: ListTile(
// // // // // //             title: Text('${item['item_name']}'),
// // // // // //             subtitle: Text('الخط 1: ${_fmt(item['line1_raw_tph'], 1)}'
// // // // // //                 ' • كفاءة ${_fmt(item['line1_efficiency_pct'], 1)}%'
// // // // // //                 '\nالخط 2: ${_fmt(item['line2_raw_tph'], 1)}'
// // // // // //                 ' • كفاءة ${_fmt(item['line2_efficiency_pct'], 1)}%'
// // // // // //                 '\nوزن البالتة: ${_fmt(item['pallet_weight_kg'], 1)} كجم'),
// // // // // //             trailing: IconButton(
// // // // // //                 icon: const Icon(Icons.edit), onPressed: () => _editItem(item)),
// // // // // //           ))),
// // // // // //       const Divider(),
// // // // // //       const Text('نسبة إنتاج الدرجة الأولى فقط',
// // // // // //           style: TextStyle(fontWeight: FontWeight.bold)),
// // // // // //       ..._items.map((item) {
// // // // // //         final code = '${item['item_code']}';
// // // // // //         return ListTile(
// // // // // //           dense: true,
// // // // // //           title: Text('${item['item_name']}'),
// // // // // //           subtitle: const Text('نسبة الدرجة الأولى من الخام'),
// // // // // //           trailing: Row(mainAxisSize: MainAxisSize.min, children: [
// // // // // //             Text('${_fmt(_gradePct(code, 'G1'), 2)}%'),
// // // // // //             IconButton(
// // // // // //                 icon: const Icon(Icons.edit),
// // // // // //                 onPressed: () => _editGrade1Yield(item)),
// // // // // //           ]),
// // // // // //         );
// // // // // //       }),
// // // // // //       const Padding(
// // // // // //         padding: EdgeInsets.all(12),
// // // // // //         child: Text(
// // // // // //             'لا تدخل العبوات أو الأحجام في هذه المرحلة. يتم التخطيط بالطن الخام والطن المتوقع من الدرجة الأولى فقط.'),
// // // // // //       ),
// // // // // //     ]);
// // // // // //   }

// // // // // //   Widget _plansTab() {
// // // // // //     return ListView(
// // // // // //       padding: const EdgeInsets.all(10),
// // // // // //       children: _plans.map((p) {
// // // // // //         final id = '${p['plan_id']}';
// // // // // //         final status = '${p['status']}';
// // // // // //         final name = '${p['plan_name']}';
// // // // // //         final selected = _selectedPlanId == id;
// // // // // //         return Card(
// // // // // //           color: selected
// // // // // //               ? Theme.of(context).colorScheme.primaryContainer
// // // // // //               : null,
// // // // // //           child: ListTile(
// // // // // //             onTap: () => _loadPlanDetails(id, openPreview: true),
// // // // // //             title: Text('$name — إصدار ${p['version_no']}'),
// // // // // //             subtitle: Text('${p['date_from']} إلى ${p['date_to']} • $status'),
// // // // // //             leading: Icon(
// // // // // //               status == 'approved' ? Icons.verified : Icons.event_note,
// // // // // //               color: status == 'approved' ? Colors.green : null,
// // // // // //             ),
// // // // // //             trailing: PopupMenuButton<String>(
// // // // // //               onSelected: (v) {
// // // // // //                 if (v == 'view') _loadPlanDetails(id, openPreview: true);
// // // // // //                 if (v == 'approve') _approve(id);
// // // // // //                 if (v == 'delete') _deletePlan(id, name, status);
// // // // // //               },
// // // // // //               itemBuilder: (_) => [
// // // // // //                 const PopupMenuItem(value: 'view', child: Text('عرض الخطة')),
// // // // // //                 if (status != 'approved')
// // // // // //                   const PopupMenuItem(
// // // // // //                       value: 'approve', child: Text('اعتماد الخطة')),
// // // // // //                 const PopupMenuItem(
// // // // // //                   value: 'delete',
// // // // // //                   child: Row(children: [
// // // // // //                     Icon(Icons.delete_outline, color: Colors.red),
// // // // // //                     SizedBox(width: 8),
// // // // // //                     Text('حذف الخطة', style: TextStyle(color: Colors.red)),
// // // // // //                   ]),
// // // // // //                 ),
// // // // // //               ],
// // // // // //             ),
// // // // // //           ),
// // // // // //         );
// // // // // //       }).toList(),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _previewTab() {
// // // // // //     final selectedPlan = _plans.cast<Map<String, dynamic>?>().firstWhere(
// // // // // //       (p) => p != null && '${p['plan_id']}' == (_selectedPlanId ?? ''),
// // // // // //       orElse: () => _plans.isEmpty ? null : _plans.first,
// // // // // //     );

// // // // // //     final segments = _selectedPlanSegments;
// // // // // //     final groupedSegments = <String, List<Map<String, dynamic>>>{};
// // // // // //     for (final segment in segments) {
// // // // // //       final key = '${segment['work_date']}|${segment['item_code']}';
// // // // // //       groupedSegments.putIfAbsent(key, () => []).add(segment);
// // // // // //     }
// // // // // //     final previewRows = groupedSegments.values.map((parts) {
// // // // // //       final first = parts.first;
// // // // // //       final allocations = <dynamic>[];
// // // // // //       final lineTotals = <int, Map<String, dynamic>>{};
// // // // // //       var raw = 0.0;
// // // // // //       var grade1 = 0.0;
// // // // // //       var productionHours = 0.0;
// // // // // //       var changeoverMinutes = 0;
// // // // // //       for (final part in parts) {
// // // // // //         raw += _n(part['planned_raw_tons']);
// // // // // //         grade1 += _n(part['projected_grade1_tons']);
// // // // // //         changeoverMinutes += _n(part['changeover_before_minutes']).round();
// // // // // //         allocations.addAll(part['citrus_plan_order_allocations'] as List? ?? []);
// // // // // //         final partLines = (part['citrus_plan_segment_lines'] as List? ?? []);
// // // // // //         var partCapacity = 0.0;
// // // // // //         for (final line in partLines) {
// // // // // //           partCapacity += _n(line['raw_tph']) * _n(line['efficiency_pct']) / 100;
// // // // // //         }
// // // // // //         if (partCapacity > 0) productionHours += _n(part['planned_raw_tons']) / partCapacity;
// // // // // //         for (final line in partLines) {
// // // // // //           final no = _n(line['line_no']).toInt();
// // // // // //           final total = lineTotals.putIfAbsent(no, () => {
// // // // // //             'line_no': no,
// // // // // //             'is_running': false,
// // // // // //             'planned_raw_tons': 0.0,
// // // // // //           });
// // // // // //           total['is_running'] = total['is_running'] == true || line['is_running'] == true;
// // // // // //           total['planned_raw_tons'] = _n(total['planned_raw_tons']) + _n(line['planned_raw_tons']);
// // // // // //         }
// // // // // //       }
// // // // // //       final uniqueOrders = allocations
// // // // // //           .map((a) => '${a['source_sub_id'] ?? a['source_serial'] ?? ''}')
// // // // // //           .where((v) => v.isNotEmpty)
// // // // // //           .toSet();
// // // // // //       final lines = lineTotals.values.toList()..sort((a, b) => _n(a['line_no']).compareTo(_n(b['line_no'])));
// // // // // //       return <String, dynamic>{
// // // // // //         'work_date': first['work_date'],
// // // // // //         'sequence_no': parts.map((p) => _n(p['sequence_no']).toInt()).reduce((a, b) => a < b ? a : b),
// // // // // //         'item_code': first['item_code'],
// // // // // //         'raw': raw,
// // // // // //         'grade1': grade1,
// // // // // //         'production_hours': productionHours,
// // // // // //         'order_count': uniqueOrders.length,
// // // // // //         'segment_count': parts.length,
// // // // // //         'changeover_minutes': changeoverMinutes,
// // // // // //         'lines': lines,
// // // // // //       };
// // // // // //     }).toList()
// // // // // //       ..sort((a, b) {
// // // // // //         final dateCompare = '${a['work_date']}'.compareTo('${b['work_date']}');
// // // // // //         if (dateCompare != 0) return dateCompare;
// // // // // //         return _n(a['sequence_no']).compareTo(_n(b['sequence_no']));
// // // // // //       });
// // // // // //     final dailyProductionHours = <String, double>{};
// // // // // //     final dailyChangeoverMinutes = <String, int>{};
// // // // // //     for (final row in previewRows) {
// // // // // //       final key = '${row['work_date']}';
// // // // // //       dailyProductionHours[key] =
// // // // // //           (dailyProductionHours[key] ?? 0) + _n(row['production_hours']);
// // // // // //       dailyChangeoverMinutes[key] =
// // // // // //           (dailyChangeoverMinutes[key] ?? 0) + _n(row['changeover_minutes']).round();
// // // // // //     }
// // // // // //     for (final row in previewRows) {
// // // // // //       final key = '${row['work_date']}';
// // // // // //       final dayHours = dailyProductionHours[key] ?? 0;
// // // // // //       final changeoverHours = (dailyChangeoverMinutes[key] ?? 0) / 60.0;
// // // // // //       row['daily_production_hours'] = dayHours;
// // // // // //       row['daily_changeover_hours'] = changeoverHours;
// // // // // //       // Shift utilization counts both productive running time and the
// // // // // //       // necessary changeover time. With two items, a 30-minute changeover
// // // // // //       // is planned time, not idle waste.
// // // // // //       final planHours = _selectedPlanDailyHours > 0
// // // // // //           ? _selectedPlanDailyHours
// // // // // //           : _dailyOperatingHours;
// // // // // //       row['daily_utilization_pct'] = planHours <= 0
// // // // // //           ? 0
// // // // // //           : ((dayHours + changeoverHours) / planHours * 100).clamp(0, 100);
// // // // // //       row['daily_productive_pct'] =
// // // // // //           planHours <= 0 ? 0 : (dayHours / planHours * 100).clamp(0, 100);
// // // // // //       row['idle_hours'] =
// // // // // //           (planHours - dayHours - changeoverHours).clamp(0.0, planHours);
// // // // // //     }
// // // // // //     final totalRaw = previewRows.fold<double>(0, (sum, row) => sum + _n(row['raw']));
// // // // // //     final totalGrade1 = previewRows.fold<double>(0, (sum, row) => sum + _n(row['grade1']));
// // // // // //     final headers = [
// // // // // //       'التاريخ', 'الترتيب', 'الصنف', 'خام مخطط (طن)',
// // // // // //       'درجة أولى متوقعة (طن)', 'ساعات إنتاج الصنف', 'استغلال اليوم %', 'إنتاج فعلي %',
// // // // // //       'الهادر (ساعة)', 'عدد الأوردرات', 'عدد المقاطع', 'تغيير صنف (دقيقة)', 'الخطوط',
// // // // // //     ];
// // // // // //     final copyRows = previewRows.map((row) {
// // // // // //       final lines = row['lines'] as List<Map<String, dynamic>>;
// // // // // //       return [
// // // // // //         '${row['work_date']}', '${row['sequence_no']}',
// // // // // //         '${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}',
// // // // // //         _fmt(row['raw']), _fmt(row['grade1']), _fmt(row['production_hours']),
// // // // // //         _fmt(row['daily_utilization_pct']), _fmt(row['daily_productive_pct']),
// // // // // //         _fmt(row['idle_hours']),
// // // // // //         '${row['order_count']}', '${row['segment_count']}', '${row['changeover_minutes']}',
// // // // // //         lines.map((l) => 'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)').join(' / '),
// // // // // //       ];
// // // // // //     }).toList();

// // // // // //     return Column(
// // // // // //       children: [
// // // // // //         Padding(
// // // // // //           padding: const EdgeInsets.all(8),
// // // // // //           child: Row(
// // // // // //             children: [
// // // // // //               Expanded(
// // // // // //                 child: Text(
// // // // // //                   selectedPlan == null
// // // // // //                       ? 'لا توجد خطة محفوظة للمعاينة'
// // // // // //                       : 'معاينة: ${selectedPlan['plan_name']} • ${selectedPlan['date_from']} إلى ${selectedPlan['date_to']}',
// // // // // //                   style: const TextStyle(fontWeight: FontWeight.bold),
// // // // // //                 ),
// // // // // //               ),
// // // // // //               if (_plans.isNotEmpty)
// // // // // //                 DropdownButton<String>(
// // // // // //                   value: _plans.any((p) => '${p['plan_id']}' == _selectedPlanId)
// // // // // //                       ? _selectedPlanId
// // // // // //                       : '${_plans.first['plan_id']}',
// // // // // //                   hint: const Text('اختر خطة'),
// // // // // //                   items: _plans.map((p) => DropdownMenuItem<String>(
// // // // // //                     value: '${p['plan_id']}',
// // // // // //                     child: Text('${p['plan_name']}'),
// // // // // //                   )).toList(),
// // // // // //                   onChanged: (id) {
// // // // // //                     if (id != null) _loadPlanDetails(id);
// // // // // //                   },
// // // // // //                 ),
// // // // // //             ],
// // // // // //           ),
// // // // // //         ),
// // // // // //         if (_planDetailsLoading)
// // // // // //           const Expanded(child: Center(child: CircularProgressIndicator()))
// // // // // //         else if (selectedPlan == null)
// // // // // //           const Expanded(child: Center(child: Text('أنشئ خطة أولاً لعرضها هنا.')))
// // // // // //         else if (segments.isEmpty)
// // // // // //           const Expanded(child: Center(child: Text('لا توجد تفاصيل محفوظة لهذه الخطة.')))
// // // // // //         else ...[
// // // // // //           _tableToolbar(
// // // // // //             'تفاصيل الخطة المجمعة (${previewRows.length} يوم/صنف)',
// // // // // //             () => _copyTableToExcel('معاينة الخطة', headers, copyRows, [
// // // // // //               'الإجمالي', '', '', _fmt(totalRaw), _fmt(totalGrade1), '', '', '', '', '', '', '', ''
// // // // // //             ]),
// // // // // //           ),
// // // // // //           Expanded(
// // // // // //             child: Scrollbar(
// // // // // //               child: SingleChildScrollView(
// // // // // //                 scrollDirection: Axis.vertical,
// // // // // //                 child: SingleChildScrollView(
// // // // // //                   scrollDirection: Axis.horizontal,
// // // // // //                   child: DataTable(
// // // // // //                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// // // // // //                     rows: previewRows.map((row) {
// // // // // //                       final lines = row['lines'] as List<Map<String, dynamic>>;
// // // // // //                       final utilization = _n(row['daily_utilization_pct']);
// // // // // //                       return DataRow(
// // // // // //                         color: utilization < 98 || utilization > 101
// // // // // //                             ? const WidgetStatePropertyAll(Color(0x1FFF0000))
// // // // // //                             : null,
// // // // // //                         cells: [
// // // // // //                         DataCell(Text('${row['work_date']}')),
// // // // // //                         DataCell(Text('${row['sequence_no']}')),
// // // // // //                         DataCell(Text('${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}')),
// // // // // //                         DataCell(Text(_fmt(row['raw']))),
// // // // // //                         DataCell(Text(_fmt(row['grade1']))),
// // // // // //                         DataCell(Text(_fmt(row['production_hours']))),
// // // // // //                         DataCell(Text('${_fmt(row['daily_utilization_pct'])}%')),
// // // // // //                         DataCell(Text('${_fmt(row['daily_productive_pct'])}%')),
// // // // // //                         DataCell(Text(_fmt(row['idle_hours']))),
// // // // // //                         DataCell(Text('${row['order_count']}')),
// // // // // //                         DataCell(Text('${row['segment_count']}')),
// // // // // //                         DataCell(Text('${row['changeover_minutes']}')),
// // // // // //                         DataCell(Text(lines.map((l) =>
// // // // // //                           'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)'
// // // // // //                         ).join(' / '))),
// // // // // //                       ]);
// // // // // //                     }).toList(),
// // // // // //                   ),
// // // // // //                 ),
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //           Container(
// // // // // //             width: double.infinity,
// // // // // //             padding: const EdgeInsets.all(10),
// // // // // //             color: Theme.of(context).colorScheme.surfaceContainerHighest,
// // // // // //             child: Wrap(
// // // // // //               alignment: WrapAlignment.spaceBetween,
// // // // // //               children: [
// // // // // //                 Text('إجمالي الخام: ${_fmt(totalRaw)} طن',
// // // // // //                     style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // //                 Text('إجمالي الدرجة الأولى: ${_fmt(totalGrade1)} طن',
// // // // // //                     style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // //                 const Text('استغلال الوردية = (ساعات الإنتاج + وقت تغيير الصنف) ÷ ساعات التشغيل اليومية. الهادر هو الوقت غير المستغل بعد خصم تغيير الصنف.',
// // // // // //                     style: TextStyle(fontSize: 11)),
// // // // // //               ],
// // // // // //             ),
// // // // // //           ),
// // // // // //         ],
// // // // // //       ],
// // // // // //     );
// // // // // //   }

// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     return Directionality(
// // // // // //       textDirection: TextDirection.rtl,
// // // // // //       child: Scaffold(
// // // // // //         appBar: AppBar(
// // // // // //           toolbarHeight: 46,
// // // // // //           title: const Text('تخطيط إنتاج الموالح', style: TextStyle(fontSize: 16)),
// // // // // //           actions: [
// // // // // //             IconButton(onPressed: _load, icon: const Icon(Icons.refresh))
// // // // // //           ],
// // // // // //           bottom: PreferredSize(
// // // // // //             preferredSize: const Size.fromHeight(38),
// // // // // //             child: SizedBox(height: 38, child: TabBar(
// // // // // //               controller: _tabs, isScrollable: true,
// // // // // //               labelPadding: const EdgeInsets.symmetric(horizontal: 12),
// // // // // //               indicatorSize: TabBarIndicatorSize.label,
// // // // // //               tabs: const [
// // // // // //                 Tab(height: 36, text: 'الأوردرات'),
// // // // // //                 Tab(height: 36, text: 'تحليل الطاقة'),
// // // // // //                 Tab(height: 36, text: 'الإعدادات'),
// // // // // //                 Tab(height: 36, text: 'الخطط'),
// // // // // //                 Tab(height: 36, text: 'المعاينة'),
// // // // // //               ],
// // // // // //             )),
// // // // // //           ),
// // // // // //         ),
// // // // // //         body: _loading
// // // // // //             ? const Center(child: CircularProgressIndicator())
// // // // // //             : _error != null
// // // // // //                 ? Center(
// // // // // //                     child: Padding(
// // // // // //                         padding: const EdgeInsets.all(16),
// // // // // //                         child: Text(_error!, textAlign: TextAlign.center)))
// // // // // //                 : TabBarView(controller: _tabs, children: [
// // // // // //                     _ordersTab(),
// // // // // //                     _capacityAnalysisTab(),
// // // // // //                     _settingsTab(),
// // // // // //                     _plansTab(),
// // // // // //                     _previewTab(),
// // // // // //                   ]),
// // // // // //       ),
// // // // // //     );
// // // // // //   }
// // // // // // }
// // // // // import 'package:flutter/material.dart';
// // // // // import 'package:flutter/services.dart';
// // // // // import 'package:intl/intl.dart' show DateFormat, NumberFormat;
// // // // // import 'package:supabase_flutter/supabase_flutter.dart';

// // // // // class CitrusPlanningPage extends StatefulWidget {
// // // // //   const CitrusPlanningPage({super.key});

// // // // //   @override
// // // // //   State<CitrusPlanningPage> createState() => _CitrusPlanningPageState();
// // // // // }

// // // // // class _CitrusPlanningPageState extends State<CitrusPlanningPage>
// // // // //     with SingleTickerProviderStateMixin {
// // // // //   final SupabaseClient db = Supabase.instance.client;
// // // // //   late final TabController _tabs;

// // // // //   bool _loading = false;
// // // // //   bool _saving = false;
// // // // //   String? _error;

// // // // //   DateTime _from = DateTime.now();
// // // // //   DateTime _to = DateTime.now().add(const Duration(days: 7));

// // // // //   List<Map<String, dynamic>> _orders = []; // Accepted actual orders used by planning engine
// // // // //   List<Map<String, dynamic>> _displayOrders = []; // All eligible view8 orders shown in Orders tab
// // // // //   List<Map<String, dynamic>> _items = [];
// // // // //   List<Map<String, dynamic>> _grades = [];
// // // // //   List<Map<String, dynamic>> _plans = [];
// // // // //   final Set<String> _selectedOrderKeys = {};
// // // // //   String? _selectedPlanId;
// // // // //   List<Map<String, dynamic>> _selectedPlanSegments = [];
// // // // //   bool _planDetailsLoading = false;
// // // // //   List<Map<String, dynamic>> _weekdayShifts = [];
// // // // //   List<Map<String, dynamic>> _dailyShifts = [];

// // // // //   final Map<String, double> _rawEdits = {};
// // // // //   final Map<String, double> _line1EffEdits = {};
// // // // //   final Map<String, double> _line2EffEdits = {};
// // // // //   final TextEditingController _planName =
// // // // //       TextEditingController(text: 'خطة تشغيل');
// // // // //   int _changeover = 30;
// // // // //   int _pickLead = 1;
// // // // //   double _dailyOperatingHours = 9;
// // // // //   int _forwardPlanningDays = 3;
// // // // //   double _selectedPlanDailyHours = 0;
// // // // //   String _ordersItemFilter = '__all__';
// // // // //   String _ordersStatusFilter = '__all__';
// // // // //   String _previewItemFilter = '__all__';

// // // // //   @override
// // // // //   void initState() {
// // // // //     super.initState();
// // // // //     _tabs = TabController(length: 5, vsync: this);
// // // // //     _load();
// // // // //   }

// // // // //   @override
// // // // //   void dispose() {
// // // // //     _tabs.dispose();
// // // // //     _planName.dispose();
// // // // //     super.dispose();
// // // // //   }

// // // // //   String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
// // // // //   double _n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
// // // // //   String _fmt(dynamic v, [int decimals = 2]) =>
// // // // //       NumberFormat('#,##0.${'0' * decimals}').format(_n(v));

// // // // //   /// The report uses Planning_Orders.workflow_status as the lifecycle source.
// // // // //   /// Weekly planning rows keep their explicit 'خطة' status from view8.
// // // // //   String _orderStatus(Map<String, dynamic> row) {
// // // // //     final viewStatus = '${row['status'] ?? ''}'.trim();
// // // // //     final actualOrder = row['ActualOrder'];
// // // // //     final isWeeklyPlan = actualOrder == 0 ||
// // // // //         actualOrder == false ||
// // // // //         '$actualOrder'.trim() == '0' ||
// // // // //         viewStatus == 'خطة';
// // // // //     if (isWeeklyPlan) return viewStatus;

// // // // //     final workflowStatus = '${row['workflow_status'] ?? ''}'.trim();
// // // // //     return workflowStatus.isNotEmpty ? workflowStatus : 'انتظار';
// // // // //   }

// // // // //   void _toast(String message) {
// // // // //     if (!mounted) return;
// // // // //     ScaffoldMessenger.of(context)
// // // // //         .showSnackBar(SnackBar(content: Text(message)));
// // // // //   }

// // // // //   Future<void> _load() async {
// // // // //     setState(() {
// // // // //       _loading = true;
// // // // //       _error = null;
// // // // //     });
// // // // //     try {
// // // // //       final res = await Future.wait([
// // // // //         db
// // // // //             .from('view8')
// // // // //             .select(
// // // // //               'Serial,SubID,ShippingDate,CustomerName,Items,Class,PalletsCount,balance,AcceptedForOperation,status,workflow_status,ActualOrder',
// // // // //             )
// // // // //             .order('ShippingDate'),
// // // // //         db.from('citrus_item_capacity').select().eq('active', true),
// // // // //         db.from('citrus_item_grade_yields').select(),
// // // // //         db
// // // // //             .from('citrus_plans')
// // // // //             .select()
// // // // //             .order('created_at', ascending: false)
// // // // //             .limit(50),
// // // // //         db
// // // // //             .from('citrus_planning_settings')
// // // // //             .select()
// // // // //             .eq('setting_id', true)
// // // // //             .maybeSingle(),
// // // // //         db.from('citrus_weekday_shifts').select(),
// // // // //         db
// // // // //             .from('citrus_daily_shifts')
// // // // //             .select()
// // // // //             .gte('work_date', _iso(_from))
// // // // //             .lte('work_date', _iso(_to)),
// // // // //       ]);

// // // // //       final viewRows = List<Map<String, dynamic>>.from(res[0] as List);
// // // // //       final orderIds = viewRows.map((r) => r['SubID']).where((v) => v != null).toSet().toList();
// // // // //       final adjustedRows = orderIds.isEmpty
// // // // //           ? <dynamic>[]
// // // // //           : await db.from('Planning_Orders')
// // // // //               .select('order_id, adjusted_shipping_date')
// // // // //               .inFilter('order_id', orderIds);
// // // // //       final adjustedDateById = <String, String>{};
// // // // //       for (final item in adjustedRows) {
// // // // //         final value = item['adjusted_shipping_date'];
// // // // //         if (value != null && '$value'.trim().isNotEmpty) {
// // // // //           adjustedDateById['${item['order_id']}'] = '$value'.substring(0, 10);
// // // // //         }
// // // // //       }
// // // // //       for (final row in viewRows) {
// // // // //         final isPlan = _orderStatus(row) == 'خطة';
// // // // //         final originalDate = '${row['ShippingDate'] ?? ''}';
// // // // //         final adjustedDate = adjustedDateById['${row['SubID']}'];
// // // // //         row['planning_shipping_date'] = (!isPlan && adjustedDate != null)
// // // // //             ? adjustedDate
// // // // //             : (originalDate.isEmpty ? null : originalDate.substring(0, 10));
// // // // //       }
// // // // //       final eligibleRows = viewRows.where((r) {
// // // // //         final status = _orderStatus(r);
// // // // //         final effectiveDate = DateTime.tryParse('${r['planning_shipping_date'] ?? ''}');
// // // // //         final inRange = effectiveDate != null &&
// // // // //             !effectiveDate.isBefore(DateTime(_from.year, _from.month, _from.day)) &&
// // // // //             !effectiveDate.isAfter(DateTime(_to.year, _to.month, _to.day));
// // // // //         return inRange && const {'خطة', 'انتظار', 'تحت التشغيل'}.contains(status);
// // // // //       }).toList();

// // // // //       // Reject a complete non-plan order when its total required-production
// // // // //       // balance is negative. Repeated view8 rows for the same item are counted
// // // // //       // once (maximum balance), matching the order-group pallet calculation.
// // // // //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// // // // //       for (final row in eligibleRows) {
// // // // //         orderGroups.putIfAbsent(_orderSelectionKey(row), () => []).add(row);
// // // // //       }
// // // // //       final rejectedOrderKeys = <String>{};
// // // // //       for (final entry in orderGroups.entries) {
// // // // //         final rows = entry.value;
// // // // //         if (rows.isEmpty || rows.every((r) => _orderStatus(r) == 'خطة')) {
// // // // //           continue;
// // // // //         }
// // // // //         final itemGroups = <String, List<Map<String, dynamic>>>{};
// // // // //         for (final row in rows) {
// // // // //           itemGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // //         }
// // // // //         final totalRequired = itemGroups.values.fold<double>(0, (sum, group) {
// // // // //           final values = group.map((r) => _n(r['balance']));
// // // // //           return sum + (values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b));
// // // // //         });
// // // // //         if (totalRequired < 0) rejectedOrderKeys.add(entry.key);
// // // // //       }
// // // // //       _displayOrders = eligibleRows
// // // // //           .where((r) => !rejectedOrderKeys.contains(_orderSelectionKey(r)))
// // // // //           .toList();

// // // // //       // Planning input is controlled by the user's row selections.
// // // // //       final availableKeys = _displayOrders.map(_orderSelectionKey).toSet();
// // // // //       _selectedOrderKeys.removeWhere((key) => !availableKeys.contains(key));
// // // // //       _orders = _selectedRows();
// // // // //       _items = List<Map<String, dynamic>>.from(res[1] as List);
// // // // //       _grades = List<Map<String, dynamic>>.from(res[2] as List);
// // // // //       // Seed missing item and Grade 1 master keys from the actual order rows.
// // // // //       // Existing capacities and percentages are never overwritten.
// // // // //       await _syncMasterKeysFromView8();
// // // // //       _plans = List<Map<String, dynamic>>.from(res[3] as List);
// // // // //       if (_plans.isNotEmpty) {
// // // // //         final latestId = '${_plans.first['plan_id']}';
// // // // //         if (_selectedPlanId == null ||
// // // // //             !_plans.any((p) => '${p['plan_id']}' == _selectedPlanId)) {
// // // // //           _selectedPlanId = latestId;
// // // // //         }
// // // // //         await _loadPlanDetails(_selectedPlanId!);
// // // // //       } else {
// // // // //         _selectedPlanId = null;
// // // // //         _selectedPlanSegments = [];
// // // // //       }
// // // // //       _weekdayShifts = List<Map<String, dynamic>>.from(res[5] as List);
// // // // //       _dailyShifts = List<Map<String, dynamic>>.from(res[6] as List);
// // // // //       final settings = res[4] as Map<String, dynamic>?;
// // // // //       if (settings != null) {
// // // // //         _changeover = (settings['changeover_minutes'] as num?)?.toInt() ?? 30;
// // // // //         _pickLead = (settings['pick_lead_days'] as num?)?.toInt() ?? 1;
// // // // //         _dailyOperatingHours = _n(settings['daily_operating_hours'] ?? 9);
// // // // //         _forwardPlanningDays =
// // // // //             (settings['forward_planning_days'] as num?)?.toInt() ?? 3;
// // // // //         _hangarCapacityRaw = _n(settings['hangar_capacity_raw_tons']);
// // // // //       }
// // // // //     } catch (e) {
// // // // //       _error =
// // // // //           'تعذر تحميل البيانات. تأكد من view8 وأسماء أعمدته وصلاحيات الجداول.\n$e';
// // // // //     } finally {
// // // // //       if (mounted) setState(() => _loading = false);
// // // // //     }
// // // // //   }

// // // // //   Future<void> _syncMasterKeysFromView8() async {
// // // // //     if (_displayOrders.isEmpty) return;

// // // // //     final itemRows = <String, Map<String, dynamic>>{};
// // // // //     final gradeRows = <String, Map<String, dynamic>>{};

// // // // //     for (final order in _displayOrders) {
// // // // //       final sourceValue = '${order['Items'] ?? ''}'.trim();
// // // // //       if (sourceValue.isEmpty) continue;
// // // // //       final existingItem = _item(sourceValue);
// // // // //       final sourceItem =
// // // // //           existingItem == null ? sourceValue : '${existingItem['item_code']}';

// // // // //       // Reuse an existing master item by code OR name; create only if absent.
// // // // //       if (existingItem == null)
// // // // //         itemRows.putIfAbsent(
// // // // //             sourceItem,
// // // // //             () => {
// // // // //                   'item_code': sourceItem,
// // // // //                   'item_name': sourceValue,
// // // // //                   'line1_raw_tph': 0,
// // // // //                   'line2_raw_tph': 0,
// // // // //                   'pallet_weight_kg': 0,
// // // // //                   'line1_efficiency_pct': 100,
// // // // //                   'line2_efficiency_pct': 100,
// // // // //                   'active': true,
// // // // //                   'notes':
// // // // //                       'Auto-created from view8; capacity requires configuration.',
// // // // //                 });

// // // // //       const grade = 'G1';
// // // // //       const gradeKeySuffix = '|G1';
// // // // //       final gradeKey = '$sourceItem$gradeKeySuffix';
// // // // //       gradeRows.putIfAbsent(
// // // // //           gradeKey,
// // // // //           () => {
// // // // //                 'item_code': sourceItem,
// // // // //                 'grade_code': grade,
// // // // //                 'grade_name': 'الدرجة الأولى',
// // // // //                 'yield_pct': 0,
// // // // //               });
// // // // //     }

// // // // //     if (itemRows.isNotEmpty) {
// // // // //       await db.from('citrus_item_capacity').upsert(
// // // // //             itemRows.values.toList(),
// // // // //             onConflict: 'item_code',
// // // // //             ignoreDuplicates: true,
// // // // //           );
// // // // //     }

// // // // //     if (gradeRows.isNotEmpty) {
// // // // //       await db.from('citrus_item_grade_yields').upsert(
// // // // //             gradeRows.values.toList(),
// // // // //             onConflict: 'item_code,grade_code',
// // // // //             ignoreDuplicates: true,
// // // // //           );
// // // // //     }

// // // // //     // Reload canonical master rows, including any pre-existing configured data.
// // // // //     final refreshed = await Future.wait([
// // // // //       db.from('citrus_item_capacity').select().eq('active', true),
// // // // //       db.from('citrus_item_grade_yields').select(),
// // // // //     ]);
// // // // //     _items = List<Map<String, dynamic>>.from(refreshed[0] as List);
// // // // //     _grades = List<Map<String, dynamic>>.from(refreshed[1] as List);
// // // // //   }

// // // // //   String _norm(String? value) =>
// // // // //       (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

// // // // //   Map<String, dynamic>? _item(String codeOrName) {
// // // // //     final key = _norm(codeOrName);
// // // // //     for (final x in _items) {
// // // // //       if (_norm('${x['item_code']}') == key ||
// // // // //           _norm('${x['item_name']}') == key) {
// // // // //         return x;
// // // // //       }
// // // // //     }
// // // // //     return null;
// // // // //   }

// // // // //   /// Resolve the order's Items value (which may be item_code OR item_name)
// // // // //   /// to the canonical master item_code used by all planning tables.
// // // // //   String _canonicalItemCode(dynamic orderItemValue) {
// // // // //     final item = _item('${orderItemValue ?? ''}');
// // // // //     return item == null
// // // // //         ? '${orderItemValue ?? ''}'.trim()
// // // // //         : '${item['item_code']}';
// // // // //   }

// // // // //   String _gradeCode(dynamic value) {
// // // // //     final raw = '${value ?? ''}'
// // // // //         .trim()
// // // // //         .toLowerCase()
// // // // //         .replaceAll('_', '')
// // // // //         .replaceAll('-', '')
// // // // //         .replaceAll(' ', '');
// // // // //     // Normalize the actual labels commonly returned by view8, e.g. class1.
// // // // //     if (raw == 'g1' ||
// // // // //         raw == '1' ||
// // // // //         raw == 'class1' ||
// // // // //         raw.contains('اول') ||
// // // // //         raw.contains('first')) return 'G1';
// // // // //     if (raw == 'g2' ||
// // // // //         raw == '2' ||
// // // // //         raw == 'class2' ||
// // // // //         raw.contains('ثان') ||
// // // // //         raw.contains('second')) return 'G2';
// // // // //     if (raw == 'g3' ||
// // // // //         raw == '3' ||
// // // // //         raw == 'class3' ||
// // // // //         raw.contains('ثال') ||
// // // // //         raw.contains('third')) return 'G3';
// // // // //     if (raw == 'reject' ||
// // // // //         raw == 'classreject' ||
// // // // //         raw.contains('رفض') ||
// // // // //         raw.contains('مرفوض')) return 'REJECT';
// // // // //     return raw.isEmpty ? 'G1' : raw;
// // // // //   }

// // // // //   double _gradePct(String itemCode, String gradeCode) {
// // // // //     for (final g in _grades) {
// // // // //       if ('${g['item_code']}' == itemCode && '${g['grade_code']}' == gradeCode)
// // // // //         return _n(g['yield_pct']);
// // // // //     }
// // // // //     return 0;
// // // // //   }

// // // // //   String _orderGroupKey(Map<String, dynamic> o) =>
// // // // //       '${o['SubID'] ?? o['Serial'] ?? ''}|${_canonicalItemCode(o['Items'])}';

// // // // //   // For weekly-plan orders use the order quantity. For all other statuses,
// // // // //   // use the remaining required-production balance (never the original order qty).
// // // // //   // Repeated view8 rows are counted once using the maximum value in the group.
// // // // //   double _groupPallets(List<Map<String, dynamic>> rows) {
// // // // //     if (rows.isEmpty) return 0;
// // // // //     final isPlan = rows.every((row) => _orderStatus(row) == 'خطة');
// // // // //     var maximum = double.negativeInfinity;
// // // // //     for (final row in rows) {
// // // // //       final value = isPlan ? _n(row['PalletsCount']) : _n(row['balance']);
// // // // //       if (value > maximum) maximum = value;
// // // // //     }
// // // // //     return maximum.isFinite ? maximum : 0;
// // // // //   }

// // // // //   double _orderGroupProductTons(List<Map<String, dynamic>> rows) {
// // // // //     if (rows.isEmpty) return 0;
// // // // //     final item = _item(_canonicalItemCode(rows.first['Items']));
// // // // //     final palletWeightKg = _n(item?['pallet_weight_kg']);
// // // // //     return _groupPallets(rows) * palletWeightKg / 1000;
// // // // //   }

// // // // //   double _orderGrade1Tons(Map<String, dynamic> order) {
// // // // //     final key = _orderGroupKey(order);
// // // // //     final rows = _orders
// // // // //         .where((row) =>
// // // // //             _orderGroupKey(row) == key && _gradeCode(row['Class']) == 'G1')
// // // // //         .toList();
// // // // //     return _orderGroupProductTons(rows.isEmpty ? [order] : rows);
// // // // //   }

// // // // //   /// Sum each distinct order group once, then convert G1 product tons to raw tons.
// // // // //   double _grade1DemandForRows(List<Map<String, dynamic>> rows) {
// // // // //     final groups = <String, List<Map<String, dynamic>>>{};
// // // // //     for (final row in rows.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // // // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // //     }
// // // // //     return groups.values
// // // // //         .fold<double>(0, (sum, group) => sum + _orderGroupProductTons(group));
// // // // //   }

// // // // //   double _rawNeedForOrder(List<Map<String, dynamic>> rows) {
// // // // //     if (rows.isEmpty) return 0;
// // // // //     final item = _canonicalItemCode(rows.first['Items']);
// // // // //     final grade1Yield = _gradePct(item, 'G1');
// // // // //     if (grade1Yield <= 0) return 0;
// // // // //     return _grade1DemandForRows(rows) / (grade1Yield / 100);
// // // // //   }

// // // // //   double _lineEfficiency(String itemCode, int line) {
// // // // //     final item = _item(itemCode);
// // // // //     if (item == null) return 0;
// // // // //     return line == 1
// // // // //         ? (_line1EffEdits[itemCode] ?? _n(item['line1_efficiency_pct']))
// // // // //         : (_line2EffEdits[itemCode] ?? _n(item['line2_efficiency_pct']));
// // // // //   }

// // // // //   double _effectiveCapacity(Map<String, dynamic> item) {
// // // // //     final code = '${item['item_code']}';
// // // // //     return _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100 +
// // // // //         _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// // // // //   }

// // // // //   int _minutesForDate(DateTime date) {
// // // // //     final key = _iso(date);
// // // // //     // A date-specific record can mark a day as non-working. Working-day
// // // // //     // duration itself is controlled by the manually entered daily hours.
// // // // //     for (final row in _dailyShifts) {
// // // // //       if ('${row['work_date']}'.substring(0, 10) == key &&
// // // // //           row['is_working_day'] != true) return 0;
// // // // //     }
// // // // //     final weekday = date.weekday % 7; // Sunday=0, Friday=5
// // // // //     for (final row in _weekdayShifts) {
// // // // //       if (_n(row['weekday']).toInt() == weekday &&
// // // // //           row['is_working_day'] != true) return 0;
// // // // //     }
// // // // //     return (_dailyOperatingHours * 60).round();
// // // // //   }

// // // // //   int _timeMinutes(String value) {
// // // // //     final parts = value.split(':');
// // // // //     if (parts.length < 2) return 0;
// // // // //     return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
// // // // //   }

// // // // //   DateTime _nextWorkDate(DateTime date) {
// // // // //     var next = date.add(const Duration(days: 1));
// // // // //     var guard = 0;
// // // // //     while (_minutesForDate(next) <= 0 && guard < 370) {
// // // // //       next = next.add(const Duration(days: 1));
// // // // //       guard++;
// // // // //     }
// // // // //     return next;
// // // // //   }

// // // // //   // ======================================================================
// // // // //   //  محرك الجدولة المحسّن — كله داخل هذا الـ State (بدون أي كلاس خارجي)
// // // // //   //
// // // // //   //  المرحلة 1 (قواعد يومية ذكية):
// // // // //   //   • الصنف الأول = الأقرب موعد شحن، وعند التساوي يُفضَّل استمرار آخر صنف.
// // // // //   //   • الصنف الثاني لا يُختار إلا إذا كان عاجلاً أو مكسبه ≥ ضعف وقت التغيير.
// // // // //   //   • ملء الهادر: لو بقي وقت يُقدَّم إنتاج أوردرات من نفس الصنف الجاري
// // // // //   //     (بدون تغيير صنف) بحد أقصى سعة الهنجر وعدد أيام تقديم محدد.
// // // // //   //   • فحص التأخير: كل مقطع يُقارن بموعد شحنه، والتأخير يظهر في التنبيه.
// // // // //   //   • الأيام تُبنى بـ DateTime(y, m, d+1) لتجنّب خطأ التوقيت الصيفي.
// // // // //   //
// // // // //   //  المرحلة 2 (بحث محلي):
// // // // //   //   • بعد بناء الخطة الجشعة، تُجرَّب بدائل (الصنف الأول/الثاني) لكل يوم،
// // // // //   //     وتُحتفظ النسخة الأفضل حسب الدرجة:
// // // // //   //       درجة = تأخير + غير مجدول + تقديم زائد + هادر داخلي + دقائق تغيير.
// // // // //   //
// // // // //   //  المرحلة 3 (حل رياضي MILP) تحتاج Solver خارجي، لذلك غير مضمّنة هنا؛
// // // // //   //  البحث المحلي أعلاه هو البديل الذي يعمل داخل التطبيق.
// // // // //   // ======================================================================
// // // // //   double _hangarCapacityRaw = 0; // طن خام — 0 تعني بدون حد
// // // // //   double _planLateRaw = 0; // خام مجدول بعد موعد الجاهزية (قبل الشحن بهامش الأمان)
// // // // //   double _planTrueLateRaw = 0; // خام مجدول بعد تاريخ الشحن نفسه
// // // // //   String _planSummary = ''; // ملخص التحسين لآخر خطة مقترحة

// // // // //   List<Map<String, dynamic>> _makeProposal() {
// // // // //     // ---------------- معاملات الضبط (عدّلها حسب واقع التشغيل) ----------------
// // // // //     const eps = 0.0001;
// // // // //     // لا تغيّر الصنف إلا إذا كان الإنتاج المكتسب ≥ هذا المعامل × وقت التغيير.
// // // // //     const secondItemMinGainFactor = 2.0;
// // // // //     // true = احسب تغيير صنف عند بداية اليوم إن اختلف عن آخر صنف أمس.
// // // // //     const chargeChangeoverAcrossDays = false;
// // // // //     // أقصى تقديم للإنتاج خارج نافذة _forwardPlanningDays (لملء الهادر).
// // // // //     // التخزين المبرّد غير محدود، فلا سقف عملياً (400 = كامل مدى الخطة).
// // // // //     const extraPullAheadDays = 400;
// // // // //     // هامش الأمان: يجب أن ينتهي الإنتاج قبل تاريخ الشحن بهذا العدد من الأيام
// // // // //     // (يُخزَّن في الثلاجات). 1 = يوم كامل احتياطي لمواجهة الأعطال.
// // // // //     const dueOffsetDays = 1;
// // // // //     const searchBudgetMs = 1500;
// // // // //     const maxSearchPasses = 4;
// // // // //     const latePenaltyPerTonDay = 1000.0;
// // // // //     const unplannedPenaltyPerTonDay = 1000.0;
// // // // //     // التأخير عن موعد الشحن الفعلي (وليس عن الهامش فقط) أخطر بكثير.
// // // // //     const trueLatePenaltyPerTonDay = 20000.0;
// // // // //     // الإنتاج المبكر مرغوب (تخزين مبرّد) فلا يُعاقَب عليه.
// // // // //     const earlyPenaltyPerTonDay = 0.0;

// // // // //     _planLateRaw = 0;
// // // // //     _planTrueLateRaw = 0;
// // // // //     _planSummary = '';

// // // // //     final d0 = DateTime(_from.year, _from.month, _from.day);
// // // // //     final lastDate = DateTime(_to.year, _to.month, _to.day);
// // // // //     int dayNum(DateTime d) => DateTime.utc(d.year, d.month, d.day)
// // // // //         .difference(DateTime.utc(d0.year, d0.month, d0.day))
// // // // //         .inDays;

// // // // //     // ---------------- أيام الخطة ----------------
// // // // //     final days = <DateTime>[];
// // // // //     for (var d = d0;
// // // // //         !d.isAfter(lastDate) && days.length < 400;
// // // // //         d = DateTime(d.year, d.month, d.day + 1)) {
// // // // //       days.add(d);
// // // // //     }
// // // // //     if (days.isEmpty) return [];
// // // // //     final dayMinutes = days.map(_minutesForDate).toList();

// // // // //     // ---------------- بناء الوظائف (وظيفة لكل أوردر/صنف) ----------------
// // // // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // // // //     for (final order in _orders) {
// // // // //       if (_gradeCode(order['Class']) != 'G1') continue;
// // // // //       grouped
// // // // //           .putIfAbsent(_canonicalItemCode(order['Items']), () => [])
// // // // //           .add(order);
// // // // //     }

// // // // //     final jCode = <String>[];
// // // // //     final jItem = <Map<String, dynamic>>[];
// // // // //     final jOrders = <List<Map<String, dynamic>>>[];
// // // // //     final jGroups = <Map<String, List<Map<String, dynamic>>>>[];
// // // // //     final jRawNeed = <double>[];
// // // // //     final jRem0 = <double>[];
// // // // //     final jDue = <int>[]; // رقم اليوم (0 = أول يوم في الخطة)
// // // // //     final jKey = <String>[];
// // // // //     final capacityOf = <String, double>{};

// // // // //     for (final entry in grouped.entries) {
// // // // //       final itemCode = entry.key;
// // // // //       final item = _item(itemCode);
// // // // //       if (item == null) continue;
// // // // //       final capacity = _effectiveCapacity(item);
// // // // //       if (capacity <= 0) continue;

// // // // //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// // // // //       for (final row in entry.value) {
// // // // //         orderGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // //       }

// // // // //       var totalRawNeed = 0.0;
// // // // //       final startIdx = jCode.length;
// // // // //       for (final group in orderGroups.values) {
// // // // //         final rawNeed = _rawNeedForOrder(group);
// // // // //         if (rawNeed <= 0) continue;
// // // // //         totalRawNeed += rawNeed;
// // // // //         final head = group.first;
// // // // //         final shipValue = head['planning_shipping_date'] ?? head['ShippingDate'];
// // // // //         final ship = DateTime.tryParse('$shipValue') ?? lastDate;
// // // // //         jCode.add(itemCode);
// // // // //         jItem.add(item);
// // // // //         jOrders.add(group);
// // // // //         jGroups.add(<String, List<Map<String, dynamic>>>{
// // // // //           _orderGroupKey(head): group,
// // // // //         });
// // // // //         jRawNeed.add(rawNeed);
// // // // //         jRem0.add(rawNeed);
// // // // //         jDue.add(dayNum(ship) - dueOffsetDays);
// // // // //         jKey.add('${head['SubID'] ?? head['Serial'] ?? ''}');
// // // // //       }

// // // // //       // تعديل الخام اليدوي لكل صنف (يُوزَّع نسبياً على أوردرات الصنف).
// // // // //       final adjustedTotal = (_rawEdits[itemCode] ?? totalRawNeed)
// // // // //           .clamp(0, totalRawNeed)
// // // // //           .toDouble();
// // // // //       final factor = totalRawNeed <= 0 ? 0.0 : adjustedTotal / totalRawNeed;
// // // // //       for (var j = startIdx; j < jCode.length; j++) {
// // // // //         jRem0[j] = jRawNeed[j] * factor;
// // // // //       }
// // // // //       capacityOf[itemCode] = capacity;
// // // // //     }
// // // // //     if (jCode.isEmpty) return [];

// // // // //     final jobsByItem = <String, List<int>>{};
// // // // //     for (var j = 0; j < jCode.length; j++) {
// // // // //       jobsByItem.putIfAbsent(jCode[j], () => []).add(j);
// // // // //     }
// // // // //     for (final list in jobsByItem.values) {
// // // // //       list.sort((a, b) {
// // // // //         final c = jDue[a].compareTo(jDue[b]);
// // // // //         return c != 0 ? c : jKey[a].compareTo(jKey[b]);
// // // // //       });
// // // // //     }
// // // // //     final itemCodes = jobsByItem.keys.toList()..sort();
// // // // //     final minDueAll = <String, int>{
// // // // //       for (final c in itemCodes) c: jDue[jobsByItem[c]!.first],
// // // // //     };
// // // // //     // التخزين غير محدود: لا سقف على الخام المقدَّم إنتاجه (سعة الهنجر مُتجاهلة).
// // // // //     const pullCap = double.infinity;

// // // // //     // ====================== المحاكي: يبني خطة كاملة ويقيّمها ======================
// // // // //     // overrides: رقم اليوم -> [الصنف الأول] أو [الأول, الثاني]
// // // // //     // record=false أثناء البحث (أسرع)، وtrue عند بناء الخطة النهائية.
// // // // //     Map<String, dynamic> simulate(Map<int, List<String>> overrides,
// // // // //         {bool record = false}) {
// // // // //       final rem = List<double>.from(jRem0);
// // // // //       final segs = <Map<String, dynamic>>[];
// // // // //       final idleByDay =
// // // // //           List<double>.generate(days.length, (i) => dayMinutes[i].toDouble());
// // // // //       var seq = 1;
// // // // //       var latePen = 0.0;
// // // // //       var lateRaw = 0.0;
// // // // //       var trueLatePen = 0.0;
// // // // //       var trueLateRaw = 0.0;
// // // // //       var earlyPen = 0.0;
// // // // //       var changeoverMin = 0.0;
// // // // //       var firstProdDay = -1;
// // // // //       var lastProdDay = -1;
// // // // //       String? prevLast;
// // // // //       var minutesLeft = 0.0;
// // // // //       String? lastToday;
// // // // //       var producedToday = false;

// // // // //       bool hasDemand(String code, int limit) {
// // // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // // //           if (jDue[j] > limit) break;
// // // // //           if (rem[j] > eps) return true;
// // // // //         }
// // // // //         return false;
// // // // //       }

// // // // //       double demandMinutes(String code, int limit) {
// // // // //         final cap = capacityOf[code] ?? 0;
// // // // //         if (cap <= 0) return 0;
// // // // //         var sum = 0.0;
// // // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // // //           if (jDue[j] > limit) break;
// // // // //           if (rem[j] > eps) sum += rem[j] / cap * 60.0;
// // // // //         }
// // // // //         return sum;
// // // // //       }

// // // // //       int earliestDue(String code, int limit) {
// // // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // // //           if (jDue[j] > limit) break;
// // // // //           if (rem[j] > eps) return jDue[j];
// // // // //         }
// // // // //         return 1 << 30;
// // // // //       }

// // // // //       // أفضلية الوظيفة a على b: أقرب موعد، ثم استمرار آخر صنف، ثم الكود.
// // // // //       bool better(int a, int b) {
// // // // //         if (jDue[a] != jDue[b]) return jDue[a] < jDue[b];
// // // // //         final pa = jCode[a] == prevLast;
// // // // //         final pb = jCode[b] == prevLast;
// // // // //         if (pa != pb) return pa;
// // // // //         final c = jCode[a].compareTo(jCode[b]);
// // // // //         if (c != 0) return c < 0;
// // // // //         return jKey[a].compareTo(jKey[b]) < 0;
// // // // //       }

// // // // //       // يشغّل أوردرات صنف بترتيب الاستحقاق حتى نفاد الوقت/الطلب/السقف.
// // // // //       double runItem(
// // // // //           int di, String code, int limit, int chBefore, double rawCap) {
// // // // //         final cap = capacityOf[code] ?? 0;
// // // // //         if (cap <= 0) return 0;
// // // // //         var produced = 0.0;
// // // // //         var firstSeg = true;
// // // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // // //           if (minutesLeft <= eps || produced >= rawCap - eps) break;
// // // // //           if (jDue[j] > limit) break;
// // // // //           if (rem[j] <= eps) continue;
// // // // //           final availRaw = cap * minutesLeft / 60.0;
// // // // //           var seg = rem[j] < availRaw ? rem[j] : availRaw;
// // // // //           if (seg > rawCap - produced) seg = rawCap - produced;
// // // // //           if (seg <= eps) continue;
// // // // //           final hours = seg / cap;

// // // // //           final lateDays = di - jDue[j];
// // // // //           final shipLate = di - (jDue[j] + dueOffsetDays);
// // // // //           if (shipLate > 0) {
// // // // //             trueLatePen += seg * shipLate;
// // // // //             trueLateRaw += seg;
// // // // //           }
// // // // //           if (lateDays > 0) {
// // // // //             latePen += seg * lateDays;
// // // // //             lateRaw += seg;
// // // // //           } else {
// // // // //             final ahead = -lateDays - _forwardPlanningDays;
// // // // //             if (ahead > 0) earlyPen += seg * ahead;
// // // // //           }

// // // // //           if (record) {
// // // // //             segs.add({
// // // // //               'date': _iso(days[di]),
// // // // //               'sequence': seq++,
// // // // //               'item': jItem[j],
// // // // //               'item_code': code,
// // // // //               'orders': jOrders[j],
// // // // //               'order_groups': jGroups[j],
// // // // //               'raw_need': jRawNeed[j],
// // // // //               'raw': seg,
// // // // //               'hours': hours,
// // // // //               'capacity': cap,
// // // // //               'shortage': 0.0,
// // // // //               'changeover_before_minutes': firstSeg ? chBefore : 0,
// // // // //               'due_day_offset': lateDays, // موجب = متأخر
// // // // //             });
// // // // //           }
// // // // //           rem[j] -= seg;
// // // // //           if (rem[j] < eps) rem[j] = 0;
// // // // //           minutesLeft -= hours * 60.0;
// // // // //           if (minutesLeft < eps) minutesLeft = 0;
// // // // //           produced += seg;
// // // // //           firstSeg = false;
// // // // //           lastToday = code;
// // // // //           producedToday = true;
// // // // //         }
// // // // //         return produced;
// // // // //       }

// // // // //       for (var di = 0; di < days.length; di++) {
// // // // //         if (dayMinutes[di] <= 0) continue;
// // // // //         minutesLeft = dayMinutes[di].toDouble();
// // // // //         lastToday = null;
// // // // //         producedToday = false;
// // // // //         final windowIdx = di + _forwardPlanningDays;
// // // // //         final pullIdx = windowIdx + extraPullAheadDays;

// // // // //         // ---- اختيار الصنف الأول ----
// // // // //         String? first;
// // // // //         String? overrideSecond;
// // // // //         var usedOverride = false;
// // // // //         final ov = overrides[di];
// // // // //         if (ov != null && ov.isNotEmpty && hasDemand(ov[0], pullIdx)) {
// // // // //           first = ov[0];
// // // // //           overrideSecond = ov.length > 1 && ov[1] != ov[0] ? ov[1] : null;
// // // // //           usedOverride = true;
// // // // //         }
// // // // //         if (first == null) {
// // // // //           var bestJob = -1;
// // // // //           for (final limit in [windowIdx, pullIdx]) {
// // // // //             for (var j = 0; j < jCode.length; j++) {
// // // // //               if (rem[j] <= eps || jDue[j] > limit) continue;
// // // // //               if (bestJob < 0 || better(j, bestJob)) bestJob = j;
// // // // //             }
// // // // //             if (bestJob >= 0) break;
// // // // //           }
// // // // //           if (bestJob < 0) continue; // لا طلب متاح اليوم
// // // // //           first = jCode[bestJob];
// // // // //         }

// // // // //         // ---- (1) الصنف الأول ----
// // // // //         var startCh = 0;
// // // // //         if (chargeChangeoverAcrossDays &&
// // // // //             prevLast != null &&
// // // // //             prevLast != first &&
// // // // //             minutesLeft > _changeover + eps) {
// // // // //           startCh = _changeover;
// // // // //           minutesLeft -= startCh;
// // // // //           changeoverMin += startCh;
// // // // //         }
// // // // //         final inWindow = hasDemand(first, windowIdx);
// // // // //         runItem(di, first, inWindow ? windowIdx : pullIdx, startCh,
// // // // //             inWindow ? double.infinity : pullCap);

// // // // //         // ---- (2) الصنف الثاني (واحد فقط، وبعد تغيير واحد) ----
// // // // //         if (minutesLeft > eps && lastToday != null) {
// // // // //           final running = lastToday!;
// // // // //           final usable = minutesLeft - _changeover;
// // // // //           String? sec;
// // // // //           var secLimit = windowIdx;
// // // // //           if (usedOverride) {
// // // // //             if (overrideSecond != null && overrideSecond != running) {
// // // // //               if (hasDemand(overrideSecond, windowIdx)) {
// // // // //                 sec = overrideSecond;
// // // // //               } else if (hasDemand(overrideSecond, pullIdx)) {
// // // // //                 sec = overrideSecond;
// // // // //                 secLimit = pullIdx;
// // // // //               }
// // // // //               if (usable <= eps) sec = null;
// // // // //             }
// // // // //           } else if (usable > eps) {
// // // // //             var bDue = 0;
// // // // //             var bGain = 0.0;
// // // // //             for (final c in itemCodes) {
// // // // //               if (c == running || !hasDemand(c, windowIdx)) continue;
// // // // //               final dem = demandMinutes(c, windowIdx);
// // // // //               final gain = dem < usable ? dem : usable;
// // // // //               final due = earliestDue(c, windowIdx);
// // // // //               final ok =
// // // // //                   due <= di || gain >= secondItemMinGainFactor * _changeover;
// // // // //               if (!ok) continue;
// // // // //               if (sec == null ||
// // // // //                   due < bDue ||
// // // // //                   (due == bDue && gain > bGain + eps)) {
// // // // //                 sec = c;
// // // // //                 bDue = due;
// // // // //                 bGain = gain;
// // // // //               }
// // // // //             }
// // // // //           }
// // // // //           if (sec != null) {
// // // // //             minutesLeft -= _changeover;
// // // // //             changeoverMin += _changeover;
// // // // //             runItem(di, sec, secLimit, _changeover,
// // // // //                 secLimit == windowIdx ? double.infinity : pullCap);
// // // // //           }
// // // // //         }

// // // // //         // ---- (3) ملء الهادر بتقديم أوردرات من نفس الصنف الجاري ----
// // // // //         if (minutesLeft > eps && lastToday != null) {
// // // // //           runItem(di, lastToday!, pullIdx, 0, pullCap);
// // // // //         }

// // // // //         if (producedToday) {
// // // // //           idleByDay[di] = minutesLeft;
// // // // //           if (firstProdDay < 0) firstProdDay = di;
// // // // //           lastProdDay = di;
// // // // //           prevLast = lastToday;
// // // // //         }
// // // // //       }

// // // // //       // ---- التقييم ----
// // // // //       var idleMin = 0.0; // الهادر الداخلي فقط (بين أول وآخر يوم إنتاج)
// // // // //       if (firstProdDay >= 0) {
// // // // //         for (var d = firstProdDay; d <= lastProdDay; d++) {
// // // // //           if (dayMinutes[d] > 0) idleMin += idleByDay[d];
// // // // //         }
// // // // //       }
// // // // //       var unplannedRaw = 0.0;
// // // // //       var unplannedPen = 0.0;
// // // // //       for (var j = 0; j < rem.length; j++) {
// // // // //         if (rem[j] > eps) {
// // // // //           unplannedRaw += rem[j];
// // // // //           final dl = days.length - jDue[j];
// // // // //           unplannedPen += rem[j] * (dl < 1 ? 1 : dl);
// // // // //         }
// // // // //       }
// // // // //       final score = trueLatePen * trueLatePenaltyPerTonDay +
// // // // //           latePen * latePenaltyPerTonDay +
// // // // //           unplannedPen * unplannedPenaltyPerTonDay +
// // // // //           earlyPen * earlyPenaltyPerTonDay +
// // // // //           idleMin +
// // // // //           changeoverMin;
// // // // //       return <String, dynamic>{
// // // // //         'score': score,
// // // // //         'segs': segs,
// // // // //         'lateRaw': lateRaw,
// // // // //         'trueLateRaw': trueLateRaw,
// // // // //         'unplannedRaw': unplannedRaw,
// // // // //         'idleMin': idleMin,
// // // // //         'changeoverMin': changeoverMin,
// // // // //       };
// // // // //     }

// // // // //     // ====================== البحث المحلي ======================
// // // // //     final baseline = simulate(<int, List<String>>{});
// // // // //     var best = baseline;
// // // // //     var bestOv = <int, List<String>>{};
// // // // //     final sw = Stopwatch()..start();
// // // // //     var improved = true;
// // // // //     var pass = 0;
// // // // //     while (improved &&
// // // // //         pass < maxSearchPasses &&
// // // // //         sw.elapsedMilliseconds < searchBudgetMs) {
// // // // //       improved = false;
// // // // //       pass++;
// // // // //       for (var di = 0; di < days.length; di++) {
// // // // //         if (dayMinutes[di] <= 0) continue;
// // // // //         if (sw.elapsedMilliseconds >= searchBudgetMs) break;
// // // // //         final limit = di + _forwardPlanningDays + extraPullAheadDays;
// // // // //         final relevant = itemCodes.where((c) => minDueAll[c]! <= limit).toList()
// // // // //           ..sort((a, b) => minDueAll[a]!.compareTo(minDueAll[b]!));
// // // // //         final top = relevant.length > 8 ? relevant.sublist(0, 8) : relevant;
// // // // //         final alts = <List<String>?>[null];
// // // // //         for (final a in top) {
// // // // //           alts.add([a]);
// // // // //           for (final b in top) {
// // // // //             if (b != a) alts.add([a, b]);
// // // // //           }
// // // // //         }
// // // // //         for (final alt in alts) {
// // // // //           final trial = Map<int, List<String>>.from(bestOv);
// // // // //           if (alt == null) {
// // // // //             if (!trial.containsKey(di)) continue;
// // // // //             trial.remove(di);
// // // // //           } else {
// // // // //             trial[di] = alt;
// // // // //           }
// // // // //           final r = simulate(trial);
// // // // //           if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
// // // // //             best = r;
// // // // //             bestOv = trial;
// // // // //             improved = true;
// // // // //           }
// // // // //         }
// // // // //       }
// // // // //     }

// // // // //     // ====================== الخطة النهائية ======================
// // // // //     final finalRes = simulate(bestOv, record: true);
// // // // //     _planLateRaw = finalRes['lateRaw'] as double;
// // // // //     _planTrueLateRaw = finalRes['trueLateRaw'] as double;
// // // // //     String hrs(double minutes) => (minutes / 60.0).toStringAsFixed(1);
// // // // //     final wasteBefore =
// // // // //         (baseline['idleMin'] as double) + (baseline['changeoverMin'] as double);
// // // // //     final wasteAfter = (finalRes['idleMin'] as double) +
// // // // //         (finalRes['changeoverMin'] as double);
// // // // //     _planSummary = 'الهادر + تغيير الصنف: ${hrs(wasteAfter)} ساعة '
// // // // //         '(قبل البحث المحلي: ${hrs(wasteBefore)} ساعة)';
// // // // //     return finalRes['segs'] as List<Map<String, dynamic>>;
// // // // //   }

// // // // //   double _selectedRawDemand() {
// // // // //     final groups = <String, List<Map<String, dynamic>>>{};
// // // // //     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // // // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // //     }
// // // // //     return groups.values.fold<double>(0, (sum, group) => sum + _rawNeedForOrder(group));
// // // // //   }

// // // // //   Future<void> _createPlan() async {
// // // // //     _orders = _selectedRows();
// // // // //     if (_orders.isEmpty) {
// // // // //       _toast('لا توجد أوردرات مقبولة في الفترة المحددة.');
// // // // //       return;
// // // // //     }
// // // // //     final issues = <String, int>{};
// // // // //     final grade1Orders =
// // // // //         _orders.where((o) => _gradeCode(o['Class']) == 'G1').toList();
// // // // //     if (grade1Orders.isEmpty) {
// // // // //       _toast('لا توجد أوردرات للدرجة الأولى G1 في الفترة المحددة.');
// // // // //       return;
// // // // //     }
// // // // //     for (final o in grade1Orders) {
// // // // //       final code = _canonicalItemCode(o['Items']);
// // // // //       if (_item(code) == null) {
// // // // //         issues['الصنف غير معرف: $code'] =
// // // // //             (issues['الصنف غير معرف: $code'] ?? 0) + 1;
// // // // //       } else if (_effectiveCapacity(_item(code)!) <= 0) {
// // // // //         issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] =
// // // // //             (issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] ?? 0) + 1;
// // // // //       } else if (_gradePct(code, 'G1') <= 0) {
// // // // //         issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] =
// // // // //             (issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] ??
// // // // //                     0) +
// // // // //                 1;
// // // // //       } else if (_n(_item(code)?['pallet_weight_kg']) <= 0 ||
// // // // //           _groupPallets([o]) <= 0) {
// // // // //         issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] =
// // // // //             (issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] ??
// // // // //                     0) +
// // // // //                 1;
// // // // //       }
// // // // //     }
// // // // //     if (issues.isNotEmpty) {
// // // // //       final details =
// // // // //           issues.entries.map((e) => '• ${e.key}: ${e.value} صف').join('\n');
// // // // //       await showDialog<void>(
// // // // //         context: context,
// // // // //         builder: (ctx) => AlertDialog(
// // // // //           title: const Text('لا يمكن إنشاء الخطة — بيانات ناقصة'),
// // // // //           content: SingleChildScrollView(child: Text(details)),
// // // // //           actions: [
// // // // //             TextButton(
// // // // //                 onPressed: () => Navigator.pop(ctx),
// // // // //                 child: const Text('إغلاق')),
// // // // //           ],
// // // // //         ),
// // // // //       );
// // // // //       return;
// // // // //     }

// // // // //     final proposal = _makeProposal();
// // // // //     if (proposal.isEmpty) {
// // // // //       _toast('لا توجد طاقة معرفة أو كميات قابلة للتخطيط.');
// // // // //       return;
// // // // //     }

// // // // //     final requiredRaw = _selectedRawDemand();
// // // // //     final plannedRaw = proposal.fold<double>(0, (sum, s) => sum + _n(s['raw']));
// // // // //     final unplannedRaw = (requiredRaw - plannedRaw).clamp(0, double.infinity);
// // // // //     if (unplannedRaw > 0.05 || _planLateRaw > 0.05) {
// // // // //       final proceed = await showDialog<bool>(
// // // // //         context: context,
// // // // //         builder: (ctx) => AlertDialog(
// // // // //           title: const Text('تنبيه على الخطة المقترحة'),
// // // // //           content: Text(
// // // // //             'الخام المطلوب: ${_fmt(requiredRaw)} طن\n'
// // // // //             'الخام المجدول: ${_fmt(plannedRaw)} طن\n'
// // // // //             'الخام غير المجدول: ${_fmt(unplannedRaw)} طن\n'
// // // // //             'الخام المجدول بعد الموعد المطلوب (قبل الشحن بيوم): ${_fmt(_planLateRaw)} طن\n'
// // // // //             'منه متأخر عن تاريخ الشحن نفسه: ${_fmt(_planTrueLateRaw)} طن\n\n'
// // // // //             '$_planSummary\n\n'
// // // // //             'قد يكون السبب محدودية ساعات التشغيل أو الطاقة أو مدة تغيير الأصناف أو عدد أيام الخطة. هل تريد حفظ الخطة المتاحة؟'),
// // // // //           actions: [
// // // // //             TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('مراجعة الخطة')),
// // // // //             FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ الخطة المتاحة')),
// // // // //           ],
// // // // //         ),
// // // // //       );
// // // // //       if (proceed != true) return;
// // // // //     }

// // // // //     setState(() => _saving = true);
// // // // //     try {
// // // // //       final p = await db
// // // // //           .from('citrus_plans')
// // // // //           .insert({
// // // // //             'plan_name': _planName.text.trim().isEmpty
// // // // //                 ? 'خطة تشغيل'
// // // // //                 : _planName.text.trim(),
// // // // //             'date_from': _iso(_from),
// // // // //             'date_to': _iso(_to),
// // // // //             'status': 'proposed',
// // // // //             'planning_mode': 'shipping_date',
// // // // //           })
// // // // //           .select()
// // // // //           .single();
// // // // //       final planId = p['plan_id'];

// // // // //       final settings = await db
// // // // //           .from('citrus_planning_settings')
// // // // //           .select()
// // // // //           .eq('setting_id', true)
// // // // //           .single();
// // // // //       final weekdays = await db.from('citrus_weekday_shifts').select();
// // // // //       final daily = await db
// // // // //           .from('citrus_daily_shifts')
// // // // //           .select()
// // // // //           .gte('work_date', _iso(_from))
// // // // //           .lte('work_date', _iso(_to));
// // // // //       await db.from('citrus_plan_settings_snapshot').insert({
// // // // //         'plan_id': planId,
// // // // //         'changeover_minutes': settings['changeover_minutes'],
// // // // //         'pick_lead_days': settings['pick_lead_days'],
// // // // //         'forward_planning_days': _forwardPlanningDays,
// // // // //         'daily_operating_hours':
// // // // //             settings['daily_operating_hours'] ?? _dailyOperatingHours,
// // // // //         'hangar_capacity_raw_tons': settings['hangar_capacity_raw_tons'],
// // // // //         'weekday_shifts': weekdays,
// // // // //         'daily_shifts': daily,
// // // // //       });

// // // // //       for (final item in _items) {
// // // // //         final code = '${item['item_code']}';
// // // // //         final gradeRows = _grades
// // // // //             .where((g) =>
// // // // //                 '${g['item_code']}' == code && '${g['grade_code']}' == 'G1')
// // // // //             .toList();
// // // // //         await db.from('citrus_plan_item_snapshots').insert({
// // // // //           'plan_id': planId,
// // // // //           'item_code': code,
// // // // //           'item_name': item['item_name'],
// // // // //           'line1_raw_tph': item['line1_raw_tph'],
// // // // //           'line2_raw_tph': item['line2_raw_tph'],
// // // // //           'pallet_weight_kg': item['pallet_weight_kg'],
// // // // //           'line1_efficiency_pct': _lineEfficiency(code, 1),
// // // // //           'line2_efficiency_pct': _lineEfficiency(code, 2),
// // // // //           'grade_yields': gradeRows,
// // // // //           'size_yields': <Map<String, dynamic>>[],
// // // // //         });
// // // // //       }

// // // // //       for (final s in proposal) {
// // // // //         final item = s['item'] as Map<String, dynamic>;
// // // // //         final raw = _n(s['raw']);
// // // // //         final code = '${s['item_code']}';
// // // // //         final g1 = _gradePct(code, 'G1');
// // // // //         final segment = await db
// // // // //             .from('citrus_plan_segments')
// // // // //             .insert({
// // // // //               'plan_id': planId,
// // // // //               'work_date': s['date'],
// // // // //               'sequence_no': s['sequence'],
// // // // //               'item_code': code,
// // // // //               'planned_raw_tons': raw,
// // // // //               'projected_grade1_tons': raw * g1 / 100,
// // // // //               'projected_grade2_tons': 0,
// // // // //               'projected_grade3_tons': 0,
// // // // //               'projected_reject_tons': 0,
// // // // //               'changeover_before_minutes': s['changeover_before_minutes'] ?? 0,
// // // // //             })
// // // // //             .select()
// // // // //             .single();

// // // // //         final sid = segment['segment_id'];
// // // // //         final r1 = _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100;
// // // // //         final r2 = _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// // // // //         final total = r1 + r2;
// // // // //         await db.from('citrus_plan_segment_lines').insert([
// // // // //           {
// // // // //             'segment_id': sid,
// // // // //             'line_no': 1,
// // // // //             'is_running': r1 > 0,
// // // // //             'raw_tph': item['line1_raw_tph'],
// // // // //             'efficiency_pct': _lineEfficiency(code, 1),
// // // // //             'planned_raw_tons': total == 0 ? 0 : raw * r1 / total
// // // // //           },
// // // // //           {
// // // // //             'segment_id': sid,
// // // // //             'line_no': 2,
// // // // //             'is_running': r2 > 0,
// // // // //             'raw_tph': item['line2_raw_tph'],
// // // // //             'efficiency_pct': _lineEfficiency(code, 2),
// // // // //             'planned_raw_tons': total == 0 ? 0 : raw * r2 / total
// // // // //           },
// // // // //         ]);

// // // // //         final groups =
// // // // //             s['order_groups'] as Map<String, List<Map<String, dynamic>>>;
// // // // //         final segmentShare =
// // // // //             _n(s['raw_need']) <= 0 ? 0.0 : raw / _n(s['raw_need']);
// // // // //         for (final group in groups.values) {
// // // // //           if (group.isEmpty) continue;
// // // // //           final o = group.first;
// // // // //           final pallets = _groupPallets(group);
// // // // //           final product = _orderGroupProductTons(group);
// // // // //           final allocatedProduct = product * segmentShare;
// // // // //           final allocatedRaw = g1 <= 0 ? 0.0 : allocatedProduct / (g1 / 100);
// // // // //           await db.from('citrus_plan_order_allocations').insert({
// // // // //             'segment_id': sid,
// // // // //             'source_sub_id': o['SubID'],
// // // // //             'source_serial': o['Serial'],
// // // // //             'customer_name': o['CustomerName'],
// // // // //             'shipping_date': (o['planning_shipping_date'] ?? o['ShippingDate']) == null
// // // // //                 ? null
// // // // //                 : '${o['planning_shipping_date'] ?? o['ShippingDate']}'.substring(0, 10),
// // // // //             'item_code': code,
// // // // //             'grade_code': 'G1',
// // // // //             'pack_code': null,
// // // // //             'size_code': null,
// // // // //             'required_pallets': pallets * segmentShare,
// // // // //             'required_product_tons': allocatedProduct,
// // // // //             'allocated_product_tons': allocatedProduct,
// // // // //             'allocated_raw_tons': allocatedRaw,
// // // // //             'priority': 2,
// // // // //             'source_snapshot': {
// // // // //               'rows': group,
// // // // //               'pallets': pallets,
// // // // //               'pallet_weight_kg': _n(item['pallet_weight_kg'])
// // // // //             },
// // // // //           });
// // // // //         }
// // // // //       }
// // // // //       await _load();
// // // // //       await _loadPlanDetails('$planId', openPreview: true);
// // // // //       _toast('تم إنشاء الخطة وحفظ تفاصيلها والأوردرات المختارة.\n$_planSummary');
// // // // //     } catch (e) {
// // // // //       _toast('حدث خطأ أثناء إنشاء الخطة: $e');
// // // // //     } finally {
// // // // //       if (mounted) setState(() => _saving = false);
// // // // //     }
// // // // //   }

// // // // //   Future<void> _approve(String id) async {
// // // // //     try {
// // // // //       await db.rpc('citrus_approve_plan', params: {'p_plan_id': id});
// // // // //       await _load();
// // // // //       _toast('تم اعتماد الخطة.');
// // // // //     } catch (e) {
// // // // //       _toast('تعذر اعتماد الخطة: $e');
// // // // //     }
// // // // //   }

// // // // //   Future<double?> _numberDialog(String title, String value) async {
// // // // //     final c = TextEditingController(text: value);
// // // // //     return showDialog<double>(
// // // // //       context: context,
// // // // //       builder: (ctx) => AlertDialog(
// // // // //         title: Text(title),
// // // // //         content: TextField(
// // // // //             controller: c,
// // // // //             keyboardType: const TextInputType.numberWithOptions(decimal: true),
// // // // //             decoration: const InputDecoration(border: OutlineInputBorder())),
// // // // //         actions: [
// // // // //           TextButton(
// // // // //               onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
// // // // //           FilledButton(
// // // // //               onPressed: () => Navigator.pop(ctx, double.tryParse(c.text)),
// // // // //               child: const Text('حفظ')),
// // // // //         ],
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   Future<void> _editItem(Map<String, dynamic> item) async {
// // // // //     final code = '${item['item_code']}';
// // // // //     final c1 = TextEditingController(text: '${item['line1_raw_tph']}');
// // // // //     final c2 = TextEditingController(text: '${item['line2_raw_tph']}');
// // // // //     final e1 = TextEditingController(text: '${item['line1_efficiency_pct']}');
// // // // //     final e2 = TextEditingController(text: '${item['line2_efficiency_pct']}');
// // // // //     final palletWeight =
// // // // //         TextEditingController(text: '${item['pallet_weight_kg'] ?? 0}');
// // // // //     final ok = await showDialog<bool>(
// // // // //       context: context,
// // // // //       builder: (ctx) => AlertDialog(
// // // // //         title: Text('طاقة ${item['item_name']} — طن خام/ساعة'),
// // // // //         content: SingleChildScrollView(
// // // // //             child: Column(mainAxisSize: MainAxisSize.min, children: [
// // // // //           TextField(
// // // // //               controller: c1,
// // // // //               keyboardType: TextInputType.number,
// // // // //               decoration: const InputDecoration(labelText: 'طاقة الخط الأول')),
// // // // //           TextField(
// // // // //               controller: e1,
// // // // //               keyboardType: TextInputType.number,
// // // // //               decoration:
// // // // //                   const InputDecoration(labelText: 'كفاءة الخط الأول %')),
// // // // //           TextField(
// // // // //               controller: c2,
// // // // //               keyboardType: TextInputType.number,
// // // // //               decoration: const InputDecoration(labelText: 'طاقة الخط الثاني')),
// // // // //           TextField(
// // // // //               controller: e2,
// // // // //               keyboardType: TextInputType.number,
// // // // //               decoration:
// // // // //                   const InputDecoration(labelText: 'كفاءة الخط الثاني %')),
// // // // //           TextField(
// // // // //               controller: palletWeight,
// // // // //               keyboardType:
// // // // //                   const TextInputType.numberWithOptions(decimal: true),
// // // // //               decoration:
// // // // //                   const InputDecoration(labelText: 'وزن البالتة بالكيلو جرام')),
// // // // //         ])),
// // // // //         actions: [
// // // // //           TextButton(
// // // // //               onPressed: () => Navigator.pop(ctx, false),
// // // // //               child: const Text('إلغاء')),
// // // // //           FilledButton(
// // // // //               onPressed: () => Navigator.pop(ctx, true),
// // // // //               child: const Text('حفظ')),
// // // // //         ],
// // // // //       ),
// // // // //     );
// // // // //     if (ok != true) return;
// // // // //     try {
// // // // //       if (double.tryParse(palletWeight.text) == null ||
// // // // //           double.parse(palletWeight.text) <= 0) {
// // // // //         _toast('يجب إدخال وزن بالتة أكبر من صفر.');
// // // // //         return;
// // // // //       }
// // // // //       await db.from('citrus_item_capacity').update({
// // // // //         'line1_raw_tph': double.parse(c1.text),
// // // // //         'line1_efficiency_pct': double.parse(e1.text),
// // // // //         'line2_raw_tph': double.parse(c2.text),
// // // // //         'line2_efficiency_pct': double.parse(e2.text),
// // // // //         'pallet_weight_kg': double.parse(palletWeight.text),
// // // // //       }).eq('item_code', code);
// // // // //       await _load();
// // // // //     } catch (e) {
// // // // //       _toast('تعذر حفظ الطاقة: $e');
// // // // //     }
// // // // //   }

// // // // //   Future<void> _editGrade1Yield(Map<String, dynamic> item) async {
// // // // //     final code = '${item['item_code']}';
// // // // //     final current = _gradePct(code, 'G1');
// // // // //     final value = await _numberDialog(
// // // // //       'نسبة الدرجة الأولى للصنف ${item['item_name']} (%)',
// // // // //       current.toString(),
// // // // //     );
// // // // //     if (value == null) return;
// // // // //     if (value <= 0 || value > 100) {
// // // // //       _toast('يجب أن تكون نسبة الدرجة الأولى أكبر من صفر ولا تتجاوز 100%.');
// // // // //       return;
// // // // //     }
// // // // //     try {
// // // // //       await db.from('citrus_item_grade_yields').upsert({
// // // // //         'item_code': code,
// // // // //         'grade_code': 'G1',
// // // // //         'grade_name': 'الدرجة الأولى',
// // // // //         'yield_pct': value,
// // // // //       }, onConflict: 'item_code,grade_code');
// // // // //       await _load();
// // // // //     } catch (e) {
// // // // //       _toast('تعذر حفظ نسبة الدرجة الأولى: $e');
// // // // //     }
// // // // //   }

// // // // //   Future<void> _datePick(bool isFrom) async {
// // // // //     final picked = await showDatePicker(
// // // // //         context: context,
// // // // //         initialDate: isFrom ? _from : _to,
// // // // //         firstDate: DateTime(2020),
// // // // //         lastDate: DateTime(2035));
// // // // //     if (picked == null) return;
// // // // //     setState(() {
// // // // //       if (isFrom) {
// // // // //         _from = picked;
// // // // //         if (_to.isBefore(_from)) _to = _from;
// // // // //       } else {
// // // // //         _to = picked;
// // // // //         if (_to.isBefore(_from)) _from = _to;
// // // // //       }
// // // // //     });
// // // // //     await _load();
// // // // //   }

// // // // //   Future<void> _copyTableToExcel(String title, List<String> headers,
// // // // //       List<List<String>> rows, List<String> totals) async {
// // // // //     final buffer = StringBuffer();
// // // // //     buffer.writeln(title);
// // // // //     buffer.writeln(headers.join('\t'));
// // // // //     for (final row in rows) {
// // // // //       buffer.writeln(row.join('\t'));
// // // // //     }
// // // // //     buffer.writeln(totals.join('\t'));
// // // // //     await Clipboard.setData(ClipboardData(text: buffer.toString()));
// // // // //     _toast('تم نسخ الجدول مع الإجمالي. يمكنك لصقه مباشرة في Excel.');
// // // // //   }

// // // // //   Widget _tableToolbar(String title, VoidCallback onCopy) {
// // // // //     return Padding(
// // // // //       padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
// // // // //       child: Row(children: [
// // // // //         Expanded(
// // // // //             child: Text(title,
// // // // //                 style: const TextStyle(
// // // // //                     fontSize: 14, fontWeight: FontWeight.bold))),
// // // // //         OutlinedButton.icon(
// // // // //           onPressed: onCopy,
// // // // //           icon: const Icon(Icons.copy, size: 15),
// // // // //           label: const Text('Excel', style: TextStyle(fontSize: 11)),
// // // // //           style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 8), visualDensity: VisualDensity.compact),
// // // // //         ),
// // // // //       ]),
// // // // //     );
// // // // //   }

// // // // //   Widget _totalCell(String text, {bool numeric = false}) => Padding(
// // // // //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
// // // // //         child: Text(text,
// // // // //             textAlign: numeric ? TextAlign.end : TextAlign.start,
// // // // //             style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // //       );

// // // // //   Future<void> _deletePlan(String id, String name, String status) async {
// // // // //     final confirmed = await showDialog<bool>(
// // // // //       context: context,
// // // // //       builder: (ctx) => AlertDialog(
// // // // //         title: const Text('تأكيد حذف الخطة'),
// // // // //         content: Text(
// // // // //             'هل تريد حذف "$name"؟\\nحالة الخطة: $status\\n\\nسيتم حذف تفاصيل الخطة وتوزيعاتها ونسخ إعداداتها، ولن يتم حذف الأوردرات الأصلية أو الإنتاج الفعلي.'),
// // // // //         actions: [
// // // // //           TextButton(
// // // // //               onPressed: () => Navigator.pop(ctx, false),
// // // // //               child: const Text('إلغاء')),
// // // // //           FilledButton.tonal(
// // // // //               style: FilledButton.styleFrom(foregroundColor: Colors.red),
// // // // //               onPressed: () => Navigator.pop(ctx, true),
// // // // //               child: const Text('حذف نهائي')),
// // // // //         ],
// // // // //       ),
// // // // //     );
// // // // //     if (confirmed != true) return;
// // // // //     try {
// // // // //       await db.rpc('citrus_delete_plan', params: {'p_plan_id': id});
// // // // //       await _load();
// // // // //       _toast('تم حذف الخطة وتفاصيلها التابعة.');
// // // // //     } catch (e) {
// // // // //       _toast('تعذر حذف الخطة: $e\\nتأكد من تنفيذ تحديث SQL المرفق.');
// // // // //     }
// // // // //   }

// // // // //   String _orderSelectionKey(Map<String, dynamic> row) {
// // // // //     final serial = '${row['Serial'] ?? ''}'.trim();
// // // // //     return serial.isNotEmpty ? 'SER:$serial' : 'SUB:${row['SubID'] ?? ''}';
// // // // //   }

// // // // //   List<Map<String, dynamic>> _selectedRows() => _displayOrders
// // // // //       .where((row) => _selectedOrderKeys.contains(_orderSelectionKey(row)))
// // // // //       .toList();

// // // // //   void _toggleOrderSelection(String key, bool selected) {
// // // // //     setState(() {
// // // // //       if (selected) {
// // // // //         _selectedOrderKeys.add(key);
// // // // //       } else {
// // // // //         _selectedOrderKeys.remove(key);
// // // // //       }
// // // // //       _orders = _selectedRows();
// // // // //     });
// // // // //   }

// // // // //   Future<void> _loadPlanDetails(String planId, {bool openPreview = false}) async {
// // // // //     setState(() {
// // // // //       _selectedPlanId = planId;
// // // // //       _planDetailsLoading = true;
// // // // //     });
// // // // //     try {
// // // // //       final rows = await db
// // // // //           .from('citrus_plan_segments')
// // // // //           .select('*, citrus_plan_segment_lines(*), citrus_plan_order_allocations(*)')
// // // // //           .eq('plan_id', planId)
// // // // //           .order('work_date')
// // // // //           .order('sequence_no');
// // // // //       final snapshot = await db
// // // // //           .from('citrus_plan_settings_snapshot')
// // // // //           .select('daily_operating_hours, forward_planning_days')
// // // // //           .eq('plan_id', planId)
// // // // //           .maybeSingle();
// // // // //       if (!mounted) return;
// // // // //       setState(() {
// // // // //         _selectedPlanDailyHours = _n(snapshot?['daily_operating_hours'] ?? _dailyOperatingHours);
// // // // //         _selectedPlanSegments = List<Map<String, dynamic>>.from(rows);
// // // // //         _planDetailsLoading = false;
// // // // //       });
// // // // //       if (openPreview) _tabs.animateTo(4);
// // // // //     } catch (e) {
// // // // //       if (!mounted) return;
// // // // //       setState(() => _planDetailsLoading = false);
// // // // //       _toast('تعذر تحميل تفاصيل الخطة: $e');
// // // // //     }
// // // // //   }

// // // // //   List<Map<String, dynamic>> _filteredOrders() {
// // // // //     return _displayOrders.where((o) {
// // // // //       final status = _orderStatus(o);
// // // // //       final matchesStatus =
// // // // //           _ordersStatusFilter == '__all__' || status == _ordersStatusFilter;
// // // // //       final matchesItem = _ordersItemFilter == '__all__' ||
// // // // //           _canonicalItemCode(o['Items']) == _ordersItemFilter;
// // // // //       return matchesStatus && matchesItem;
// // // // //     }).toList();
// // // // //   }

// // // // //   /// Aggregate Grade 1 demand once per SubID/item group, then roll it up
// // // // //   /// to one visible row per Serial.
// // // // //   Map<String, double> _serialGrade1Totals(
// // // // //       List<Map<String, dynamic>> serialRows) {
// // // // //     final groups = <String, List<Map<String, dynamic>>>{};
// // // // //     for (final row in serialRows) {
// // // // //       if (_gradeCode(row['Class']) != 'G1') continue;
// // // // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // // //     }

// // // // //     var pallets = 0.0;
// // // // //     var productTons = 0.0;
// // // // //     var rawTons = 0.0;

// // // // //     for (final group in groups.values) {
// // // // //       if (group.isEmpty) continue;
// // // // //       final itemCode = _canonicalItemCode(group.first['Items']);
// // // // //       final groupPallets = _groupPallets(group);
// // // // //       final groupProductTons = _orderGroupProductTons(group);
// // // // //       final yieldPct = _gradePct(itemCode, 'G1');

// // // // //       pallets += groupPallets;
// // // // //       productTons += groupProductTons;
// // // // //       if (yieldPct > 0) rawTons += groupProductTons / (yieldPct / 100);
// // // // //     }

// // // // //     return {
// // // // //       'pallets': pallets,
// // // // //       'product_tons': productTons,
// // // // //       'raw_tons': rawTons,
// // // // //     };
// // // // //   }

// // // // //   List<Map<String, dynamic>> _ordersGroupedBySerial() {
// // // // //     // One visible row per order AND item. Selection remains order-wide, so
// // // // //     // selecting either item row selects the complete customer order.
// // // // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // // // //     for (final row in _filteredOrders()) {
// // // // //       final serial = '${row['Serial'] ?? ''}'.trim();
// // // // //       final orderKey = serial.isEmpty ? 'SUB:${row['SubID'] ?? ''}' : serial;
// // // // //       final itemCode = _canonicalItemCode(row['Items']);
// // // // //       grouped.putIfAbsent('$orderKey|$itemCode', () => []).add(row);
// // // // //     }

// // // // //     return grouped.entries.map((entry) {
// // // // //       final rows = entry.value;
// // // // //       final first = rows.first;
// // // // //       final totals = _serialGrade1Totals(rows);
// // // // //       return <String, dynamic>{
// // // // //         'selection_key': _orderSelectionKey(first),
// // // // //         'selected': _selectedOrderKeys.contains(_orderSelectionKey(first)),
// // // // //         'Serial': first['Serial'] ?? first['SubID'] ?? '',
// // // // //         'CustomerName': first['CustomerName'] ?? '',
// // // // //         'ShippingDate': first['planning_shipping_date'] ?? first['ShippingDate'] ?? '',
// // // // //         'Items': _item(_canonicalItemCode(first['Items']))?['item_name'] ?? first['Items'] ?? '',
// // // // //         'status': _orderStatus(first),
// // // // //         'pallets': totals['pallets']!,
// // // // //         'product_tons': totals['product_tons']!,
// // // // //         'raw_tons': totals['raw_tons']!,
// // // // //       };
// // // // //     }).toList()
// // // // //       ..sort((a, b) {
// // // // //         final serialCompare = '${a['Serial']}'.compareTo('${b['Serial']}');
// // // // //         if (serialCompare != 0) return serialCompare;
// // // // //         return '${a['Items']}'.compareTo('${b['Items']}');
// // // // //       });
// // // // //   }

// // // // //   List<Map<String, dynamic>> _capacityAnalysisRows() {
// // // // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // // // //     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // // // //       final code = _canonicalItemCode(row['Items']);
// // // // //       final date = '${row['planning_shipping_date'] ?? row['ShippingDate'] ?? ''}'.substring(0, 10);
// // // // //       grouped.putIfAbsent('$date|$code', () => []).add(row);
// // // // //     }

// // // // //     final demandRows = <Map<String, dynamic>>[];
// // // // //     for (final entry in grouped.entries) {
// // // // //       final rows = entry.value;
// // // // //       if (rows.isEmpty) continue;
// // // // //       final itemCode = _canonicalItemCode(rows.first['Items']);
// // // // //       final item = _item(itemCode);
// // // // //       final capacity = item == null ? 0.0 : _effectiveCapacity(item);
// // // // //       final raw = _rawNeedForOrder(rows);
// // // // //       final date = DateTime.tryParse('${rows.first['planning_shipping_date'] ?? rows.first['ShippingDate']}');
// // // // //       if (date == null || raw <= 0) continue;
// // // // //       final activeLines = item == null ? 0 :
// // // // //           (_n(item['line1_raw_tph']) * _lineEfficiency(itemCode, 1) > 0 ? 1 : 0) +
// // // // //           (_n(item['line2_raw_tph']) * _lineEfficiency(itemCode, 2) > 0 ? 1 : 0);
// // // // //       demandRows.add({
// // // // //         'date': date,
// // // // //         'date_text': _iso(date),
// // // // //         'item_code': itemCode,
// // // // //         'item_name': item?['item_name'] ?? itemCode,
// // // // //         'raw': raw,
// // // // //         'lines': activeLines,
// // // // //         'capacity': capacity,
// // // // //         'hours': capacity <= 0 ? 0.0 : raw / capacity,
// // // // //       });
// // // // //     }

// // // // //     demandRows.sort((a, b) {
// // // // //       final byDate = (a['date'] as DateTime).compareTo(b['date'] as DateTime);
// // // // //       return byDate != 0 ? byDate : '${a['item_code']}'.compareTo('${b['item_code']}');
// // // // //     });

// // // // //     var cumulativeRequired = 0.0;
// // // // //     DateTime? lastDate;
// // // // //     var cumulativeAvailable = 0.0;
// // // // //     for (final row in demandRows) {
// // // // //       cumulativeRequired += _n(row['hours']);
// // // // //       final date = row['date'] as DateTime;
// // // // //       if (lastDate == null || date.isAfter(lastDate)) {
// // // // //         var cursor = lastDate == null
// // // // //             ? DateTime(_from.year, _from.month, _from.day)
// // // // //             : lastDate.add(const Duration(days: 1));
// // // // //         while (!cursor.isAfter(date)) {
// // // // //           if (_minutesForDate(cursor) > 0) cumulativeAvailable += _dailyOperatingHours;
// // // // //           cursor = cursor.add(const Duration(days: 1));
// // // // //         }
// // // // //         lastDate = date;
// // // // //       }
// // // // //       row['cumulative_required'] = cumulativeRequired;
// // // // //       row['cumulative_available'] = cumulativeAvailable;
// // // // //       row['net_available'] = cumulativeAvailable - cumulativeRequired;
// // // // //     }
// // // // //     return demandRows;
// // // // //   }

// // // // //   Widget _capacityAnalysisTab() {
// // // // //     final rows = _capacityAnalysisRows();
// // // // //     final totalRaw = rows.fold<double>(0, (sum, r) => sum + _n(r['raw']));
// // // // //     final totalHours = rows.fold<double>(0, (sum, r) => sum + _n(r['hours']));
// // // // //     final critical = rows.where((r) => _n(r['net_available']) < -0.0001).length;
// // // // //     const headers = [
// // // // //       'تاريخ الشحن', 'الصنف', 'خام مطلوب (طن)', 'عدد الخطوط',
// // // // //       'إجمالي الطاقة (طن/ساعة)', 'الساعات المطلوبة',
// // // // //       'الساعات المطلوبة تراكمي', 'الساعات المتاحة تراكمي',
// // // // //       'صافي الساعات المتاحة',
// // // // //     ];
// // // // //     final copyRows = rows.map((r) => [
// // // // //       '${r['date_text']}', '${r['item_name']}', _fmt(r['raw']),
// // // // //       '${r['lines']}', _fmt(r['capacity']), _fmt(r['hours']),
// // // // //       _fmt(r['cumulative_required']), _fmt(r['cumulative_available']),
// // // // //       _fmt(r['net_available']),
// // // // //     ]).toList();
// // // // //     return Column(children: [
// // // // //       Padding(
// // // // //         padding: const EdgeInsets.all(8),
// // // // //         child: Wrap(spacing: 14, runSpacing: 6, children: [
// // // // //           Text('إجمالي الخام: ${_fmt(totalRaw)} طن', style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // //           Text('إجمالي ساعات الإنتاج: ${_fmt(totalHours)} ساعة', style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // //           Text('عدد نقاط العجز التراكمي: $critical', style: TextStyle(fontWeight: FontWeight.bold, color: critical > 0 ? Colors.red : Colors.green)),
// // // // //         ]),
// // // // //       ),
// // // // //       _tableToolbar('تحليل الطاقة حسب تاريخ الشحن والصنف', () => _copyTableToExcel(
// // // // //         'تحليل الطاقة', headers, copyRows,
// // // // //         ['الإجمالي', '', _fmt(totalRaw), '', '', _fmt(totalHours), '', '', ''],
// // // // //       )),
// // // // //       Expanded(
// // // // //         child: rows.isEmpty
// // // // //             ? const Center(child: Text('حدد الأوردرات أولاً لعرض تحليل الطاقة.'))
// // // // //             : Scrollbar(child: SingleChildScrollView(
// // // // //                 scrollDirection: Axis.vertical,
// // // // //                 child: SingleChildScrollView(
// // // // //                   scrollDirection: Axis.horizontal,
// // // // //                   child: DataTable(
// // // // //                     headingRowColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.surfaceContainerHighest),
// // // // //                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// // // // //                     rows: rows.map((r) {
// // // // //                       final deficit = _n(r['net_available']) < -0.0001;
// // // // //                       return DataRow(
// // // // //                         color: deficit ? const WidgetStatePropertyAll(Color(0x1FFF0000)) : null,
// // // // //                         cells: [
// // // // //                           DataCell(Text('${r['date_text']}')),
// // // // //                           DataCell(Text('${r['item_name']}')),
// // // // //                           DataCell(Text(_fmt(r['raw']))),
// // // // //                           DataCell(Text('${r['lines']}')),
// // // // //                           DataCell(Text(_fmt(r['capacity']))),
// // // // //                           DataCell(Text(_fmt(r['hours']))),
// // // // //                           DataCell(Text(_fmt(r['cumulative_required']))),
// // // // //                           DataCell(Text(_fmt(r['cumulative_available']))),
// // // // //                           DataCell(Text(_fmt(r['net_available']), style: TextStyle(color: deficit ? Colors.red : null, fontWeight: FontWeight.bold))),
// // // // //                         ],
// // // // //                       );
// // // // //                     }).toList(),
// // // // //                   ),
// // // // //                 ),
// // // // //               )),
// // // // //       ),
// // // // //       Padding(
// // // // //         padding: const EdgeInsets.all(8),
// // // // //         child: const Text('القيمة السالبة في صافي الساعات تعني أن الطلب التراكمي حتى تاريخ الشحن أكبر من ساعات التشغيل المتاحة حتى هذا التاريخ. هذا تحليل ضغط الطاقة وليس توزيع خطة التشغيل اليومية.'),
// // // // //       ),
// // // // //     ]);
// // // // //   }

// // // // //   Widget _itemFilter(String value, ValueChanged<String?> onChanged) {
// // // // //     final options = _items
// // // // //         .where((i) => _displayOrders.any((o) =>
// // // // //             _canonicalItemCode(o['Items']) == '${i['item_code']}' &&
// // // // //             _gradeCode(o['Class']) == 'G1'))
// // // // //         .toList();
// // // // //     final valid = options.any((i) => '${i['item_code']}' == value);
// // // // //     return SizedBox(
// // // // //       height: 38,
// // // // //       child: DropdownButtonFormField<String>(
// // // // //         value: value == '__all__' || !valid ? '__all__' : value,
// // // // //         isExpanded: true,
// // // // //         decoration: const InputDecoration(
// // // // //             hintText: 'كل الأصناف',
// // // // //             border: OutlineInputBorder(),
// // // // //             isDense: true,
// // // // //             contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
// // // // //             prefixIcon: Icon(Icons.filter_alt_outlined, size: 17)),
// // // // //         items: [
// // // // //           const DropdownMenuItem(value: '__all__', child: Text('كل الأصناف')),
// // // // //           ...options.map((i) => DropdownMenuItem(
// // // // //               value: '${i['item_code']}', child: Text('${i['item_name']}'))),
// // // // //         ],
// // // // //         onChanged: onChanged,
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   Widget _compactDateButton(String label, DateTime date, VoidCallback onTap) {
// // // // //     return OutlinedButton(
// // // // //       onPressed: onTap,
// // // // //       style: OutlinedButton.styleFrom(
// // // // //         minimumSize: const Size(0, 38),
// // // // //         padding: const EdgeInsets.symmetric(horizontal: 8),
// // // // //         visualDensity: VisualDensity.compact,
// // // // //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
// // // // //       ),
// // // // //       child: Text('$label ${_iso(date)}', style: const TextStyle(fontSize: 11)),
// // // // //     );
// // // // //   }

// // // // //   Widget _ordersTab() {
// // // // //     final visibleOrders = _ordersGroupedBySerial();
// // // // //     final totalPallets = visibleOrders.fold<double>(
// // // // //         0, (sum, o) => sum + _n(o['pallets']));
// // // // //     final totalGrade1 = visibleOrders.fold<double>(
// // // // //         0, (sum, o) => sum + _n(o['product_tons']));
// // // // //     final totalRaw = visibleOrders.fold<double>(
// // // // //         0, (sum, o) => sum + _n(o['raw_tons']));
// // // // //     final visibleSelectionKeys = visibleOrders
// // // // //         .map((o) => '${o['selection_key']}')
// // // // //         .toSet();
// // // // //     final selectedCount = visibleOrders
// // // // //         .where((o) => o['selected'] == true)
// // // // //         .map((o) => '${o['selection_key']}')
// // // // //         .toSet()
// // // // //         .length;
// // // // //     final allVisibleSelected =
// // // // //         visibleSelectionKeys.isNotEmpty && selectedCount == visibleSelectionKeys.length;

// // // // //     const headers = [
// // // // //       'تحديد',
// // // // //       'رقم الأوردر',
// // // // //       'العميل',
// // // // //       'الصنف',
// // // // //       'الحالة',
// // // // //       'تاريخ الشحن',
// // // // //       'مطلوب درجة أولى (بالتات)',
// // // // //       'مطلوب درجة أولى (طن)',
// // // // //       'خام مطلوب (طن)',
// // // // //     ];

// // // // //     final copyRows = visibleOrders.map((o) => [
// // // // //       o['selected'] == true ? 'محدد' : 'غير محدد',
// // // // //       '${o['Serial']}',
// // // // //       '${o['CustomerName']}',
// // // // //       '${o['Items']}',
// // // // //       '${o['status']}',
// // // // //       '${o['planning_shipping_date'] ?? o['ShippingDate']}',
// // // // //       _fmt(o['pallets']),
// // // // //       _fmt(o['product_tons']),
// // // // //       _fmt(o['raw_tons']),
// // // // //     ]).toList();

// // // // //     return Column(children: [
// // // // //       // Compact plan controls: dates and plan name share one line.
// // // // //       Padding(
// // // // //         padding: const EdgeInsets.fromLTRB(8, 5, 8, 2),
// // // // //         child: Row(children: [
// // // // //           Expanded(
// // // // //             flex: 3,
// // // // //             child: TextField(
// // // // //               controller: _planName,
// // // // //               style: const TextStyle(fontSize: 13),
// // // // //               decoration: const InputDecoration(
// // // // //                 labelText: 'اسم الخطة', isDense: true,
// // // // //                 contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
// // // // //                 border: OutlineInputBorder(),
// // // // //               ),
// // // // //             ),
// // // // //           ),
// // // // //           const SizedBox(width: 6),
// // // // //           _compactDateButton('من', _from, () => _datePick(true)),
// // // // //           const SizedBox(width: 5),
// // // // //           _compactDateButton('إلى', _to, () => _datePick(false)),
// // // // //         ]),
// // // // //       ),
// // // // //       // Status and item filters share a single compact row.
// // // // //       Padding(
// // // // //         padding: const EdgeInsets.fromLTRB(8, 3, 8, 1),
// // // // //         child: Row(children: [
// // // // //           const Text('الحالة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
// // // // //           const SizedBox(width: 5),
// // // // //           ...[
// // // // //             ('__all__', 'الكل'), ('خطة', 'خطة'),
// // // // //             ('انتظار', 'انتظار'), ('تحت التشغيل', 'تشغيل'),
// // // // //           ].map((entry) => Padding(
// // // // //             padding: const EdgeInsetsDirectional.only(end: 4),
// // // // //             child: ChoiceChip(
// // // // //               label: Text(entry.$2, style: const TextStyle(fontSize: 11)),
// // // // //               visualDensity: VisualDensity.compact,
// // // // //               materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
// // // // //               padding: const EdgeInsets.symmetric(horizontal: 5),
// // // // //               labelPadding: EdgeInsets.zero,
// // // // //               selected: _ordersStatusFilter == entry.$1,
// // // // //               onSelected: (_) => setState(() => _ordersStatusFilter = entry.$1),
// // // // //             ),
// // // // //           )),
// // // // //           const SizedBox(width: 5),
// // // // //           Expanded(child: _itemFilter(_ordersItemFilter,
// // // // //               (v) => setState(() => _ordersItemFilter = v ?? '__all__'))),
// // // // //         ]),
// // // // //       ),
// // // // //       _tableToolbar(
// // // // //         'الأوردرات (${visibleOrders.length}) — المحدد: $selectedCount',
// // // // //         () => _copyTableToExcel('الأوردرات', headers, copyRows,
// // // // //           ['الإجمالي', '', '', '', '', '', _fmt(totalPallets), _fmt(totalGrade1), _fmt(totalRaw)]),
// // // // //       ),
// // // // //       Expanded(
// // // // //         child: visibleOrders.isEmpty
// // // // //             ? const Center(
// // // // //                 child: Text('لا توجد أوردرات تطابق فلاتر العرض المحددة.'))
// // // // //             : Scrollbar(
// // // // //                 child: SingleChildScrollView(
// // // // //                   scrollDirection: Axis.vertical,
// // // // //                   child: SingleChildScrollView(
// // // // //                     scrollDirection: Axis.horizontal,
// // // // //                     child: DataTable(
// // // // //                       headingRowHeight: 38,
// // // // //                       dataRowMinHeight: 34,
// // // // //                       dataRowMaxHeight: 42,
// // // // //                       horizontalMargin: 10,
// // // // //                       columnSpacing: 18,
// // // // //                       headingRowColor: WidgetStatePropertyAll(
// // // // //                           Theme.of(context).colorScheme.surfaceContainerHighest),
// // // // //                       columns: [
// // // // //                         DataColumn(
// // // // //                           label: Checkbox(
// // // // //                             value: allVisibleSelected
// // // // //                                 ? true
// // // // //                                 : selectedCount > 0
// // // // //                                     ? null
// // // // //                                     : false,
// // // // //                             tristate: true,
// // // // //                             onChanged: (v) {
// // // // //                               final keys = visibleOrders
// // // // //                                   .map((o) => '${o['selection_key']}')
// // // // //                                   .toSet();
// // // // //                               setState(() {
// // // // //                                 if (v == true) {
// // // // //                                   _selectedOrderKeys.addAll(keys);
// // // // //                                 } else {
// // // // //                                   _selectedOrderKeys.removeAll(keys);
// // // // //                                 }
// // // // //                                 _orders = _selectedRows();
// // // // //                               });
// // // // //                             },
// // // // //                           ),
// // // // //                         ),
// // // // //                         ...headers.skip(1).map((h) => DataColumn(label: Text(h))),
// // // // //                       ],
// // // // //                       rows: [
// // // // //                         ...visibleOrders.map((o) => DataRow(cells: [
// // // // //                               DataCell(Checkbox(
// // // // //                                 value: o['selected'] == true,
// // // // //                                 onChanged: (v) => _toggleOrderSelection(
// // // // //                                     '${o['selection_key']}', v == true),
// // // // //                               )),
// // // // //                               DataCell(Text('${o['Serial']}')),
// // // // //                               DataCell(Text('${o['CustomerName']}')),
// // // // //                               DataCell(Text('${o['Items']}')),
// // // // //                               DataCell(Text('${o['status']}')),
// // // // //                               DataCell(Text('${o['planning_shipping_date'] ?? o['ShippingDate']}')),
// // // // //                               DataCell(Text(_fmt(o['pallets']))),
// // // // //                               DataCell(Text(_fmt(o['product_tons']))),
// // // // //                               DataCell(Text(_fmt(o['raw_tons']))),
// // // // //                             ])),
// // // // //                         DataRow(
// // // // //                           color: WidgetStatePropertyAll(
// // // // //                               Theme.of(context).colorScheme.surfaceContainerHighest),
// // // // //                           cells: [
// // // // //                             const DataCell(Text('')),
// // // // //                             const DataCell(Text('الإجمالي',
// // // // //                                 style: TextStyle(fontWeight: FontWeight.bold))),
// // // // //                             const DataCell(Text('')),
// // // // //                             const DataCell(Text('')),
// // // // //                             const DataCell(Text('')),
// // // // //                             const DataCell(Text('')),
// // // // //                             DataCell(Text(_fmt(totalPallets))),
// // // // //                             DataCell(Text(_fmt(totalGrade1))),
// // // // //                             DataCell(Text(_fmt(totalRaw))),
// // // // //                           ],
// // // // //                         ),
// // // // //                       ],
// // // // //                     ),
// // // // //                   ),
// // // // //                 ),
// // // // //               ),
// // // // //       ),
// // // // //       Container(
// // // // //         width: double.infinity,
// // // // //         decoration: BoxDecoration(
// // // // //           color: Theme.of(context).colorScheme.surfaceContainerHighest,
// // // // //           border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
// // // // //         ),
// // // // //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
// // // // //         child: Wrap(
// // // // //           alignment: WrapAlignment.spaceBetween,
// // // // //           spacing: 20,
// // // // //           runSpacing: 6,
// // // // //           children: [
// // // // //             const Text('إجمالي النتائج المعروضة',
// // // // //                 style: TextStyle(fontWeight: FontWeight.bold)),
// // // // //             Text('بالتات: ${_fmt(totalPallets)}',
// // // // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // //             Text('الدرجة الأولى: ${_fmt(totalGrade1)} طن',
// // // // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // //             Text('الخام المطلوب: ${_fmt(totalRaw)} طن',
// // // // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // //           ],
// // // // //         ),
// // // // //       ),
// // // // //       Padding(
// // // // //         padding: const EdgeInsets.fromLTRB(8, 4, 8, 5),
// // // // //         child: SizedBox(
// // // // //           width: double.infinity,
// // // // //           height: 36,
// // // // //           child: FilledButton.icon(
// // // // //             onPressed: _saving ? null : _createPlan,
// // // // //             icon: _saving
// // // // //                 ? const SizedBox(
// // // // //                     width: 18,
// // // // //                     height: 18,
// // // // //                     child: CircularProgressIndicator(strokeWidth: 2))
// // // // //                 : const Icon(Icons.auto_awesome),
// // // // //             label: const Text('إنشاء خطة مقترحة', style: TextStyle(fontSize: 12)),
// // // // //           ),
// // // // //         ),
// // // // //       ),
// // // // //     ]);
// // // // //   }

// // // // //   Widget _settingsTab() {
// // // // //     return ListView(padding: const EdgeInsets.all(10), children: [
// // // // //       ListTile(
// // // // //         title: const Text('ساعات التشغيل اليومية'),
// // // // //         subtitle: Text(
// // // // //             '${_fmt(_dailyOperatingHours, 2)} ساعة يومياً — تُستخدم في حساب الطاقة المتاحة لكل يوم عمل'),
// // // // //         trailing: IconButton(
// // // // //             icon: const Icon(Icons.edit),
// // // // //             onPressed: () async {
// // // // //               final v = await _numberDialog(
// // // // //                   'عدد ساعات التشغيل اليومية', _dailyOperatingHours.toString());
// // // // //               if (v == null) return;
// // // // //               if (v <= 0 || v > 24) {
// // // // //                 _toast('أدخل عدداً أكبر من صفر ولا يتجاوز 24 ساعة.');
// // // // //                 return;
// // // // //               }
// // // // //               try {
// // // // //                 await db.from('citrus_planning_settings').update({
// // // // //                   'daily_operating_hours': v,
// // // // //                 }).eq('setting_id', true);
// // // // //                 setState(() => _dailyOperatingHours = v);
// // // // //                 _toast('تم حفظ ساعات التشغيل اليومية.');
// // // // //               } catch (e) {
// // // // //                 _toast('تعذر حفظ ساعات التشغيل. نفّذ تحديث SQL أولاً: $e');
// // // // //               }
// // // // //             }),
// // // // //       ),
// // // // //       ListTile(
// // // // //         title: const Text('عدد أيام أمامية'),
// // // // //         subtitle: Text('$_forwardPlanningDays يوم — يسمح باستخدام فائض اليوم لتقديم أوردرات قريبة دون تجاوز أولوية مواعيد الشحن الأقرب'),
// // // // //         trailing: IconButton(
// // // // //           icon: const Icon(Icons.edit),
// // // // //           onPressed: () async {
// // // // //             final value = await _numberDialog('عدد أيام أمامية', '$_forwardPlanningDays');
// // // // //             if (value == null) return;
// // // // //             if (value < 0 || value > 60) {
// // // // //               _toast('أدخل قيمة من صفر إلى 60 يوماً.');
// // // // //               return;
// // // // //             }
// // // // //             try {
// // // // //               await db.from('citrus_planning_settings').update({
// // // // //                 'forward_planning_days': value.round(),
// // // // //               }).eq('setting_id', true);
// // // // //               setState(() => _forwardPlanningDays = value.round());
// // // // //               _toast('تم حفظ عدد الأيام الأمامية.');
// // // // //             } catch (e) {
// // // // //               _toast('تعذر حفظ الإعداد. نفّذ تحديث SQL المرفق أولاً: $e');
// // // // //             }
// // // // //           },
// // // // //         ),
// // // // //       ),
// // // // //       ListTile(
// // // // //           title: const Text('مدة تغيير الصنف'),
// // // // //           subtitle: Text('$_changeover دقيقة — يتوقف الخطان معاً'),
// // // // //           trailing: IconButton(
// // // // //               icon: const Icon(Icons.edit),
// // // // //               onPressed: () async {
// // // // //                 final v = await _numberDialog(
// // // // //                     'مدة تغيير الصنف بالدقائق', '$_changeover');
// // // // //                 if (v == null) return;
// // // // //                 await db.from('citrus_planning_settings').update(
// // // // //                     {'changeover_minutes': v.round()}).eq('setting_id', true);
// // // // //                 setState(() => _changeover = v.round());
// // // // //               })),
// // // // //       ListTile(
// // // // //           title: const Text('القطف قبل التشغيل'),
// // // // //           subtitle: Text('$_pickLead يوم'),
// // // // //           trailing: IconButton(
// // // // //               icon: const Icon(Icons.edit),
// // // // //               onPressed: () async {
// // // // //                 final v =
// // // // //                     await _numberDialog('عدد أيام القطف المسبق', '$_pickLead');
// // // // //                 if (v == null) return;
// // // // //                 await db.from('citrus_planning_settings').update(
// // // // //                     {'pick_lead_days': v.round()}).eq('setting_id', true);
// // // // //                 setState(() => _pickLead = v.round());
// // // // //               })),
// // // // //       const Divider(),
// // // // //       const Text('طاقة الأصناف — طن خام/ساعة لكل خط',
// // // // //           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// // // // //       ..._items.map((item) => Card(
// // // // //               child: ListTile(
// // // // //             title: Text('${item['item_name']}'),
// // // // //             subtitle: Text('الخط 1: ${_fmt(item['line1_raw_tph'], 1)}'
// // // // //                 ' • كفاءة ${_fmt(item['line1_efficiency_pct'], 1)}%'
// // // // //                 '\nالخط 2: ${_fmt(item['line2_raw_tph'], 1)}'
// // // // //                 ' • كفاءة ${_fmt(item['line2_efficiency_pct'], 1)}%'
// // // // //                 '\nوزن البالتة: ${_fmt(item['pallet_weight_kg'], 1)} كجم'),
// // // // //             trailing: IconButton(
// // // // //                 icon: const Icon(Icons.edit), onPressed: () => _editItem(item)),
// // // // //           ))),
// // // // //       const Divider(),
// // // // //       const Text('نسبة إنتاج الدرجة الأولى فقط',
// // // // //           style: TextStyle(fontWeight: FontWeight.bold)),
// // // // //       ..._items.map((item) {
// // // // //         final code = '${item['item_code']}';
// // // // //         return ListTile(
// // // // //           dense: true,
// // // // //           title: Text('${item['item_name']}'),
// // // // //           subtitle: const Text('نسبة الدرجة الأولى من الخام'),
// // // // //           trailing: Row(mainAxisSize: MainAxisSize.min, children: [
// // // // //             Text('${_fmt(_gradePct(code, 'G1'), 2)}%'),
// // // // //             IconButton(
// // // // //                 icon: const Icon(Icons.edit),
// // // // //                 onPressed: () => _editGrade1Yield(item)),
// // // // //           ]),
// // // // //         );
// // // // //       }),
// // // // //       const Padding(
// // // // //         padding: EdgeInsets.all(12),
// // // // //         child: Text(
// // // // //             'لا تدخل العبوات أو الأحجام في هذه المرحلة. يتم التخطيط بالطن الخام والطن المتوقع من الدرجة الأولى فقط.'),
// // // // //       ),
// // // // //     ]);
// // // // //   }

// // // // //   Widget _plansTab() {
// // // // //     return ListView(
// // // // //       padding: const EdgeInsets.all(10),
// // // // //       children: _plans.map((p) {
// // // // //         final id = '${p['plan_id']}';
// // // // //         final status = '${p['status']}';
// // // // //         final name = '${p['plan_name']}';
// // // // //         final selected = _selectedPlanId == id;
// // // // //         return Card(
// // // // //           color: selected
// // // // //               ? Theme.of(context).colorScheme.primaryContainer
// // // // //               : null,
// // // // //           child: ListTile(
// // // // //             onTap: () => _loadPlanDetails(id, openPreview: true),
// // // // //             title: Text('$name — إصدار ${p['version_no']}'),
// // // // //             subtitle: Text('${p['date_from']} إلى ${p['date_to']} • $status'),
// // // // //             leading: Icon(
// // // // //               status == 'approved' ? Icons.verified : Icons.event_note,
// // // // //               color: status == 'approved' ? Colors.green : null,
// // // // //             ),
// // // // //             trailing: PopupMenuButton<String>(
// // // // //               onSelected: (v) {
// // // // //                 if (v == 'view') _loadPlanDetails(id, openPreview: true);
// // // // //                 if (v == 'approve') _approve(id);
// // // // //                 if (v == 'delete') _deletePlan(id, name, status);
// // // // //               },
// // // // //               itemBuilder: (_) => [
// // // // //                 const PopupMenuItem(value: 'view', child: Text('عرض الخطة')),
// // // // //                 if (status != 'approved')
// // // // //                   const PopupMenuItem(
// // // // //                       value: 'approve', child: Text('اعتماد الخطة')),
// // // // //                 const PopupMenuItem(
// // // // //                   value: 'delete',
// // // // //                   child: Row(children: [
// // // // //                     Icon(Icons.delete_outline, color: Colors.red),
// // // // //                     SizedBox(width: 8),
// // // // //                     Text('حذف الخطة', style: TextStyle(color: Colors.red)),
// // // // //                   ]),
// // // // //                 ),
// // // // //               ],
// // // // //             ),
// // // // //           ),
// // // // //         );
// // // // //       }).toList(),
// // // // //     );
// // // // //   }

// // // // //   Widget _previewTab() {
// // // // //     final selectedPlan = _plans.cast<Map<String, dynamic>?>().firstWhere(
// // // // //       (p) => p != null && '${p['plan_id']}' == (_selectedPlanId ?? ''),
// // // // //       orElse: () => _plans.isEmpty ? null : _plans.first,
// // // // //     );

// // // // //     final segments = _selectedPlanSegments;
// // // // //     final groupedSegments = <String, List<Map<String, dynamic>>>{};
// // // // //     for (final segment in segments) {
// // // // //       final key = '${segment['work_date']}|${segment['item_code']}';
// // // // //       groupedSegments.putIfAbsent(key, () => []).add(segment);
// // // // //     }
// // // // //     final previewRows = groupedSegments.values.map((parts) {
// // // // //       final first = parts.first;
// // // // //       final allocations = <dynamic>[];
// // // // //       final lineTotals = <int, Map<String, dynamic>>{};
// // // // //       var raw = 0.0;
// // // // //       var grade1 = 0.0;
// // // // //       var productionHours = 0.0;
// // // // //       var changeoverMinutes = 0;
// // // // //       for (final part in parts) {
// // // // //         raw += _n(part['planned_raw_tons']);
// // // // //         grade1 += _n(part['projected_grade1_tons']);
// // // // //         changeoverMinutes += _n(part['changeover_before_minutes']).round();
// // // // //         allocations.addAll(part['citrus_plan_order_allocations'] as List? ?? []);
// // // // //         final partLines = (part['citrus_plan_segment_lines'] as List? ?? []);
// // // // //         var partCapacity = 0.0;
// // // // //         for (final line in partLines) {
// // // // //           partCapacity += _n(line['raw_tph']) * _n(line['efficiency_pct']) / 100;
// // // // //         }
// // // // //         if (partCapacity > 0) productionHours += _n(part['planned_raw_tons']) / partCapacity;
// // // // //         for (final line in partLines) {
// // // // //           final no = _n(line['line_no']).toInt();
// // // // //           final total = lineTotals.putIfAbsent(no, () => {
// // // // //             'line_no': no,
// // // // //             'is_running': false,
// // // // //             'planned_raw_tons': 0.0,
// // // // //           });
// // // // //           total['is_running'] = total['is_running'] == true || line['is_running'] == true;
// // // // //           total['planned_raw_tons'] = _n(total['planned_raw_tons']) + _n(line['planned_raw_tons']);
// // // // //         }
// // // // //       }
// // // // //       final uniqueOrders = allocations
// // // // //           .map((a) => '${a['source_sub_id'] ?? a['source_serial'] ?? ''}')
// // // // //           .where((v) => v.isNotEmpty)
// // // // //           .toSet();
// // // // //       final lines = lineTotals.values.toList()..sort((a, b) => _n(a['line_no']).compareTo(_n(b['line_no'])));
// // // // //       return <String, dynamic>{
// // // // //         'work_date': first['work_date'],
// // // // //         'sequence_no': parts.map((p) => _n(p['sequence_no']).toInt()).reduce((a, b) => a < b ? a : b),
// // // // //         'item_code': first['item_code'],
// // // // //         'raw': raw,
// // // // //         'grade1': grade1,
// // // // //         'production_hours': productionHours,
// // // // //         'order_count': uniqueOrders.length,
// // // // //         'segment_count': parts.length,
// // // // //         'changeover_minutes': changeoverMinutes,
// // // // //         'lines': lines,
// // // // //       };
// // // // //     }).toList()
// // // // //       ..sort((a, b) {
// // // // //         final dateCompare = '${a['work_date']}'.compareTo('${b['work_date']}');
// // // // //         if (dateCompare != 0) return dateCompare;
// // // // //         return _n(a['sequence_no']).compareTo(_n(b['sequence_no']));
// // // // //       });
// // // // //     final dailyProductionHours = <String, double>{};
// // // // //     final dailyChangeoverMinutes = <String, int>{};
// // // // //     for (final row in previewRows) {
// // // // //       final key = '${row['work_date']}';
// // // // //       dailyProductionHours[key] =
// // // // //           (dailyProductionHours[key] ?? 0) + _n(row['production_hours']);
// // // // //       dailyChangeoverMinutes[key] =
// // // // //           (dailyChangeoverMinutes[key] ?? 0) + _n(row['changeover_minutes']).round();
// // // // //     }
// // // // //     for (final row in previewRows) {
// // // // //       final key = '${row['work_date']}';
// // // // //       final dayHours = dailyProductionHours[key] ?? 0;
// // // // //       final changeoverHours = (dailyChangeoverMinutes[key] ?? 0) / 60.0;
// // // // //       row['daily_production_hours'] = dayHours;
// // // // //       row['daily_changeover_hours'] = changeoverHours;
// // // // //       // Shift utilization counts both productive running time and the
// // // // //       // necessary changeover time. With two items, a 30-minute changeover
// // // // //       // is planned time, not idle waste.
// // // // //       final planHours = _selectedPlanDailyHours > 0
// // // // //           ? _selectedPlanDailyHours
// // // // //           : _dailyOperatingHours;
// // // // //       row['daily_utilization_pct'] = planHours <= 0
// // // // //           ? 0
// // // // //           : ((dayHours + changeoverHours) / planHours * 100).clamp(0, 100);
// // // // //       row['daily_productive_pct'] =
// // // // //           planHours <= 0 ? 0 : (dayHours / planHours * 100).clamp(0, 100);
// // // // //       row['idle_hours'] =
// // // // //           (planHours - dayHours - changeoverHours).clamp(0.0, planHours);
// // // // //     }
// // // // //     final totalRaw = previewRows.fold<double>(0, (sum, row) => sum + _n(row['raw']));
// // // // //     final totalGrade1 = previewRows.fold<double>(0, (sum, row) => sum + _n(row['grade1']));
// // // // //     final headers = [
// // // // //       'التاريخ', 'الترتيب', 'الصنف', 'خام مخطط (طن)',
// // // // //       'درجة أولى متوقعة (طن)', 'ساعات إنتاج الصنف', 'استغلال اليوم %', 'إنتاج فعلي %',
// // // // //       'الهادر (ساعة)', 'عدد الأوردرات', 'عدد المقاطع', 'تغيير صنف (دقيقة)', 'الخطوط',
// // // // //     ];
// // // // //     final copyRows = previewRows.map((row) {
// // // // //       final lines = row['lines'] as List<Map<String, dynamic>>;
// // // // //       return [
// // // // //         '${row['work_date']}', '${row['sequence_no']}',
// // // // //         '${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}',
// // // // //         _fmt(row['raw']), _fmt(row['grade1']), _fmt(row['production_hours']),
// // // // //         _fmt(row['daily_utilization_pct']), _fmt(row['daily_productive_pct']),
// // // // //         _fmt(row['idle_hours']),
// // // // //         '${row['order_count']}', '${row['segment_count']}', '${row['changeover_minutes']}',
// // // // //         lines.map((l) => 'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)').join(' / '),
// // // // //       ];
// // // // //     }).toList();

// // // // //     return Column(
// // // // //       children: [
// // // // //         Padding(
// // // // //           padding: const EdgeInsets.all(8),
// // // // //           child: Row(
// // // // //             children: [
// // // // //               Expanded(
// // // // //                 child: Text(
// // // // //                   selectedPlan == null
// // // // //                       ? 'لا توجد خطة محفوظة للمعاينة'
// // // // //                       : 'معاينة: ${selectedPlan['plan_name']} • ${selectedPlan['date_from']} إلى ${selectedPlan['date_to']}',
// // // // //                   style: const TextStyle(fontWeight: FontWeight.bold),
// // // // //                 ),
// // // // //               ),
// // // // //               if (_plans.isNotEmpty)
// // // // //                 DropdownButton<String>(
// // // // //                   value: _plans.any((p) => '${p['plan_id']}' == _selectedPlanId)
// // // // //                       ? _selectedPlanId
// // // // //                       : '${_plans.first['plan_id']}',
// // // // //                   hint: const Text('اختر خطة'),
// // // // //                   items: _plans.map((p) => DropdownMenuItem<String>(
// // // // //                     value: '${p['plan_id']}',
// // // // //                     child: Text('${p['plan_name']}'),
// // // // //                   )).toList(),
// // // // //                   onChanged: (id) {
// // // // //                     if (id != null) _loadPlanDetails(id);
// // // // //                   },
// // // // //                 ),
// // // // //             ],
// // // // //           ),
// // // // //         ),
// // // // //         if (_planDetailsLoading)
// // // // //           const Expanded(child: Center(child: CircularProgressIndicator()))
// // // // //         else if (selectedPlan == null)
// // // // //           const Expanded(child: Center(child: Text('أنشئ خطة أولاً لعرضها هنا.')))
// // // // //         else if (segments.isEmpty)
// // // // //           const Expanded(child: Center(child: Text('لا توجد تفاصيل محفوظة لهذه الخطة.')))
// // // // //         else ...[
// // // // //           _tableToolbar(
// // // // //             'تفاصيل الخطة المجمعة (${previewRows.length} يوم/صنف)',
// // // // //             () => _copyTableToExcel('معاينة الخطة', headers, copyRows, [
// // // // //               'الإجمالي', '', '', _fmt(totalRaw), _fmt(totalGrade1), '', '', '', '', '', '', '', ''
// // // // //             ]),
// // // // //           ),
// // // // //           Expanded(
// // // // //             child: Scrollbar(
// // // // //               child: SingleChildScrollView(
// // // // //                 scrollDirection: Axis.vertical,
// // // // //                 child: SingleChildScrollView(
// // // // //                   scrollDirection: Axis.horizontal,
// // // // //                   child: DataTable(
// // // // //                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// // // // //                     rows: previewRows.map((row) {
// // // // //                       final lines = row['lines'] as List<Map<String, dynamic>>;
// // // // //                       final utilization = _n(row['daily_utilization_pct']);
// // // // //                       return DataRow(
// // // // //                         color: utilization < 98 || utilization > 101
// // // // //                             ? const WidgetStatePropertyAll(Color(0x1FFF0000))
// // // // //                             : null,
// // // // //                         cells: [
// // // // //                         DataCell(Text('${row['work_date']}')),
// // // // //                         DataCell(Text('${row['sequence_no']}')),
// // // // //                         DataCell(Text('${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}')),
// // // // //                         DataCell(Text(_fmt(row['raw']))),
// // // // //                         DataCell(Text(_fmt(row['grade1']))),
// // // // //                         DataCell(Text(_fmt(row['production_hours']))),
// // // // //                         DataCell(Text('${_fmt(row['daily_utilization_pct'])}%')),
// // // // //                         DataCell(Text('${_fmt(row['daily_productive_pct'])}%')),
// // // // //                         DataCell(Text(_fmt(row['idle_hours']))),
// // // // //                         DataCell(Text('${row['order_count']}')),
// // // // //                         DataCell(Text('${row['segment_count']}')),
// // // // //                         DataCell(Text('${row['changeover_minutes']}')),
// // // // //                         DataCell(Text(lines.map((l) =>
// // // // //                           'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)'
// // // // //                         ).join(' / '))),
// // // // //                       ]);
// // // // //                     }).toList(),
// // // // //                   ),
// // // // //                 ),
// // // // //               ),
// // // // //             ),
// // // // //           ),
// // // // //           Container(
// // // // //             width: double.infinity,
// // // // //             padding: const EdgeInsets.all(10),
// // // // //             color: Theme.of(context).colorScheme.surfaceContainerHighest,
// // // // //             child: Wrap(
// // // // //               alignment: WrapAlignment.spaceBetween,
// // // // //               children: [
// // // // //                 Text('إجمالي الخام: ${_fmt(totalRaw)} طن',
// // // // //                     style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // //                 Text('إجمالي الدرجة الأولى: ${_fmt(totalGrade1)} طن',
// // // // //                     style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // //                 const Text('استغلال الوردية = (ساعات الإنتاج + وقت تغيير الصنف) ÷ ساعات التشغيل اليومية. الهادر هو الوقت غير المستغل بعد خصم تغيير الصنف.',
// // // // //                     style: TextStyle(fontSize: 11)),
// // // // //               ],
// // // // //             ),
// // // // //           ),
// // // // //         ],
// // // // //       ],
// // // // //     );
// // // // //   }

// // // // //   @override
// // // // //   Widget build(BuildContext context) {
// // // // //     return Directionality(
// // // // //       textDirection: TextDirection.rtl,
// // // // //       child: Scaffold(
// // // // //         appBar: AppBar(
// // // // //           toolbarHeight: 46,
// // // // //           title: const Text('تخطيط إنتاج الموالح', style: TextStyle(fontSize: 16)),
// // // // //           actions: [
// // // // //             IconButton(onPressed: _load, icon: const Icon(Icons.refresh))
// // // // //           ],
// // // // //           bottom: PreferredSize(
// // // // //             preferredSize: const Size.fromHeight(38),
// // // // //             child: SizedBox(height: 38, child: TabBar(
// // // // //               controller: _tabs, isScrollable: true,
// // // // //               labelPadding: const EdgeInsets.symmetric(horizontal: 12),
// // // // //               indicatorSize: TabBarIndicatorSize.label,
// // // // //               tabs: const [
// // // // //                 Tab(height: 36, text: 'الأوردرات'),
// // // // //                 Tab(height: 36, text: 'تحليل الطاقة'),
// // // // //                 Tab(height: 36, text: 'الإعدادات'),
// // // // //                 Tab(height: 36, text: 'الخطط'),
// // // // //                 Tab(height: 36, text: 'المعاينة'),
// // // // //               ],
// // // // //             )),
// // // // //           ),
// // // // //         ),
// // // // //         body: _loading
// // // // //             ? const Center(child: CircularProgressIndicator())
// // // // //             : _error != null
// // // // //                 ? Center(
// // // // //                     child: Padding(
// // // // //                         padding: const EdgeInsets.all(16),
// // // // //                         child: Text(_error!, textAlign: TextAlign.center)))
// // // // //                 : TabBarView(controller: _tabs, children: [
// // // // //                     _ordersTab(),
// // // // //                     _capacityAnalysisTab(),
// // // // //                     _settingsTab(),
// // // // //                     _plansTab(),
// // // // //                     _previewTab(),
// // // // //                   ]),
// // // // //       ),
// // // // //     );
// // // // //   }
// // // // // }
// // // // import 'package:flutter/material.dart';
// // // // import 'package:flutter/services.dart';
// // // // import 'package:intl/intl.dart' show DateFormat, NumberFormat;
// // // // import 'package:supabase_flutter/supabase_flutter.dart';

// // // // class CitrusPlanningPage extends StatefulWidget {
// // // //   const CitrusPlanningPage({super.key});

// // // //   @override
// // // //   State<CitrusPlanningPage> createState() => _CitrusPlanningPageState();
// // // // }

// // // // class _CitrusPlanningPageState extends State<CitrusPlanningPage>
// // // //     with SingleTickerProviderStateMixin {
// // // //   final SupabaseClient db = Supabase.instance.client;
// // // //   late final TabController _tabs;

// // // //   bool _loading = false;
// // // //   bool _saving = false;
// // // //   String? _error;

// // // //   DateTime _from = DateTime.now();
// // // //   DateTime _to = DateTime.now().add(const Duration(days: 7));

// // // //   List<Map<String, dynamic>> _orders = []; // Accepted actual orders used by planning engine
// // // //   List<Map<String, dynamic>> _displayOrders = []; // All eligible view8 orders shown in Orders tab
// // // //   List<Map<String, dynamic>> _items = [];
// // // //   List<Map<String, dynamic>> _grades = [];
// // // //   List<Map<String, dynamic>> _plans = [];
// // // //   final Set<String> _selectedOrderKeys = {};
// // // //   String? _selectedPlanId;
// // // //   List<Map<String, dynamic>> _selectedPlanSegments = [];
// // // //   bool _planDetailsLoading = false;
// // // //   List<Map<String, dynamic>> _weekdayShifts = [];
// // // //   List<Map<String, dynamic>> _dailyShifts = [];

// // // //   final Map<String, double> _rawEdits = {};
// // // //   final Map<String, double> _line1EffEdits = {};
// // // //   final Map<String, double> _line2EffEdits = {};
// // // //   final TextEditingController _planName =
// // // //       TextEditingController(text: 'خطة تشغيل');
// // // //   int _changeover = 30;
// // // //   int _pickLead = 1;
// // // //   double _dailyOperatingHours = 9;
// // // //   int _forwardPlanningDays = 3;
// // // //   double _selectedPlanDailyHours = 0;
// // // //   String _ordersItemFilter = '__all__';
// // // //   String _ordersStatusFilter = '__all__';
// // // //   String _previewItemFilter = '__all__';

// // // //   @override
// // // //   void initState() {
// // // //     super.initState();
// // // //     _tabs = TabController(length: 5, vsync: this);
// // // //     _load();
// // // //   }

// // // //   @override
// // // //   void dispose() {
// // // //     _tabs.dispose();
// // // //     _planName.dispose();
// // // //     super.dispose();
// // // //   }

// // // //   String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
// // // //   double _n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
// // // //   String _fmt(dynamic v, [int decimals = 2]) =>
// // // //       NumberFormat('#,##0.${'0' * decimals}').format(_n(v));

// // // //   /// The report uses Planning_Orders.workflow_status as the lifecycle source.
// // // //   /// Weekly planning rows keep their explicit 'خطة' status from view8.
// // // //   String _orderStatus(Map<String, dynamic> row) {
// // // //     final viewStatus = '${row['status'] ?? ''}'.trim();
// // // //     final actualOrder = row['ActualOrder'];
// // // //     final isWeeklyPlan = actualOrder == 0 ||
// // // //         actualOrder == false ||
// // // //         '$actualOrder'.trim() == '0' ||
// // // //         viewStatus == 'خطة';
// // // //     if (isWeeklyPlan) return viewStatus;

// // // //     final workflowStatus = '${row['workflow_status'] ?? ''}'.trim();
// // // //     return workflowStatus.isNotEmpty ? workflowStatus : 'انتظار';
// // // //   }

// // // //   void _toast(String message) {
// // // //     if (!mounted) return;
// // // //     ScaffoldMessenger.of(context)
// // // //         .showSnackBar(SnackBar(content: Text(message)));
// // // //   }

// // // //   Future<void> _load() async {
// // // //     setState(() {
// // // //       _loading = true;
// // // //       _error = null;
// // // //     });
// // // //     try {
// // // //       final res = await Future.wait([
// // // //         db
// // // //             .from('view8')
// // // //             .select(
// // // //               'Serial,SubID,ShippingDate,CustomerName,Items,Class,PalletsCount,balance,AcceptedForOperation,status,workflow_status,ActualOrder',
// // // //             )
// // // //             .order('ShippingDate'),
// // // //         db.from('citrus_item_capacity').select().eq('active', true),
// // // //         db.from('citrus_item_grade_yields').select(),
// // // //         db
// // // //             .from('citrus_plans')
// // // //             .select()
// // // //             .order('created_at', ascending: false)
// // // //             .limit(50),
// // // //         db
// // // //             .from('citrus_planning_settings')
// // // //             .select()
// // // //             .eq('setting_id', true)
// // // //             .maybeSingle(),
// // // //         db.from('citrus_weekday_shifts').select(),
// // // //         db
// // // //             .from('citrus_daily_shifts')
// // // //             .select()
// // // //             .gte('work_date', _iso(_from))
// // // //             .lte('work_date', _iso(_to)),
// // // //       ]);

// // // //       final viewRows = List<Map<String, dynamic>>.from(res[0] as List);
// // // //       final orderIds = viewRows.map((r) => r['SubID']).where((v) => v != null).toSet().toList();
// // // //       final adjustedRows = orderIds.isEmpty
// // // //           ? <dynamic>[]
// // // //           : await db.from('Planning_Orders')
// // // //               .select('order_id, adjusted_shipping_date')
// // // //               .inFilter('order_id', orderIds);
// // // //       final adjustedDateById = <String, String>{};
// // // //       for (final item in adjustedRows) {
// // // //         final value = item['adjusted_shipping_date'];
// // // //         if (value != null && '$value'.trim().isNotEmpty) {
// // // //           adjustedDateById['${item['order_id']}'] = '$value'.substring(0, 10);
// // // //         }
// // // //       }
// // // //       for (final row in viewRows) {
// // // //         final isPlan = _orderStatus(row) == 'خطة';
// // // //         final originalDate = '${row['ShippingDate'] ?? ''}';
// // // //         final adjustedDate = adjustedDateById['${row['SubID']}'];
// // // //         row['planning_shipping_date'] = (!isPlan && adjustedDate != null)
// // // //             ? adjustedDate
// // // //             : (originalDate.isEmpty ? null : originalDate.substring(0, 10));
// // // //       }
// // // //       final eligibleRows = viewRows.where((r) {
// // // //         final status = _orderStatus(r);
// // // //         final effectiveDate = DateTime.tryParse('${r['planning_shipping_date'] ?? ''}');
// // // //         final inRange = effectiveDate != null &&
// // // //             !effectiveDate.isBefore(DateTime(_from.year, _from.month, _from.day)) &&
// // // //             !effectiveDate.isAfter(DateTime(_to.year, _to.month, _to.day));
// // // //         return inRange && const {'خطة', 'انتظار', 'تحت التشغيل'}.contains(status);
// // // //       }).toList();

// // // //       // Reject a complete non-plan order when its total required-production
// // // //       // balance is negative. Repeated view8 rows for the same item are counted
// // // //       // once (maximum balance), matching the order-group pallet calculation.
// // // //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// // // //       for (final row in eligibleRows) {
// // // //         orderGroups.putIfAbsent(_orderSelectionKey(row), () => []).add(row);
// // // //       }
// // // //       final rejectedOrderKeys = <String>{};
// // // //       for (final entry in orderGroups.entries) {
// // // //         final rows = entry.value;
// // // //         if (rows.isEmpty || rows.every((r) => _orderStatus(r) == 'خطة')) {
// // // //           continue;
// // // //         }
// // // //         final itemGroups = <String, List<Map<String, dynamic>>>{};
// // // //         for (final row in rows) {
// // // //           itemGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // //         }
// // // //         final totalRequired = itemGroups.values.fold<double>(0, (sum, group) {
// // // //           final values = group.map((r) => _n(r['balance']));
// // // //           return sum + (values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b));
// // // //         });
// // // //         if (totalRequired < 0) rejectedOrderKeys.add(entry.key);
// // // //       }
// // // //       _displayOrders = eligibleRows
// // // //           .where((r) => !rejectedOrderKeys.contains(_orderSelectionKey(r)))
// // // //           .toList();

// // // //       // Planning input is controlled by the user's row selections.
// // // //       final availableKeys = _displayOrders.map(_orderSelectionKey).toSet();
// // // //       _selectedOrderKeys.removeWhere((key) => !availableKeys.contains(key));
// // // //       _orders = _selectedRows();
// // // //       _items = List<Map<String, dynamic>>.from(res[1] as List);
// // // //       _grades = List<Map<String, dynamic>>.from(res[2] as List);
// // // //       // Seed missing item and Grade 1 master keys from the actual order rows.
// // // //       // Existing capacities and percentages are never overwritten.
// // // //       await _syncMasterKeysFromView8();
// // // //       _plans = List<Map<String, dynamic>>.from(res[3] as List);
// // // //       if (_plans.isNotEmpty) {
// // // //         final latestId = '${_plans.first['plan_id']}';
// // // //         if (_selectedPlanId == null ||
// // // //             !_plans.any((p) => '${p['plan_id']}' == _selectedPlanId)) {
// // // //           _selectedPlanId = latestId;
// // // //         }
// // // //         await _loadPlanDetails(_selectedPlanId!);
// // // //       } else {
// // // //         _selectedPlanId = null;
// // // //         _selectedPlanSegments = [];
// // // //       }
// // // //       _weekdayShifts = List<Map<String, dynamic>>.from(res[5] as List);
// // // //       _dailyShifts = List<Map<String, dynamic>>.from(res[6] as List);
// // // //       final settings = res[4] as Map<String, dynamic>?;
// // // //       if (settings != null) {
// // // //         _changeover = (settings['changeover_minutes'] as num?)?.toInt() ?? 30;
// // // //         _pickLead = (settings['pick_lead_days'] as num?)?.toInt() ?? 1;
// // // //         _dailyOperatingHours = _n(settings['daily_operating_hours'] ?? 9);
// // // //         _forwardPlanningDays =
// // // //             (settings['forward_planning_days'] as num?)?.toInt() ?? 3;
// // // //         _hangarCapacityRaw = _n(settings['hangar_capacity_raw_tons']);
// // // //       }
// // // //     } catch (e) {
// // // //       _error =
// // // //           'تعذر تحميل البيانات. تأكد من view8 وأسماء أعمدته وصلاحيات الجداول.\n$e';
// // // //     } finally {
// // // //       if (mounted) setState(() => _loading = false);
// // // //     }
// // // //   }

// // // //   Future<void> _syncMasterKeysFromView8() async {
// // // //     if (_displayOrders.isEmpty) return;

// // // //     final itemRows = <String, Map<String, dynamic>>{};
// // // //     final gradeRows = <String, Map<String, dynamic>>{};

// // // //     for (final order in _displayOrders) {
// // // //       final sourceValue = '${order['Items'] ?? ''}'.trim();
// // // //       if (sourceValue.isEmpty) continue;
// // // //       final existingItem = _item(sourceValue);
// // // //       final sourceItem =
// // // //           existingItem == null ? sourceValue : '${existingItem['item_code']}';

// // // //       // Reuse an existing master item by code OR name; create only if absent.
// // // //       if (existingItem == null)
// // // //         itemRows.putIfAbsent(
// // // //             sourceItem,
// // // //             () => {
// // // //                   'item_code': sourceItem,
// // // //                   'item_name': sourceValue,
// // // //                   'line1_raw_tph': 0,
// // // //                   'line2_raw_tph': 0,
// // // //                   'pallet_weight_kg': 0,
// // // //                   'line1_efficiency_pct': 100,
// // // //                   'line2_efficiency_pct': 100,
// // // //                   'active': true,
// // // //                   'notes':
// // // //                       'Auto-created from view8; capacity requires configuration.',
// // // //                 });

// // // //       const grade = 'G1';
// // // //       const gradeKeySuffix = '|G1';
// // // //       final gradeKey = '$sourceItem$gradeKeySuffix';
// // // //       gradeRows.putIfAbsent(
// // // //           gradeKey,
// // // //           () => {
// // // //                 'item_code': sourceItem,
// // // //                 'grade_code': grade,
// // // //                 'grade_name': 'الدرجة الأولى',
// // // //                 'yield_pct': 0,
// // // //               });
// // // //     }

// // // //     if (itemRows.isNotEmpty) {
// // // //       await db.from('citrus_item_capacity').upsert(
// // // //             itemRows.values.toList(),
// // // //             onConflict: 'item_code',
// // // //             ignoreDuplicates: true,
// // // //           );
// // // //     }

// // // //     if (gradeRows.isNotEmpty) {
// // // //       await db.from('citrus_item_grade_yields').upsert(
// // // //             gradeRows.values.toList(),
// // // //             onConflict: 'item_code,grade_code',
// // // //             ignoreDuplicates: true,
// // // //           );
// // // //     }

// // // //     // Reload canonical master rows, including any pre-existing configured data.
// // // //     final refreshed = await Future.wait([
// // // //       db.from('citrus_item_capacity').select().eq('active', true),
// // // //       db.from('citrus_item_grade_yields').select(),
// // // //     ]);
// // // //     _items = List<Map<String, dynamic>>.from(refreshed[0] as List);
// // // //     _grades = List<Map<String, dynamic>>.from(refreshed[1] as List);
// // // //   }

// // // //   String _norm(String? value) =>
// // // //       (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

// // // //   Map<String, dynamic>? _item(String codeOrName) {
// // // //     final key = _norm(codeOrName);
// // // //     for (final x in _items) {
// // // //       if (_norm('${x['item_code']}') == key ||
// // // //           _norm('${x['item_name']}') == key) {
// // // //         return x;
// // // //       }
// // // //     }
// // // //     return null;
// // // //   }

// // // //   /// Resolve the order's Items value (which may be item_code OR item_name)
// // // //   /// to the canonical master item_code used by all planning tables.
// // // //   String _canonicalItemCode(dynamic orderItemValue) {
// // // //     final item = _item('${orderItemValue ?? ''}');
// // // //     return item == null
// // // //         ? '${orderItemValue ?? ''}'.trim()
// // // //         : '${item['item_code']}';
// // // //   }

// // // //   String _gradeCode(dynamic value) {
// // // //     final raw = '${value ?? ''}'
// // // //         .trim()
// // // //         .toLowerCase()
// // // //         .replaceAll('_', '')
// // // //         .replaceAll('-', '')
// // // //         .replaceAll(' ', '');
// // // //     // Normalize the actual labels commonly returned by view8, e.g. class1.
// // // //     if (raw == 'g1' ||
// // // //         raw == '1' ||
// // // //         raw == 'class1' ||
// // // //         raw.contains('اول') ||
// // // //         raw.contains('first')) return 'G1';
// // // //     if (raw == 'g2' ||
// // // //         raw == '2' ||
// // // //         raw == 'class2' ||
// // // //         raw.contains('ثان') ||
// // // //         raw.contains('second')) return 'G2';
// // // //     if (raw == 'g3' ||
// // // //         raw == '3' ||
// // // //         raw == 'class3' ||
// // // //         raw.contains('ثال') ||
// // // //         raw.contains('third')) return 'G3';
// // // //     if (raw == 'reject' ||
// // // //         raw == 'classreject' ||
// // // //         raw.contains('رفض') ||
// // // //         raw.contains('مرفوض')) return 'REJECT';
// // // //     return raw.isEmpty ? 'G1' : raw;
// // // //   }

// // // //   double _gradePct(String itemCode, String gradeCode) {
// // // //     for (final g in _grades) {
// // // //       if ('${g['item_code']}' == itemCode && '${g['grade_code']}' == gradeCode)
// // // //         return _n(g['yield_pct']);
// // // //     }
// // // //     return 0;
// // // //   }

// // // //   String _orderGroupKey(Map<String, dynamic> o) =>
// // // //       '${o['SubID'] ?? o['Serial'] ?? ''}|${_canonicalItemCode(o['Items'])}';

// // // //   // For weekly-plan orders use the order quantity. For all other statuses,
// // // //   // use the remaining required-production balance (never the original order qty).
// // // //   // Repeated view8 rows are counted once using the maximum value in the group.
// // // //   double _groupPallets(List<Map<String, dynamic>> rows) {
// // // //     if (rows.isEmpty) return 0;
// // // //     final isPlan = rows.every((row) => _orderStatus(row) == 'خطة');
// // // //     var maximum = double.negativeInfinity;
// // // //     for (final row in rows) {
// // // //       final value = isPlan ? _n(row['PalletsCount']) : _n(row['balance']);
// // // //       if (value > maximum) maximum = value;
// // // //     }
// // // //     return maximum.isFinite ? maximum : 0;
// // // //   }

// // // //   double _orderGroupProductTons(List<Map<String, dynamic>> rows) {
// // // //     if (rows.isEmpty) return 0;
// // // //     final item = _item(_canonicalItemCode(rows.first['Items']));
// // // //     final palletWeightKg = _n(item?['pallet_weight_kg']);
// // // //     return _groupPallets(rows) * palletWeightKg / 1000;
// // // //   }

// // // //   double _orderGrade1Tons(Map<String, dynamic> order) {
// // // //     final key = _orderGroupKey(order);
// // // //     final rows = _orders
// // // //         .where((row) =>
// // // //             _orderGroupKey(row) == key && _gradeCode(row['Class']) == 'G1')
// // // //         .toList();
// // // //     return _orderGroupProductTons(rows.isEmpty ? [order] : rows);
// // // //   }

// // // //   /// Sum each distinct order group once, then convert G1 product tons to raw tons.
// // // //   double _grade1DemandForRows(List<Map<String, dynamic>> rows) {
// // // //     final groups = <String, List<Map<String, dynamic>>>{};
// // // //     for (final row in rows.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // //     }
// // // //     return groups.values
// // // //         .fold<double>(0, (sum, group) => sum + _orderGroupProductTons(group));
// // // //   }

// // // //   double _rawNeedForOrder(List<Map<String, dynamic>> rows) {
// // // //     if (rows.isEmpty) return 0;
// // // //     final item = _canonicalItemCode(rows.first['Items']);
// // // //     final grade1Yield = _gradePct(item, 'G1');
// // // //     if (grade1Yield <= 0) return 0;
// // // //     return _grade1DemandForRows(rows) / (grade1Yield / 100);
// // // //   }

// // // //   double _lineEfficiency(String itemCode, int line) {
// // // //     final item = _item(itemCode);
// // // //     if (item == null) return 0;
// // // //     return line == 1
// // // //         ? (_line1EffEdits[itemCode] ?? _n(item['line1_efficiency_pct']))
// // // //         : (_line2EffEdits[itemCode] ?? _n(item['line2_efficiency_pct']));
// // // //   }

// // // //   double _effectiveCapacity(Map<String, dynamic> item) {
// // // //     final code = '${item['item_code']}';
// // // //     return _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100 +
// // // //         _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// // // //   }

// // // //   int _minutesForDate(DateTime date) {
// // // //     final key = _iso(date);
// // // //     // A date-specific record can mark a day as non-working. Working-day
// // // //     // duration itself is controlled by the manually entered daily hours.
// // // //     for (final row in _dailyShifts) {
// // // //       if ('${row['work_date']}'.substring(0, 10) == key &&
// // // //           row['is_working_day'] != true) return 0;
// // // //     }
// // // //     final weekday = date.weekday % 7; // Sunday=0, Friday=5
// // // //     for (final row in _weekdayShifts) {
// // // //       if (_n(row['weekday']).toInt() == weekday &&
// // // //           row['is_working_day'] != true) return 0;
// // // //     }
// // // //     return (_dailyOperatingHours * 60).round();
// // // //   }

// // // //   int _timeMinutes(String value) {
// // // //     final parts = value.split(':');
// // // //     if (parts.length < 2) return 0;
// // // //     return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
// // // //   }

// // // //   DateTime _nextWorkDate(DateTime date) {
// // // //     var next = date.add(const Duration(days: 1));
// // // //     var guard = 0;
// // // //     while (_minutesForDate(next) <= 0 && guard < 370) {
// // // //       next = next.add(const Duration(days: 1));
// // // //       guard++;
// // // //     }
// // // //     return next;
// // // //   }

// // // //   // ======================================================================
// // // //   //  محرك الجدولة المحسّن — كله داخل هذا الـ State (بدون أي كلاس خارجي)
// // // //   //
// // // //   //  المرحلة 1 (قواعد يومية ذكية):
// // // //   //   • الصنف الأول = الأقرب موعد شحن، وعند التساوي يُفضَّل استمرار آخر صنف.
// // // //   //   • الصنف الثاني لا يُختار إلا إذا كان عاجلاً أو مكسبه ≥ ضعف وقت التغيير.
// // // //   //   • ملء الهادر: لو بقي وقت يُقدَّم إنتاج أوردرات من نفس الصنف الجاري
// // // //   //     (بدون تغيير صنف) بحد أقصى سعة الهنجر وعدد أيام تقديم محدد.
// // // //   //   • فحص التأخير: كل مقطع يُقارن بموعد شحنه، والتأخير يظهر في التنبيه.
// // // //   //   • الأيام تُبنى بـ DateTime(y, m, d+1) لتجنّب خطأ التوقيت الصيفي.
// // // //   //
// // // //   //  المرحلة 2 (بحث محلي):
// // // //   //   • بعد بناء الخطة الجشعة، تُجرَّب بدائل (الصنف الأول/الثاني) لكل يوم،
// // // //   //     وتُحتفظ النسخة الأفضل حسب الدرجة:
// // // //   //       درجة = تأخير + غير مجدول + تقديم زائد + هادر داخلي + دقائق تغيير.
// // // //   //
// // // //   //  المرحلة 3 (حل رياضي MILP) تحتاج Solver خارجي، لذلك غير مضمّنة هنا؛
// // // //   //  البحث المحلي أعلاه هو البديل الذي يعمل داخل التطبيق.
// // // //   // ======================================================================
// // // //   double _hangarCapacityRaw = 0; // طن خام — 0 تعني بدون حد
// // // //   double _planLateRaw = 0; // خام مجدول بعد موعد الجاهزية (قبل الشحن بهامش الأمان)
// // // //   double _planTrueLateRaw = 0; // خام مجدول بعد تاريخ الشحن نفسه
// // // //   String _planSummary = ''; // ملخص التحسين لآخر خطة مقترحة

// // // //   List<Map<String, dynamic>> _makeProposal() {
// // // //     // ---------------- معاملات الضبط (عدّلها حسب واقع التشغيل) ----------------
// // // //     const eps = 0.0001;
// // // //     // لا تغيّر الصنف إلا إذا كان الإنتاج المكتسب ≥ هذا المعامل × وقت التغيير.
// // // //     const secondItemMinGainFactor = 2.0;
// // // //     // true = احسب تغيير صنف عند بداية اليوم إن اختلف عن آخر صنف أمس.
// // // //     const chargeChangeoverAcrossDays = false;
// // // //     // أقصى تقديم للإنتاج خارج نافذة _forwardPlanningDays (لملء الهادر).
// // // //     // التخزين المبرّد غير محدود، فلا سقف عملياً (400 = كامل مدى الخطة).
// // // //     const extraPullAheadDays = 400;
// // // //     // هامش الأمان: يجب أن ينتهي الإنتاج قبل تاريخ الشحن بهذا العدد من الأيام
// // // //     // (يُخزَّن في الثلاجات). 1 = يوم كامل احتياطي لمواجهة الأعطال.
// // // //     const dueOffsetDays = 1;
// // // //     const searchBudgetMs = 1500;
// // // //     const maxSearchPasses = 4;
// // // //     const latePenaltyPerTonDay = 1000.0;
// // // //     const unplannedPenaltyPerTonDay = 1000.0;
// // // //     // التأخير عن موعد الشحن الفعلي (وليس عن الهامش فقط) أخطر بكثير.
// // // //     const trueLatePenaltyPerTonDay = 20000.0;
// // // //     // الإنتاج المبكر مرغوب (تخزين مبرّد) فلا يُعاقَب عليه.
// // // //     const earlyPenaltyPerTonDay = 0.0;

// // // //     _planLateRaw = 0;
// // // //     _planTrueLateRaw = 0;
// // // //     _planSummary = '';

// // // //     final d0 = DateTime(_from.year, _from.month, _from.day);
// // // //     final lastDate = DateTime(_to.year, _to.month, _to.day);
// // // //     int dayNum(DateTime d) => DateTime.utc(d.year, d.month, d.day)
// // // //         .difference(DateTime.utc(d0.year, d0.month, d0.day))
// // // //         .inDays;

// // // //     // ---------------- أيام الخطة ----------------
// // // //     final days = <DateTime>[];
// // // //     for (var d = d0;
// // // //         !d.isAfter(lastDate) && days.length < 400;
// // // //         d = DateTime(d.year, d.month, d.day + 1)) {
// // // //       days.add(d);
// // // //     }
// // // //     if (days.isEmpty) return [];
// // // //     final dayMinutes = days.map(_minutesForDate).toList();

// // // //     // ---------------- بناء الوظائف (وظيفة لكل أوردر/صنف) ----------------
// // // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // // //     for (final order in _orders) {
// // // //       if (_gradeCode(order['Class']) != 'G1') continue;
// // // //       grouped
// // // //           .putIfAbsent(_canonicalItemCode(order['Items']), () => [])
// // // //           .add(order);
// // // //     }

// // // //     final jCode = <String>[];
// // // //     final jItem = <Map<String, dynamic>>[];
// // // //     final jOrders = <List<Map<String, dynamic>>>[];
// // // //     final jGroups = <Map<String, List<Map<String, dynamic>>>>[];
// // // //     final jRawNeed = <double>[];
// // // //     final jRem0 = <double>[];
// // // //     final jDue = <int>[]; // رقم اليوم (0 = أول يوم في الخطة)
// // // //     final jKey = <String>[];
// // // //     final capacityOf = <String, double>{};

// // // //     for (final entry in grouped.entries) {
// // // //       final itemCode = entry.key;
// // // //       final item = _item(itemCode);
// // // //       if (item == null) continue;
// // // //       final capacity = _effectiveCapacity(item);
// // // //       if (capacity <= 0) continue;

// // // //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// // // //       for (final row in entry.value) {
// // // //         orderGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // //       }

// // // //       var totalRawNeed = 0.0;
// // // //       final startIdx = jCode.length;
// // // //       for (final group in orderGroups.values) {
// // // //         final rawNeed = _rawNeedForOrder(group);
// // // //         if (rawNeed <= 0) continue;
// // // //         totalRawNeed += rawNeed;
// // // //         final head = group.first;
// // // //         final shipValue = head['planning_shipping_date'] ?? head['ShippingDate'];
// // // //         final ship = DateTime.tryParse('$shipValue') ?? lastDate;
// // // //         jCode.add(itemCode);
// // // //         jItem.add(item);
// // // //         jOrders.add(group);
// // // //         jGroups.add(<String, List<Map<String, dynamic>>>{
// // // //           _orderGroupKey(head): group,
// // // //         });
// // // //         jRawNeed.add(rawNeed);
// // // //         jRem0.add(rawNeed);
// // // //         jDue.add(dayNum(ship) - dueOffsetDays);
// // // //         jKey.add('${head['SubID'] ?? head['Serial'] ?? ''}');
// // // //       }

// // // //       // تعديل الخام اليدوي لكل صنف (يُوزَّع نسبياً على أوردرات الصنف).
// // // //       final adjustedTotal = (_rawEdits[itemCode] ?? totalRawNeed)
// // // //           .clamp(0, totalRawNeed)
// // // //           .toDouble();
// // // //       final factor = totalRawNeed <= 0 ? 0.0 : adjustedTotal / totalRawNeed;
// // // //       for (var j = startIdx; j < jCode.length; j++) {
// // // //         jRem0[j] = jRawNeed[j] * factor;
// // // //       }
// // // //       capacityOf[itemCode] = capacity;
// // // //     }
// // // //     if (jCode.isEmpty) return [];

// // // //     final jobsByItem = <String, List<int>>{};
// // // //     for (var j = 0; j < jCode.length; j++) {
// // // //       jobsByItem.putIfAbsent(jCode[j], () => []).add(j);
// // // //     }
// // // //     for (final list in jobsByItem.values) {
// // // //       list.sort((a, b) {
// // // //         final c = jDue[a].compareTo(jDue[b]);
// // // //         return c != 0 ? c : jKey[a].compareTo(jKey[b]);
// // // //       });
// // // //     }
// // // //     final itemCodes = jobsByItem.keys.toList()..sort();
// // // //     final minDueAll = <String, int>{
// // // //       for (final c in itemCodes) c: jDue[jobsByItem[c]!.first],
// // // //     };
// // // //     // التخزين غير محدود: لا سقف على الخام المقدَّم إنتاجه (سعة الهنجر مُتجاهلة).
// // // //     const pullCap = double.infinity;

// // // //     // ====================== المحاكي: يبني خطة كاملة ويقيّمها ======================
// // // //     // overrides: رقم اليوم -> [الصنف الأول] أو [الأول, الثاني]
// // // //     // record=false أثناء البحث (أسرع)، وtrue عند بناء الخطة النهائية.
// // // //     Map<String, dynamic> simulate(Map<int, List<String>> overrides,
// // // //         {bool record = false}) {
// // // //       final rem = List<double>.from(jRem0);
// // // //       final segs = <Map<String, dynamic>>[];
// // // //       final idleByDay =
// // // //           List<double>.generate(days.length, (i) => dayMinutes[i].toDouble());
// // // //       var seq = 1;
// // // //       var latePen = 0.0;
// // // //       var lateRaw = 0.0;
// // // //       var trueLatePen = 0.0;
// // // //       var trueLateRaw = 0.0;
// // // //       var earlyPen = 0.0;
// // // //       var changeoverMin = 0.0;
// // // //       var firstProdDay = -1;
// // // //       var lastProdDay = -1;
// // // //       String? prevLast;
// // // //       var minutesLeft = 0.0;
// // // //       String? lastToday;
// // // //       var producedToday = false;

// // // //       bool hasDemand(String code, int limit) {
// // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // //           if (jDue[j] > limit) break;
// // // //           if (rem[j] > eps) return true;
// // // //         }
// // // //         return false;
// // // //       }

// // // //       double demandMinutes(String code, int limit) {
// // // //         final cap = capacityOf[code] ?? 0;
// // // //         if (cap <= 0) return 0;
// // // //         var sum = 0.0;
// // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // //           if (jDue[j] > limit) break;
// // // //           if (rem[j] > eps) sum += rem[j] / cap * 60.0;
// // // //         }
// // // //         return sum;
// // // //       }

// // // //       int earliestDue(String code, int limit) {
// // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // //           if (jDue[j] > limit) break;
// // // //           if (rem[j] > eps) return jDue[j];
// // // //         }
// // // //         return 1 << 30;
// // // //       }

// // // //       // أفضلية الوظيفة a على b: أقرب موعد، ثم استمرار آخر صنف، ثم الكود.
// // // //       bool better(int a, int b) {
// // // //         if (jDue[a] != jDue[b]) return jDue[a] < jDue[b];
// // // //         final pa = jCode[a] == prevLast;
// // // //         final pb = jCode[b] == prevLast;
// // // //         if (pa != pb) return pa;
// // // //         final c = jCode[a].compareTo(jCode[b]);
// // // //         if (c != 0) return c < 0;
// // // //         return jKey[a].compareTo(jKey[b]) < 0;
// // // //       }

// // // //       // يشغّل أوردرات صنف بترتيب الاستحقاق حتى نفاد الوقت/الطلب/السقف.
// // // //       double runItem(
// // // //           int di, String code, int limit, int chBefore, double rawCap) {
// // // //         final cap = capacityOf[code] ?? 0;
// // // //         if (cap <= 0) return 0;
// // // //         var produced = 0.0;
// // // //         var firstSeg = true;
// // // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // // //           if (minutesLeft <= eps || produced >= rawCap - eps) break;
// // // //           if (jDue[j] > limit) break;
// // // //           if (rem[j] <= eps) continue;
// // // //           final availRaw = cap * minutesLeft / 60.0;
// // // //           var seg = rem[j] < availRaw ? rem[j] : availRaw;
// // // //           if (seg > rawCap - produced) seg = rawCap - produced;
// // // //           if (seg <= eps) continue;
// // // //           final hours = seg / cap;

// // // //           final lateDays = di - jDue[j];
// // // //           final shipLate = di - (jDue[j] + dueOffsetDays);
// // // //           if (shipLate > 0) {
// // // //             trueLatePen += seg * shipLate;
// // // //             trueLateRaw += seg;
// // // //           }
// // // //           if (lateDays > 0) {
// // // //             latePen += seg * lateDays;
// // // //             lateRaw += seg;
// // // //           } else {
// // // //             final ahead = -lateDays - _forwardPlanningDays;
// // // //             if (ahead > 0) earlyPen += seg * ahead;
// // // //           }

// // // //           if (record) {
// // // //             segs.add({
// // // //               'date': _iso(days[di]),
// // // //               'sequence': seq++,
// // // //               'item': jItem[j],
// // // //               'item_code': code,
// // // //               'orders': jOrders[j],
// // // //               'order_groups': jGroups[j],
// // // //               'raw_need': jRawNeed[j],
// // // //               'raw': seg,
// // // //               'hours': hours,
// // // //               'capacity': cap,
// // // //               'shortage': 0.0,
// // // //               'changeover_before_minutes': firstSeg ? chBefore : 0,
// // // //               'due_day_offset': lateDays, // موجب = متأخر
// // // //             });
// // // //           }
// // // //           rem[j] -= seg;
// // // //           if (rem[j] < eps) rem[j] = 0;
// // // //           minutesLeft -= hours * 60.0;
// // // //           if (minutesLeft < eps) minutesLeft = 0;
// // // //           produced += seg;
// // // //           firstSeg = false;
// // // //           lastToday = code;
// // // //           producedToday = true;
// // // //         }
// // // //         return produced;
// // // //       }

// // // //       for (var di = 0; di < days.length; di++) {
// // // //         if (dayMinutes[di] <= 0) continue;
// // // //         minutesLeft = dayMinutes[di].toDouble();
// // // //         lastToday = null;
// // // //         producedToday = false;
// // // //         final windowIdx = di + _forwardPlanningDays;
// // // //         final pullIdx = windowIdx + extraPullAheadDays;

// // // //         // ---- اختيار الصنف الأول ----
// // // //         String? first;
// // // //         String? overrideSecond;
// // // //         var usedOverride = false;
// // // //         final ov = overrides[di];
// // // //         if (ov != null && ov.isNotEmpty && hasDemand(ov[0], pullIdx)) {
// // // //           first = ov[0];
// // // //           overrideSecond = ov.length > 1 && ov[1] != ov[0] ? ov[1] : null;
// // // //           usedOverride = true;
// // // //         }
// // // //         if (first == null) {
// // // //           var bestJob = -1;
// // // //           for (final limit in [windowIdx, pullIdx]) {
// // // //             for (var j = 0; j < jCode.length; j++) {
// // // //               if (rem[j] <= eps || jDue[j] > limit) continue;
// // // //               if (bestJob < 0 || better(j, bestJob)) bestJob = j;
// // // //             }
// // // //             if (bestJob >= 0) break;
// // // //           }
// // // //           if (bestJob < 0) continue; // لا طلب متاح اليوم
// // // //           first = jCode[bestJob];
// // // //         }

// // // //         // ---- (1) الصنف الأول ----
// // // //         var startCh = 0;
// // // //         if (chargeChangeoverAcrossDays &&
// // // //             prevLast != null &&
// // // //             prevLast != first &&
// // // //             minutesLeft > _changeover + eps) {
// // // //           startCh = _changeover;
// // // //           minutesLeft -= startCh;
// // // //           changeoverMin += startCh;
// // // //         }
// // // //         final inWindow = hasDemand(first, windowIdx);
// // // //         runItem(di, first, inWindow ? windowIdx : pullIdx, startCh,
// // // //             inWindow ? double.infinity : pullCap);

// // // //         // ---- (2) الصنف الثاني (واحد فقط، وبعد تغيير واحد) ----
// // // //         if (minutesLeft > eps && lastToday != null) {
// // // //           final running = lastToday!;
// // // //           final usable = minutesLeft - _changeover;
// // // //           String? sec;
// // // //           var secLimit = windowIdx;
// // // //           if (usedOverride) {
// // // //             if (overrideSecond != null && overrideSecond != running) {
// // // //               if (hasDemand(overrideSecond, windowIdx)) {
// // // //                 sec = overrideSecond;
// // // //               } else if (hasDemand(overrideSecond, pullIdx)) {
// // // //                 sec = overrideSecond;
// // // //                 secLimit = pullIdx;
// // // //               }
// // // //               if (usable <= eps) sec = null;
// // // //             }
// // // //           } else if (usable > eps) {
// // // //             var bDue = 0;
// // // //             var bGain = 0.0;
// // // //             for (final c in itemCodes) {
// // // //               if (c == running || !hasDemand(c, windowIdx)) continue;
// // // //               final dem = demandMinutes(c, windowIdx);
// // // //               final gain = dem < usable ? dem : usable;
// // // //               final due = earliestDue(c, windowIdx);
// // // //               final ok =
// // // //                   due <= di || gain >= secondItemMinGainFactor * _changeover;
// // // //               if (!ok) continue;
// // // //               if (sec == null ||
// // // //                   due < bDue ||
// // // //                   (due == bDue && gain > bGain + eps)) {
// // // //                 sec = c;
// // // //                 bDue = due;
// // // //                 bGain = gain;
// // // //               }
// // // //             }
// // // //           }
// // // //           if (sec != null) {
// // // //             minutesLeft -= _changeover;
// // // //             changeoverMin += _changeover;
// // // //             runItem(di, sec, secLimit, _changeover,
// // // //                 secLimit == windowIdx ? double.infinity : pullCap);
// // // //           }
// // // //         }

// // // //         // ---- (3) ملء الهادر بتقديم أوردرات من نفس الصنف الجاري ----
// // // //         if (minutesLeft > eps && lastToday != null) {
// // // //           runItem(di, lastToday!, pullIdx, 0, pullCap);
// // // //         }

// // // //         if (producedToday) {
// // // //           idleByDay[di] = minutesLeft;
// // // //           if (firstProdDay < 0) firstProdDay = di;
// // // //           lastProdDay = di;
// // // //           prevLast = lastToday;
// // // //         }
// // // //       }

// // // //       // ---- التقييم ----
// // // //       var idleMin = 0.0; // الهادر الداخلي فقط (بين أول وآخر يوم إنتاج)
// // // //       if (firstProdDay >= 0) {
// // // //         for (var d = firstProdDay; d <= lastProdDay; d++) {
// // // //           if (dayMinutes[d] > 0) idleMin += idleByDay[d];
// // // //         }
// // // //       }
// // // //       var unplannedRaw = 0.0;
// // // //       var unplannedPen = 0.0;
// // // //       for (var j = 0; j < rem.length; j++) {
// // // //         if (rem[j] > eps) {
// // // //           unplannedRaw += rem[j];
// // // //           final dl = days.length - jDue[j];
// // // //           unplannedPen += rem[j] * (dl < 1 ? 1 : dl);
// // // //         }
// // // //       }
// // // //       final score = trueLatePen * trueLatePenaltyPerTonDay +
// // // //           latePen * latePenaltyPerTonDay +
// // // //           unplannedPen * unplannedPenaltyPerTonDay +
// // // //           earlyPen * earlyPenaltyPerTonDay +
// // // //           idleMin +
// // // //           changeoverMin;
// // // //       return <String, dynamic>{
// // // //         'score': score,
// // // //         'segs': segs,
// // // //         'lateRaw': lateRaw,
// // // //         'trueLateRaw': trueLateRaw,
// // // //         'unplannedRaw': unplannedRaw,
// // // //         'idleMin': idleMin,
// // // //         'changeoverMin': changeoverMin,
// // // //       };
// // // //     }

// // // //     // ====================== البحث المحلي ======================
// // // //     final baseline = simulate(<int, List<String>>{});
// // // //     var best = baseline;
// // // //     var bestOv = <int, List<String>>{};
// // // //     final sw = Stopwatch()..start();
// // // //     // جولات: تحسين يوم-يوم، ثم تحسين يومين متجاورين معاً للخروج من الحلول العالقة.
// // // //     for (var round = 0; round < 3; round++) {
// // // //     var improved = true;
// // // //     var pass = 0;
// // // //     while (improved &&
// // // //         pass < maxSearchPasses &&
// // // //         sw.elapsedMilliseconds < searchBudgetMs) {
// // // //       improved = false;
// // // //       pass++;
// // // //       for (var di = 0; di < days.length; di++) {
// // // //         if (dayMinutes[di] <= 0) continue;
// // // //         if (sw.elapsedMilliseconds >= searchBudgetMs) break;
// // // //         final limit = di + _forwardPlanningDays + extraPullAheadDays;
// // // //         final relevant = itemCodes.where((c) => minDueAll[c]! <= limit).toList()
// // // //           ..sort((a, b) => minDueAll[a]!.compareTo(minDueAll[b]!));
// // // //         final top = relevant.length > 8 ? relevant.sublist(0, 8) : relevant;
// // // //         final alts = <List<String>?>[null];
// // // //         for (final a in top) {
// // // //           alts.add([a]);
// // // //           for (final b in top) {
// // // //             if (b != a) alts.add([a, b]);
// // // //           }
// // // //         }
// // // //         for (final alt in alts) {
// // // //           final trial = Map<int, List<String>>.from(bestOv);
// // // //           if (alt == null) {
// // // //             if (!trial.containsKey(di)) continue;
// // // //             trial.remove(di);
// // // //           } else {
// // // //             trial[di] = alt;
// // // //           }
// // // //           final r = simulate(trial);
// // // //           if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
// // // //             best = r;
// // // //             bestOv = trial;
// // // //             improved = true;
// // // //           }
// // // //         }
// // // //       }
// // // //     }

// // // //     // ---- مرحلة الأزواج: تغيير يومين متجاورين في آن واحد ----
// // // //     // بعض التحسينات (مثل نقل صنف من يوم ليوم) لا تظهر إلا بتغيير يومين معاً.
// // // //     List<List<String>?> altsFor(int di, int k) {
// // // //       final lim = di + _forwardPlanningDays + extraPullAheadDays;
// // // //       final rel = itemCodes.where((c) => minDueAll[c]! <= lim).toList()
// // // //         ..sort((a, b) => minDueAll[a]!.compareTo(minDueAll[b]!));
// // // //       final top = rel.length > k ? rel.sublist(0, k) : rel;
// // // //       final out = <List<String>?>[null];
// // // //       for (final a in top) {
// // // //         out.add([a]);
// // // //         for (final b in top) {
// // // //           if (b != a) out.add([a, b]);
// // // //         }
// // // //       }
// // // //       return out;
// // // //     }

// // // //     var pairImproved = false;
// // // //     for (var di = 0; di < days.length; di++) {
// // // //       if (sw.elapsedMilliseconds >= searchBudgetMs) break;
// // // //       if (dayMinutes[di] <= 0) continue;
// // // //       var dj = di + 1;
// // // //       while (dj < days.length && dayMinutes[dj] <= 0) {
// // // //         dj++;
// // // //       }
// // // //       if (dj >= days.length) break;
// // // //       final altsA = altsFor(di, 6);
// // // //       final altsB = altsFor(dj, 6);
// // // //       for (final a in altsA) {
// // // //         if (sw.elapsedMilliseconds >= searchBudgetMs) break;
// // // //         for (final b in altsB) {
// // // //           final trial = Map<int, List<String>>.from(bestOv);
// // // //           if (a == null) {
// // // //             trial.remove(di);
// // // //           } else {
// // // //             trial[di] = a;
// // // //           }
// // // //           if (b == null) {
// // // //             trial.remove(dj);
// // // //           } else {
// // // //             trial[dj] = b;
// // // //           }
// // // //           final r = simulate(trial);
// // // //           if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
// // // //             best = r;
// // // //             bestOv = trial;
// // // //             pairImproved = true;
// // // //           }
// // // //         }
// // // //       }
// // // //     }
// // // //     if (!pairImproved) break;
// // // //     }

// // // //     // ====================== الخطة النهائية ======================
// // // //     final finalRes = simulate(bestOv, record: true);
// // // //     _planLateRaw = finalRes['lateRaw'] as double;
// // // //     _planTrueLateRaw = finalRes['trueLateRaw'] as double;
// // // //     String hrs(double minutes) => (minutes / 60.0).toStringAsFixed(1);
// // // //     final wasteBefore =
// // // //         (baseline['idleMin'] as double) + (baseline['changeoverMin'] as double);
// // // //     final wasteAfter = (finalRes['idleMin'] as double) +
// // // //         (finalRes['changeoverMin'] as double);
// // // //     _planSummary = 'الهادر + تغيير الصنف: ${hrs(wasteAfter)} ساعة '
// // // //         '(قبل البحث المحلي: ${hrs(wasteBefore)} ساعة)';
// // // //     return finalRes['segs'] as List<Map<String, dynamic>>;
// // // //   }

// // // //   double _selectedRawDemand() {
// // // //     final groups = <String, List<Map<String, dynamic>>>{};
// // // //     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // //     }
// // // //     return groups.values.fold<double>(0, (sum, group) => sum + _rawNeedForOrder(group));
// // // //   }

// // // //   Future<void> _createPlan() async {
// // // //     _orders = _selectedRows();
// // // //     if (_orders.isEmpty) {
// // // //       _toast('لا توجد أوردرات مقبولة في الفترة المحددة.');
// // // //       return;
// // // //     }
// // // //     final issues = <String, int>{};
// // // //     final grade1Orders =
// // // //         _orders.where((o) => _gradeCode(o['Class']) == 'G1').toList();
// // // //     if (grade1Orders.isEmpty) {
// // // //       _toast('لا توجد أوردرات للدرجة الأولى G1 في الفترة المحددة.');
// // // //       return;
// // // //     }
// // // //     for (final o in grade1Orders) {
// // // //       final code = _canonicalItemCode(o['Items']);
// // // //       if (_item(code) == null) {
// // // //         issues['الصنف غير معرف: $code'] =
// // // //             (issues['الصنف غير معرف: $code'] ?? 0) + 1;
// // // //       } else if (_effectiveCapacity(_item(code)!) <= 0) {
// // // //         issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] =
// // // //             (issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] ?? 0) + 1;
// // // //       } else if (_gradePct(code, 'G1') <= 0) {
// // // //         issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] =
// // // //             (issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] ??
// // // //                     0) +
// // // //                 1;
// // // //       } else if (_n(_item(code)?['pallet_weight_kg']) <= 0 ||
// // // //           _groupPallets([o]) <= 0) {
// // // //         issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] =
// // // //             (issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] ??
// // // //                     0) +
// // // //                 1;
// // // //       }
// // // //     }
// // // //     if (issues.isNotEmpty) {
// // // //       final details =
// // // //           issues.entries.map((e) => '• ${e.key}: ${e.value} صف').join('\n');
// // // //       await showDialog<void>(
// // // //         context: context,
// // // //         builder: (ctx) => AlertDialog(
// // // //           title: const Text('لا يمكن إنشاء الخطة — بيانات ناقصة'),
// // // //           content: SingleChildScrollView(child: Text(details)),
// // // //           actions: [
// // // //             TextButton(
// // // //                 onPressed: () => Navigator.pop(ctx),
// // // //                 child: const Text('إغلاق')),
// // // //           ],
// // // //         ),
// // // //       );
// // // //       return;
// // // //     }

// // // //     final proposal = _makeProposal();
// // // //     if (proposal.isEmpty) {
// // // //       _toast('لا توجد طاقة معرفة أو كميات قابلة للتخطيط.');
// // // //       return;
// // // //     }

// // // //     final requiredRaw = _selectedRawDemand();
// // // //     final plannedRaw = proposal.fold<double>(0, (sum, s) => sum + _n(s['raw']));
// // // //     final unplannedRaw = (requiredRaw - plannedRaw).clamp(0, double.infinity);
// // // //     if (unplannedRaw > 0.05 || _planLateRaw > 0.05) {
// // // //       final proceed = await showDialog<bool>(
// // // //         context: context,
// // // //         builder: (ctx) => AlertDialog(
// // // //           title: const Text('تنبيه على الخطة المقترحة'),
// // // //           content: Text(
// // // //             'الخام المطلوب: ${_fmt(requiredRaw)} طن\n'
// // // //             'الخام المجدول: ${_fmt(plannedRaw)} طن\n'
// // // //             'الخام غير المجدول: ${_fmt(unplannedRaw)} طن\n'
// // // //             'الخام المجدول بعد الموعد المطلوب (قبل الشحن بيوم): ${_fmt(_planLateRaw)} طن\n'
// // // //             'منه متأخر عن تاريخ الشحن نفسه: ${_fmt(_planTrueLateRaw)} طن\n\n'
// // // //             '$_planSummary\n\n'
// // // //             'قد يكون السبب محدودية ساعات التشغيل أو الطاقة أو مدة تغيير الأصناف أو عدد أيام الخطة. هل تريد حفظ الخطة المتاحة؟'),
// // // //           actions: [
// // // //             TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('مراجعة الخطة')),
// // // //             FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ الخطة المتاحة')),
// // // //           ],
// // // //         ),
// // // //       );
// // // //       if (proceed != true) return;
// // // //     }

// // // //     setState(() => _saving = true);
// // // //     try {
// // // //       final p = await db
// // // //           .from('citrus_plans')
// // // //           .insert({
// // // //             'plan_name': _planName.text.trim().isEmpty
// // // //                 ? 'خطة تشغيل'
// // // //                 : _planName.text.trim(),
// // // //             'date_from': _iso(_from),
// // // //             'date_to': _iso(_to),
// // // //             'status': 'proposed',
// // // //             'planning_mode': 'shipping_date',
// // // //           })
// // // //           .select()
// // // //           .single();
// // // //       final planId = p['plan_id'];

// // // //       final settings = await db
// // // //           .from('citrus_planning_settings')
// // // //           .select()
// // // //           .eq('setting_id', true)
// // // //           .single();
// // // //       final weekdays = await db.from('citrus_weekday_shifts').select();
// // // //       final daily = await db
// // // //           .from('citrus_daily_shifts')
// // // //           .select()
// // // //           .gte('work_date', _iso(_from))
// // // //           .lte('work_date', _iso(_to));
// // // //       await db.from('citrus_plan_settings_snapshot').insert({
// // // //         'plan_id': planId,
// // // //         'changeover_minutes': settings['changeover_minutes'],
// // // //         'pick_lead_days': settings['pick_lead_days'],
// // // //         'forward_planning_days': _forwardPlanningDays,
// // // //         'daily_operating_hours':
// // // //             settings['daily_operating_hours'] ?? _dailyOperatingHours,
// // // //         'hangar_capacity_raw_tons': settings['hangar_capacity_raw_tons'],
// // // //         'weekday_shifts': weekdays,
// // // //         'daily_shifts': daily,
// // // //       });

// // // //       for (final item in _items) {
// // // //         final code = '${item['item_code']}';
// // // //         final gradeRows = _grades
// // // //             .where((g) =>
// // // //                 '${g['item_code']}' == code && '${g['grade_code']}' == 'G1')
// // // //             .toList();
// // // //         await db.from('citrus_plan_item_snapshots').insert({
// // // //           'plan_id': planId,
// // // //           'item_code': code,
// // // //           'item_name': item['item_name'],
// // // //           'line1_raw_tph': item['line1_raw_tph'],
// // // //           'line2_raw_tph': item['line2_raw_tph'],
// // // //           'pallet_weight_kg': item['pallet_weight_kg'],
// // // //           'line1_efficiency_pct': _lineEfficiency(code, 1),
// // // //           'line2_efficiency_pct': _lineEfficiency(code, 2),
// // // //           'grade_yields': gradeRows,
// // // //           'size_yields': <Map<String, dynamic>>[],
// // // //         });
// // // //       }

// // // //       for (final s in proposal) {
// // // //         final item = s['item'] as Map<String, dynamic>;
// // // //         final raw = _n(s['raw']);
// // // //         final code = '${s['item_code']}';
// // // //         final g1 = _gradePct(code, 'G1');
// // // //         final segment = await db
// // // //             .from('citrus_plan_segments')
// // // //             .insert({
// // // //               'plan_id': planId,
// // // //               'work_date': s['date'],
// // // //               'sequence_no': s['sequence'],
// // // //               'item_code': code,
// // // //               'planned_raw_tons': raw,
// // // //               'projected_grade1_tons': raw * g1 / 100,
// // // //               'projected_grade2_tons': 0,
// // // //               'projected_grade3_tons': 0,
// // // //               'projected_reject_tons': 0,
// // // //               'changeover_before_minutes': s['changeover_before_minutes'] ?? 0,
// // // //             })
// // // //             .select()
// // // //             .single();

// // // //         final sid = segment['segment_id'];
// // // //         final r1 = _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100;
// // // //         final r2 = _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// // // //         final total = r1 + r2;
// // // //         await db.from('citrus_plan_segment_lines').insert([
// // // //           {
// // // //             'segment_id': sid,
// // // //             'line_no': 1,
// // // //             'is_running': r1 > 0,
// // // //             'raw_tph': item['line1_raw_tph'],
// // // //             'efficiency_pct': _lineEfficiency(code, 1),
// // // //             'planned_raw_tons': total == 0 ? 0 : raw * r1 / total
// // // //           },
// // // //           {
// // // //             'segment_id': sid,
// // // //             'line_no': 2,
// // // //             'is_running': r2 > 0,
// // // //             'raw_tph': item['line2_raw_tph'],
// // // //             'efficiency_pct': _lineEfficiency(code, 2),
// // // //             'planned_raw_tons': total == 0 ? 0 : raw * r2 / total
// // // //           },
// // // //         ]);

// // // //         final groups =
// // // //             s['order_groups'] as Map<String, List<Map<String, dynamic>>>;
// // // //         final segmentShare =
// // // //             _n(s['raw_need']) <= 0 ? 0.0 : raw / _n(s['raw_need']);
// // // //         for (final group in groups.values) {
// // // //           if (group.isEmpty) continue;
// // // //           final o = group.first;
// // // //           final pallets = _groupPallets(group);
// // // //           final product = _orderGroupProductTons(group);
// // // //           final allocatedProduct = product * segmentShare;
// // // //           final allocatedRaw = g1 <= 0 ? 0.0 : allocatedProduct / (g1 / 100);
// // // //           await db.from('citrus_plan_order_allocations').insert({
// // // //             'segment_id': sid,
// // // //             'source_sub_id': o['SubID'],
// // // //             'source_serial': o['Serial'],
// // // //             'customer_name': o['CustomerName'],
// // // //             'shipping_date': (o['planning_shipping_date'] ?? o['ShippingDate']) == null
// // // //                 ? null
// // // //                 : '${o['planning_shipping_date'] ?? o['ShippingDate']}'.substring(0, 10),
// // // //             'item_code': code,
// // // //             'grade_code': 'G1',
// // // //             'pack_code': null,
// // // //             'size_code': null,
// // // //             'required_pallets': pallets * segmentShare,
// // // //             'required_product_tons': allocatedProduct,
// // // //             'allocated_product_tons': allocatedProduct,
// // // //             'allocated_raw_tons': allocatedRaw,
// // // //             'priority': 2,
// // // //             'source_snapshot': {
// // // //               'rows': group,
// // // //               'pallets': pallets,
// // // //               'pallet_weight_kg': _n(item['pallet_weight_kg'])
// // // //             },
// // // //           });
// // // //         }
// // // //       }
// // // //       await _load();
// // // //       await _loadPlanDetails('$planId', openPreview: true);
// // // //       _toast('تم إنشاء الخطة وحفظ تفاصيلها والأوردرات المختارة.\n$_planSummary');
// // // //     } catch (e) {
// // // //       _toast('حدث خطأ أثناء إنشاء الخطة: $e');
// // // //     } finally {
// // // //       if (mounted) setState(() => _saving = false);
// // // //     }
// // // //   }

// // // //   Future<void> _approve(String id) async {
// // // //     try {
// // // //       await db.rpc('citrus_approve_plan', params: {'p_plan_id': id});
// // // //       await _load();
// // // //       _toast('تم اعتماد الخطة.');
// // // //     } catch (e) {
// // // //       _toast('تعذر اعتماد الخطة: $e');
// // // //     }
// // // //   }

// // // //   Future<double?> _numberDialog(String title, String value) async {
// // // //     final c = TextEditingController(text: value);
// // // //     return showDialog<double>(
// // // //       context: context,
// // // //       builder: (ctx) => AlertDialog(
// // // //         title: Text(title),
// // // //         content: TextField(
// // // //             controller: c,
// // // //             keyboardType: const TextInputType.numberWithOptions(decimal: true),
// // // //             decoration: const InputDecoration(border: OutlineInputBorder())),
// // // //         actions: [
// // // //           TextButton(
// // // //               onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
// // // //           FilledButton(
// // // //               onPressed: () => Navigator.pop(ctx, double.tryParse(c.text)),
// // // //               child: const Text('حفظ')),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }

// // // //   Future<void> _editItem(Map<String, dynamic> item) async {
// // // //     final code = '${item['item_code']}';
// // // //     final c1 = TextEditingController(text: '${item['line1_raw_tph']}');
// // // //     final c2 = TextEditingController(text: '${item['line2_raw_tph']}');
// // // //     final e1 = TextEditingController(text: '${item['line1_efficiency_pct']}');
// // // //     final e2 = TextEditingController(text: '${item['line2_efficiency_pct']}');
// // // //     final palletWeight =
// // // //         TextEditingController(text: '${item['pallet_weight_kg'] ?? 0}');
// // // //     final ok = await showDialog<bool>(
// // // //       context: context,
// // // //       builder: (ctx) => AlertDialog(
// // // //         title: Text('طاقة ${item['item_name']} — طن خام/ساعة'),
// // // //         content: SingleChildScrollView(
// // // //             child: Column(mainAxisSize: MainAxisSize.min, children: [
// // // //           TextField(
// // // //               controller: c1,
// // // //               keyboardType: TextInputType.number,
// // // //               decoration: const InputDecoration(labelText: 'طاقة الخط الأول')),
// // // //           TextField(
// // // //               controller: e1,
// // // //               keyboardType: TextInputType.number,
// // // //               decoration:
// // // //                   const InputDecoration(labelText: 'كفاءة الخط الأول %')),
// // // //           TextField(
// // // //               controller: c2,
// // // //               keyboardType: TextInputType.number,
// // // //               decoration: const InputDecoration(labelText: 'طاقة الخط الثاني')),
// // // //           TextField(
// // // //               controller: e2,
// // // //               keyboardType: TextInputType.number,
// // // //               decoration:
// // // //                   const InputDecoration(labelText: 'كفاءة الخط الثاني %')),
// // // //           TextField(
// // // //               controller: palletWeight,
// // // //               keyboardType:
// // // //                   const TextInputType.numberWithOptions(decimal: true),
// // // //               decoration:
// // // //                   const InputDecoration(labelText: 'وزن البالتة بالكيلو جرام')),
// // // //         ])),
// // // //         actions: [
// // // //           TextButton(
// // // //               onPressed: () => Navigator.pop(ctx, false),
// // // //               child: const Text('إلغاء')),
// // // //           FilledButton(
// // // //               onPressed: () => Navigator.pop(ctx, true),
// // // //               child: const Text('حفظ')),
// // // //         ],
// // // //       ),
// // // //     );
// // // //     if (ok != true) return;
// // // //     try {
// // // //       if (double.tryParse(palletWeight.text) == null ||
// // // //           double.parse(palletWeight.text) <= 0) {
// // // //         _toast('يجب إدخال وزن بالتة أكبر من صفر.');
// // // //         return;
// // // //       }
// // // //       await db.from('citrus_item_capacity').update({
// // // //         'line1_raw_tph': double.parse(c1.text),
// // // //         'line1_efficiency_pct': double.parse(e1.text),
// // // //         'line2_raw_tph': double.parse(c2.text),
// // // //         'line2_efficiency_pct': double.parse(e2.text),
// // // //         'pallet_weight_kg': double.parse(palletWeight.text),
// // // //       }).eq('item_code', code);
// // // //       await _load();
// // // //     } catch (e) {
// // // //       _toast('تعذر حفظ الطاقة: $e');
// // // //     }
// // // //   }

// // // //   Future<void> _editGrade1Yield(Map<String, dynamic> item) async {
// // // //     final code = '${item['item_code']}';
// // // //     final current = _gradePct(code, 'G1');
// // // //     final value = await _numberDialog(
// // // //       'نسبة الدرجة الأولى للصنف ${item['item_name']} (%)',
// // // //       current.toString(),
// // // //     );
// // // //     if (value == null) return;
// // // //     if (value <= 0 || value > 100) {
// // // //       _toast('يجب أن تكون نسبة الدرجة الأولى أكبر من صفر ولا تتجاوز 100%.');
// // // //       return;
// // // //     }
// // // //     try {
// // // //       await db.from('citrus_item_grade_yields').upsert({
// // // //         'item_code': code,
// // // //         'grade_code': 'G1',
// // // //         'grade_name': 'الدرجة الأولى',
// // // //         'yield_pct': value,
// // // //       }, onConflict: 'item_code,grade_code');
// // // //       await _load();
// // // //     } catch (e) {
// // // //       _toast('تعذر حفظ نسبة الدرجة الأولى: $e');
// // // //     }
// // // //   }

// // // //   Future<void> _datePick(bool isFrom) async {
// // // //     final picked = await showDatePicker(
// // // //         context: context,
// // // //         initialDate: isFrom ? _from : _to,
// // // //         firstDate: DateTime(2020),
// // // //         lastDate: DateTime(2035));
// // // //     if (picked == null) return;
// // // //     setState(() {
// // // //       if (isFrom) {
// // // //         _from = picked;
// // // //         if (_to.isBefore(_from)) _to = _from;
// // // //       } else {
// // // //         _to = picked;
// // // //         if (_to.isBefore(_from)) _from = _to;
// // // //       }
// // // //     });
// // // //     await _load();
// // // //   }

// // // //   Future<void> _copyTableToExcel(String title, List<String> headers,
// // // //       List<List<String>> rows, List<String> totals) async {
// // // //     final buffer = StringBuffer();
// // // //     buffer.writeln(title);
// // // //     buffer.writeln(headers.join('\t'));
// // // //     for (final row in rows) {
// // // //       buffer.writeln(row.join('\t'));
// // // //     }
// // // //     buffer.writeln(totals.join('\t'));
// // // //     await Clipboard.setData(ClipboardData(text: buffer.toString()));
// // // //     _toast('تم نسخ الجدول مع الإجمالي. يمكنك لصقه مباشرة في Excel.');
// // // //   }

// // // //   Widget _tableToolbar(String title, VoidCallback onCopy) {
// // // //     return Padding(
// // // //       padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
// // // //       child: Row(children: [
// // // //         Expanded(
// // // //             child: Text(title,
// // // //                 style: const TextStyle(
// // // //                     fontSize: 14, fontWeight: FontWeight.bold))),
// // // //         OutlinedButton.icon(
// // // //           onPressed: onCopy,
// // // //           icon: const Icon(Icons.copy, size: 15),
// // // //           label: const Text('Excel', style: TextStyle(fontSize: 11)),
// // // //           style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 8), visualDensity: VisualDensity.compact),
// // // //         ),
// // // //       ]),
// // // //     );
// // // //   }

// // // //   Widget _totalCell(String text, {bool numeric = false}) => Padding(
// // // //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
// // // //         child: Text(text,
// // // //             textAlign: numeric ? TextAlign.end : TextAlign.start,
// // // //             style: const TextStyle(fontWeight: FontWeight.bold)),
// // // //       );

// // // //   Future<void> _deletePlan(String id, String name, String status) async {
// // // //     final confirmed = await showDialog<bool>(
// // // //       context: context,
// // // //       builder: (ctx) => AlertDialog(
// // // //         title: const Text('تأكيد حذف الخطة'),
// // // //         content: Text(
// // // //             'هل تريد حذف "$name"؟\\nحالة الخطة: $status\\n\\nسيتم حذف تفاصيل الخطة وتوزيعاتها ونسخ إعداداتها، ولن يتم حذف الأوردرات الأصلية أو الإنتاج الفعلي.'),
// // // //         actions: [
// // // //           TextButton(
// // // //               onPressed: () => Navigator.pop(ctx, false),
// // // //               child: const Text('إلغاء')),
// // // //           FilledButton.tonal(
// // // //               style: FilledButton.styleFrom(foregroundColor: Colors.red),
// // // //               onPressed: () => Navigator.pop(ctx, true),
// // // //               child: const Text('حذف نهائي')),
// // // //         ],
// // // //       ),
// // // //     );
// // // //     if (confirmed != true) return;
// // // //     try {
// // // //       await db.rpc('citrus_delete_plan', params: {'p_plan_id': id});
// // // //       await _load();
// // // //       _toast('تم حذف الخطة وتفاصيلها التابعة.');
// // // //     } catch (e) {
// // // //       _toast('تعذر حذف الخطة: $e\\nتأكد من تنفيذ تحديث SQL المرفق.');
// // // //     }
// // // //   }

// // // //   String _orderSelectionKey(Map<String, dynamic> row) {
// // // //     final serial = '${row['Serial'] ?? ''}'.trim();
// // // //     return serial.isNotEmpty ? 'SER:$serial' : 'SUB:${row['SubID'] ?? ''}';
// // // //   }

// // // //   List<Map<String, dynamic>> _selectedRows() => _displayOrders
// // // //       .where((row) => _selectedOrderKeys.contains(_orderSelectionKey(row)))
// // // //       .toList();

// // // //   void _toggleOrderSelection(String key, bool selected) {
// // // //     setState(() {
// // // //       if (selected) {
// // // //         _selectedOrderKeys.add(key);
// // // //       } else {
// // // //         _selectedOrderKeys.remove(key);
// // // //       }
// // // //       _orders = _selectedRows();
// // // //     });
// // // //   }

// // // //   Future<void> _loadPlanDetails(String planId, {bool openPreview = false}) async {
// // // //     setState(() {
// // // //       _selectedPlanId = planId;
// // // //       _planDetailsLoading = true;
// // // //     });
// // // //     try {
// // // //       final rows = await db
// // // //           .from('citrus_plan_segments')
// // // //           .select('*, citrus_plan_segment_lines(*), citrus_plan_order_allocations(*)')
// // // //           .eq('plan_id', planId)
// // // //           .order('work_date')
// // // //           .order('sequence_no');
// // // //       final snapshot = await db
// // // //           .from('citrus_plan_settings_snapshot')
// // // //           .select('daily_operating_hours, forward_planning_days')
// // // //           .eq('plan_id', planId)
// // // //           .maybeSingle();
// // // //       if (!mounted) return;
// // // //       setState(() {
// // // //         _selectedPlanDailyHours = _n(snapshot?['daily_operating_hours'] ?? _dailyOperatingHours);
// // // //         _selectedPlanSegments = List<Map<String, dynamic>>.from(rows);
// // // //         _planDetailsLoading = false;
// // // //       });
// // // //       if (openPreview) _tabs.animateTo(4);
// // // //     } catch (e) {
// // // //       if (!mounted) return;
// // // //       setState(() => _planDetailsLoading = false);
// // // //       _toast('تعذر تحميل تفاصيل الخطة: $e');
// // // //     }
// // // //   }

// // // //   List<Map<String, dynamic>> _filteredOrders() {
// // // //     return _displayOrders.where((o) {
// // // //       final status = _orderStatus(o);
// // // //       final matchesStatus =
// // // //           _ordersStatusFilter == '__all__' || status == _ordersStatusFilter;
// // // //       final matchesItem = _ordersItemFilter == '__all__' ||
// // // //           _canonicalItemCode(o['Items']) == _ordersItemFilter;
// // // //       return matchesStatus && matchesItem;
// // // //     }).toList();
// // // //   }

// // // //   /// Aggregate Grade 1 demand once per SubID/item group, then roll it up
// // // //   /// to one visible row per Serial.
// // // //   Map<String, double> _serialGrade1Totals(
// // // //       List<Map<String, dynamic>> serialRows) {
// // // //     final groups = <String, List<Map<String, dynamic>>>{};
// // // //     for (final row in serialRows) {
// // // //       if (_gradeCode(row['Class']) != 'G1') continue;
// // // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // // //     }

// // // //     var pallets = 0.0;
// // // //     var productTons = 0.0;
// // // //     var rawTons = 0.0;

// // // //     for (final group in groups.values) {
// // // //       if (group.isEmpty) continue;
// // // //       final itemCode = _canonicalItemCode(group.first['Items']);
// // // //       final groupPallets = _groupPallets(group);
// // // //       final groupProductTons = _orderGroupProductTons(group);
// // // //       final yieldPct = _gradePct(itemCode, 'G1');

// // // //       pallets += groupPallets;
// // // //       productTons += groupProductTons;
// // // //       if (yieldPct > 0) rawTons += groupProductTons / (yieldPct / 100);
// // // //     }

// // // //     return {
// // // //       'pallets': pallets,
// // // //       'product_tons': productTons,
// // // //       'raw_tons': rawTons,
// // // //     };
// // // //   }

// // // //   List<Map<String, dynamic>> _ordersGroupedBySerial() {
// // // //     // One visible row per order AND item. Selection remains order-wide, so
// // // //     // selecting either item row selects the complete customer order.
// // // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // // //     for (final row in _filteredOrders()) {
// // // //       final serial = '${row['Serial'] ?? ''}'.trim();
// // // //       final orderKey = serial.isEmpty ? 'SUB:${row['SubID'] ?? ''}' : serial;
// // // //       final itemCode = _canonicalItemCode(row['Items']);
// // // //       grouped.putIfAbsent('$orderKey|$itemCode', () => []).add(row);
// // // //     }

// // // //     return grouped.entries.map((entry) {
// // // //       final rows = entry.value;
// // // //       final first = rows.first;
// // // //       final totals = _serialGrade1Totals(rows);
// // // //       return <String, dynamic>{
// // // //         'selection_key': _orderSelectionKey(first),
// // // //         'selected': _selectedOrderKeys.contains(_orderSelectionKey(first)),
// // // //         'Serial': first['Serial'] ?? first['SubID'] ?? '',
// // // //         'CustomerName': first['CustomerName'] ?? '',
// // // //         'ShippingDate': first['planning_shipping_date'] ?? first['ShippingDate'] ?? '',
// // // //         'Items': _item(_canonicalItemCode(first['Items']))?['item_name'] ?? first['Items'] ?? '',
// // // //         'status': _orderStatus(first),
// // // //         'pallets': totals['pallets']!,
// // // //         'product_tons': totals['product_tons']!,
// // // //         'raw_tons': totals['raw_tons']!,
// // // //       };
// // // //     }).toList()
// // // //       ..sort((a, b) {
// // // //         final serialCompare = '${a['Serial']}'.compareTo('${b['Serial']}');
// // // //         if (serialCompare != 0) return serialCompare;
// // // //         return '${a['Items']}'.compareTo('${b['Items']}');
// // // //       });
// // // //   }

// // // //   List<Map<String, dynamic>> _capacityAnalysisRows() {
// // // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // // //     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // // //       final code = _canonicalItemCode(row['Items']);
// // // //       final date = '${row['planning_shipping_date'] ?? row['ShippingDate'] ?? ''}'.substring(0, 10);
// // // //       grouped.putIfAbsent('$date|$code', () => []).add(row);
// // // //     }

// // // //     final demandRows = <Map<String, dynamic>>[];
// // // //     for (final entry in grouped.entries) {
// // // //       final rows = entry.value;
// // // //       if (rows.isEmpty) continue;
// // // //       final itemCode = _canonicalItemCode(rows.first['Items']);
// // // //       final item = _item(itemCode);
// // // //       final capacity = item == null ? 0.0 : _effectiveCapacity(item);
// // // //       final raw = _rawNeedForOrder(rows);
// // // //       final date = DateTime.tryParse('${rows.first['planning_shipping_date'] ?? rows.first['ShippingDate']}');
// // // //       if (date == null || raw <= 0) continue;
// // // //       final activeLines = item == null ? 0 :
// // // //           (_n(item['line1_raw_tph']) * _lineEfficiency(itemCode, 1) > 0 ? 1 : 0) +
// // // //           (_n(item['line2_raw_tph']) * _lineEfficiency(itemCode, 2) > 0 ? 1 : 0);
// // // //       demandRows.add({
// // // //         'date': date,
// // // //         'date_text': _iso(date),
// // // //         'item_code': itemCode,
// // // //         'item_name': item?['item_name'] ?? itemCode,
// // // //         'raw': raw,
// // // //         'lines': activeLines,
// // // //         'capacity': capacity,
// // // //         'hours': capacity <= 0 ? 0.0 : raw / capacity,
// // // //       });
// // // //     }

// // // //     demandRows.sort((a, b) {
// // // //       final byDate = (a['date'] as DateTime).compareTo(b['date'] as DateTime);
// // // //       return byDate != 0 ? byDate : '${a['item_code']}'.compareTo('${b['item_code']}');
// // // //     });

// // // //     var cumulativeRequired = 0.0;
// // // //     DateTime? lastDate;
// // // //     var cumulativeAvailable = 0.0;
// // // //     for (final row in demandRows) {
// // // //       cumulativeRequired += _n(row['hours']);
// // // //       final date = row['date'] as DateTime;
// // // //       if (lastDate == null || date.isAfter(lastDate)) {
// // // //         var cursor = lastDate == null
// // // //             ? DateTime(_from.year, _from.month, _from.day)
// // // //             : lastDate.add(const Duration(days: 1));
// // // //         while (!cursor.isAfter(date)) {
// // // //           if (_minutesForDate(cursor) > 0) cumulativeAvailable += _dailyOperatingHours;
// // // //           cursor = cursor.add(const Duration(days: 1));
// // // //         }
// // // //         lastDate = date;
// // // //       }
// // // //       row['cumulative_required'] = cumulativeRequired;
// // // //       row['cumulative_available'] = cumulativeAvailable;
// // // //       row['net_available'] = cumulativeAvailable - cumulativeRequired;
// // // //     }
// // // //     return demandRows;
// // // //   }

// // // //   Widget _capacityAnalysisTab() {
// // // //     final rows = _capacityAnalysisRows();
// // // //     final totalRaw = rows.fold<double>(0, (sum, r) => sum + _n(r['raw']));
// // // //     final totalHours = rows.fold<double>(0, (sum, r) => sum + _n(r['hours']));
// // // //     final critical = rows.where((r) => _n(r['net_available']) < -0.0001).length;
// // // //     const headers = [
// // // //       'تاريخ الشحن', 'الصنف', 'خام مطلوب (طن)', 'عدد الخطوط',
// // // //       'إجمالي الطاقة (طن/ساعة)', 'الساعات المطلوبة',
// // // //       'الساعات المطلوبة تراكمي', 'الساعات المتاحة تراكمي',
// // // //       'صافي الساعات المتاحة',
// // // //     ];
// // // //     final copyRows = rows.map((r) => [
// // // //       '${r['date_text']}', '${r['item_name']}', _fmt(r['raw']),
// // // //       '${r['lines']}', _fmt(r['capacity']), _fmt(r['hours']),
// // // //       _fmt(r['cumulative_required']), _fmt(r['cumulative_available']),
// // // //       _fmt(r['net_available']),
// // // //     ]).toList();
// // // //     return Column(children: [
// // // //       Padding(
// // // //         padding: const EdgeInsets.all(8),
// // // //         child: Wrap(spacing: 14, runSpacing: 6, children: [
// // // //           Text('إجمالي الخام: ${_fmt(totalRaw)} طن', style: const TextStyle(fontWeight: FontWeight.bold)),
// // // //           Text('إجمالي ساعات الإنتاج: ${_fmt(totalHours)} ساعة', style: const TextStyle(fontWeight: FontWeight.bold)),
// // // //           Text('عدد نقاط العجز التراكمي: $critical', style: TextStyle(fontWeight: FontWeight.bold, color: critical > 0 ? Colors.red : Colors.green)),
// // // //         ]),
// // // //       ),
// // // //       _tableToolbar('تحليل الطاقة حسب تاريخ الشحن والصنف', () => _copyTableToExcel(
// // // //         'تحليل الطاقة', headers, copyRows,
// // // //         ['الإجمالي', '', _fmt(totalRaw), '', '', _fmt(totalHours), '', '', ''],
// // // //       )),
// // // //       Expanded(
// // // //         child: rows.isEmpty
// // // //             ? const Center(child: Text('حدد الأوردرات أولاً لعرض تحليل الطاقة.'))
// // // //             : Scrollbar(child: SingleChildScrollView(
// // // //                 scrollDirection: Axis.vertical,
// // // //                 child: SingleChildScrollView(
// // // //                   scrollDirection: Axis.horizontal,
// // // //                   child: DataTable(
// // // //                     headingRowColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.surfaceContainerHighest),
// // // //                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// // // //                     rows: rows.map((r) {
// // // //                       final deficit = _n(r['net_available']) < -0.0001;
// // // //                       return DataRow(
// // // //                         color: deficit ? const WidgetStatePropertyAll(Color(0x1FFF0000)) : null,
// // // //                         cells: [
// // // //                           DataCell(Text('${r['date_text']}')),
// // // //                           DataCell(Text('${r['item_name']}')),
// // // //                           DataCell(Text(_fmt(r['raw']))),
// // // //                           DataCell(Text('${r['lines']}')),
// // // //                           DataCell(Text(_fmt(r['capacity']))),
// // // //                           DataCell(Text(_fmt(r['hours']))),
// // // //                           DataCell(Text(_fmt(r['cumulative_required']))),
// // // //                           DataCell(Text(_fmt(r['cumulative_available']))),
// // // //                           DataCell(Text(_fmt(r['net_available']), style: TextStyle(color: deficit ? Colors.red : null, fontWeight: FontWeight.bold))),
// // // //                         ],
// // // //                       );
// // // //                     }).toList(),
// // // //                   ),
// // // //                 ),
// // // //               )),
// // // //       ),
// // // //       Padding(
// // // //         padding: const EdgeInsets.all(8),
// // // //         child: const Text('القيمة السالبة في صافي الساعات تعني أن الطلب التراكمي حتى تاريخ الشحن أكبر من ساعات التشغيل المتاحة حتى هذا التاريخ. هذا تحليل ضغط الطاقة وليس توزيع خطة التشغيل اليومية.'),
// // // //       ),
// // // //     ]);
// // // //   }

// // // //   Widget _itemFilter(String value, ValueChanged<String?> onChanged) {
// // // //     final options = _items
// // // //         .where((i) => _displayOrders.any((o) =>
// // // //             _canonicalItemCode(o['Items']) == '${i['item_code']}' &&
// // // //             _gradeCode(o['Class']) == 'G1'))
// // // //         .toList();
// // // //     final valid = options.any((i) => '${i['item_code']}' == value);
// // // //     return SizedBox(
// // // //       height: 38,
// // // //       child: DropdownButtonFormField<String>(
// // // //         value: value == '__all__' || !valid ? '__all__' : value,
// // // //         isExpanded: true,
// // // //         decoration: const InputDecoration(
// // // //             hintText: 'كل الأصناف',
// // // //             border: OutlineInputBorder(),
// // // //             isDense: true,
// // // //             contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
// // // //             prefixIcon: Icon(Icons.filter_alt_outlined, size: 17)),
// // // //         items: [
// // // //           const DropdownMenuItem(value: '__all__', child: Text('كل الأصناف')),
// // // //           ...options.map((i) => DropdownMenuItem(
// // // //               value: '${i['item_code']}', child: Text('${i['item_name']}'))),
// // // //         ],
// // // //         onChanged: onChanged,
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _compactDateButton(String label, DateTime date, VoidCallback onTap) {
// // // //     return OutlinedButton(
// // // //       onPressed: onTap,
// // // //       style: OutlinedButton.styleFrom(
// // // //         minimumSize: const Size(0, 38),
// // // //         padding: const EdgeInsets.symmetric(horizontal: 8),
// // // //         visualDensity: VisualDensity.compact,
// // // //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
// // // //       ),
// // // //       child: Text('$label ${_iso(date)}', style: const TextStyle(fontSize: 11)),
// // // //     );
// // // //   }

// // // //   Widget _ordersTab() {
// // // //     final visibleOrders = _ordersGroupedBySerial();
// // // //     final totalPallets = visibleOrders.fold<double>(
// // // //         0, (sum, o) => sum + _n(o['pallets']));
// // // //     final totalGrade1 = visibleOrders.fold<double>(
// // // //         0, (sum, o) => sum + _n(o['product_tons']));
// // // //     final totalRaw = visibleOrders.fold<double>(
// // // //         0, (sum, o) => sum + _n(o['raw_tons']));
// // // //     final visibleSelectionKeys = visibleOrders
// // // //         .map((o) => '${o['selection_key']}')
// // // //         .toSet();
// // // //     final selectedCount = visibleOrders
// // // //         .where((o) => o['selected'] == true)
// // // //         .map((o) => '${o['selection_key']}')
// // // //         .toSet()
// // // //         .length;
// // // //     final allVisibleSelected =
// // // //         visibleSelectionKeys.isNotEmpty && selectedCount == visibleSelectionKeys.length;

// // // //     const headers = [
// // // //       'تحديد',
// // // //       'رقم الأوردر',
// // // //       'العميل',
// // // //       'الصنف',
// // // //       'الحالة',
// // // //       'تاريخ الشحن',
// // // //       'مطلوب درجة أولى (بالتات)',
// // // //       'مطلوب درجة أولى (طن)',
// // // //       'خام مطلوب (طن)',
// // // //     ];

// // // //     final copyRows = visibleOrders.map((o) => [
// // // //       o['selected'] == true ? 'محدد' : 'غير محدد',
// // // //       '${o['Serial']}',
// // // //       '${o['CustomerName']}',
// // // //       '${o['Items']}',
// // // //       '${o['status']}',
// // // //       '${o['planning_shipping_date'] ?? o['ShippingDate']}',
// // // //       _fmt(o['pallets']),
// // // //       _fmt(o['product_tons']),
// // // //       _fmt(o['raw_tons']),
// // // //     ]).toList();

// // // //     return Column(children: [
// // // //       // Compact plan controls: dates and plan name share one line.
// // // //       Padding(
// // // //         padding: const EdgeInsets.fromLTRB(8, 5, 8, 2),
// // // //         child: Row(children: [
// // // //           Expanded(
// // // //             flex: 3,
// // // //             child: TextField(
// // // //               controller: _planName,
// // // //               style: const TextStyle(fontSize: 13),
// // // //               decoration: const InputDecoration(
// // // //                 labelText: 'اسم الخطة', isDense: true,
// // // //                 contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
// // // //                 border: OutlineInputBorder(),
// // // //               ),
// // // //             ),
// // // //           ),
// // // //           const SizedBox(width: 6),
// // // //           _compactDateButton('من', _from, () => _datePick(true)),
// // // //           const SizedBox(width: 5),
// // // //           _compactDateButton('إلى', _to, () => _datePick(false)),
// // // //         ]),
// // // //       ),
// // // //       // Status and item filters share a single compact row.
// // // //       Padding(
// // // //         padding: const EdgeInsets.fromLTRB(8, 3, 8, 1),
// // // //         child: Row(children: [
// // // //           const Text('الحالة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
// // // //           const SizedBox(width: 5),
// // // //           ...[
// // // //             ('__all__', 'الكل'), ('خطة', 'خطة'),
// // // //             ('انتظار', 'انتظار'), ('تحت التشغيل', 'تشغيل'),
// // // //           ].map((entry) => Padding(
// // // //             padding: const EdgeInsetsDirectional.only(end: 4),
// // // //             child: ChoiceChip(
// // // //               label: Text(entry.$2, style: const TextStyle(fontSize: 11)),
// // // //               visualDensity: VisualDensity.compact,
// // // //               materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
// // // //               padding: const EdgeInsets.symmetric(horizontal: 5),
// // // //               labelPadding: EdgeInsets.zero,
// // // //               selected: _ordersStatusFilter == entry.$1,
// // // //               onSelected: (_) => setState(() => _ordersStatusFilter = entry.$1),
// // // //             ),
// // // //           )),
// // // //           const SizedBox(width: 5),
// // // //           Expanded(child: _itemFilter(_ordersItemFilter,
// // // //               (v) => setState(() => _ordersItemFilter = v ?? '__all__'))),
// // // //         ]),
// // // //       ),
// // // //       _tableToolbar(
// // // //         'الأوردرات (${visibleOrders.length}) — المحدد: $selectedCount',
// // // //         () => _copyTableToExcel('الأوردرات', headers, copyRows,
// // // //           ['الإجمالي', '', '', '', '', '', _fmt(totalPallets), _fmt(totalGrade1), _fmt(totalRaw)]),
// // // //       ),
// // // //       Expanded(
// // // //         child: visibleOrders.isEmpty
// // // //             ? const Center(
// // // //                 child: Text('لا توجد أوردرات تطابق فلاتر العرض المحددة.'))
// // // //             : Scrollbar(
// // // //                 child: SingleChildScrollView(
// // // //                   scrollDirection: Axis.vertical,
// // // //                   child: SingleChildScrollView(
// // // //                     scrollDirection: Axis.horizontal,
// // // //                     child: DataTable(
// // // //                       headingRowHeight: 38,
// // // //                       dataRowMinHeight: 34,
// // // //                       dataRowMaxHeight: 42,
// // // //                       horizontalMargin: 10,
// // // //                       columnSpacing: 18,
// // // //                       headingRowColor: WidgetStatePropertyAll(
// // // //                           Theme.of(context).colorScheme.surfaceContainerHighest),
// // // //                       columns: [
// // // //                         DataColumn(
// // // //                           label: Checkbox(
// // // //                             value: allVisibleSelected
// // // //                                 ? true
// // // //                                 : selectedCount > 0
// // // //                                     ? null
// // // //                                     : false,
// // // //                             tristate: true,
// // // //                             onChanged: (v) {
// // // //                               final keys = visibleOrders
// // // //                                   .map((o) => '${o['selection_key']}')
// // // //                                   .toSet();
// // // //                               setState(() {
// // // //                                 if (v == true) {
// // // //                                   _selectedOrderKeys.addAll(keys);
// // // //                                 } else {
// // // //                                   _selectedOrderKeys.removeAll(keys);
// // // //                                 }
// // // //                                 _orders = _selectedRows();
// // // //                               });
// // // //                             },
// // // //                           ),
// // // //                         ),
// // // //                         ...headers.skip(1).map((h) => DataColumn(label: Text(h))),
// // // //                       ],
// // // //                       rows: [
// // // //                         ...visibleOrders.map((o) => DataRow(cells: [
// // // //                               DataCell(Checkbox(
// // // //                                 value: o['selected'] == true,
// // // //                                 onChanged: (v) => _toggleOrderSelection(
// // // //                                     '${o['selection_key']}', v == true),
// // // //                               )),
// // // //                               DataCell(Text('${o['Serial']}')),
// // // //                               DataCell(Text('${o['CustomerName']}')),
// // // //                               DataCell(Text('${o['Items']}')),
// // // //                               DataCell(Text('${o['status']}')),
// // // //                               DataCell(Text('${o['planning_shipping_date'] ?? o['ShippingDate']}')),
// // // //                               DataCell(Text(_fmt(o['pallets']))),
// // // //                               DataCell(Text(_fmt(o['product_tons']))),
// // // //                               DataCell(Text(_fmt(o['raw_tons']))),
// // // //                             ])),
// // // //                         DataRow(
// // // //                           color: WidgetStatePropertyAll(
// // // //                               Theme.of(context).colorScheme.surfaceContainerHighest),
// // // //                           cells: [
// // // //                             const DataCell(Text('')),
// // // //                             const DataCell(Text('الإجمالي',
// // // //                                 style: TextStyle(fontWeight: FontWeight.bold))),
// // // //                             const DataCell(Text('')),
// // // //                             const DataCell(Text('')),
// // // //                             const DataCell(Text('')),
// // // //                             const DataCell(Text('')),
// // // //                             DataCell(Text(_fmt(totalPallets))),
// // // //                             DataCell(Text(_fmt(totalGrade1))),
// // // //                             DataCell(Text(_fmt(totalRaw))),
// // // //                           ],
// // // //                         ),
// // // //                       ],
// // // //                     ),
// // // //                   ),
// // // //                 ),
// // // //               ),
// // // //       ),
// // // //       Container(
// // // //         width: double.infinity,
// // // //         decoration: BoxDecoration(
// // // //           color: Theme.of(context).colorScheme.surfaceContainerHighest,
// // // //           border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
// // // //         ),
// // // //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
// // // //         child: Wrap(
// // // //           alignment: WrapAlignment.spaceBetween,
// // // //           spacing: 20,
// // // //           runSpacing: 6,
// // // //           children: [
// // // //             const Text('إجمالي النتائج المعروضة',
// // // //                 style: TextStyle(fontWeight: FontWeight.bold)),
// // // //             Text('بالتات: ${_fmt(totalPallets)}',
// // // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // // //             Text('الدرجة الأولى: ${_fmt(totalGrade1)} طن',
// // // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // // //             Text('الخام المطلوب: ${_fmt(totalRaw)} طن',
// // // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // // //           ],
// // // //         ),
// // // //       ),
// // // //       Padding(
// // // //         padding: const EdgeInsets.fromLTRB(8, 4, 8, 5),
// // // //         child: SizedBox(
// // // //           width: double.infinity,
// // // //           height: 36,
// // // //           child: FilledButton.icon(
// // // //             onPressed: _saving ? null : _createPlan,
// // // //             icon: _saving
// // // //                 ? const SizedBox(
// // // //                     width: 18,
// // // //                     height: 18,
// // // //                     child: CircularProgressIndicator(strokeWidth: 2))
// // // //                 : const Icon(Icons.auto_awesome),
// // // //             label: const Text('إنشاء خطة مقترحة', style: TextStyle(fontSize: 12)),
// // // //           ),
// // // //         ),
// // // //       ),
// // // //     ]);
// // // //   }

// // // //   Widget _settingsTab() {
// // // //     return ListView(padding: const EdgeInsets.all(10), children: [
// // // //       ListTile(
// // // //         title: const Text('ساعات التشغيل اليومية'),
// // // //         subtitle: Text(
// // // //             '${_fmt(_dailyOperatingHours, 2)} ساعة يومياً — تُستخدم في حساب الطاقة المتاحة لكل يوم عمل'),
// // // //         trailing: IconButton(
// // // //             icon: const Icon(Icons.edit),
// // // //             onPressed: () async {
// // // //               final v = await _numberDialog(
// // // //                   'عدد ساعات التشغيل اليومية', _dailyOperatingHours.toString());
// // // //               if (v == null) return;
// // // //               if (v <= 0 || v > 24) {
// // // //                 _toast('أدخل عدداً أكبر من صفر ولا يتجاوز 24 ساعة.');
// // // //                 return;
// // // //               }
// // // //               try {
// // // //                 await db.from('citrus_planning_settings').update({
// // // //                   'daily_operating_hours': v,
// // // //                 }).eq('setting_id', true);
// // // //                 setState(() => _dailyOperatingHours = v);
// // // //                 _toast('تم حفظ ساعات التشغيل اليومية.');
// // // //               } catch (e) {
// // // //                 _toast('تعذر حفظ ساعات التشغيل. نفّذ تحديث SQL أولاً: $e');
// // // //               }
// // // //             }),
// // // //       ),
// // // //       ListTile(
// // // //         title: const Text('عدد أيام أمامية'),
// // // //         subtitle: Text('$_forwardPlanningDays يوم — يسمح باستخدام فائض اليوم لتقديم أوردرات قريبة دون تجاوز أولوية مواعيد الشحن الأقرب'),
// // // //         trailing: IconButton(
// // // //           icon: const Icon(Icons.edit),
// // // //           onPressed: () async {
// // // //             final value = await _numberDialog('عدد أيام أمامية', '$_forwardPlanningDays');
// // // //             if (value == null) return;
// // // //             if (value < 0 || value > 60) {
// // // //               _toast('أدخل قيمة من صفر إلى 60 يوماً.');
// // // //               return;
// // // //             }
// // // //             try {
// // // //               await db.from('citrus_planning_settings').update({
// // // //                 'forward_planning_days': value.round(),
// // // //               }).eq('setting_id', true);
// // // //               setState(() => _forwardPlanningDays = value.round());
// // // //               _toast('تم حفظ عدد الأيام الأمامية.');
// // // //             } catch (e) {
// // // //               _toast('تعذر حفظ الإعداد. نفّذ تحديث SQL المرفق أولاً: $e');
// // // //             }
// // // //           },
// // // //         ),
// // // //       ),
// // // //       ListTile(
// // // //           title: const Text('مدة تغيير الصنف'),
// // // //           subtitle: Text('$_changeover دقيقة — يتوقف الخطان معاً'),
// // // //           trailing: IconButton(
// // // //               icon: const Icon(Icons.edit),
// // // //               onPressed: () async {
// // // //                 final v = await _numberDialog(
// // // //                     'مدة تغيير الصنف بالدقائق', '$_changeover');
// // // //                 if (v == null) return;
// // // //                 await db.from('citrus_planning_settings').update(
// // // //                     {'changeover_minutes': v.round()}).eq('setting_id', true);
// // // //                 setState(() => _changeover = v.round());
// // // //               })),
// // // //       ListTile(
// // // //           title: const Text('القطف قبل التشغيل'),
// // // //           subtitle: Text('$_pickLead يوم'),
// // // //           trailing: IconButton(
// // // //               icon: const Icon(Icons.edit),
// // // //               onPressed: () async {
// // // //                 final v =
// // // //                     await _numberDialog('عدد أيام القطف المسبق', '$_pickLead');
// // // //                 if (v == null) return;
// // // //                 await db.from('citrus_planning_settings').update(
// // // //                     {'pick_lead_days': v.round()}).eq('setting_id', true);
// // // //                 setState(() => _pickLead = v.round());
// // // //               })),
// // // //       const Divider(),
// // // //       const Text('طاقة الأصناف — طن خام/ساعة لكل خط',
// // // //           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// // // //       ..._items.map((item) => Card(
// // // //               child: ListTile(
// // // //             title: Text('${item['item_name']}'),
// // // //             subtitle: Text('الخط 1: ${_fmt(item['line1_raw_tph'], 1)}'
// // // //                 ' • كفاءة ${_fmt(item['line1_efficiency_pct'], 1)}%'
// // // //                 '\nالخط 2: ${_fmt(item['line2_raw_tph'], 1)}'
// // // //                 ' • كفاءة ${_fmt(item['line2_efficiency_pct'], 1)}%'
// // // //                 '\nوزن البالتة: ${_fmt(item['pallet_weight_kg'], 1)} كجم'),
// // // //             trailing: IconButton(
// // // //                 icon: const Icon(Icons.edit), onPressed: () => _editItem(item)),
// // // //           ))),
// // // //       const Divider(),
// // // //       const Text('نسبة إنتاج الدرجة الأولى فقط',
// // // //           style: TextStyle(fontWeight: FontWeight.bold)),
// // // //       ..._items.map((item) {
// // // //         final code = '${item['item_code']}';
// // // //         return ListTile(
// // // //           dense: true,
// // // //           title: Text('${item['item_name']}'),
// // // //           subtitle: const Text('نسبة الدرجة الأولى من الخام'),
// // // //           trailing: Row(mainAxisSize: MainAxisSize.min, children: [
// // // //             Text('${_fmt(_gradePct(code, 'G1'), 2)}%'),
// // // //             IconButton(
// // // //                 icon: const Icon(Icons.edit),
// // // //                 onPressed: () => _editGrade1Yield(item)),
// // // //           ]),
// // // //         );
// // // //       }),
// // // //       const Padding(
// // // //         padding: EdgeInsets.all(12),
// // // //         child: Text(
// // // //             'لا تدخل العبوات أو الأحجام في هذه المرحلة. يتم التخطيط بالطن الخام والطن المتوقع من الدرجة الأولى فقط.'),
// // // //       ),
// // // //     ]);
// // // //   }

// // // //   Widget _plansTab() {
// // // //     return ListView(
// // // //       padding: const EdgeInsets.all(10),
// // // //       children: _plans.map((p) {
// // // //         final id = '${p['plan_id']}';
// // // //         final status = '${p['status']}';
// // // //         final name = '${p['plan_name']}';
// // // //         final selected = _selectedPlanId == id;
// // // //         return Card(
// // // //           color: selected
// // // //               ? Theme.of(context).colorScheme.primaryContainer
// // // //               : null,
// // // //           child: ListTile(
// // // //             onTap: () => _loadPlanDetails(id, openPreview: true),
// // // //             title: Text('$name — إصدار ${p['version_no']}'),
// // // //             subtitle: Text('${p['date_from']} إلى ${p['date_to']} • $status'),
// // // //             leading: Icon(
// // // //               status == 'approved' ? Icons.verified : Icons.event_note,
// // // //               color: status == 'approved' ? Colors.green : null,
// // // //             ),
// // // //             trailing: PopupMenuButton<String>(
// // // //               onSelected: (v) {
// // // //                 if (v == 'view') _loadPlanDetails(id, openPreview: true);
// // // //                 if (v == 'approve') _approve(id);
// // // //                 if (v == 'delete') _deletePlan(id, name, status);
// // // //               },
// // // //               itemBuilder: (_) => [
// // // //                 const PopupMenuItem(value: 'view', child: Text('عرض الخطة')),
// // // //                 if (status != 'approved')
// // // //                   const PopupMenuItem(
// // // //                       value: 'approve', child: Text('اعتماد الخطة')),
// // // //                 const PopupMenuItem(
// // // //                   value: 'delete',
// // // //                   child: Row(children: [
// // // //                     Icon(Icons.delete_outline, color: Colors.red),
// // // //                     SizedBox(width: 8),
// // // //                     Text('حذف الخطة', style: TextStyle(color: Colors.red)),
// // // //                   ]),
// // // //                 ),
// // // //               ],
// // // //             ),
// // // //           ),
// // // //         );
// // // //       }).toList(),
// // // //     );
// // // //   }

// // // //   Widget _previewTab() {
// // // //     final selectedPlan = _plans.cast<Map<String, dynamic>?>().firstWhere(
// // // //       (p) => p != null && '${p['plan_id']}' == (_selectedPlanId ?? ''),
// // // //       orElse: () => _plans.isEmpty ? null : _plans.first,
// // // //     );

// // // //     final segments = _selectedPlanSegments;
// // // //     final groupedSegments = <String, List<Map<String, dynamic>>>{};
// // // //     for (final segment in segments) {
// // // //       final key = '${segment['work_date']}|${segment['item_code']}';
// // // //       groupedSegments.putIfAbsent(key, () => []).add(segment);
// // // //     }
// // // //     final previewRows = groupedSegments.values.map((parts) {
// // // //       final first = parts.first;
// // // //       final allocations = <dynamic>[];
// // // //       final lineTotals = <int, Map<String, dynamic>>{};
// // // //       var raw = 0.0;
// // // //       var grade1 = 0.0;
// // // //       var productionHours = 0.0;
// // // //       var changeoverMinutes = 0;
// // // //       for (final part in parts) {
// // // //         raw += _n(part['planned_raw_tons']);
// // // //         grade1 += _n(part['projected_grade1_tons']);
// // // //         changeoverMinutes += _n(part['changeover_before_minutes']).round();
// // // //         allocations.addAll(part['citrus_plan_order_allocations'] as List? ?? []);
// // // //         final partLines = (part['citrus_plan_segment_lines'] as List? ?? []);
// // // //         var partCapacity = 0.0;
// // // //         for (final line in partLines) {
// // // //           partCapacity += _n(line['raw_tph']) * _n(line['efficiency_pct']) / 100;
// // // //         }
// // // //         if (partCapacity > 0) productionHours += _n(part['planned_raw_tons']) / partCapacity;
// // // //         for (final line in partLines) {
// // // //           final no = _n(line['line_no']).toInt();
// // // //           final total = lineTotals.putIfAbsent(no, () => {
// // // //             'line_no': no,
// // // //             'is_running': false,
// // // //             'planned_raw_tons': 0.0,
// // // //           });
// // // //           total['is_running'] = total['is_running'] == true || line['is_running'] == true;
// // // //           total['planned_raw_tons'] = _n(total['planned_raw_tons']) + _n(line['planned_raw_tons']);
// // // //         }
// // // //       }
// // // //       final uniqueOrders = allocations
// // // //           .map((a) => '${a['source_sub_id'] ?? a['source_serial'] ?? ''}')
// // // //           .where((v) => v.isNotEmpty)
// // // //           .toSet();
// // // //       final lines = lineTotals.values.toList()..sort((a, b) => _n(a['line_no']).compareTo(_n(b['line_no'])));
// // // //       return <String, dynamic>{
// // // //         'work_date': first['work_date'],
// // // //         'sequence_no': parts.map((p) => _n(p['sequence_no']).toInt()).reduce((a, b) => a < b ? a : b),
// // // //         'item_code': first['item_code'],
// // // //         'raw': raw,
// // // //         'grade1': grade1,
// // // //         'production_hours': productionHours,
// // // //         'order_count': uniqueOrders.length,
// // // //         'segment_count': parts.length,
// // // //         'changeover_minutes': changeoverMinutes,
// // // //         'lines': lines,
// // // //       };
// // // //     }).toList()
// // // //       ..sort((a, b) {
// // // //         final dateCompare = '${a['work_date']}'.compareTo('${b['work_date']}');
// // // //         if (dateCompare != 0) return dateCompare;
// // // //         return _n(a['sequence_no']).compareTo(_n(b['sequence_no']));
// // // //       });
// // // //     final dailyProductionHours = <String, double>{};
// // // //     final dailyChangeoverMinutes = <String, int>{};
// // // //     for (final row in previewRows) {
// // // //       final key = '${row['work_date']}';
// // // //       dailyProductionHours[key] =
// // // //           (dailyProductionHours[key] ?? 0) + _n(row['production_hours']);
// // // //       dailyChangeoverMinutes[key] =
// // // //           (dailyChangeoverMinutes[key] ?? 0) + _n(row['changeover_minutes']).round();
// // // //     }
// // // //     for (final row in previewRows) {
// // // //       final key = '${row['work_date']}';
// // // //       final dayHours = dailyProductionHours[key] ?? 0;
// // // //       final changeoverHours = (dailyChangeoverMinutes[key] ?? 0) / 60.0;
// // // //       row['daily_production_hours'] = dayHours;
// // // //       row['daily_changeover_hours'] = changeoverHours;
// // // //       // Shift utilization counts both productive running time and the
// // // //       // necessary changeover time. With two items, a 30-minute changeover
// // // //       // is planned time, not idle waste.
// // // //       final planHours = _selectedPlanDailyHours > 0
// // // //           ? _selectedPlanDailyHours
// // // //           : _dailyOperatingHours;
// // // //       row['daily_utilization_pct'] = planHours <= 0
// // // //           ? 0
// // // //           : ((dayHours + changeoverHours) / planHours * 100).clamp(0, 100);
// // // //       row['daily_productive_pct'] =
// // // //           planHours <= 0 ? 0 : (dayHours / planHours * 100).clamp(0, 100);
// // // //       row['idle_hours'] =
// // // //           (planHours - dayHours - changeoverHours).clamp(0.0, planHours);
// // // //     }
// // // //     final totalRaw = previewRows.fold<double>(0, (sum, row) => sum + _n(row['raw']));
// // // //     final totalGrade1 = previewRows.fold<double>(0, (sum, row) => sum + _n(row['grade1']));
// // // //     final headers = [
// // // //       'التاريخ', 'الترتيب', 'الصنف', 'خام مخطط (طن)',
// // // //       'درجة أولى متوقعة (طن)', 'ساعات إنتاج الصنف', 'استغلال اليوم %', 'إنتاج فعلي %',
// // // //       'الهادر (ساعة)', 'عدد الأوردرات', 'عدد المقاطع', 'تغيير صنف (دقيقة)', 'الخطوط',
// // // //     ];
// // // //     final copyRows = previewRows.map((row) {
// // // //       final lines = row['lines'] as List<Map<String, dynamic>>;
// // // //       return [
// // // //         '${row['work_date']}', '${row['sequence_no']}',
// // // //         '${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}',
// // // //         _fmt(row['raw']), _fmt(row['grade1']), _fmt(row['production_hours']),
// // // //         _fmt(row['daily_utilization_pct']), _fmt(row['daily_productive_pct']),
// // // //         _fmt(row['idle_hours']),
// // // //         '${row['order_count']}', '${row['segment_count']}', '${row['changeover_minutes']}',
// // // //         lines.map((l) => 'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)').join(' / '),
// // // //       ];
// // // //     }).toList();

// // // //     return Column(
// // // //       children: [
// // // //         Padding(
// // // //           padding: const EdgeInsets.all(8),
// // // //           child: Row(
// // // //             children: [
// // // //               Expanded(
// // // //                 child: Text(
// // // //                   selectedPlan == null
// // // //                       ? 'لا توجد خطة محفوظة للمعاينة'
// // // //                       : 'معاينة: ${selectedPlan['plan_name']} • ${selectedPlan['date_from']} إلى ${selectedPlan['date_to']}',
// // // //                   style: const TextStyle(fontWeight: FontWeight.bold),
// // // //                 ),
// // // //               ),
// // // //               if (_plans.isNotEmpty)
// // // //                 DropdownButton<String>(
// // // //                   value: _plans.any((p) => '${p['plan_id']}' == _selectedPlanId)
// // // //                       ? _selectedPlanId
// // // //                       : '${_plans.first['plan_id']}',
// // // //                   hint: const Text('اختر خطة'),
// // // //                   items: _plans.map((p) => DropdownMenuItem<String>(
// // // //                     value: '${p['plan_id']}',
// // // //                     child: Text('${p['plan_name']}'),
// // // //                   )).toList(),
// // // //                   onChanged: (id) {
// // // //                     if (id != null) _loadPlanDetails(id);
// // // //                   },
// // // //                 ),
// // // //             ],
// // // //           ),
// // // //         ),
// // // //         if (_planDetailsLoading)
// // // //           const Expanded(child: Center(child: CircularProgressIndicator()))
// // // //         else if (selectedPlan == null)
// // // //           const Expanded(child: Center(child: Text('أنشئ خطة أولاً لعرضها هنا.')))
// // // //         else if (segments.isEmpty)
// // // //           const Expanded(child: Center(child: Text('لا توجد تفاصيل محفوظة لهذه الخطة.')))
// // // //         else ...[
// // // //           _tableToolbar(
// // // //             'تفاصيل الخطة المجمعة (${previewRows.length} يوم/صنف)',
// // // //             () => _copyTableToExcel('معاينة الخطة', headers, copyRows, [
// // // //               'الإجمالي', '', '', _fmt(totalRaw), _fmt(totalGrade1), '', '', '', '', '', '', '', ''
// // // //             ]),
// // // //           ),
// // // //           Expanded(
// // // //             child: Scrollbar(
// // // //               child: SingleChildScrollView(
// // // //                 scrollDirection: Axis.vertical,
// // // //                 child: SingleChildScrollView(
// // // //                   scrollDirection: Axis.horizontal,
// // // //                   child: DataTable(
// // // //                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// // // //                     rows: previewRows.map((row) {
// // // //                       final lines = row['lines'] as List<Map<String, dynamic>>;
// // // //                       final utilization = _n(row['daily_utilization_pct']);
// // // //                       return DataRow(
// // // //                         color: utilization < 98 || utilization > 101
// // // //                             ? const WidgetStatePropertyAll(Color(0x1FFF0000))
// // // //                             : null,
// // // //                         cells: [
// // // //                         DataCell(Text('${row['work_date']}')),
// // // //                         DataCell(Text('${row['sequence_no']}')),
// // // //                         DataCell(Text('${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}')),
// // // //                         DataCell(Text(_fmt(row['raw']))),
// // // //                         DataCell(Text(_fmt(row['grade1']))),
// // // //                         DataCell(Text(_fmt(row['production_hours']))),
// // // //                         DataCell(Text('${_fmt(row['daily_utilization_pct'])}%')),
// // // //                         DataCell(Text('${_fmt(row['daily_productive_pct'])}%')),
// // // //                         DataCell(Text(_fmt(row['idle_hours']))),
// // // //                         DataCell(Text('${row['order_count']}')),
// // // //                         DataCell(Text('${row['segment_count']}')),
// // // //                         DataCell(Text('${row['changeover_minutes']}')),
// // // //                         DataCell(Text(lines.map((l) =>
// // // //                           'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)'
// // // //                         ).join(' / '))),
// // // //                       ]);
// // // //                     }).toList(),
// // // //                   ),
// // // //                 ),
// // // //               ),
// // // //             ),
// // // //           ),
// // // //           Container(
// // // //             width: double.infinity,
// // // //             padding: const EdgeInsets.all(10),
// // // //             color: Theme.of(context).colorScheme.surfaceContainerHighest,
// // // //             child: Wrap(
// // // //               alignment: WrapAlignment.spaceBetween,
// // // //               children: [
// // // //                 Text('إجمالي الخام: ${_fmt(totalRaw)} طن',
// // // //                     style: const TextStyle(fontWeight: FontWeight.bold)),
// // // //                 Text('إجمالي الدرجة الأولى: ${_fmt(totalGrade1)} طن',
// // // //                     style: const TextStyle(fontWeight: FontWeight.bold)),
// // // //                 const Text('استغلال الوردية = (ساعات الإنتاج + وقت تغيير الصنف) ÷ ساعات التشغيل اليومية. الهادر هو الوقت غير المستغل بعد خصم تغيير الصنف.',
// // // //                     style: TextStyle(fontSize: 11)),
// // // //               ],
// // // //             ),
// // // //           ),
// // // //         ],
// // // //       ],
// // // //     );
// // // //   }

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     return Directionality(
// // // //       textDirection: TextDirection.rtl,
// // // //       child: Scaffold(
// // // //         appBar: AppBar(
// // // //           toolbarHeight: 46,
// // // //           title: const Text('تخطيط إنتاج الموالح', style: TextStyle(fontSize: 16)),
// // // //           actions: [
// // // //             IconButton(onPressed: _load, icon: const Icon(Icons.refresh))
// // // //           ],
// // // //           bottom: PreferredSize(
// // // //             preferredSize: const Size.fromHeight(38),
// // // //             child: SizedBox(height: 38, child: TabBar(
// // // //               controller: _tabs, isScrollable: true,
// // // //               labelPadding: const EdgeInsets.symmetric(horizontal: 12),
// // // //               indicatorSize: TabBarIndicatorSize.label,
// // // //               tabs: const [
// // // //                 Tab(height: 36, text: 'الأوردرات'),
// // // //                 Tab(height: 36, text: 'تحليل الطاقة'),
// // // //                 Tab(height: 36, text: 'الإعدادات'),
// // // //                 Tab(height: 36, text: 'الخطط'),
// // // //                 Tab(height: 36, text: 'المعاينة'),
// // // //               ],
// // // //             )),
// // // //           ),
// // // //         ),
// // // //         body: _loading
// // // //             ? const Center(child: CircularProgressIndicator())
// // // //             : _error != null
// // // //                 ? Center(
// // // //                     child: Padding(
// // // //                         padding: const EdgeInsets.all(16),
// // // //                         child: Text(_error!, textAlign: TextAlign.center)))
// // // //                 : TabBarView(controller: _tabs, children: [
// // // //                     _ordersTab(),
// // // //                     _capacityAnalysisTab(),
// // // //                     _settingsTab(),
// // // //                     _plansTab(),
// // // //                     _previewTab(),
// // // //                   ]),
// // // //       ),
// // // //     );
// // // //   }
// // // // }
// // // import 'package:flutter/material.dart';
// // // import 'package:flutter/services.dart';
// // // import 'package:intl/intl.dart' show DateFormat, NumberFormat;
// // // import 'package:supabase_flutter/supabase_flutter.dart';

// // // class CitrusPlanningPage extends StatefulWidget {
// // //   const CitrusPlanningPage({super.key});

// // //   @override
// // //   State<CitrusPlanningPage> createState() => _CitrusPlanningPageState();
// // // }

// // // class _CitrusPlanningPageState extends State<CitrusPlanningPage>
// // //     with SingleTickerProviderStateMixin {
// // //   final SupabaseClient db = Supabase.instance.client;
// // //   late final TabController _tabs;

// // //   bool _loading = false;
// // //   bool _saving = false;
// // //   String? _error;

// // //   DateTime _from = DateTime.now();
// // //   DateTime _to = DateTime.now().add(const Duration(days: 7));

// // //   List<Map<String, dynamic>> _orders = []; // Accepted actual orders used by planning engine
// // //   List<Map<String, dynamic>> _displayOrders = []; // All eligible view8 orders shown in Orders tab
// // //   List<Map<String, dynamic>> _items = [];
// // //   List<Map<String, dynamic>> _grades = [];
// // //   List<Map<String, dynamic>> _plans = [];
// // //   final Set<String> _selectedOrderKeys = {};
// // //   String? _selectedPlanId;
// // //   List<Map<String, dynamic>> _selectedPlanSegments = [];
// // //   bool _planDetailsLoading = false;
// // //   List<Map<String, dynamic>> _weekdayShifts = [];
// // //   List<Map<String, dynamic>> _dailyShifts = [];

// // //   final Map<String, double> _rawEdits = {};
// // //   final Map<String, double> _line1EffEdits = {};
// // //   final Map<String, double> _line2EffEdits = {};
// // //   final TextEditingController _planName =
// // //       TextEditingController(text: 'خطة تشغيل');
// // //   int _changeover = 30;
// // //   int _pickLead = 1;
// // //   double _dailyOperatingHours = 9;
// // //   int _forwardPlanningDays = 3;
// // //   double _selectedPlanDailyHours = 0;
// // //   String _ordersItemFilter = '__all__';
// // //   String _ordersStatusFilter = '__all__';
// // //   String _previewItemFilter = '__all__';

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _tabs = TabController(length: 6, vsync: this);
// // //     _load();
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _tabs.dispose();
// // //     _planName.dispose();
// // //     super.dispose();
// // //   }

// // //   String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
// // //   double _n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
// // //   String _fmt(dynamic v, [int decimals = 2]) =>
// // //       NumberFormat('#,##0.${'0' * decimals}').format(_n(v));

// // //   /// The report uses Planning_Orders.workflow_status as the lifecycle source.
// // //   /// Weekly planning rows keep their explicit 'خطة' status from view8.
// // //   String _orderStatus(Map<String, dynamic> row) {
// // //     final viewStatus = '${row['status'] ?? ''}'.trim();
// // //     final actualOrder = row['ActualOrder'];
// // //     final isWeeklyPlan = actualOrder == 0 ||
// // //         actualOrder == false ||
// // //         '$actualOrder'.trim() == '0' ||
// // //         viewStatus == 'خطة';
// // //     if (isWeeklyPlan) return viewStatus;

// // //     final workflowStatus = '${row['workflow_status'] ?? ''}'.trim();
// // //     return workflowStatus.isNotEmpty ? workflowStatus : 'انتظار';
// // //   }

// // //   void _toast(String message) {
// // //     if (!mounted) return;
// // //     ScaffoldMessenger.of(context)
// // //         .showSnackBar(SnackBar(content: Text(message)));
// // //   }

// // //   Future<void> _load() async {
// // //     setState(() {
// // //       _loading = true;
// // //       _error = null;
// // //     });
// // //     try {
// // //       final res = await Future.wait([
// // //         db
// // //             .from('view8')
// // //             .select(
// // //               'Serial,SubID,ShippingDate,CustomerName,Items,Class,PalletsCount,balance,AcceptedForOperation,status,workflow_status,ActualOrder',
// // //             )
// // //             .order('ShippingDate'),
// // //         db.from('citrus_item_capacity').select().eq('active', true),
// // //         db.from('citrus_item_grade_yields').select(),
// // //         db
// // //             .from('citrus_plans')
// // //             .select()
// // //             .order('created_at', ascending: false)
// // //             .limit(50),
// // //         db
// // //             .from('citrus_planning_settings')
// // //             .select()
// // //             .eq('setting_id', true)
// // //             .maybeSingle(),
// // //         db.from('citrus_weekday_shifts').select(),
// // //         db
// // //             .from('citrus_daily_shifts')
// // //             .select()
// // //             .gte('work_date', _iso(_from))
// // //             .lte('work_date', _iso(_to)),
// // //       ]);

// // //       final viewRows = List<Map<String, dynamic>>.from(res[0] as List);
// // //       final orderIds = viewRows.map((r) => r['SubID']).where((v) => v != null).toSet().toList();
// // //       final adjustedRows = orderIds.isEmpty
// // //           ? <dynamic>[]
// // //           : await db.from('Planning_Orders')
// // //               .select('order_id, adjusted_shipping_date')
// // //               .inFilter('order_id', orderIds);
// // //       final adjustedDateById = <String, String>{};
// // //       for (final item in adjustedRows) {
// // //         final value = item['adjusted_shipping_date'];
// // //         if (value != null && '$value'.trim().isNotEmpty) {
// // //           adjustedDateById['${item['order_id']}'] = '$value'.substring(0, 10);
// // //         }
// // //       }
// // //       for (final row in viewRows) {
// // //         final isPlan = _orderStatus(row) == 'خطة';
// // //         final originalDate = '${row['ShippingDate'] ?? ''}';
// // //         final adjustedDate = adjustedDateById['${row['SubID']}'];
// // //         row['planning_shipping_date'] = (!isPlan && adjustedDate != null)
// // //             ? adjustedDate
// // //             : (originalDate.isEmpty ? null : originalDate.substring(0, 10));
// // //       }
// // //       final eligibleRows = viewRows.where((r) {
// // //         final status = _orderStatus(r);
// // //         final effectiveDate = DateTime.tryParse('${r['planning_shipping_date'] ?? ''}');
// // //         final inRange = effectiveDate != null &&
// // //             !effectiveDate.isBefore(DateTime(_from.year, _from.month, _from.day)) &&
// // //             !effectiveDate.isAfter(DateTime(_to.year, _to.month, _to.day));
// // //         return inRange && const {'خطة', 'انتظار', 'تحت التشغيل'}.contains(status);
// // //       }).toList();

// // //       // Reject a complete non-plan order when its total required-production
// // //       // balance is negative. Repeated view8 rows for the same item are counted
// // //       // once (maximum balance), matching the order-group pallet calculation.
// // //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// // //       for (final row in eligibleRows) {
// // //         orderGroups.putIfAbsent(_orderSelectionKey(row), () => []).add(row);
// // //       }
// // //       final rejectedOrderKeys = <String>{};
// // //       for (final entry in orderGroups.entries) {
// // //         final rows = entry.value;
// // //         if (rows.isEmpty || rows.every((r) => _orderStatus(r) == 'خطة')) {
// // //           continue;
// // //         }
// // //         final itemGroups = <String, List<Map<String, dynamic>>>{};
// // //         for (final row in rows) {
// // //           itemGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // //         }
// // //         final totalRequired = itemGroups.values.fold<double>(0, (sum, group) {
// // //           final values = group.map((r) => _n(r['balance']));
// // //           return sum + (values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b));
// // //         });
// // //         if (totalRequired < 0) rejectedOrderKeys.add(entry.key);
// // //       }
// // //       _displayOrders = eligibleRows
// // //           .where((r) => !rejectedOrderKeys.contains(_orderSelectionKey(r)))
// // //           .toList();

// // //       // Planning input is controlled by the user's row selections.
// // //       final availableKeys = _displayOrders.map(_orderSelectionKey).toSet();
// // //       _selectedOrderKeys.removeWhere((key) => !availableKeys.contains(key));
// // //       _orders = _selectedRows();
// // //       _items = List<Map<String, dynamic>>.from(res[1] as List);
// // //       _grades = List<Map<String, dynamic>>.from(res[2] as List);
// // //       // Seed missing item and Grade 1 master keys from the actual order rows.
// // //       // Existing capacities and percentages are never overwritten.
// // //       await _syncMasterKeysFromView8();
// // //       _plans = List<Map<String, dynamic>>.from(res[3] as List);
// // //       if (_plans.isNotEmpty) {
// // //         final latestId = '${_plans.first['plan_id']}';
// // //         if (_selectedPlanId == null ||
// // //             !_plans.any((p) => '${p['plan_id']}' == _selectedPlanId)) {
// // //           _selectedPlanId = latestId;
// // //         }
// // //         await _loadPlanDetails(_selectedPlanId!);
// // //       } else {
// // //         _selectedPlanId = null;
// // //         _selectedPlanSegments = [];
// // //       }
// // //       _weekdayShifts = List<Map<String, dynamic>>.from(res[5] as List);
// // //       _dailyShifts = List<Map<String, dynamic>>.from(res[6] as List);
// // //       final settings = res[4] as Map<String, dynamic>?;
// // //       if (settings != null) {
// // //         _changeover = (settings['changeover_minutes'] as num?)?.toInt() ?? 30;
// // //         _pickLead = (settings['pick_lead_days'] as num?)?.toInt() ?? 1;
// // //         _dailyOperatingHours = _n(settings['daily_operating_hours'] ?? 9);
// // //         _forwardPlanningDays =
// // //             (settings['forward_planning_days'] as num?)?.toInt() ?? 3;
// // //         _hangarCapacityRaw = _n(settings['hangar_capacity_raw_tons']);
// // //       }
// // //     } catch (e) {
// // //       _error =
// // //           'تعذر تحميل البيانات. تأكد من view8 وأسماء أعمدته وصلاحيات الجداول.\n$e';
// // //     } finally {
// // //       if (mounted) setState(() => _loading = false);
// // //     }
// // //   }

// // //   Future<void> _syncMasterKeysFromView8() async {
// // //     if (_displayOrders.isEmpty) return;

// // //     final itemRows = <String, Map<String, dynamic>>{};
// // //     final gradeRows = <String, Map<String, dynamic>>{};

// // //     for (final order in _displayOrders) {
// // //       final sourceValue = '${order['Items'] ?? ''}'.trim();
// // //       if (sourceValue.isEmpty) continue;
// // //       final existingItem = _item(sourceValue);
// // //       final sourceItem =
// // //           existingItem == null ? sourceValue : '${existingItem['item_code']}';

// // //       // Reuse an existing master item by code OR name; create only if absent.
// // //       if (existingItem == null)
// // //         itemRows.putIfAbsent(
// // //             sourceItem,
// // //             () => {
// // //                   'item_code': sourceItem,
// // //                   'item_name': sourceValue,
// // //                   'line1_raw_tph': 0,
// // //                   'line2_raw_tph': 0,
// // //                   'pallet_weight_kg': 0,
// // //                   'line1_efficiency_pct': 100,
// // //                   'line2_efficiency_pct': 100,
// // //                   'active': true,
// // //                   'notes':
// // //                       'Auto-created from view8; capacity requires configuration.',
// // //                 });

// // //       const grade = 'G1';
// // //       const gradeKeySuffix = '|G1';
// // //       final gradeKey = '$sourceItem$gradeKeySuffix';
// // //       gradeRows.putIfAbsent(
// // //           gradeKey,
// // //           () => {
// // //                 'item_code': sourceItem,
// // //                 'grade_code': grade,
// // //                 'grade_name': 'الدرجة الأولى',
// // //                 'yield_pct': 0,
// // //               });
// // //     }

// // //     if (itemRows.isNotEmpty) {
// // //       await db.from('citrus_item_capacity').upsert(
// // //             itemRows.values.toList(),
// // //             onConflict: 'item_code',
// // //             ignoreDuplicates: true,
// // //           );
// // //     }

// // //     if (gradeRows.isNotEmpty) {
// // //       await db.from('citrus_item_grade_yields').upsert(
// // //             gradeRows.values.toList(),
// // //             onConflict: 'item_code,grade_code',
// // //             ignoreDuplicates: true,
// // //           );
// // //     }

// // //     // Reload canonical master rows, including any pre-existing configured data.
// // //     final refreshed = await Future.wait([
// // //       db.from('citrus_item_capacity').select().eq('active', true),
// // //       db.from('citrus_item_grade_yields').select(),
// // //     ]);
// // //     _items = List<Map<String, dynamic>>.from(refreshed[0] as List);
// // //     _grades = List<Map<String, dynamic>>.from(refreshed[1] as List);
// // //   }

// // //   String _norm(String? value) =>
// // //       (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

// // //   Map<String, dynamic>? _item(String codeOrName) {
// // //     final key = _norm(codeOrName);
// // //     for (final x in _items) {
// // //       if (_norm('${x['item_code']}') == key ||
// // //           _norm('${x['item_name']}') == key) {
// // //         return x;
// // //       }
// // //     }
// // //     return null;
// // //   }

// // //   /// Resolve the order's Items value (which may be item_code OR item_name)
// // //   /// to the canonical master item_code used by all planning tables.
// // //   String _canonicalItemCode(dynamic orderItemValue) {
// // //     final item = _item('${orderItemValue ?? ''}');
// // //     return item == null
// // //         ? '${orderItemValue ?? ''}'.trim()
// // //         : '${item['item_code']}';
// // //   }

// // //   String _gradeCode(dynamic value) {
// // //     final raw = '${value ?? ''}'
// // //         .trim()
// // //         .toLowerCase()
// // //         .replaceAll('_', '')
// // //         .replaceAll('-', '')
// // //         .replaceAll(' ', '');
// // //     // Normalize the actual labels commonly returned by view8, e.g. class1.
// // //     if (raw == 'g1' ||
// // //         raw == '1' ||
// // //         raw == 'class1' ||
// // //         raw.contains('اول') ||
// // //         raw.contains('first')) return 'G1';
// // //     if (raw == 'g2' ||
// // //         raw == '2' ||
// // //         raw == 'class2' ||
// // //         raw.contains('ثان') ||
// // //         raw.contains('second')) return 'G2';
// // //     if (raw == 'g3' ||
// // //         raw == '3' ||
// // //         raw == 'class3' ||
// // //         raw.contains('ثال') ||
// // //         raw.contains('third')) return 'G3';
// // //     if (raw == 'reject' ||
// // //         raw == 'classreject' ||
// // //         raw.contains('رفض') ||
// // //         raw.contains('مرفوض')) return 'REJECT';
// // //     return raw.isEmpty ? 'G1' : raw;
// // //   }

// // //   double _gradePct(String itemCode, String gradeCode) {
// // //     for (final g in _grades) {
// // //       if ('${g['item_code']}' == itemCode && '${g['grade_code']}' == gradeCode)
// // //         return _n(g['yield_pct']);
// // //     }
// // //     return 0;
// // //   }

// // //   String _orderGroupKey(Map<String, dynamic> o) =>
// // //       '${o['SubID'] ?? o['Serial'] ?? ''}|${_canonicalItemCode(o['Items'])}';

// // //   // For weekly-plan orders use the order quantity. For all other statuses,
// // //   // use the remaining required-production balance (never the original order qty).
// // //   // Repeated view8 rows are counted once using the maximum value in the group.
// // //   double _groupPallets(List<Map<String, dynamic>> rows) {
// // //     if (rows.isEmpty) return 0;
// // //     final isPlan = rows.every((row) => _orderStatus(row) == 'خطة');
// // //     var maximum = double.negativeInfinity;
// // //     for (final row in rows) {
// // //       final value = isPlan ? _n(row['PalletsCount']) : _n(row['balance']);
// // //       if (value > maximum) maximum = value;
// // //     }
// // //     return maximum.isFinite ? maximum : 0;
// // //   }

// // //   double _orderGroupProductTons(List<Map<String, dynamic>> rows) {
// // //     if (rows.isEmpty) return 0;
// // //     final item = _item(_canonicalItemCode(rows.first['Items']));
// // //     final palletWeightKg = _n(item?['pallet_weight_kg']);
// // //     return _groupPallets(rows) * palletWeightKg / 1000;
// // //   }

// // //   double _orderGrade1Tons(Map<String, dynamic> order) {
// // //     final key = _orderGroupKey(order);
// // //     final rows = _orders
// // //         .where((row) =>
// // //             _orderGroupKey(row) == key && _gradeCode(row['Class']) == 'G1')
// // //         .toList();
// // //     return _orderGroupProductTons(rows.isEmpty ? [order] : rows);
// // //   }

// // //   /// Sum each distinct order group once, then convert G1 product tons to raw tons.
// // //   double _grade1DemandForRows(List<Map<String, dynamic>> rows) {
// // //     final groups = <String, List<Map<String, dynamic>>>{};
// // //     for (final row in rows.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // //     }
// // //     return groups.values
// // //         .fold<double>(0, (sum, group) => sum + _orderGroupProductTons(group));
// // //   }

// // //   double _rawNeedForOrder(List<Map<String, dynamic>> rows) {
// // //     if (rows.isEmpty) return 0;
// // //     final item = _canonicalItemCode(rows.first['Items']);
// // //     final grade1Yield = _gradePct(item, 'G1');
// // //     if (grade1Yield <= 0) return 0;
// // //     return _grade1DemandForRows(rows) / (grade1Yield / 100);
// // //   }

// // //   double _lineEfficiency(String itemCode, int line) {
// // //     final item = _item(itemCode);
// // //     if (item == null) return 0;
// // //     return line == 1
// // //         ? (_line1EffEdits[itemCode] ?? _n(item['line1_efficiency_pct']))
// // //         : (_line2EffEdits[itemCode] ?? _n(item['line2_efficiency_pct']));
// // //   }

// // //   double _effectiveCapacity(Map<String, dynamic> item) {
// // //     final code = '${item['item_code']}';
// // //     return _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100 +
// // //         _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// // //   }

// // //   int _minutesForDate(DateTime date) {
// // //     final key = _iso(date);
// // //     // A date-specific record can mark a day as non-working. Working-day
// // //     // duration itself is controlled by the manually entered daily hours.
// // //     for (final row in _dailyShifts) {
// // //       if ('${row['work_date']}'.substring(0, 10) == key &&
// // //           row['is_working_day'] != true) return 0;
// // //     }
// // //     final weekday = date.weekday % 7; // Sunday=0, Friday=5
// // //     for (final row in _weekdayShifts) {
// // //       if (_n(row['weekday']).toInt() == weekday &&
// // //           row['is_working_day'] != true) return 0;
// // //     }
// // //     return (_dailyOperatingHours * 60).round();
// // //   }

// // //   int _timeMinutes(String value) {
// // //     final parts = value.split(':');
// // //     if (parts.length < 2) return 0;
// // //     return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
// // //   }

// // //   DateTime _nextWorkDate(DateTime date) {
// // //     var next = date.add(const Duration(days: 1));
// // //     var guard = 0;
// // //     while (_minutesForDate(next) <= 0 && guard < 370) {
// // //       next = next.add(const Duration(days: 1));
// // //       guard++;
// // //     }
// // //     return next;
// // //   }

// // //   // ======================================================================
// // //   //  محرك الجدولة المحسّن — كله داخل هذا الـ State (بدون أي كلاس خارجي)
// // //   //
// // //   //  المرحلة 1 (قواعد يومية ذكية):
// // //   //   • الصنف الأول = الأقرب موعد شحن، وعند التساوي يُفضَّل استمرار آخر صنف.
// // //   //   • الصنف الثاني لا يُختار إلا إذا كان عاجلاً أو مكسبه ≥ ضعف وقت التغيير.
// // //   //   • ملء الهادر: لو بقي وقت يُقدَّم إنتاج أوردرات من نفس الصنف الجاري
// // //   //     (بدون تغيير صنف) بحد أقصى سعة الهنجر وعدد أيام تقديم محدد.
// // //   //   • فحص التأخير: كل مقطع يُقارن بموعد شحنه، والتأخير يظهر في التنبيه.
// // //   //   • الأيام تُبنى بـ DateTime(y, m, d+1) لتجنّب خطأ التوقيت الصيفي.
// // //   //
// // //   //  المرحلة 2 (بحث محلي):
// // //   //   • بعد بناء الخطة الجشعة، تُجرَّب بدائل (الصنف الأول/الثاني) لكل يوم،
// // //   //     وتُحتفظ النسخة الأفضل حسب الدرجة:
// // //   //       درجة = تأخير + غير مجدول + تقديم زائد + هادر داخلي + دقائق تغيير.
// // //   //
// // //   //  المرحلة 3 (حل رياضي MILP) تحتاج Solver خارجي، لذلك غير مضمّنة هنا؛
// // //   //  البحث المحلي أعلاه هو البديل الذي يعمل داخل التطبيق.
// // //   // ======================================================================
// // //   double _hangarCapacityRaw = 0; // طن خام — 0 تعني بدون حد
// // //   double _planLateRaw = 0; // خام مجدول بعد موعد الجاهزية (قبل الشحن بهامش الأمان)
// // //   double _planTrueLateRaw = 0; // خام مجدول بعد تاريخ الشحن نفسه
// // //   String _planSummary = ''; // ملخص التحسين لآخر خطة مقترحة
// // //   // تفاصيل التأخيرات لآخر خطة مقترحة: إنتاج يوم الشحن / بعد الشحن.
// // //   List<Map<String, dynamic>> _planDelays = [];

// // //   double _delayRaw(String kind) => _planDelays
// // //       .where((d) => d['kind'] == kind)
// // //       .fold<double>(0, (sum, d) => sum + _n(d['raw']));

// // //   int _delayOrdersCount(String kind) => _planDelays
// // //       .where((d) => d['kind'] == kind)
// // //       .map((d) => '${d['serial']}')
// // //       .toSet()
// // //       .length;

// // //   List<Map<String, dynamic>> _makeProposal() {
// // //     // ---------------- معاملات الضبط (عدّلها حسب واقع التشغيل) ----------------
// // //     const eps = 0.0001;
// // //     // لا تغيّر الصنف إلا إذا كان الإنتاج المكتسب ≥ هذا المعامل × وقت التغيير.
// // //     const secondItemMinGainFactor = 2.0;
// // //     // true = احسب تغيير صنف عند بداية اليوم إن اختلف عن آخر صنف أمس.
// // //     const chargeChangeoverAcrossDays = false;
// // //     // أقصى تقديم للإنتاج خارج نافذة _forwardPlanningDays (لملء الهادر).
// // //     // التخزين المبرّد غير محدود، فلا سقف عملياً (400 = كامل مدى الخطة).
// // //     const extraPullAheadDays = 400;
// // //     // هامش الأمان: يجب أن ينتهي الإنتاج قبل تاريخ الشحن بهذا العدد من الأيام
// // //     // (يُخزَّن في الثلاجات). 1 = يوم كامل احتياطي لمواجهة الأعطال.
// // //     const dueOffsetDays = 1;
// // //     const searchBudgetMs = 1500;
// // //     const maxSearchPasses = 4;
// // //     const latePenaltyPerTonDay = 1000.0;
// // //     const unplannedPenaltyPerTonDay = 1000.0;
// // //     // التأخير عن موعد الشحن الفعلي (وليس عن الهامش فقط) أخطر بكثير.
// // //     const trueLatePenaltyPerTonDay = 20000.0;
// // //     // الإنتاج المبكر مرغوب (تخزين مبرّد) فلا يُعاقَب عليه.
// // //     const earlyPenaltyPerTonDay = 0.0;

// // //     _planLateRaw = 0;
// // //     _planTrueLateRaw = 0;
// // //     _planSummary = '';
// // //     _planDelays = [];

// // //     final d0 = DateTime(_from.year, _from.month, _from.day);
// // //     final lastDate = DateTime(_to.year, _to.month, _to.day);
// // //     int dayNum(DateTime d) => DateTime.utc(d.year, d.month, d.day)
// // //         .difference(DateTime.utc(d0.year, d0.month, d0.day))
// // //         .inDays;

// // //     // ---------------- أيام الخطة ----------------
// // //     final days = <DateTime>[];
// // //     for (var d = d0;
// // //         !d.isAfter(lastDate) && days.length < 400;
// // //         d = DateTime(d.year, d.month, d.day + 1)) {
// // //       days.add(d);
// // //     }
// // //     if (days.isEmpty) return [];
// // //     final dayMinutes = days.map(_minutesForDate).toList();

// // //     // ---------------- بناء الوظائف (وظيفة لكل أوردر/صنف) ----------------
// // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // //     for (final order in _orders) {
// // //       if (_gradeCode(order['Class']) != 'G1') continue;
// // //       grouped
// // //           .putIfAbsent(_canonicalItemCode(order['Items']), () => [])
// // //           .add(order);
// // //     }

// // //     final jCode = <String>[];
// // //     final jItem = <Map<String, dynamic>>[];
// // //     final jOrders = <List<Map<String, dynamic>>>[];
// // //     final jGroups = <Map<String, List<Map<String, dynamic>>>>[];
// // //     final jRawNeed = <double>[];
// // //     final jRem0 = <double>[];
// // //     final jDue = <int>[]; // رقم اليوم (0 = أول يوم في الخطة)
// // //     final jKey = <String>[];
// // //     final jShip = <DateTime>[]; // تاريخ الشحن الفعلي (للتقرير)
// // //     final capacityOf = <String, double>{};

// // //     for (final entry in grouped.entries) {
// // //       final itemCode = entry.key;
// // //       final item = _item(itemCode);
// // //       if (item == null) continue;
// // //       final capacity = _effectiveCapacity(item);
// // //       if (capacity <= 0) continue;

// // //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// // //       for (final row in entry.value) {
// // //         orderGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // //       }

// // //       var totalRawNeed = 0.0;
// // //       final startIdx = jCode.length;
// // //       for (final group in orderGroups.values) {
// // //         final rawNeed = _rawNeedForOrder(group);
// // //         if (rawNeed <= 0) continue;
// // //         totalRawNeed += rawNeed;
// // //         final head = group.first;
// // //         final shipValue = head['planning_shipping_date'] ?? head['ShippingDate'];
// // //         final ship = DateTime.tryParse('$shipValue') ?? lastDate;
// // //         jCode.add(itemCode);
// // //         jItem.add(item);
// // //         jOrders.add(group);
// // //         jGroups.add(<String, List<Map<String, dynamic>>>{
// // //           _orderGroupKey(head): group,
// // //         });
// // //         jRawNeed.add(rawNeed);
// // //         jRem0.add(rawNeed);
// // //         jDue.add(dayNum(ship) - dueOffsetDays);
// // //         jKey.add('${head['SubID'] ?? head['Serial'] ?? ''}');
// // //         jShip.add(DateTime(ship.year, ship.month, ship.day));
// // //       }

// // //       // تعديل الخام اليدوي لكل صنف (يُوزَّع نسبياً على أوردرات الصنف).
// // //       final adjustedTotal = (_rawEdits[itemCode] ?? totalRawNeed)
// // //           .clamp(0, totalRawNeed)
// // //           .toDouble();
// // //       final factor = totalRawNeed <= 0 ? 0.0 : adjustedTotal / totalRawNeed;
// // //       for (var j = startIdx; j < jCode.length; j++) {
// // //         jRem0[j] = jRawNeed[j] * factor;
// // //       }
// // //       capacityOf[itemCode] = capacity;
// // //     }
// // //     if (jCode.isEmpty) return [];

// // //     final jobsByItem = <String, List<int>>{};
// // //     for (var j = 0; j < jCode.length; j++) {
// // //       jobsByItem.putIfAbsent(jCode[j], () => []).add(j);
// // //     }
// // //     for (final list in jobsByItem.values) {
// // //       list.sort((a, b) {
// // //         final c = jDue[a].compareTo(jDue[b]);
// // //         return c != 0 ? c : jKey[a].compareTo(jKey[b]);
// // //       });
// // //     }
// // //     final itemCodes = jobsByItem.keys.toList()..sort();
// // //     final minDueAll = <String, int>{
// // //       for (final c in itemCodes) c: jDue[jobsByItem[c]!.first],
// // //     };
// // //     // التخزين غير محدود: لا سقف على الخام المقدَّم إنتاجه (سعة الهنجر مُتجاهلة).
// // //     const pullCap = double.infinity;

// // //     // ====================== المحاكي: يبني خطة كاملة ويقيّمها ======================
// // //     // overrides: رقم اليوم -> [الصنف الأول] أو [الأول, الثاني]
// // //     // record=false أثناء البحث (أسرع)، وtrue عند بناء الخطة النهائية.
// // //     Map<String, dynamic> simulate(Map<int, List<String>> overrides,
// // //         {bool record = false}) {
// // //       final rem = List<double>.from(jRem0);
// // //       final segs = <Map<String, dynamic>>[];
// // //       final idleByDay =
// // //           List<double>.generate(days.length, (i) => dayMinutes[i].toDouble());
// // //       var seq = 1;
// // //       var latePen = 0.0;
// // //       var lateRaw = 0.0;
// // //       var trueLatePen = 0.0;
// // //       var trueLateRaw = 0.0;
// // //       var earlyPen = 0.0;
// // //       var changeoverMin = 0.0;
// // //       var firstProdDay = -1;
// // //       var lastProdDay = -1;
// // //       String? prevLast;
// // //       var minutesLeft = 0.0;
// // //       String? lastToday;
// // //       var producedToday = false;

// // //       bool hasDemand(String code, int limit) {
// // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // //           if (jDue[j] > limit) break;
// // //           if (rem[j] > eps) return true;
// // //         }
// // //         return false;
// // //       }

// // //       double demandMinutes(String code, int limit) {
// // //         final cap = capacityOf[code] ?? 0;
// // //         if (cap <= 0) return 0;
// // //         var sum = 0.0;
// // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // //           if (jDue[j] > limit) break;
// // //           if (rem[j] > eps) sum += rem[j] / cap * 60.0;
// // //         }
// // //         return sum;
// // //       }

// // //       int earliestDue(String code, int limit) {
// // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // //           if (jDue[j] > limit) break;
// // //           if (rem[j] > eps) return jDue[j];
// // //         }
// // //         return 1 << 30;
// // //       }

// // //       // أفضلية الوظيفة a على b: أقرب موعد، ثم استمرار آخر صنف، ثم الكود.
// // //       bool better(int a, int b) {
// // //         if (jDue[a] != jDue[b]) return jDue[a] < jDue[b];
// // //         final pa = jCode[a] == prevLast;
// // //         final pb = jCode[b] == prevLast;
// // //         if (pa != pb) return pa;
// // //         final c = jCode[a].compareTo(jCode[b]);
// // //         if (c != 0) return c < 0;
// // //         return jKey[a].compareTo(jKey[b]) < 0;
// // //       }

// // //       // يشغّل أوردرات صنف بترتيب الاستحقاق حتى نفاد الوقت/الطلب/السقف.
// // //       double runItem(
// // //           int di, String code, int limit, int chBefore, double rawCap) {
// // //         final cap = capacityOf[code] ?? 0;
// // //         if (cap <= 0) return 0;
// // //         var produced = 0.0;
// // //         var firstSeg = true;
// // //         for (final j in jobsByItem[code] ?? const <int>[]) {
// // //           if (minutesLeft <= eps || produced >= rawCap - eps) break;
// // //           if (jDue[j] > limit) break;
// // //           if (rem[j] <= eps) continue;
// // //           final availRaw = cap * minutesLeft / 60.0;
// // //           var seg = rem[j] < availRaw ? rem[j] : availRaw;
// // //           if (seg > rawCap - produced) seg = rawCap - produced;
// // //           if (seg <= eps) continue;
// // //           final hours = seg / cap;

// // //           final lateDays = di - jDue[j];
// // //           final shipLate = di - (jDue[j] + dueOffsetDays);
// // //           if (shipLate > 0) {
// // //             trueLatePen += seg * shipLate;
// // //             trueLateRaw += seg;
// // //           }
// // //           if (lateDays > 0) {
// // //             latePen += seg * lateDays;
// // //             lateRaw += seg;
// // //           } else {
// // //             final ahead = -lateDays - _forwardPlanningDays;
// // //             if (ahead > 0) earlyPen += seg * ahead;
// // //           }

// // //           if (record) {
// // //             segs.add({
// // //               'date': _iso(days[di]),
// // //               'sequence': seq++,
// // //               'item': jItem[j],
// // //               'item_code': code,
// // //               'orders': jOrders[j],
// // //               'order_groups': jGroups[j],
// // //               'raw_need': jRawNeed[j],
// // //               'raw': seg,
// // //               'hours': hours,
// // //               'capacity': cap,
// // //               'shortage': 0.0,
// // //               'changeover_before_minutes': firstSeg ? chBefore : 0,
// // //               'due_day_offset': lateDays, // موجب = متأخر
// // //               'ship_date': _iso(jShip[j]),
// // //               // 0 = إنتاج يوم الشحن، موجب = إنتاج بعد الشحن، سالب = قبل الشحن
// // //               'days_vs_ship': di - (jDue[j] + dueOffsetDays),
// // //             });
// // //           }
// // //           rem[j] -= seg;
// // //           if (rem[j] < eps) rem[j] = 0;
// // //           minutesLeft -= hours * 60.0;
// // //           if (minutesLeft < eps) minutesLeft = 0;
// // //           produced += seg;
// // //           firstSeg = false;
// // //           lastToday = code;
// // //           producedToday = true;
// // //         }
// // //         return produced;
// // //       }

// // //       for (var di = 0; di < days.length; di++) {
// // //         if (dayMinutes[di] <= 0) continue;
// // //         minutesLeft = dayMinutes[di].toDouble();
// // //         lastToday = null;
// // //         producedToday = false;
// // //         final windowIdx = di + _forwardPlanningDays;
// // //         final pullIdx = windowIdx + extraPullAheadDays;

// // //         // ---- اختيار الصنف الأول ----
// // //         String? first;
// // //         String? overrideSecond;
// // //         var usedOverride = false;
// // //         final ov = overrides[di];
// // //         if (ov != null && ov.isNotEmpty && hasDemand(ov[0], pullIdx)) {
// // //           first = ov[0];
// // //           overrideSecond = ov.length > 1 && ov[1] != ov[0] ? ov[1] : null;
// // //           usedOverride = true;
// // //         }
// // //         if (first == null) {
// // //           var bestJob = -1;
// // //           for (final limit in [windowIdx, pullIdx]) {
// // //             for (var j = 0; j < jCode.length; j++) {
// // //               if (rem[j] <= eps || jDue[j] > limit) continue;
// // //               if (bestJob < 0 || better(j, bestJob)) bestJob = j;
// // //             }
// // //             if (bestJob >= 0) break;
// // //           }
// // //           if (bestJob < 0) continue; // لا طلب متاح اليوم
// // //           first = jCode[bestJob];
// // //         }

// // //         // ---- (1) الصنف الأول ----
// // //         var startCh = 0;
// // //         if (chargeChangeoverAcrossDays &&
// // //             prevLast != null &&
// // //             prevLast != first &&
// // //             minutesLeft > _changeover + eps) {
// // //           startCh = _changeover;
// // //           minutesLeft -= startCh;
// // //           changeoverMin += startCh;
// // //         }
// // //         final inWindow = hasDemand(first, windowIdx);
// // //         runItem(di, first, inWindow ? windowIdx : pullIdx, startCh,
// // //             inWindow ? double.infinity : pullCap);

// // //         // ---- (2) الصنف الثاني (واحد فقط، وبعد تغيير واحد) ----
// // //         if (minutesLeft > eps && lastToday != null) {
// // //           final running = lastToday!;
// // //           final usable = minutesLeft - _changeover;
// // //           String? sec;
// // //           var secLimit = windowIdx;
// // //           if (usedOverride) {
// // //             if (overrideSecond != null && overrideSecond != running) {
// // //               if (hasDemand(overrideSecond, windowIdx)) {
// // //                 sec = overrideSecond;
// // //               } else if (hasDemand(overrideSecond, pullIdx)) {
// // //                 sec = overrideSecond;
// // //                 secLimit = pullIdx;
// // //               }
// // //               if (usable <= eps) sec = null;
// // //             }
// // //           } else if (usable > eps) {
// // //             var bDue = 0;
// // //             var bGain = 0.0;
// // //             for (final c in itemCodes) {
// // //               if (c == running || !hasDemand(c, windowIdx)) continue;
// // //               final dem = demandMinutes(c, windowIdx);
// // //               final gain = dem < usable ? dem : usable;
// // //               final due = earliestDue(c, windowIdx);
// // //               final ok =
// // //                   due <= di || gain >= secondItemMinGainFactor * _changeover;
// // //               if (!ok) continue;
// // //               if (sec == null ||
// // //                   due < bDue ||
// // //                   (due == bDue && gain > bGain + eps)) {
// // //                 sec = c;
// // //                 bDue = due;
// // //                 bGain = gain;
// // //               }
// // //             }
// // //           }
// // //           if (sec != null) {
// // //             minutesLeft -= _changeover;
// // //             changeoverMin += _changeover;
// // //             runItem(di, sec, secLimit, _changeover,
// // //                 secLimit == windowIdx ? double.infinity : pullCap);
// // //           }
// // //         }

// // //         // ---- (3) ملء الهادر بتقديم أوردرات من نفس الصنف الجاري ----
// // //         if (minutesLeft > eps && lastToday != null) {
// // //           runItem(di, lastToday!, pullIdx, 0, pullCap);
// // //         }

// // //         if (producedToday) {
// // //           idleByDay[di] = minutesLeft;
// // //           if (firstProdDay < 0) firstProdDay = di;
// // //           lastProdDay = di;
// // //           prevLast = lastToday;
// // //         }
// // //       }

// // //       // ---- التقييم ----
// // //       var idleMin = 0.0; // الهادر الداخلي فقط (بين أول وآخر يوم إنتاج)
// // //       if (firstProdDay >= 0) {
// // //         for (var d = firstProdDay; d <= lastProdDay; d++) {
// // //           if (dayMinutes[d] > 0) idleMin += idleByDay[d];
// // //         }
// // //       }
// // //       var unplannedRaw = 0.0;
// // //       var unplannedPen = 0.0;
// // //       for (var j = 0; j < rem.length; j++) {
// // //         if (rem[j] > eps) {
// // //           unplannedRaw += rem[j];
// // //           final dl = days.length - jDue[j];
// // //           unplannedPen += rem[j] * (dl < 1 ? 1 : dl);
// // //         }
// // //       }
// // //       final score = trueLatePen * trueLatePenaltyPerTonDay +
// // //           latePen * latePenaltyPerTonDay +
// // //           unplannedPen * unplannedPenaltyPerTonDay +
// // //           earlyPen * earlyPenaltyPerTonDay +
// // //           idleMin +
// // //           changeoverMin;
// // //       return <String, dynamic>{
// // //         'score': score,
// // //         'segs': segs,
// // //         'lateRaw': lateRaw,
// // //         'trueLateRaw': trueLateRaw,
// // //         'unplannedRaw': unplannedRaw,
// // //         'idleMin': idleMin,
// // //         'changeoverMin': changeoverMin,
// // //       };
// // //     }

// // //     // ====================== البحث المحلي ======================
// // //     final baseline = simulate(<int, List<String>>{});
// // //     var best = baseline;
// // //     var bestOv = <int, List<String>>{};
// // //     final sw = Stopwatch()..start();
// // //     // جولات: تحسين يوم-يوم، ثم تحسين يومين متجاورين معاً للخروج من الحلول العالقة.
// // //     for (var round = 0; round < 3; round++) {
// // //     var improved = true;
// // //     var pass = 0;
// // //     while (improved &&
// // //         pass < maxSearchPasses &&
// // //         sw.elapsedMilliseconds < searchBudgetMs) {
// // //       improved = false;
// // //       pass++;
// // //       for (var di = 0; di < days.length; di++) {
// // //         if (dayMinutes[di] <= 0) continue;
// // //         if (sw.elapsedMilliseconds >= searchBudgetMs) break;
// // //         final limit = di + _forwardPlanningDays + extraPullAheadDays;
// // //         final relevant = itemCodes.where((c) => minDueAll[c]! <= limit).toList()
// // //           ..sort((a, b) => minDueAll[a]!.compareTo(minDueAll[b]!));
// // //         final top = relevant.length > 8 ? relevant.sublist(0, 8) : relevant;
// // //         final alts = <List<String>?>[null];
// // //         for (final a in top) {
// // //           alts.add([a]);
// // //           for (final b in top) {
// // //             if (b != a) alts.add([a, b]);
// // //           }
// // //         }
// // //         for (final alt in alts) {
// // //           final trial = Map<int, List<String>>.from(bestOv);
// // //           if (alt == null) {
// // //             if (!trial.containsKey(di)) continue;
// // //             trial.remove(di);
// // //           } else {
// // //             trial[di] = alt;
// // //           }
// // //           final r = simulate(trial);
// // //           if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
// // //             best = r;
// // //             bestOv = trial;
// // //             improved = true;
// // //           }
// // //         }
// // //       }
// // //     }

// // //     // ---- مرحلة الأزواج: تغيير يومين متجاورين في آن واحد ----
// // //     // بعض التحسينات (مثل نقل صنف من يوم ليوم) لا تظهر إلا بتغيير يومين معاً.
// // //     List<List<String>?> altsFor(int di, int k) {
// // //       final lim = di + _forwardPlanningDays + extraPullAheadDays;
// // //       final rel = itemCodes.where((c) => minDueAll[c]! <= lim).toList()
// // //         ..sort((a, b) => minDueAll[a]!.compareTo(minDueAll[b]!));
// // //       final top = rel.length > k ? rel.sublist(0, k) : rel;
// // //       final out = <List<String>?>[null];
// // //       for (final a in top) {
// // //         out.add([a]);
// // //         for (final b in top) {
// // //           if (b != a) out.add([a, b]);
// // //         }
// // //       }
// // //       return out;
// // //     }

// // //     var pairImproved = false;
// // //     for (var di = 0; di < days.length; di++) {
// // //       if (sw.elapsedMilliseconds >= searchBudgetMs) break;
// // //       if (dayMinutes[di] <= 0) continue;
// // //       var dj = di + 1;
// // //       while (dj < days.length && dayMinutes[dj] <= 0) {
// // //         dj++;
// // //       }
// // //       if (dj >= days.length) break;
// // //       final altsA = altsFor(di, 6);
// // //       final altsB = altsFor(dj, 6);
// // //       for (final a in altsA) {
// // //         if (sw.elapsedMilliseconds >= searchBudgetMs) break;
// // //         for (final b in altsB) {
// // //           final trial = Map<int, List<String>>.from(bestOv);
// // //           if (a == null) {
// // //             trial.remove(di);
// // //           } else {
// // //             trial[di] = a;
// // //           }
// // //           if (b == null) {
// // //             trial.remove(dj);
// // //           } else {
// // //             trial[dj] = b;
// // //           }
// // //           final r = simulate(trial);
// // //           if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
// // //             best = r;
// // //             bestOv = trial;
// // //             pairImproved = true;
// // //           }
// // //         }
// // //       }
// // //     }
// // //     if (!pairImproved) break;
// // //     }

// // //     // ====================== الخطة النهائية ======================
// // //     final finalRes = simulate(bestOv, record: true);
// // //     _planLateRaw = finalRes['lateRaw'] as double;
// // //     _planTrueLateRaw = finalRes['trueLateRaw'] as double;

// // //     // تفاصيل التأخيرات: لكل (أوردر، صنف، يوم إنتاج) وقع في/بعد يوم الشحن.
// // //     final delayAgg = <String, Map<String, dynamic>>{};
// // //     for (final seg in (finalRes['segs'] as List<Map<String, dynamic>>)) {
// // //       final dv = seg['days_vs_ship'] as int;
// // //       if (dv < 0) continue;
// // //       final head = (seg['orders'] as List<Map<String, dynamic>>).first;
// // //       final serial = '${head['Serial'] ?? head['SubID'] ?? ''}';
// // //       final code = '${seg['item_code']}';
// // //       final key = '$serial|$code|${seg['date']}';
// // //       final row = delayAgg.putIfAbsent(
// // //         key,
// // //         () => <String, dynamic>{
// // //           'serial': serial,
// // //           'customer': '${head['CustomerName'] ?? ''}',
// // //           'item': '${(seg['item'] as Map<String, dynamic>)['item_name'] ?? code}',
// // //           'ship_date': seg['ship_date'],
// // //           'work_date': seg['date'],
// // //           'days_vs_ship': dv,
// // //           'kind': dv == 0 ? 'on_ship_day' : 'after_ship',
// // //           'raw': 0.0,
// // //           'g1': 0.0,
// // //         },
// // //       );
// // //       row['raw'] = _n(row['raw']) + _n(seg['raw']);
// // //       row['g1'] = _n(row['g1']) + _n(seg['raw']) * _gradePct(code, 'G1') / 100;
// // //     }
// // //     _planDelays = delayAgg.values.toList()
// // //       ..sort((a, b) {
// // //         final k = '${a['kind']}'.compareTo('${b['kind']}'); // after_ship أولاً
// // //         if (k != 0) return k;
// // //         final sd = '${a['ship_date']}'.compareTo('${b['ship_date']}');
// // //         if (sd != 0) return sd;
// // //         final wd = '${a['work_date']}'.compareTo('${b['work_date']}');
// // //         if (wd != 0) return wd;
// // //         return '${a['serial']}'.compareTo('${b['serial']}');
// // //       });
// // //     String hrs(double minutes) => (minutes / 60.0).toStringAsFixed(1);
// // //     final wasteBefore =
// // //         (baseline['idleMin'] as double) + (baseline['changeoverMin'] as double);
// // //     final wasteAfter = (finalRes['idleMin'] as double) +
// // //         (finalRes['changeoverMin'] as double);
// // //     _planSummary = 'الهادر + تغيير الصنف: ${hrs(wasteAfter)} ساعة '
// // //         '(قبل البحث المحلي: ${hrs(wasteBefore)} ساعة)';
// // //     return finalRes['segs'] as List<Map<String, dynamic>>;
// // //   }

// // //   double _selectedRawDemand() {
// // //     final groups = <String, List<Map<String, dynamic>>>{};
// // //     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // //     }
// // //     return groups.values.fold<double>(0, (sum, group) => sum + _rawNeedForOrder(group));
// // //   }

// // //   Future<void> _createPlan() async {
// // //     _orders = _selectedRows();
// // //     if (_orders.isEmpty) {
// // //       _toast('لا توجد أوردرات مقبولة في الفترة المحددة.');
// // //       return;
// // //     }
// // //     final issues = <String, int>{};
// // //     final grade1Orders =
// // //         _orders.where((o) => _gradeCode(o['Class']) == 'G1').toList();
// // //     if (grade1Orders.isEmpty) {
// // //       _toast('لا توجد أوردرات للدرجة الأولى G1 في الفترة المحددة.');
// // //       return;
// // //     }
// // //     // عدد البالتات يُحسب لكل مجموعة (أوردر+صنف) بأقصى قيمة بين صفوفها، تماماً
// // //     // كما يفعل جدول الأوردرات والحساب، فلا يُفحص كل صف منفرداً.
// // //     final palletGroups = <String, List<Map<String, dynamic>>>{};
// // //     for (final o in grade1Orders) {
// // //       palletGroups.putIfAbsent(_orderGroupKey(o), () => []).add(o);
// // //     }
// // //     for (final o in grade1Orders) {
// // //       final code = _canonicalItemCode(o['Items']);
// // //       if (_item(code) == null) {
// // //         issues['الصنف غير معرف: $code'] =
// // //             (issues['الصنف غير معرف: $code'] ?? 0) + 1;
// // //       } else if (_effectiveCapacity(_item(code)!) <= 0) {
// // //         issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] =
// // //             (issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] ?? 0) + 1;
// // //       } else if (_gradePct(code, 'G1') <= 0) {
// // //         issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] =
// // //             (issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] ??
// // //                     0) +
// // //                 1;
// // //       } else if (_n(_item(code)?['pallet_weight_kg']) <= 0) {
// // //         final msg = 'وزن البالتة غير معرّف للصنف $code';
// // //         issues[msg] = (issues[msg] ?? 0) + 1;
// // //       } else {
// // //         final group = palletGroups[_orderGroupKey(o)] ?? [o];
// // //         if (_groupPallets(group) <= 0) {
// // //           final isPlan = group.every((r) => _orderStatus(r) == 'خطة');
// // //           final msg =
// // //               'عدد البالتات = 0 للأوردر ${o['Serial'] ?? o['SubID']} (${o['Items']}) — الحقل المستخدم: ${isPlan ? 'PalletsCount' : 'balance'}';
// // //           issues[msg] = (issues[msg] ?? 0) + 1;
// // //         }
// // //       }
// // //     }
// // //     if (issues.isNotEmpty) {
// // //       final details =
// // //           issues.entries.map((e) => '• ${e.key}: ${e.value} صف').join('\n');
// // //       await showDialog<void>(
// // //         context: context,
// // //         builder: (ctx) => AlertDialog(
// // //           title: const Text('لا يمكن إنشاء الخطة — بيانات ناقصة'),
// // //           content: SingleChildScrollView(child: Text(details)),
// // //           actions: [
// // //             TextButton(
// // //                 onPressed: () => Navigator.pop(ctx),
// // //                 child: const Text('إغلاق')),
// // //           ],
// // //         ),
// // //       );
// // //       return;
// // //     }

// // //     final proposal = _makeProposal();
// // //     if (mounted) setState(() {});
// // //     if (proposal.isEmpty) {
// // //       _toast('لا توجد طاقة معرفة أو كميات قابلة للتخطيط.');
// // //       return;
// // //     }

// // //     final requiredRaw = _selectedRawDemand();
// // //     final plannedRaw = proposal.fold<double>(0, (sum, s) => sum + _n(s['raw']));
// // //     final unplannedRaw = (requiredRaw - plannedRaw).clamp(0, double.infinity);
// // //     if (unplannedRaw > 0.05 || _planLateRaw > 0.05) {
// // //       final proceed = await showDialog<bool>(
// // //         context: context,
// // //         builder: (ctx) => AlertDialog(
// // //           title: const Text('تنبيه على الخطة المقترحة'),
// // //           content: Text(
// // //             'الخام المطلوب: ${_fmt(requiredRaw)} طن\n'
// // //             'الخام المجدول: ${_fmt(plannedRaw)} طن\n'
// // //             'الخام غير المجدول: ${_fmt(unplannedRaw)} طن\n'
// // //             'إنتاج يوم الشحن: ${_delayOrdersCount('on_ship_day')} أوردر • ${_fmt(_delayRaw('on_ship_day'))} طن\n'
// // //             'إنتاج بعد الشحن: ${_delayOrdersCount('after_ship')} أوردر • ${_fmt(_delayRaw('after_ship'))} طن\n\n'
// // //             '$_planSummary\n\n'
// // //             'قد يكون السبب محدودية ساعات التشغيل أو الطاقة أو مدة تغيير الأصناف أو عدد أيام الخطة. هل تريد حفظ الخطة المتاحة؟'),
// // //           actions: [
// // //             if (_planDelays.isNotEmpty)
// // //               TextButton(
// // //                 onPressed: () {
// // //                   Navigator.pop(ctx, false);
// // //                   setState(() {});
// // //                   _tabs.animateTo(5);
// // //                 },
// // //                 child: const Text('تفاصيل التأخير'),
// // //               ),
// // //             TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('مراجعة الخطة')),
// // //             FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ الخطة المتاحة')),
// // //           ],
// // //         ),
// // //       );
// // //       if (proceed != true) return;
// // //     }

// // //     setState(() => _saving = true);
// // //     try {
// // //       final p = await db
// // //           .from('citrus_plans')
// // //           .insert({
// // //             'plan_name': _planName.text.trim().isEmpty
// // //                 ? 'خطة تشغيل'
// // //                 : _planName.text.trim(),
// // //             'date_from': _iso(_from),
// // //             'date_to': _iso(_to),
// // //             'status': 'proposed',
// // //             'planning_mode': 'shipping_date',
// // //           })
// // //           .select()
// // //           .single();
// // //       final planId = p['plan_id'];

// // //       final settings = await db
// // //           .from('citrus_planning_settings')
// // //           .select()
// // //           .eq('setting_id', true)
// // //           .single();
// // //       final weekdays = await db.from('citrus_weekday_shifts').select();
// // //       final daily = await db
// // //           .from('citrus_daily_shifts')
// // //           .select()
// // //           .gte('work_date', _iso(_from))
// // //           .lte('work_date', _iso(_to));
// // //       await db.from('citrus_plan_settings_snapshot').insert({
// // //         'plan_id': planId,
// // //         'changeover_minutes': settings['changeover_minutes'],
// // //         'pick_lead_days': settings['pick_lead_days'],
// // //         'forward_planning_days': _forwardPlanningDays,
// // //         'daily_operating_hours':
// // //             settings['daily_operating_hours'] ?? _dailyOperatingHours,
// // //         'hangar_capacity_raw_tons': settings['hangar_capacity_raw_tons'],
// // //         'weekday_shifts': weekdays,
// // //         'daily_shifts': daily,
// // //       });

// // //       for (final item in _items) {
// // //         final code = '${item['item_code']}';
// // //         final gradeRows = _grades
// // //             .where((g) =>
// // //                 '${g['item_code']}' == code && '${g['grade_code']}' == 'G1')
// // //             .toList();
// // //         await db.from('citrus_plan_item_snapshots').insert({
// // //           'plan_id': planId,
// // //           'item_code': code,
// // //           'item_name': item['item_name'],
// // //           'line1_raw_tph': item['line1_raw_tph'],
// // //           'line2_raw_tph': item['line2_raw_tph'],
// // //           'pallet_weight_kg': item['pallet_weight_kg'],
// // //           'line1_efficiency_pct': _lineEfficiency(code, 1),
// // //           'line2_efficiency_pct': _lineEfficiency(code, 2),
// // //           'grade_yields': gradeRows,
// // //           'size_yields': <Map<String, dynamic>>[],
// // //         });
// // //       }

// // //       for (final s in proposal) {
// // //         final item = s['item'] as Map<String, dynamic>;
// // //         final raw = _n(s['raw']);
// // //         final code = '${s['item_code']}';
// // //         final g1 = _gradePct(code, 'G1');
// // //         final segment = await db
// // //             .from('citrus_plan_segments')
// // //             .insert({
// // //               'plan_id': planId,
// // //               'work_date': s['date'],
// // //               'sequence_no': s['sequence'],
// // //               'item_code': code,
// // //               'planned_raw_tons': raw,
// // //               'projected_grade1_tons': raw * g1 / 100,
// // //               'projected_grade2_tons': 0,
// // //               'projected_grade3_tons': 0,
// // //               'projected_reject_tons': 0,
// // //               'changeover_before_minutes': s['changeover_before_minutes'] ?? 0,
// // //             })
// // //             .select()
// // //             .single();

// // //         final sid = segment['segment_id'];
// // //         final r1 = _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100;
// // //         final r2 = _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// // //         final total = r1 + r2;
// // //         await db.from('citrus_plan_segment_lines').insert([
// // //           {
// // //             'segment_id': sid,
// // //             'line_no': 1,
// // //             'is_running': r1 > 0,
// // //             'raw_tph': item['line1_raw_tph'],
// // //             'efficiency_pct': _lineEfficiency(code, 1),
// // //             'planned_raw_tons': total == 0 ? 0 : raw * r1 / total
// // //           },
// // //           {
// // //             'segment_id': sid,
// // //             'line_no': 2,
// // //             'is_running': r2 > 0,
// // //             'raw_tph': item['line2_raw_tph'],
// // //             'efficiency_pct': _lineEfficiency(code, 2),
// // //             'planned_raw_tons': total == 0 ? 0 : raw * r2 / total
// // //           },
// // //         ]);

// // //         final groups =
// // //             s['order_groups'] as Map<String, List<Map<String, dynamic>>>;
// // //         final segmentShare =
// // //             _n(s['raw_need']) <= 0 ? 0.0 : raw / _n(s['raw_need']);
// // //         for (final group in groups.values) {
// // //           if (group.isEmpty) continue;
// // //           final o = group.first;
// // //           final pallets = _groupPallets(group);
// // //           final product = _orderGroupProductTons(group);
// // //           final allocatedProduct = product * segmentShare;
// // //           final allocatedRaw = g1 <= 0 ? 0.0 : allocatedProduct / (g1 / 100);
// // //           await db.from('citrus_plan_order_allocations').insert({
// // //             'segment_id': sid,
// // //             'source_sub_id': o['SubID'],
// // //             'source_serial': o['Serial'],
// // //             'customer_name': o['CustomerName'],
// // //             'shipping_date': (o['planning_shipping_date'] ?? o['ShippingDate']) == null
// // //                 ? null
// // //                 : '${o['planning_shipping_date'] ?? o['ShippingDate']}'.substring(0, 10),
// // //             'item_code': code,
// // //             'grade_code': 'G1',
// // //             'pack_code': null,
// // //             'size_code': null,
// // //             'required_pallets': pallets * segmentShare,
// // //             'required_product_tons': allocatedProduct,
// // //             'allocated_product_tons': allocatedProduct,
// // //             'allocated_raw_tons': allocatedRaw,
// // //             'priority': 2,
// // //             'source_snapshot': {
// // //               'rows': group,
// // //               'pallets': pallets,
// // //               'pallet_weight_kg': _n(item['pallet_weight_kg'])
// // //             },
// // //           });
// // //         }
// // //       }
// // //       await _load();
// // //       await _loadPlanDetails('$planId', openPreview: true);
// // //       _toast('تم إنشاء الخطة وحفظ تفاصيلها والأوردرات المختارة.\n$_planSummary');
// // //     } catch (e) {
// // //       _toast('حدث خطأ أثناء إنشاء الخطة: $e');
// // //     } finally {
// // //       if (mounted) setState(() => _saving = false);
// // //     }
// // //   }

// // //   Future<void> _approve(String id) async {
// // //     try {
// // //       await db.rpc('citrus_approve_plan', params: {'p_plan_id': id});
// // //       await _load();
// // //       _toast('تم اعتماد الخطة.');
// // //     } catch (e) {
// // //       _toast('تعذر اعتماد الخطة: $e');
// // //     }
// // //   }

// // //   Future<double?> _numberDialog(String title, String value) async {
// // //     final c = TextEditingController(text: value);
// // //     return showDialog<double>(
// // //       context: context,
// // //       builder: (ctx) => AlertDialog(
// // //         title: Text(title),
// // //         content: TextField(
// // //             controller: c,
// // //             keyboardType: const TextInputType.numberWithOptions(decimal: true),
// // //             decoration: const InputDecoration(border: OutlineInputBorder())),
// // //         actions: [
// // //           TextButton(
// // //               onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
// // //           FilledButton(
// // //               onPressed: () => Navigator.pop(ctx, double.tryParse(c.text)),
// // //               child: const Text('حفظ')),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Future<void> _editItem(Map<String, dynamic> item) async {
// // //     final code = '${item['item_code']}';
// // //     final c1 = TextEditingController(text: '${item['line1_raw_tph']}');
// // //     final c2 = TextEditingController(text: '${item['line2_raw_tph']}');
// // //     final e1 = TextEditingController(text: '${item['line1_efficiency_pct']}');
// // //     final e2 = TextEditingController(text: '${item['line2_efficiency_pct']}');
// // //     final palletWeight =
// // //         TextEditingController(text: '${item['pallet_weight_kg'] ?? 0}');
// // //     final ok = await showDialog<bool>(
// // //       context: context,
// // //       builder: (ctx) => AlertDialog(
// // //         title: Text('طاقة ${item['item_name']} — طن خام/ساعة'),
// // //         content: SingleChildScrollView(
// // //             child: Column(mainAxisSize: MainAxisSize.min, children: [
// // //           TextField(
// // //               controller: c1,
// // //               keyboardType: TextInputType.number,
// // //               decoration: const InputDecoration(labelText: 'طاقة الخط الأول')),
// // //           TextField(
// // //               controller: e1,
// // //               keyboardType: TextInputType.number,
// // //               decoration:
// // //                   const InputDecoration(labelText: 'كفاءة الخط الأول %')),
// // //           TextField(
// // //               controller: c2,
// // //               keyboardType: TextInputType.number,
// // //               decoration: const InputDecoration(labelText: 'طاقة الخط الثاني')),
// // //           TextField(
// // //               controller: e2,
// // //               keyboardType: TextInputType.number,
// // //               decoration:
// // //                   const InputDecoration(labelText: 'كفاءة الخط الثاني %')),
// // //           TextField(
// // //               controller: palletWeight,
// // //               keyboardType:
// // //                   const TextInputType.numberWithOptions(decimal: true),
// // //               decoration:
// // //                   const InputDecoration(labelText: 'وزن البالتة بالكيلو جرام')),
// // //         ])),
// // //         actions: [
// // //           TextButton(
// // //               onPressed: () => Navigator.pop(ctx, false),
// // //               child: const Text('إلغاء')),
// // //           FilledButton(
// // //               onPressed: () => Navigator.pop(ctx, true),
// // //               child: const Text('حفظ')),
// // //         ],
// // //       ),
// // //     );
// // //     if (ok != true) return;
// // //     try {
// // //       if (double.tryParse(palletWeight.text) == null ||
// // //           double.parse(palletWeight.text) <= 0) {
// // //         _toast('يجب إدخال وزن بالتة أكبر من صفر.');
// // //         return;
// // //       }
// // //       await db.from('citrus_item_capacity').update({
// // //         'line1_raw_tph': double.parse(c1.text),
// // //         'line1_efficiency_pct': double.parse(e1.text),
// // //         'line2_raw_tph': double.parse(c2.text),
// // //         'line2_efficiency_pct': double.parse(e2.text),
// // //         'pallet_weight_kg': double.parse(palletWeight.text),
// // //       }).eq('item_code', code);
// // //       await _load();
// // //     } catch (e) {
// // //       _toast('تعذر حفظ الطاقة: $e');
// // //     }
// // //   }

// // //   Future<void> _editGrade1Yield(Map<String, dynamic> item) async {
// // //     final code = '${item['item_code']}';
// // //     final current = _gradePct(code, 'G1');
// // //     final value = await _numberDialog(
// // //       'نسبة الدرجة الأولى للصنف ${item['item_name']} (%)',
// // //       current.toString(),
// // //     );
// // //     if (value == null) return;
// // //     if (value <= 0 || value > 100) {
// // //       _toast('يجب أن تكون نسبة الدرجة الأولى أكبر من صفر ولا تتجاوز 100%.');
// // //       return;
// // //     }
// // //     try {
// // //       await db.from('citrus_item_grade_yields').upsert({
// // //         'item_code': code,
// // //         'grade_code': 'G1',
// // //         'grade_name': 'الدرجة الأولى',
// // //         'yield_pct': value,
// // //       }, onConflict: 'item_code,grade_code');
// // //       await _load();
// // //     } catch (e) {
// // //       _toast('تعذر حفظ نسبة الدرجة الأولى: $e');
// // //     }
// // //   }

// // //   Future<void> _datePick(bool isFrom) async {
// // //     final picked = await showDatePicker(
// // //         context: context,
// // //         initialDate: isFrom ? _from : _to,
// // //         firstDate: DateTime(2020),
// // //         lastDate: DateTime(2035));
// // //     if (picked == null) return;
// // //     setState(() {
// // //       if (isFrom) {
// // //         _from = picked;
// // //         if (_to.isBefore(_from)) _to = _from;
// // //       } else {
// // //         _to = picked;
// // //         if (_to.isBefore(_from)) _from = _to;
// // //       }
// // //     });
// // //     await _load();
// // //   }

// // //   Future<void> _copyTableToExcel(String title, List<String> headers,
// // //       List<List<String>> rows, List<String> totals) async {
// // //     final buffer = StringBuffer();
// // //     buffer.writeln(title);
// // //     buffer.writeln(headers.join('\t'));
// // //     for (final row in rows) {
// // //       buffer.writeln(row.join('\t'));
// // //     }
// // //     buffer.writeln(totals.join('\t'));
// // //     await Clipboard.setData(ClipboardData(text: buffer.toString()));
// // //     _toast('تم نسخ الجدول مع الإجمالي. يمكنك لصقه مباشرة في Excel.');
// // //   }

// // //   Widget _tableToolbar(String title, VoidCallback onCopy) {
// // //     return Padding(
// // //       padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
// // //       child: Row(children: [
// // //         Expanded(
// // //             child: Text(title,
// // //                 style: const TextStyle(
// // //                     fontSize: 14, fontWeight: FontWeight.bold))),
// // //         OutlinedButton.icon(
// // //           onPressed: onCopy,
// // //           icon: const Icon(Icons.copy, size: 15),
// // //           label: const Text('Excel', style: TextStyle(fontSize: 11)),
// // //           style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 8), visualDensity: VisualDensity.compact),
// // //         ),
// // //       ]),
// // //     );
// // //   }

// // //   Widget _totalCell(String text, {bool numeric = false}) => Padding(
// // //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
// // //         child: Text(text,
// // //             textAlign: numeric ? TextAlign.end : TextAlign.start,
// // //             style: const TextStyle(fontWeight: FontWeight.bold)),
// // //       );

// // //   Future<void> _deletePlan(String id, String name, String status) async {
// // //     final confirmed = await showDialog<bool>(
// // //       context: context,
// // //       builder: (ctx) => AlertDialog(
// // //         title: const Text('تأكيد حذف الخطة'),
// // //         content: Text(
// // //             'هل تريد حذف "$name"؟\\nحالة الخطة: $status\\n\\nسيتم حذف تفاصيل الخطة وتوزيعاتها ونسخ إعداداتها، ولن يتم حذف الأوردرات الأصلية أو الإنتاج الفعلي.'),
// // //         actions: [
// // //           TextButton(
// // //               onPressed: () => Navigator.pop(ctx, false),
// // //               child: const Text('إلغاء')),
// // //           FilledButton.tonal(
// // //               style: FilledButton.styleFrom(foregroundColor: Colors.red),
// // //               onPressed: () => Navigator.pop(ctx, true),
// // //               child: const Text('حذف نهائي')),
// // //         ],
// // //       ),
// // //     );
// // //     if (confirmed != true) return;
// // //     try {
// // //       await db.rpc('citrus_delete_plan', params: {'p_plan_id': id});
// // //       await _load();
// // //       _toast('تم حذف الخطة وتفاصيلها التابعة.');
// // //     } catch (e) {
// // //       _toast('تعذر حذف الخطة: $e\\nتأكد من تنفيذ تحديث SQL المرفق.');
// // //     }
// // //   }

// // //   String _orderSelectionKey(Map<String, dynamic> row) {
// // //     final serial = '${row['Serial'] ?? ''}'.trim();
// // //     return serial.isNotEmpty ? 'SER:$serial' : 'SUB:${row['SubID'] ?? ''}';
// // //   }

// // //   List<Map<String, dynamic>> _selectedRows() => _displayOrders
// // //       .where((row) => _selectedOrderKeys.contains(_orderSelectionKey(row)))
// // //       .toList();

// // //   void _toggleOrderSelection(String key, bool selected) {
// // //     setState(() {
// // //       if (selected) {
// // //         _selectedOrderKeys.add(key);
// // //       } else {
// // //         _selectedOrderKeys.remove(key);
// // //       }
// // //       _orders = _selectedRows();
// // //     });
// // //   }

// // //   Future<void> _loadPlanDetails(String planId, {bool openPreview = false}) async {
// // //     setState(() {
// // //       _selectedPlanId = planId;
// // //       _planDetailsLoading = true;
// // //     });
// // //     try {
// // //       final rows = await db
// // //           .from('citrus_plan_segments')
// // //           .select('*, citrus_plan_segment_lines(*), citrus_plan_order_allocations(*)')
// // //           .eq('plan_id', planId)
// // //           .order('work_date')
// // //           .order('sequence_no');
// // //       final snapshot = await db
// // //           .from('citrus_plan_settings_snapshot')
// // //           .select('daily_operating_hours, forward_planning_days')
// // //           .eq('plan_id', planId)
// // //           .maybeSingle();
// // //       if (!mounted) return;
// // //       setState(() {
// // //         _selectedPlanDailyHours = _n(snapshot?['daily_operating_hours'] ?? _dailyOperatingHours);
// // //         _selectedPlanSegments = List<Map<String, dynamic>>.from(rows);
// // //         _planDetailsLoading = false;
// // //       });
// // //       if (openPreview) _tabs.animateTo(4);
// // //     } catch (e) {
// // //       if (!mounted) return;
// // //       setState(() => _planDetailsLoading = false);
// // //       _toast('تعذر تحميل تفاصيل الخطة: $e');
// // //     }
// // //   }

// // //   List<Map<String, dynamic>> _filteredOrders() {
// // //     return _displayOrders.where((o) {
// // //       final status = _orderStatus(o);
// // //       final matchesStatus =
// // //           _ordersStatusFilter == '__all__' || status == _ordersStatusFilter;
// // //       final matchesItem = _ordersItemFilter == '__all__' ||
// // //           _canonicalItemCode(o['Items']) == _ordersItemFilter;
// // //       return matchesStatus && matchesItem;
// // //     }).toList();
// // //   }

// // //   /// Aggregate Grade 1 demand once per SubID/item group, then roll it up
// // //   /// to one visible row per Serial.
// // //   Map<String, double> _serialGrade1Totals(
// // //       List<Map<String, dynamic>> serialRows) {
// // //     final groups = <String, List<Map<String, dynamic>>>{};
// // //     for (final row in serialRows) {
// // //       if (_gradeCode(row['Class']) != 'G1') continue;
// // //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // //     }

// // //     var pallets = 0.0;
// // //     var productTons = 0.0;
// // //     var rawTons = 0.0;

// // //     for (final group in groups.values) {
// // //       if (group.isEmpty) continue;
// // //       final itemCode = _canonicalItemCode(group.first['Items']);
// // //       final groupPallets = _groupPallets(group);
// // //       final groupProductTons = _orderGroupProductTons(group);
// // //       final yieldPct = _gradePct(itemCode, 'G1');

// // //       pallets += groupPallets;
// // //       productTons += groupProductTons;
// // //       if (yieldPct > 0) rawTons += groupProductTons / (yieldPct / 100);
// // //     }

// // //     return {
// // //       'pallets': pallets,
// // //       'product_tons': productTons,
// // //       'raw_tons': rawTons,
// // //     };
// // //   }

// // //   List<Map<String, dynamic>> _ordersGroupedBySerial() {
// // //     // One visible row per order AND item. Selection remains order-wide, so
// // //     // selecting either item row selects the complete customer order.
// // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // //     for (final row in _filteredOrders()) {
// // //       final serial = '${row['Serial'] ?? ''}'.trim();
// // //       final orderKey = serial.isEmpty ? 'SUB:${row['SubID'] ?? ''}' : serial;
// // //       final itemCode = _canonicalItemCode(row['Items']);
// // //       grouped.putIfAbsent('$orderKey|$itemCode', () => []).add(row);
// // //     }

// // //     return grouped.entries.map((entry) {
// // //       final rows = entry.value;
// // //       final first = rows.first;
// // //       final totals = _serialGrade1Totals(rows);
// // //       return <String, dynamic>{
// // //         'selection_key': _orderSelectionKey(first),
// // //         'selected': _selectedOrderKeys.contains(_orderSelectionKey(first)),
// // //         'Serial': first['Serial'] ?? first['SubID'] ?? '',
// // //         'CustomerName': first['CustomerName'] ?? '',
// // //         'ShippingDate': first['planning_shipping_date'] ?? first['ShippingDate'] ?? '',
// // //         'Items': _item(_canonicalItemCode(first['Items']))?['item_name'] ?? first['Items'] ?? '',
// // //         'status': _orderStatus(first),
// // //         'pallets': totals['pallets']!,
// // //         'product_tons': totals['product_tons']!,
// // //         'raw_tons': totals['raw_tons']!,
// // //       };
// // //     }).toList()
// // //       ..sort((a, b) {
// // //         final serialCompare = '${a['Serial']}'.compareTo('${b['Serial']}');
// // //         if (serialCompare != 0) return serialCompare;
// // //         return '${a['Items']}'.compareTo('${b['Items']}');
// // //       });
// // //   }

// // //   List<Map<String, dynamic>> _capacityAnalysisRows() {
// // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // //     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
// // //       final code = _canonicalItemCode(row['Items']);
// // //       final date = '${row['planning_shipping_date'] ?? row['ShippingDate'] ?? ''}'.substring(0, 10);
// // //       grouped.putIfAbsent('$date|$code', () => []).add(row);
// // //     }

// // //     final demandRows = <Map<String, dynamic>>[];
// // //     for (final entry in grouped.entries) {
// // //       final rows = entry.value;
// // //       if (rows.isEmpty) continue;
// // //       final itemCode = _canonicalItemCode(rows.first['Items']);
// // //       final item = _item(itemCode);
// // //       final capacity = item == null ? 0.0 : _effectiveCapacity(item);
// // //       final raw = _rawNeedForOrder(rows);
// // //       final date = DateTime.tryParse('${rows.first['planning_shipping_date'] ?? rows.first['ShippingDate']}');
// // //       if (date == null || raw <= 0) continue;
// // //       final activeLines = item == null ? 0 :
// // //           (_n(item['line1_raw_tph']) * _lineEfficiency(itemCode, 1) > 0 ? 1 : 0) +
// // //           (_n(item['line2_raw_tph']) * _lineEfficiency(itemCode, 2) > 0 ? 1 : 0);
// // //       demandRows.add({
// // //         'date': date,
// // //         'date_text': _iso(date),
// // //         'item_code': itemCode,
// // //         'item_name': item?['item_name'] ?? itemCode,
// // //         'raw': raw,
// // //         'lines': activeLines,
// // //         'capacity': capacity,
// // //         'hours': capacity <= 0 ? 0.0 : raw / capacity,
// // //       });
// // //     }

// // //     demandRows.sort((a, b) {
// // //       final byDate = (a['date'] as DateTime).compareTo(b['date'] as DateTime);
// // //       return byDate != 0 ? byDate : '${a['item_code']}'.compareTo('${b['item_code']}');
// // //     });

// // //     var cumulativeRequired = 0.0;
// // //     DateTime? lastDate;
// // //     var cumulativeAvailable = 0.0;
// // //     for (final row in demandRows) {
// // //       cumulativeRequired += _n(row['hours']);
// // //       final date = row['date'] as DateTime;
// // //       if (lastDate == null || date.isAfter(lastDate)) {
// // //         var cursor = lastDate == null
// // //             ? DateTime(_from.year, _from.month, _from.day)
// // //             : lastDate.add(const Duration(days: 1));
// // //         while (!cursor.isAfter(date)) {
// // //           if (_minutesForDate(cursor) > 0) cumulativeAvailable += _dailyOperatingHours;
// // //           cursor = cursor.add(const Duration(days: 1));
// // //         }
// // //         lastDate = date;
// // //       }
// // //       row['cumulative_required'] = cumulativeRequired;
// // //       row['cumulative_available'] = cumulativeAvailable;
// // //       row['net_available'] = cumulativeAvailable - cumulativeRequired;
// // //     }
// // //     return demandRows;
// // //   }

// // //   Widget _capacityAnalysisTab() {
// // //     final rows = _capacityAnalysisRows();
// // //     final totalRaw = rows.fold<double>(0, (sum, r) => sum + _n(r['raw']));
// // //     final totalHours = rows.fold<double>(0, (sum, r) => sum + _n(r['hours']));
// // //     final critical = rows.where((r) => _n(r['net_available']) < -0.0001).length;
// // //     const headers = [
// // //       'تاريخ الشحن', 'الصنف', 'خام مطلوب (طن)', 'عدد الخطوط',
// // //       'إجمالي الطاقة (طن/ساعة)', 'الساعات المطلوبة',
// // //       'الساعات المطلوبة تراكمي', 'الساعات المتاحة تراكمي',
// // //       'صافي الساعات المتاحة',
// // //     ];
// // //     final copyRows = rows.map((r) => [
// // //       '${r['date_text']}', '${r['item_name']}', _fmt(r['raw']),
// // //       '${r['lines']}', _fmt(r['capacity']), _fmt(r['hours']),
// // //       _fmt(r['cumulative_required']), _fmt(r['cumulative_available']),
// // //       _fmt(r['net_available']),
// // //     ]).toList();
// // //     return Column(children: [
// // //       Padding(
// // //         padding: const EdgeInsets.all(8),
// // //         child: Wrap(spacing: 14, runSpacing: 6, children: [
// // //           Text('إجمالي الخام: ${_fmt(totalRaw)} طن', style: const TextStyle(fontWeight: FontWeight.bold)),
// // //           Text('إجمالي ساعات الإنتاج: ${_fmt(totalHours)} ساعة', style: const TextStyle(fontWeight: FontWeight.bold)),
// // //           Text('عدد نقاط العجز التراكمي: $critical', style: TextStyle(fontWeight: FontWeight.bold, color: critical > 0 ? Colors.red : Colors.green)),
// // //         ]),
// // //       ),
// // //       _tableToolbar('تحليل الطاقة حسب تاريخ الشحن والصنف', () => _copyTableToExcel(
// // //         'تحليل الطاقة', headers, copyRows,
// // //         ['الإجمالي', '', _fmt(totalRaw), '', '', _fmt(totalHours), '', '', ''],
// // //       )),
// // //       Expanded(
// // //         child: rows.isEmpty
// // //             ? const Center(child: Text('حدد الأوردرات أولاً لعرض تحليل الطاقة.'))
// // //             : Scrollbar(child: SingleChildScrollView(
// // //                 scrollDirection: Axis.vertical,
// // //                 child: SingleChildScrollView(
// // //                   scrollDirection: Axis.horizontal,
// // //                   child: DataTable(
// // //                     headingRowColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.surfaceContainerHighest),
// // //                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// // //                     rows: rows.map((r) {
// // //                       final deficit = _n(r['net_available']) < -0.0001;
// // //                       return DataRow(
// // //                         color: deficit ? const WidgetStatePropertyAll(Color(0x1FFF0000)) : null,
// // //                         cells: [
// // //                           DataCell(Text('${r['date_text']}')),
// // //                           DataCell(Text('${r['item_name']}')),
// // //                           DataCell(Text(_fmt(r['raw']))),
// // //                           DataCell(Text('${r['lines']}')),
// // //                           DataCell(Text(_fmt(r['capacity']))),
// // //                           DataCell(Text(_fmt(r['hours']))),
// // //                           DataCell(Text(_fmt(r['cumulative_required']))),
// // //                           DataCell(Text(_fmt(r['cumulative_available']))),
// // //                           DataCell(Text(_fmt(r['net_available']), style: TextStyle(color: deficit ? Colors.red : null, fontWeight: FontWeight.bold))),
// // //                         ],
// // //                       );
// // //                     }).toList(),
// // //                   ),
// // //                 ),
// // //               )),
// // //       ),
// // //       Padding(
// // //         padding: const EdgeInsets.all(8),
// // //         child: const Text('القيمة السالبة في صافي الساعات تعني أن الطلب التراكمي حتى تاريخ الشحن أكبر من ساعات التشغيل المتاحة حتى هذا التاريخ. هذا تحليل ضغط الطاقة وليس توزيع خطة التشغيل اليومية.'),
// // //       ),
// // //     ]);
// // //   }

// // //   Widget _itemFilter(String value, ValueChanged<String?> onChanged) {
// // //     final options = _items
// // //         .where((i) => _displayOrders.any((o) =>
// // //             _canonicalItemCode(o['Items']) == '${i['item_code']}' &&
// // //             _gradeCode(o['Class']) == 'G1'))
// // //         .toList();
// // //     final valid = options.any((i) => '${i['item_code']}' == value);
// // //     return SizedBox(
// // //       height: 38,
// // //       child: DropdownButtonFormField<String>(
// // //         value: value == '__all__' || !valid ? '__all__' : value,
// // //         isExpanded: true,
// // //         decoration: const InputDecoration(
// // //             hintText: 'كل الأصناف',
// // //             border: OutlineInputBorder(),
// // //             isDense: true,
// // //             contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
// // //             prefixIcon: Icon(Icons.filter_alt_outlined, size: 17)),
// // //         items: [
// // //           const DropdownMenuItem(value: '__all__', child: Text('كل الأصناف')),
// // //           ...options.map((i) => DropdownMenuItem(
// // //               value: '${i['item_code']}', child: Text('${i['item_name']}'))),
// // //         ],
// // //         onChanged: onChanged,
// // //       ),
// // //     );
// // //   }

// // //   Widget _compactDateButton(String label, DateTime date, VoidCallback onTap) {
// // //     return OutlinedButton(
// // //       onPressed: onTap,
// // //       style: OutlinedButton.styleFrom(
// // //         minimumSize: const Size(0, 38),
// // //         padding: const EdgeInsets.symmetric(horizontal: 8),
// // //         visualDensity: VisualDensity.compact,
// // //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
// // //       ),
// // //       child: Text('$label ${_iso(date)}', style: const TextStyle(fontSize: 11)),
// // //     );
// // //   }

// // //   Widget _ordersTab() {
// // //     final visibleOrders = _ordersGroupedBySerial();
// // //     final totalPallets = visibleOrders.fold<double>(
// // //         0, (sum, o) => sum + _n(o['pallets']));
// // //     final totalGrade1 = visibleOrders.fold<double>(
// // //         0, (sum, o) => sum + _n(o['product_tons']));
// // //     final totalRaw = visibleOrders.fold<double>(
// // //         0, (sum, o) => sum + _n(o['raw_tons']));
// // //     final visibleSelectionKeys = visibleOrders
// // //         .map((o) => '${o['selection_key']}')
// // //         .toSet();
// // //     final selectedCount = visibleOrders
// // //         .where((o) => o['selected'] == true)
// // //         .map((o) => '${o['selection_key']}')
// // //         .toSet()
// // //         .length;
// // //     final allVisibleSelected =
// // //         visibleSelectionKeys.isNotEmpty && selectedCount == visibleSelectionKeys.length;

// // //     const headers = [
// // //       'تحديد',
// // //       'رقم الأوردر',
// // //       'العميل',
// // //       'الصنف',
// // //       'الحالة',
// // //       'تاريخ الشحن',
// // //       'مطلوب درجة أولى (بالتات)',
// // //       'مطلوب درجة أولى (طن)',
// // //       'خام مطلوب (طن)',
// // //     ];

// // //     final copyRows = visibleOrders.map((o) => [
// // //       o['selected'] == true ? 'محدد' : 'غير محدد',
// // //       '${o['Serial']}',
// // //       '${o['CustomerName']}',
// // //       '${o['Items']}',
// // //       '${o['status']}',
// // //       '${o['planning_shipping_date'] ?? o['ShippingDate']}',
// // //       _fmt(o['pallets']),
// // //       _fmt(o['product_tons']),
// // //       _fmt(o['raw_tons']),
// // //     ]).toList();

// // //     return Column(children: [
// // //       // Compact plan controls: dates and plan name share one line.
// // //       Padding(
// // //         padding: const EdgeInsets.fromLTRB(8, 5, 8, 2),
// // //         child: Row(children: [
// // //           Expanded(
// // //             flex: 3,
// // //             child: TextField(
// // //               controller: _planName,
// // //               style: const TextStyle(fontSize: 13),
// // //               decoration: const InputDecoration(
// // //                 labelText: 'اسم الخطة', isDense: true,
// // //                 contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
// // //                 border: OutlineInputBorder(),
// // //               ),
// // //             ),
// // //           ),
// // //           const SizedBox(width: 6),
// // //           _compactDateButton('من', _from, () => _datePick(true)),
// // //           const SizedBox(width: 5),
// // //           _compactDateButton('إلى', _to, () => _datePick(false)),
// // //         ]),
// // //       ),
// // //       // Status and item filters share a single compact row.
// // //       Padding(
// // //         padding: const EdgeInsets.fromLTRB(8, 3, 8, 1),
// // //         child: Row(children: [
// // //           const Text('الحالة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
// // //           const SizedBox(width: 5),
// // //           ...[
// // //             ('__all__', 'الكل'), ('خطة', 'خطة'),
// // //             ('انتظار', 'انتظار'), ('تحت التشغيل', 'تشغيل'),
// // //           ].map((entry) => Padding(
// // //             padding: const EdgeInsetsDirectional.only(end: 4),
// // //             child: ChoiceChip(
// // //               label: Text(entry.$2, style: const TextStyle(fontSize: 11)),
// // //               visualDensity: VisualDensity.compact,
// // //               materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
// // //               padding: const EdgeInsets.symmetric(horizontal: 5),
// // //               labelPadding: EdgeInsets.zero,
// // //               selected: _ordersStatusFilter == entry.$1,
// // //               onSelected: (_) => setState(() => _ordersStatusFilter = entry.$1),
// // //             ),
// // //           )),
// // //           const SizedBox(width: 5),
// // //           Expanded(child: _itemFilter(_ordersItemFilter,
// // //               (v) => setState(() => _ordersItemFilter = v ?? '__all__'))),
// // //         ]),
// // //       ),
// // //       _tableToolbar(
// // //         'الأوردرات (${visibleOrders.length}) — المحدد: $selectedCount',
// // //         () => _copyTableToExcel('الأوردرات', headers, copyRows,
// // //           ['الإجمالي', '', '', '', '', '', _fmt(totalPallets), _fmt(totalGrade1), _fmt(totalRaw)]),
// // //       ),
// // //       Expanded(
// // //         child: visibleOrders.isEmpty
// // //             ? const Center(
// // //                 child: Text('لا توجد أوردرات تطابق فلاتر العرض المحددة.'))
// // //             : Scrollbar(
// // //                 child: SingleChildScrollView(
// // //                   scrollDirection: Axis.vertical,
// // //                   child: SingleChildScrollView(
// // //                     scrollDirection: Axis.horizontal,
// // //                     child: DataTable(
// // //                       headingRowHeight: 38,
// // //                       dataRowMinHeight: 34,
// // //                       dataRowMaxHeight: 42,
// // //                       horizontalMargin: 10,
// // //                       columnSpacing: 18,
// // //                       headingRowColor: WidgetStatePropertyAll(
// // //                           Theme.of(context).colorScheme.surfaceContainerHighest),
// // //                       columns: [
// // //                         DataColumn(
// // //                           label: Checkbox(
// // //                             value: allVisibleSelected
// // //                                 ? true
// // //                                 : selectedCount > 0
// // //                                     ? null
// // //                                     : false,
// // //                             tristate: true,
// // //                             onChanged: (v) {
// // //                               final keys = visibleOrders
// // //                                   .map((o) => '${o['selection_key']}')
// // //                                   .toSet();
// // //                               setState(() {
// // //                                 if (v == true) {
// // //                                   _selectedOrderKeys.addAll(keys);
// // //                                 } else {
// // //                                   _selectedOrderKeys.removeAll(keys);
// // //                                 }
// // //                                 _orders = _selectedRows();
// // //                               });
// // //                             },
// // //                           ),
// // //                         ),
// // //                         ...headers.skip(1).map((h) => DataColumn(label: Text(h))),
// // //                       ],
// // //                       rows: [
// // //                         ...visibleOrders.map((o) => DataRow(cells: [
// // //                               DataCell(Checkbox(
// // //                                 value: o['selected'] == true,
// // //                                 onChanged: (v) => _toggleOrderSelection(
// // //                                     '${o['selection_key']}', v == true),
// // //                               )),
// // //                               DataCell(Text('${o['Serial']}')),
// // //                               DataCell(Text('${o['CustomerName']}')),
// // //                               DataCell(Text('${o['Items']}')),
// // //                               DataCell(Text('${o['status']}')),
// // //                               DataCell(Text('${o['planning_shipping_date'] ?? o['ShippingDate']}')),
// // //                               DataCell(Text(_fmt(o['pallets']))),
// // //                               DataCell(Text(_fmt(o['product_tons']))),
// // //                               DataCell(Text(_fmt(o['raw_tons']))),
// // //                             ])),
// // //                         DataRow(
// // //                           color: WidgetStatePropertyAll(
// // //                               Theme.of(context).colorScheme.surfaceContainerHighest),
// // //                           cells: [
// // //                             const DataCell(Text('')),
// // //                             const DataCell(Text('الإجمالي',
// // //                                 style: TextStyle(fontWeight: FontWeight.bold))),
// // //                             const DataCell(Text('')),
// // //                             const DataCell(Text('')),
// // //                             const DataCell(Text('')),
// // //                             const DataCell(Text('')),
// // //                             DataCell(Text(_fmt(totalPallets))),
// // //                             DataCell(Text(_fmt(totalGrade1))),
// // //                             DataCell(Text(_fmt(totalRaw))),
// // //                           ],
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ),
// // //       ),
// // //       Container(
// // //         width: double.infinity,
// // //         decoration: BoxDecoration(
// // //           color: Theme.of(context).colorScheme.surfaceContainerHighest,
// // //           border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
// // //         ),
// // //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
// // //         child: Wrap(
// // //           alignment: WrapAlignment.spaceBetween,
// // //           spacing: 20,
// // //           runSpacing: 6,
// // //           children: [
// // //             const Text('إجمالي النتائج المعروضة',
// // //                 style: TextStyle(fontWeight: FontWeight.bold)),
// // //             Text('بالتات: ${_fmt(totalPallets)}',
// // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // //             Text('الدرجة الأولى: ${_fmt(totalGrade1)} طن',
// // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // //             Text('الخام المطلوب: ${_fmt(totalRaw)} طن',
// // //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// // //           ],
// // //         ),
// // //       ),
// // //       Padding(
// // //         padding: const EdgeInsets.fromLTRB(8, 4, 8, 5),
// // //         child: SizedBox(
// // //           width: double.infinity,
// // //           height: 36,
// // //           child: FilledButton.icon(
// // //             onPressed: _saving ? null : _createPlan,
// // //             icon: _saving
// // //                 ? const SizedBox(
// // //                     width: 18,
// // //                     height: 18,
// // //                     child: CircularProgressIndicator(strokeWidth: 2))
// // //                 : const Icon(Icons.auto_awesome),
// // //             label: const Text('إنشاء خطة مقترحة', style: TextStyle(fontSize: 12)),
// // //           ),
// // //         ),
// // //       ),
// // //     ]);
// // //   }

// // //   Widget _settingsTab() {
// // //     return ListView(padding: const EdgeInsets.all(10), children: [
// // //       ListTile(
// // //         title: const Text('ساعات التشغيل اليومية'),
// // //         subtitle: Text(
// // //             '${_fmt(_dailyOperatingHours, 2)} ساعة يومياً — تُستخدم في حساب الطاقة المتاحة لكل يوم عمل'),
// // //         trailing: IconButton(
// // //             icon: const Icon(Icons.edit),
// // //             onPressed: () async {
// // //               final v = await _numberDialog(
// // //                   'عدد ساعات التشغيل اليومية', _dailyOperatingHours.toString());
// // //               if (v == null) return;
// // //               if (v <= 0 || v > 24) {
// // //                 _toast('أدخل عدداً أكبر من صفر ولا يتجاوز 24 ساعة.');
// // //                 return;
// // //               }
// // //               try {
// // //                 await db.from('citrus_planning_settings').update({
// // //                   'daily_operating_hours': v,
// // //                 }).eq('setting_id', true);
// // //                 setState(() => _dailyOperatingHours = v);
// // //                 _toast('تم حفظ ساعات التشغيل اليومية.');
// // //               } catch (e) {
// // //                 _toast('تعذر حفظ ساعات التشغيل. نفّذ تحديث SQL أولاً: $e');
// // //               }
// // //             }),
// // //       ),
// // //       ListTile(
// // //         title: const Text('عدد أيام أمامية'),
// // //         subtitle: Text('$_forwardPlanningDays يوم — يسمح باستخدام فائض اليوم لتقديم أوردرات قريبة دون تجاوز أولوية مواعيد الشحن الأقرب'),
// // //         trailing: IconButton(
// // //           icon: const Icon(Icons.edit),
// // //           onPressed: () async {
// // //             final value = await _numberDialog('عدد أيام أمامية', '$_forwardPlanningDays');
// // //             if (value == null) return;
// // //             if (value < 0 || value > 60) {
// // //               _toast('أدخل قيمة من صفر إلى 60 يوماً.');
// // //               return;
// // //             }
// // //             try {
// // //               await db.from('citrus_planning_settings').update({
// // //                 'forward_planning_days': value.round(),
// // //               }).eq('setting_id', true);
// // //               setState(() => _forwardPlanningDays = value.round());
// // //               _toast('تم حفظ عدد الأيام الأمامية.');
// // //             } catch (e) {
// // //               _toast('تعذر حفظ الإعداد. نفّذ تحديث SQL المرفق أولاً: $e');
// // //             }
// // //           },
// // //         ),
// // //       ),
// // //       ListTile(
// // //           title: const Text('مدة تغيير الصنف'),
// // //           subtitle: Text('$_changeover دقيقة — يتوقف الخطان معاً'),
// // //           trailing: IconButton(
// // //               icon: const Icon(Icons.edit),
// // //               onPressed: () async {
// // //                 final v = await _numberDialog(
// // //                     'مدة تغيير الصنف بالدقائق', '$_changeover');
// // //                 if (v == null) return;
// // //                 await db.from('citrus_planning_settings').update(
// // //                     {'changeover_minutes': v.round()}).eq('setting_id', true);
// // //                 setState(() => _changeover = v.round());
// // //               })),
// // //       ListTile(
// // //           title: const Text('القطف قبل التشغيل'),
// // //           subtitle: Text('$_pickLead يوم'),
// // //           trailing: IconButton(
// // //               icon: const Icon(Icons.edit),
// // //               onPressed: () async {
// // //                 final v =
// // //                     await _numberDialog('عدد أيام القطف المسبق', '$_pickLead');
// // //                 if (v == null) return;
// // //                 await db.from('citrus_planning_settings').update(
// // //                     {'pick_lead_days': v.round()}).eq('setting_id', true);
// // //                 setState(() => _pickLead = v.round());
// // //               })),
// // //       const Divider(),
// // //       const Text('طاقة الأصناف — طن خام/ساعة لكل خط',
// // //           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// // //       ..._items.map((item) => Card(
// // //               child: ListTile(
// // //             title: Text('${item['item_name']}'),
// // //             subtitle: Text('الخط 1: ${_fmt(item['line1_raw_tph'], 1)}'
// // //                 ' • كفاءة ${_fmt(item['line1_efficiency_pct'], 1)}%'
// // //                 '\nالخط 2: ${_fmt(item['line2_raw_tph'], 1)}'
// // //                 ' • كفاءة ${_fmt(item['line2_efficiency_pct'], 1)}%'
// // //                 '\nوزن البالتة: ${_fmt(item['pallet_weight_kg'], 1)} كجم'),
// // //             trailing: IconButton(
// // //                 icon: const Icon(Icons.edit), onPressed: () => _editItem(item)),
// // //           ))),
// // //       const Divider(),
// // //       const Text('نسبة إنتاج الدرجة الأولى فقط',
// // //           style: TextStyle(fontWeight: FontWeight.bold)),
// // //       ..._items.map((item) {
// // //         final code = '${item['item_code']}';
// // //         return ListTile(
// // //           dense: true,
// // //           title: Text('${item['item_name']}'),
// // //           subtitle: const Text('نسبة الدرجة الأولى من الخام'),
// // //           trailing: Row(mainAxisSize: MainAxisSize.min, children: [
// // //             Text('${_fmt(_gradePct(code, 'G1'), 2)}%'),
// // //             IconButton(
// // //                 icon: const Icon(Icons.edit),
// // //                 onPressed: () => _editGrade1Yield(item)),
// // //           ]),
// // //         );
// // //       }),
// // //       const Padding(
// // //         padding: EdgeInsets.all(12),
// // //         child: Text(
// // //             'لا تدخل العبوات أو الأحجام في هذه المرحلة. يتم التخطيط بالطن الخام والطن المتوقع من الدرجة الأولى فقط.'),
// // //       ),
// // //     ]);
// // //   }

// // //   Widget _plansTab() {
// // //     return ListView(
// // //       padding: const EdgeInsets.all(10),
// // //       children: _plans.map((p) {
// // //         final id = '${p['plan_id']}';
// // //         final status = '${p['status']}';
// // //         final name = '${p['plan_name']}';
// // //         final selected = _selectedPlanId == id;
// // //         return Card(
// // //           color: selected
// // //               ? Theme.of(context).colorScheme.primaryContainer
// // //               : null,
// // //           child: ListTile(
// // //             onTap: () => _loadPlanDetails(id, openPreview: true),
// // //             title: Text('$name — إصدار ${p['version_no']}'),
// // //             subtitle: Text('${p['date_from']} إلى ${p['date_to']} • $status'),
// // //             leading: Icon(
// // //               status == 'approved' ? Icons.verified : Icons.event_note,
// // //               color: status == 'approved' ? Colors.green : null,
// // //             ),
// // //             trailing: PopupMenuButton<String>(
// // //               onSelected: (v) {
// // //                 if (v == 'view') _loadPlanDetails(id, openPreview: true);
// // //                 if (v == 'approve') _approve(id);
// // //                 if (v == 'delete') _deletePlan(id, name, status);
// // //               },
// // //               itemBuilder: (_) => [
// // //                 const PopupMenuItem(value: 'view', child: Text('عرض الخطة')),
// // //                 if (status != 'approved')
// // //                   const PopupMenuItem(
// // //                       value: 'approve', child: Text('اعتماد الخطة')),
// // //                 const PopupMenuItem(
// // //                   value: 'delete',
// // //                   child: Row(children: [
// // //                     Icon(Icons.delete_outline, color: Colors.red),
// // //                     SizedBox(width: 8),
// // //                     Text('حذف الخطة', style: TextStyle(color: Colors.red)),
// // //                   ]),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //         );
// // //       }).toList(),
// // //     );
// // //   }

// // //   Widget _delaysTab() {
// // //     const headers = [
// // //       'النوع',
// // //       'رقم الأوردر',
// // //       'العميل',
// // //       'الصنف',
// // //       'تاريخ الشحن',
// // //       'تاريخ الإنتاج',
// // //       'الفرق (يوم)',
// // //       'خام (طن)',
// // //       'درجة أولى (طن)',
// // //     ];
// // //     String kindLabel(dynamic kind) =>
// // //         kind == 'after_ship' ? 'إنتاج بعد الشحن' : 'إنتاج يوم الشحن';
// // //     List<String> cells(Map<String, dynamic> d) => [
// // //           kindLabel(d['kind']),
// // //           '${d['serial']}',
// // //           '${d['customer']}',
// // //           '${d['item']}',
// // //           '${d['ship_date']}',
// // //           '${d['work_date']}',
// // //           '${d['days_vs_ship']}',
// // //           _fmt(d['raw']),
// // //           _fmt(d['g1']),
// // //         ];
// // //     final totalRaw = _planDelays.fold<double>(0, (sum, d) => sum + _n(d['raw']));
// // //     final totalG1 = _planDelays.fold<double>(0, (sum, d) => sum + _n(d['g1']));

// // //     Widget summaryCard(String title, String kind, Color color) {
// // //       return Expanded(
// // //         child: Card(
// // //           color: color,
// // //           child: Padding(
// // //             padding: const EdgeInsets.all(10),
// // //             child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
// // //               Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
// // //               const SizedBox(height: 4),
// // //               Text('${_delayOrdersCount(kind)} أوردر'),
// // //               Text('${_fmt(_delayRaw(kind))} طن خام'),
// // //             ]),
// // //           ),
// // //         ),
// // //       );
// // //     }

// // //     return Column(children: [
// // //       Padding(
// // //         padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
// // //         child: Row(children: [
// // //           summaryCard('إنتاج بعد الشحن (متأخر فعلياً)', 'after_ship',
// // //               const Color(0x33FF0000)),
// // //           summaryCard('إنتاج يوم الشحن (بدون هامش أمان)', 'on_ship_day',
// // //               const Color(0x33FF9800)),
// // //         ]),
// // //       ),
// // //       if (_planSummary.isEmpty)
// // //         const Expanded(
// // //             child: Center(child: Text('أنشئ خطة مقترحة أولاً لعرض التأخيرات.')))
// // //       else if (_planDelays.isEmpty)
// // //         const Expanded(
// // //             child: Center(
// // //                 child: Text('لا توجد تأخيرات: كل الإنتاج قبل يوم الشحن.')))
// // //       else ...[
// // //         _tableToolbar(
// // //           'تفاصيل التأخيرات لآخر خطة مقترحة (${_planDelays.length} سطر)',
// // //           () => _copyTableToExcel(
// // //             'تفاصيل التأخيرات',
// // //             headers,
// // //             _planDelays.map(cells).toList(),
// // //             ['الإجمالي', '', '', '', '', '', '', _fmt(totalRaw), _fmt(totalG1)],
// // //           ),
// // //         ),
// // //         Expanded(
// // //           child: Scrollbar(
// // //             child: SingleChildScrollView(
// // //               scrollDirection: Axis.vertical,
// // //               child: SingleChildScrollView(
// // //                 scrollDirection: Axis.horizontal,
// // //                 child: DataTable(
// // //                   columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// // //                   rows: _planDelays.map((d) {
// // //                     final after = d['kind'] == 'after_ship';
// // //                     return DataRow(
// // //                       color: WidgetStatePropertyAll(
// // //                           after ? const Color(0x1FFF0000) : const Color(0x1FFF9800)),
// // //                       cells: cells(d).map((c) => DataCell(Text(c))).toList(),
// // //                     );
// // //                   }).toList(),
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //         ),
// // //         Container(
// // //           width: double.infinity,
// // //           padding: const EdgeInsets.all(10),
// // //           color: Theme.of(context).colorScheme.surfaceContainerHighest,
// // //           child: const Text(
// // //             'الفرق = يوم الإنتاج − يوم الشحن (0 = يوم الشحن نفسه، 1 = بعده بيوم). '
// // //             'تُحسب من آخر خطة مقترحة، وتتجدد عند كل إنشاء خطة.',
// // //             style: TextStyle(fontSize: 11),
// // //           ),
// // //         ),
// // //       ],
// // //     ]);
// // //   }

// // //   Widget _previewTab() {
// // //     final selectedPlan = _plans.cast<Map<String, dynamic>?>().firstWhere(
// // //       (p) => p != null && '${p['plan_id']}' == (_selectedPlanId ?? ''),
// // //       orElse: () => _plans.isEmpty ? null : _plans.first,
// // //     );

// // //     final segments = _selectedPlanSegments;
// // //     final groupedSegments = <String, List<Map<String, dynamic>>>{};
// // //     for (final segment in segments) {
// // //       final key = '${segment['work_date']}|${segment['item_code']}';
// // //       groupedSegments.putIfAbsent(key, () => []).add(segment);
// // //     }
// // //     final previewRows = groupedSegments.values.map((parts) {
// // //       final first = parts.first;
// // //       final allocations = <dynamic>[];
// // //       final lineTotals = <int, Map<String, dynamic>>{};
// // //       var raw = 0.0;
// // //       var grade1 = 0.0;
// // //       var productionHours = 0.0;
// // //       var changeoverMinutes = 0;
// // //       for (final part in parts) {
// // //         raw += _n(part['planned_raw_tons']);
// // //         grade1 += _n(part['projected_grade1_tons']);
// // //         changeoverMinutes += _n(part['changeover_before_minutes']).round();
// // //         allocations.addAll(part['citrus_plan_order_allocations'] as List? ?? []);
// // //         final partLines = (part['citrus_plan_segment_lines'] as List? ?? []);
// // //         var partCapacity = 0.0;
// // //         for (final line in partLines) {
// // //           partCapacity += _n(line['raw_tph']) * _n(line['efficiency_pct']) / 100;
// // //         }
// // //         if (partCapacity > 0) productionHours += _n(part['planned_raw_tons']) / partCapacity;
// // //         for (final line in partLines) {
// // //           final no = _n(line['line_no']).toInt();
// // //           final total = lineTotals.putIfAbsent(no, () => {
// // //             'line_no': no,
// // //             'is_running': false,
// // //             'planned_raw_tons': 0.0,
// // //           });
// // //           total['is_running'] = total['is_running'] == true || line['is_running'] == true;
// // //           total['planned_raw_tons'] = _n(total['planned_raw_tons']) + _n(line['planned_raw_tons']);
// // //         }
// // //       }
// // //       final uniqueOrders = allocations
// // //           .map((a) => '${a['source_sub_id'] ?? a['source_serial'] ?? ''}')
// // //           .where((v) => v.isNotEmpty)
// // //           .toSet();
// // //       final lines = lineTotals.values.toList()..sort((a, b) => _n(a['line_no']).compareTo(_n(b['line_no'])));
// // //       return <String, dynamic>{
// // //         'work_date': first['work_date'],
// // //         'sequence_no': parts.map((p) => _n(p['sequence_no']).toInt()).reduce((a, b) => a < b ? a : b),
// // //         'item_code': first['item_code'],
// // //         'raw': raw,
// // //         'grade1': grade1,
// // //         'production_hours': productionHours,
// // //         'order_count': uniqueOrders.length,
// // //         'segment_count': parts.length,
// // //         'changeover_minutes': changeoverMinutes,
// // //         'lines': lines,
// // //       };
// // //     }).toList()
// // //       ..sort((a, b) {
// // //         final dateCompare = '${a['work_date']}'.compareTo('${b['work_date']}');
// // //         if (dateCompare != 0) return dateCompare;
// // //         return _n(a['sequence_no']).compareTo(_n(b['sequence_no']));
// // //       });
// // //     final dailyProductionHours = <String, double>{};
// // //     final dailyChangeoverMinutes = <String, int>{};
// // //     for (final row in previewRows) {
// // //       final key = '${row['work_date']}';
// // //       dailyProductionHours[key] =
// // //           (dailyProductionHours[key] ?? 0) + _n(row['production_hours']);
// // //       dailyChangeoverMinutes[key] =
// // //           (dailyChangeoverMinutes[key] ?? 0) + _n(row['changeover_minutes']).round();
// // //     }
// // //     for (final row in previewRows) {
// // //       final key = '${row['work_date']}';
// // //       final dayHours = dailyProductionHours[key] ?? 0;
// // //       final changeoverHours = (dailyChangeoverMinutes[key] ?? 0) / 60.0;
// // //       row['daily_production_hours'] = dayHours;
// // //       row['daily_changeover_hours'] = changeoverHours;
// // //       // Shift utilization counts both productive running time and the
// // //       // necessary changeover time. With two items, a 30-minute changeover
// // //       // is planned time, not idle waste.
// // //       final planHours = _selectedPlanDailyHours > 0
// // //           ? _selectedPlanDailyHours
// // //           : _dailyOperatingHours;
// // //       row['daily_utilization_pct'] = planHours <= 0
// // //           ? 0
// // //           : ((dayHours + changeoverHours) / planHours * 100).clamp(0, 100);
// // //       row['daily_productive_pct'] =
// // //           planHours <= 0 ? 0 : (dayHours / planHours * 100).clamp(0, 100);
// // //       row['idle_hours'] =
// // //           (planHours - dayHours - changeoverHours).clamp(0.0, planHours);
// // //     }
// // //     final totalRaw = previewRows.fold<double>(0, (sum, row) => sum + _n(row['raw']));
// // //     final totalGrade1 = previewRows.fold<double>(0, (sum, row) => sum + _n(row['grade1']));
// // //     final headers = [
// // //       'التاريخ', 'الترتيب', 'الصنف', 'خام مخطط (طن)',
// // //       'درجة أولى متوقعة (طن)', 'ساعات إنتاج الصنف', 'استغلال اليوم %', 'إنتاج فعلي %',
// // //       'الهادر (ساعة)', 'عدد الأوردرات', 'عدد المقاطع', 'تغيير صنف (دقيقة)', 'الخطوط',
// // //     ];
// // //     final copyRows = previewRows.map((row) {
// // //       final lines = row['lines'] as List<Map<String, dynamic>>;
// // //       return [
// // //         '${row['work_date']}', '${row['sequence_no']}',
// // //         '${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}',
// // //         _fmt(row['raw']), _fmt(row['grade1']), _fmt(row['production_hours']),
// // //         _fmt(row['daily_utilization_pct']), _fmt(row['daily_productive_pct']),
// // //         _fmt(row['idle_hours']),
// // //         '${row['order_count']}', '${row['segment_count']}', '${row['changeover_minutes']}',
// // //         lines.map((l) => 'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)').join(' / '),
// // //       ];
// // //     }).toList();

// // //     return Column(
// // //       children: [
// // //         Padding(
// // //           padding: const EdgeInsets.all(8),
// // //           child: Row(
// // //             children: [
// // //               Expanded(
// // //                 child: Text(
// // //                   selectedPlan == null
// // //                       ? 'لا توجد خطة محفوظة للمعاينة'
// // //                       : 'معاينة: ${selectedPlan['plan_name']} • ${selectedPlan['date_from']} إلى ${selectedPlan['date_to']}',
// // //                   style: const TextStyle(fontWeight: FontWeight.bold),
// // //                 ),
// // //               ),
// // //               if (_plans.isNotEmpty)
// // //                 DropdownButton<String>(
// // //                   value: _plans.any((p) => '${p['plan_id']}' == _selectedPlanId)
// // //                       ? _selectedPlanId
// // //                       : '${_plans.first['plan_id']}',
// // //                   hint: const Text('اختر خطة'),
// // //                   items: _plans.map((p) => DropdownMenuItem<String>(
// // //                     value: '${p['plan_id']}',
// // //                     child: Text('${p['plan_name']}'),
// // //                   )).toList(),
// // //                   onChanged: (id) {
// // //                     if (id != null) _loadPlanDetails(id);
// // //                   },
// // //                 ),
// // //             ],
// // //           ),
// // //         ),
// // //         if (_planDetailsLoading)
// // //           const Expanded(child: Center(child: CircularProgressIndicator()))
// // //         else if (selectedPlan == null)
// // //           const Expanded(child: Center(child: Text('أنشئ خطة أولاً لعرضها هنا.')))
// // //         else if (segments.isEmpty)
// // //           const Expanded(child: Center(child: Text('لا توجد تفاصيل محفوظة لهذه الخطة.')))
// // //         else ...[
// // //           _tableToolbar(
// // //             'تفاصيل الخطة المجمعة (${previewRows.length} يوم/صنف)',
// // //             () => _copyTableToExcel('معاينة الخطة', headers, copyRows, [
// // //               'الإجمالي', '', '', _fmt(totalRaw), _fmt(totalGrade1), '', '', '', '', '', '', '', ''
// // //             ]),
// // //           ),
// // //           Expanded(
// // //             child: Scrollbar(
// // //               child: SingleChildScrollView(
// // //                 scrollDirection: Axis.vertical,
// // //                 child: SingleChildScrollView(
// // //                   scrollDirection: Axis.horizontal,
// // //                   child: DataTable(
// // //                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// // //                     rows: previewRows.map((row) {
// // //                       final lines = row['lines'] as List<Map<String, dynamic>>;
// // //                       final utilization = _n(row['daily_utilization_pct']);
// // //                       return DataRow(
// // //                         color: utilization < 98 || utilization > 101
// // //                             ? const WidgetStatePropertyAll(Color(0x1FFF0000))
// // //                             : null,
// // //                         cells: [
// // //                         DataCell(Text('${row['work_date']}')),
// // //                         DataCell(Text('${row['sequence_no']}')),
// // //                         DataCell(Text('${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}')),
// // //                         DataCell(Text(_fmt(row['raw']))),
// // //                         DataCell(Text(_fmt(row['grade1']))),
// // //                         DataCell(Text(_fmt(row['production_hours']))),
// // //                         DataCell(Text('${_fmt(row['daily_utilization_pct'])}%')),
// // //                         DataCell(Text('${_fmt(row['daily_productive_pct'])}%')),
// // //                         DataCell(Text(_fmt(row['idle_hours']))),
// // //                         DataCell(Text('${row['order_count']}')),
// // //                         DataCell(Text('${row['segment_count']}')),
// // //                         DataCell(Text('${row['changeover_minutes']}')),
// // //                         DataCell(Text(lines.map((l) =>
// // //                           'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)'
// // //                         ).join(' / '))),
// // //                       ]);
// // //                     }).toList(),
// // //                   ),
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //           Container(
// // //             width: double.infinity,
// // //             padding: const EdgeInsets.all(10),
// // //             color: Theme.of(context).colorScheme.surfaceContainerHighest,
// // //             child: Wrap(
// // //               alignment: WrapAlignment.spaceBetween,
// // //               children: [
// // //                 Text('إجمالي الخام: ${_fmt(totalRaw)} طن',
// // //                     style: const TextStyle(fontWeight: FontWeight.bold)),
// // //                 Text('إجمالي الدرجة الأولى: ${_fmt(totalGrade1)} طن',
// // //                     style: const TextStyle(fontWeight: FontWeight.bold)),
// // //                 const Text('استغلال الوردية = (ساعات الإنتاج + وقت تغيير الصنف) ÷ ساعات التشغيل اليومية. الهادر هو الوقت غير المستغل بعد خصم تغيير الصنف.',
// // //                     style: TextStyle(fontSize: 11)),
// // //               ],
// // //             ),
// // //           ),
// // //         ],
// // //       ],
// // //     );
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Directionality(
// // //       textDirection: TextDirection.rtl,
// // //       child: Scaffold(
// // //         appBar: AppBar(
// // //           toolbarHeight: 46,
// // //           title: const Text('تخطيط إنتاج الموالح', style: TextStyle(fontSize: 16)),
// // //           actions: [
// // //             IconButton(onPressed: _load, icon: const Icon(Icons.refresh))
// // //           ],
// // //           bottom: PreferredSize(
// // //             preferredSize: const Size.fromHeight(38),
// // //             child: SizedBox(height: 38, child: TabBar(
// // //               controller: _tabs, isScrollable: true,
// // //               labelPadding: const EdgeInsets.symmetric(horizontal: 12),
// // //               indicatorSize: TabBarIndicatorSize.label,
// // //               tabs: const [
// // //                 Tab(height: 36, text: 'الأوردرات'),
// // //                 Tab(height: 36, text: 'تحليل الطاقة'),
// // //                 Tab(height: 36, text: 'الإعدادات'),
// // //                 Tab(height: 36, text: 'الخطط'),
// // //                 Tab(height: 36, text: 'المعاينة'),
// // //                 Tab(height: 36, text: 'التأخيرات'),
// // //               ],
// // //             )),
// // //           ),
// // //         ),
// // //         body: _loading
// // //             ? const Center(child: CircularProgressIndicator())
// // //             : _error != null
// // //                 ? Center(
// // //                     child: Padding(
// // //                         padding: const EdgeInsets.all(16),
// // //                         child: Text(_error!, textAlign: TextAlign.center)))
// // //                 : TabBarView(controller: _tabs, children: [
// // //                     _ordersTab(),
// // //                     _capacityAnalysisTab(),
// // //                     _settingsTab(),
// // //                     _plansTab(),
// // //                     _previewTab(),
// // //                     _delaysTab(),
// // //                   ]),
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:intl/intl.dart' show DateFormat, NumberFormat;
// // import 'package:supabase_flutter/supabase_flutter.dart';

// // class CitrusPlanningPage extends StatefulWidget {
// //   const CitrusPlanningPage({super.key});

// //   @override
// //   State<CitrusPlanningPage> createState() => _CitrusPlanningPageState();
// // }

// // class _CitrusPlanningPageState extends State<CitrusPlanningPage>
// //     with SingleTickerProviderStateMixin {
// //   final SupabaseClient db = Supabase.instance.client;
// //   late final TabController _tabs;

// //   bool _loading = false;
// //   bool _saving = false;
// //   String? _error;

// //   DateTime _from = DateTime.now();
// //   DateTime _to = DateTime.now().add(const Duration(days: 7));

// //   List<Map<String, dynamic>> _orders = []; // Accepted actual orders used by planning engine
// //   List<Map<String, dynamic>> _displayOrders = []; // All eligible view8 orders shown in Orders tab
// //   List<Map<String, dynamic>> _items = [];
// //   List<Map<String, dynamic>> _grades = [];
// //   List<Map<String, dynamic>> _plans = [];
// //   final Set<String> _selectedOrderKeys = {};
// //   String? _selectedPlanId;
// //   List<Map<String, dynamic>> _selectedPlanSegments = [];
// //   bool _planDetailsLoading = false;
// //   List<Map<String, dynamic>> _weekdayShifts = [];
// //   List<Map<String, dynamic>> _dailyShifts = [];

// //   final Map<String, double> _rawEdits = {};
// //   final Map<String, double> _line1EffEdits = {};
// //   final Map<String, double> _line2EffEdits = {};
// //   final TextEditingController _planName =
// //       TextEditingController(text: 'خطة تشغيل');
// //   int _changeover = 30;
// //   int _pickLead = 1;
// //   double _dailyOperatingHours = 9;
// //   int _forwardPlanningDays = 3;
// //   double _selectedPlanDailyHours = 0;
// //   String _ordersItemFilter = '__all__';
// //   String _ordersStatusFilter = '__all__';
// //   String _previewItemFilter = '__all__';

// //   @override
// //   void initState() {
// //     super.initState();
// //     _tabs = TabController(length: 6, vsync: this);
// //     _load();
// //   }

// //   @override
// //   void dispose() {
// //     _tabs.dispose();
// //     _planName.dispose();
// //     super.dispose();
// //   }

// //   String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
// //   double _n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
// //   String _fmt(dynamic v, [int decimals = 2]) =>
// //       NumberFormat('#,##0.${'0' * decimals}').format(_n(v));

// //   /// The report uses Planning_Orders.workflow_status as the lifecycle source.
// //   /// Weekly planning rows keep their explicit 'خطة' status from view8.
// //   String _orderStatus(Map<String, dynamic> row) {
// //     final viewStatus = '${row['status'] ?? ''}'.trim();
// //     final actualOrder = row['ActualOrder'];
// //     final isWeeklyPlan = actualOrder == 0 ||
// //         actualOrder == false ||
// //         '$actualOrder'.trim() == '0' ||
// //         viewStatus == 'خطة';
// //     if (isWeeklyPlan) return viewStatus;

// //     final workflowStatus = '${row['workflow_status'] ?? ''}'.trim();
// //     return workflowStatus.isNotEmpty ? workflowStatus : 'انتظار';
// //   }

// //   void _toast(String message) {
// //     if (!mounted) return;
// //     ScaffoldMessenger.of(context)
// //         .showSnackBar(SnackBar(content: Text(message)));
// //   }

// //   Future<void> _load() async {
// //     setState(() {
// //       _loading = true;
// //       _error = null;
// //     });
// //     try {
// //       final res = await Future.wait([
// //         db
// //             .from('view8')
// //             .select(
// //               'Serial,SubID,ShippingDate,CustomerName,Items,Class,PalletsCount,balance,AcceptedForOperation,status,workflow_status,ActualOrder',
// //             )
// //             .order('ShippingDate'),
// //         db.from('citrus_item_capacity').select().eq('active', true),
// //         db.from('citrus_item_grade_yields').select(),
// //         db
// //             .from('citrus_plans')
// //             .select()
// //             .order('created_at', ascending: false)
// //             .limit(50),
// //         db
// //             .from('citrus_planning_settings')
// //             .select()
// //             .eq('setting_id', true)
// //             .maybeSingle(),
// //         db.from('citrus_weekday_shifts').select(),
// //         db
// //             .from('citrus_daily_shifts')
// //             .select()
// //             .gte('work_date', _iso(_from))
// //             .lte('work_date', _iso(_to)),
// //       ]);

// //       final viewRows = List<Map<String, dynamic>>.from(res[0] as List);
// //       final orderIds = viewRows.map((r) => r['SubID']).where((v) => v != null).toSet().toList();
// //       final adjustedRows = orderIds.isEmpty
// //           ? <dynamic>[]
// //           : await db.from('Planning_Orders')
// //               .select('order_id, adjusted_shipping_date')
// //               .inFilter('order_id', orderIds);
// //       final adjustedDateById = <String, String>{};
// //       for (final item in adjustedRows) {
// //         final value = item['adjusted_shipping_date'];
// //         if (value != null && '$value'.trim().isNotEmpty) {
// //           adjustedDateById['${item['order_id']}'] = '$value'.substring(0, 10);
// //         }
// //       }
// //       for (final row in viewRows) {
// //         final isPlan = _orderStatus(row) == 'خطة';
// //         final originalDate = '${row['ShippingDate'] ?? ''}';
// //         final adjustedDate = adjustedDateById['${row['SubID']}'];
// //         row['planning_shipping_date'] = (!isPlan && adjustedDate != null)
// //             ? adjustedDate
// //             : (originalDate.isEmpty ? null : originalDate.substring(0, 10));
// //       }
// //       final eligibleRows = viewRows.where((r) {
// //         final status = _orderStatus(r);
// //         final effectiveDate = DateTime.tryParse('${r['planning_shipping_date'] ?? ''}');
// //         final inRange = effectiveDate != null &&
// //             !effectiveDate.isBefore(DateTime(_from.year, _from.month, _from.day)) &&
// //             !effectiveDate.isAfter(DateTime(_to.year, _to.month, _to.day));
// //         return inRange && const {'خطة', 'انتظار', 'تحت التشغيل'}.contains(status);
// //       }).toList();

// //       // Reject a complete non-plan order when its total required-production
// //       // balance is negative. Repeated view8 rows for the same item are counted
// //       // once (maximum balance), matching the order-group pallet calculation.
// //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// //       for (final row in eligibleRows) {
// //         orderGroups.putIfAbsent(_orderSelectionKey(row), () => []).add(row);
// //       }
// //       final rejectedOrderKeys = <String>{};
// //       for (final entry in orderGroups.entries) {
// //         final rows = entry.value;
// //         if (rows.isEmpty || rows.every((r) => _orderStatus(r) == 'خطة')) {
// //           continue;
// //         }
// //         final itemGroups = <String, List<Map<String, dynamic>>>{};
// //         for (final row in rows) {
// //           itemGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// //         }
// //         final totalRequired = itemGroups.values.fold<double>(0, (sum, group) {
// //           final values = group.map((r) => _n(r['balance']));
// //           return sum + (values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b));
// //         });
// //         if (totalRequired < 0) rejectedOrderKeys.add(entry.key);
// //       }
// //       _displayOrders = eligibleRows
// //           .where((r) => !rejectedOrderKeys.contains(_orderSelectionKey(r)))
// //           .toList();

// //       // Planning input is controlled by the user's row selections.
// //       final availableKeys = _displayOrders.map(_orderSelectionKey).toSet();
// //       _selectedOrderKeys.removeWhere((key) => !availableKeys.contains(key));
// //       _orders = _selectedRows();
// //       _items = List<Map<String, dynamic>>.from(res[1] as List);
// //       _grades = List<Map<String, dynamic>>.from(res[2] as List);
// //       // Seed missing item and Grade 1 master keys from the actual order rows.
// //       // Existing capacities and percentages are never overwritten.
// //       await _syncMasterKeysFromView8();
// //       _plans = List<Map<String, dynamic>>.from(res[3] as List);
// //       if (_plans.isNotEmpty) {
// //         final latestId = '${_plans.first['plan_id']}';
// //         if (_selectedPlanId == null ||
// //             !_plans.any((p) => '${p['plan_id']}' == _selectedPlanId)) {
// //           _selectedPlanId = latestId;
// //         }
// //         await _loadPlanDetails(_selectedPlanId!);
// //       } else {
// //         _selectedPlanId = null;
// //         _selectedPlanSegments = [];
// //       }
// //       _weekdayShifts = List<Map<String, dynamic>>.from(res[5] as List);
// //       _dailyShifts = List<Map<String, dynamic>>.from(res[6] as List);
// //       final settings = res[4] as Map<String, dynamic>?;
// //       if (settings != null) {
// //         _changeover = (settings['changeover_minutes'] as num?)?.toInt() ?? 30;
// //         _pickLead = (settings['pick_lead_days'] as num?)?.toInt() ?? 1;
// //         _dailyOperatingHours = _n(settings['daily_operating_hours'] ?? 9);
// //         _forwardPlanningDays =
// //             (settings['forward_planning_days'] as num?)?.toInt() ?? 3;
// //         _hangarCapacityRaw = _n(settings['hangar_capacity_raw_tons']);
// //       }
// //     } catch (e) {
// //       _error =
// //           'تعذر تحميل البيانات. تأكد من view8 وأسماء أعمدته وصلاحيات الجداول.\n$e';
// //     } finally {
// //       if (mounted) setState(() => _loading = false);
// //     }
// //   }

// //   Future<void> _syncMasterKeysFromView8() async {
// //     if (_displayOrders.isEmpty) return;

// //     final itemRows = <String, Map<String, dynamic>>{};
// //     final gradeRows = <String, Map<String, dynamic>>{};

// //     for (final order in _displayOrders) {
// //       final sourceValue = '${order['Items'] ?? ''}'.trim();
// //       if (sourceValue.isEmpty) continue;
// //       final existingItem = _item(sourceValue);
// //       final sourceItem =
// //           existingItem == null ? sourceValue : '${existingItem['item_code']}';

// //       // Reuse an existing master item by code OR name; create only if absent.
// //       if (existingItem == null)
// //         itemRows.putIfAbsent(
// //             sourceItem,
// //             () => {
// //                   'item_code': sourceItem,
// //                   'item_name': sourceValue,
// //                   'line1_raw_tph': 0,
// //                   'line2_raw_tph': 0,
// //                   'pallet_weight_kg': 0,
// //                   'line1_efficiency_pct': 100,
// //                   'line2_efficiency_pct': 100,
// //                   'active': true,
// //                   'notes':
// //                       'Auto-created from view8; capacity requires configuration.',
// //                 });

// //       const grade = 'G1';
// //       const gradeKeySuffix = '|G1';
// //       final gradeKey = '$sourceItem$gradeKeySuffix';
// //       gradeRows.putIfAbsent(
// //           gradeKey,
// //           () => {
// //                 'item_code': sourceItem,
// //                 'grade_code': grade,
// //                 'grade_name': 'الدرجة الأولى',
// //                 'yield_pct': 0,
// //               });
// //     }

// //     if (itemRows.isNotEmpty) {
// //       await db.from('citrus_item_capacity').upsert(
// //             itemRows.values.toList(),
// //             onConflict: 'item_code',
// //             ignoreDuplicates: true,
// //           );
// //     }

// //     if (gradeRows.isNotEmpty) {
// //       await db.from('citrus_item_grade_yields').upsert(
// //             gradeRows.values.toList(),
// //             onConflict: 'item_code,grade_code',
// //             ignoreDuplicates: true,
// //           );
// //     }

// //     // Reload canonical master rows, including any pre-existing configured data.
// //     final refreshed = await Future.wait([
// //       db.from('citrus_item_capacity').select().eq('active', true),
// //       db.from('citrus_item_grade_yields').select(),
// //     ]);
// //     _items = List<Map<String, dynamic>>.from(refreshed[0] as List);
// //     _grades = List<Map<String, dynamic>>.from(refreshed[1] as List);
// //   }

// //   String _norm(String? value) =>
// //       (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

// //   Map<String, dynamic>? _item(String codeOrName) {
// //     final key = _norm(codeOrName);
// //     for (final x in _items) {
// //       if (_norm('${x['item_code']}') == key ||
// //           _norm('${x['item_name']}') == key) {
// //         return x;
// //       }
// //     }
// //     return null;
// //   }

// //   /// Resolve the order's Items value (which may be item_code OR item_name)
// //   /// to the canonical master item_code used by all planning tables.
// //   String _canonicalItemCode(dynamic orderItemValue) {
// //     final item = _item('${orderItemValue ?? ''}');
// //     return item == null
// //         ? '${orderItemValue ?? ''}'.trim()
// //         : '${item['item_code']}';
// //   }

// //   String _gradeCode(dynamic value) {
// //     final raw = '${value ?? ''}'
// //         .trim()
// //         .toLowerCase()
// //         .replaceAll('_', '')
// //         .replaceAll('-', '')
// //         .replaceAll(' ', '');
// //     // Normalize the actual labels commonly returned by view8, e.g. class1.
// //     if (raw == 'g1' ||
// //         raw == '1' ||
// //         raw == 'class1' ||
// //         raw.contains('اول') ||
// //         raw.contains('first')) return 'G1';
// //     if (raw == 'g2' ||
// //         raw == '2' ||
// //         raw == 'class2' ||
// //         raw.contains('ثان') ||
// //         raw.contains('second')) return 'G2';
// //     if (raw == 'g3' ||
// //         raw == '3' ||
// //         raw == 'class3' ||
// //         raw.contains('ثال') ||
// //         raw.contains('third')) return 'G3';
// //     if (raw == 'reject' ||
// //         raw == 'classreject' ||
// //         raw.contains('رفض') ||
// //         raw.contains('مرفوض')) return 'REJECT';
// //     return raw.isEmpty ? 'G1' : raw;
// //   }

// //   double _gradePct(String itemCode, String gradeCode) {
// //     for (final g in _grades) {
// //       if ('${g['item_code']}' == itemCode && '${g['grade_code']}' == gradeCode)
// //         return _n(g['yield_pct']);
// //     }
// //     return 0;
// //   }

// //   String _orderGroupKey(Map<String, dynamic> o) =>
// //       '${o['SubID'] ?? o['Serial'] ?? ''}|${_canonicalItemCode(o['Items'])}';

// //   // For weekly-plan orders use the order quantity. For all other statuses,
// //   // use the remaining required-production balance (never the original order qty).
// //   // Repeated view8 rows are counted once using the maximum value in the group.
// //   double _groupPallets(List<Map<String, dynamic>> rows) {
// //     if (rows.isEmpty) return 0;
// //     final isPlan = rows.every((row) => _orderStatus(row) == 'خطة');
// //     var maximum = double.negativeInfinity;
// //     for (final row in rows) {
// //       final value = isPlan ? _n(row['PalletsCount']) : _n(row['balance']);
// //       if (value > maximum) maximum = value;
// //     }
// //     return maximum.isFinite ? maximum : 0;
// //   }

// //   double _orderGroupProductTons(List<Map<String, dynamic>> rows) {
// //     if (rows.isEmpty) return 0;
// //     final item = _item(_canonicalItemCode(rows.first['Items']));
// //     final palletWeightKg = _n(item?['pallet_weight_kg']);
// //     return _groupPallets(rows) * palletWeightKg / 1000;
// //   }

// //   double _orderGrade1Tons(Map<String, dynamic> order) {
// //     final key = _orderGroupKey(order);
// //     final rows = _orders
// //         .where((row) =>
// //             _orderGroupKey(row) == key && _gradeCode(row['Class']) == 'G1')
// //         .toList();
// //     return _orderGroupProductTons(rows.isEmpty ? [order] : rows);
// //   }

// //   /// Sum each distinct order group once, then convert G1 product tons to raw tons.
// //   double _grade1DemandForRows(List<Map<String, dynamic>> rows) {
// //     final groups = <String, List<Map<String, dynamic>>>{};
// //     for (final row in rows.where((o) => _gradeCode(o['Class']) == 'G1')) {
// //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// //     }
// //     return groups.values
// //         .fold<double>(0, (sum, group) => sum + _orderGroupProductTons(group));
// //   }

// //   double _rawNeedForOrder(List<Map<String, dynamic>> rows) {
// //     if (rows.isEmpty) return 0;
// //     final item = _canonicalItemCode(rows.first['Items']);
// //     final grade1Yield = _gradePct(item, 'G1');
// //     if (grade1Yield <= 0) return 0;
// //     return _grade1DemandForRows(rows) / (grade1Yield / 100);
// //   }

// //   double _lineEfficiency(String itemCode, int line) {
// //     final item = _item(itemCode);
// //     if (item == null) return 0;
// //     return line == 1
// //         ? (_line1EffEdits[itemCode] ?? _n(item['line1_efficiency_pct']))
// //         : (_line2EffEdits[itemCode] ?? _n(item['line2_efficiency_pct']));
// //   }

// //   double _effectiveCapacity(Map<String, dynamic> item) {
// //     final code = '${item['item_code']}';
// //     return _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100 +
// //         _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// //   }

// //   int _minutesForDate(DateTime date) {
// //     final key = _iso(date);
// //     // A date-specific record can mark a day as non-working. Working-day
// //     // duration itself is controlled by the manually entered daily hours.
// //     for (final row in _dailyShifts) {
// //       if ('${row['work_date']}'.substring(0, 10) == key &&
// //           row['is_working_day'] != true) return 0;
// //     }
// //     final weekday = date.weekday % 7; // Sunday=0, Friday=5
// //     for (final row in _weekdayShifts) {
// //       if (_n(row['weekday']).toInt() == weekday &&
// //           row['is_working_day'] != true) return 0;
// //     }
// //     return (_dailyOperatingHours * 60).round();
// //   }

// //   int _timeMinutes(String value) {
// //     final parts = value.split(':');
// //     if (parts.length < 2) return 0;
// //     return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
// //   }

// //   DateTime _nextWorkDate(DateTime date) {
// //     var next = date.add(const Duration(days: 1));
// //     var guard = 0;
// //     while (_minutesForDate(next) <= 0 && guard < 370) {
// //       next = next.add(const Duration(days: 1));
// //       guard++;
// //     }
// //     return next;
// //   }

// //   // ======================================================================
// //   //  محرك الجدولة المحسّن — كله داخل هذا الـ State (بدون أي كلاس خارجي)
// //   //
// //   //  المرحلة 1 (قواعد يومية ذكية):
// //   //   • الصنف الأول = الأقرب موعد شحن، وعند التساوي يُفضَّل استمرار آخر صنف.
// //   //   • الصنف الثاني لا يُختار إلا إذا كان عاجلاً أو مكسبه ≥ ضعف وقت التغيير.
// //   //   • ملء الهادر: لو بقي وقت يُقدَّم إنتاج أوردرات من نفس الصنف الجاري
// //   //     (بدون تغيير صنف) بحد أقصى سعة الهنجر وعدد أيام تقديم محدد.
// //   //   • فحص التأخير: كل مقطع يُقارن بموعد شحنه، والتأخير يظهر في التنبيه.
// //   //   • الأيام تُبنى بـ DateTime(y, m, d+1) لتجنّب خطأ التوقيت الصيفي.
// //   //
// //   //  المرحلة 2 (بحث محلي):
// //   //   • بعد بناء الخطة الجشعة، تُجرَّب بدائل (الصنف الأول/الثاني) لكل يوم،
// //   //     وتُحتفظ النسخة الأفضل حسب الدرجة:
// //   //       درجة = تأخير + غير مجدول + تقديم زائد + هادر داخلي + دقائق تغيير.
// //   //
// //   //  المرحلة 3 (حل رياضي MILP) تحتاج Solver خارجي، لذلك غير مضمّنة هنا؛
// //   //  البحث المحلي أعلاه هو البديل الذي يعمل داخل التطبيق.
// //   // ======================================================================
// //   double _hangarCapacityRaw = 0; // طن خام — 0 تعني بدون حد
// //   double _planLateRaw = 0; // خام مجدول بعد موعد الجاهزية (قبل الشحن بهامش الأمان)
// //   double _planTrueLateRaw = 0; // خام مجدول بعد تاريخ الشحن نفسه
// //   String _planSummary = ''; // ملخص التحسين لآخر خطة مقترحة
// //   // تفاصيل التأخيرات لآخر خطة مقترحة: إنتاج يوم الشحن / بعد الشحن.
// //   List<Map<String, dynamic>> _planDelays = [];

// //   double _delayRaw(String kind) => _planDelays
// //       .where((d) => d['kind'] == kind)
// //       .fold<double>(0, (sum, d) => sum + _n(d['raw']));

// //   int _delayOrdersCount(String kind) => _planDelays
// //       .where((d) => d['kind'] == kind)
// //       .map((d) => '${d['serial']}')
// //       .toSet()
// //       .length;

// //   List<Map<String, dynamic>> _makeProposal() {
// //     // ---------------- معاملات الضبط (عدّلها حسب واقع التشغيل) ----------------
// //     const eps = 0.0001;
// //     // لا تغيّر الصنف إلا إذا كان الإنتاج المكتسب ≥ هذا المعامل × وقت التغيير.
// //     const secondItemMinGainFactor = 2.0;
// //     // true = احسب تغيير صنف عند بداية اليوم إن اختلف عن آخر صنف أمس.
// //     const chargeChangeoverAcrossDays = false;
// //     // أقصى تقديم للإنتاج خارج نافذة _forwardPlanningDays (لملء الهادر).
// //     // التخزين المبرّد غير محدود، فلا سقف عملياً (400 = كامل مدى الخطة).
// //     const extraPullAheadDays = 400;
// //     // هامش الأمان: يجب أن ينتهي الإنتاج قبل تاريخ الشحن بهذا العدد من الأيام
// //     // (يُخزَّن في الثلاجات). 1 = يوم كامل احتياطي لمواجهة الأعطال.
// //     const dueOffsetDays = 1;
// //     const searchBudgetMs = 1500;
// //     const maxSearchPasses = 4;
// //     const latePenaltyPerTonDay = 1000.0;
// //     const unplannedPenaltyPerTonDay = 1000.0;
// //     // التأخير عن موعد الشحن الفعلي (وليس عن الهامش فقط) أخطر بكثير.
// //     const trueLatePenaltyPerTonDay = 20000.0;
// //     // الإنتاج المبكر مرغوب (تخزين مبرّد) فلا يُعاقَب عليه.
// //     const earlyPenaltyPerTonDay = 0.0;

// //     _planLateRaw = 0;
// //     _planTrueLateRaw = 0;
// //     _planSummary = '';
// //     _planDelays = [];

// //     final d0 = DateTime(_from.year, _from.month, _from.day);
// //     final lastDate = DateTime(_to.year, _to.month, _to.day);
// //     int dayNum(DateTime d) => DateTime.utc(d.year, d.month, d.day)
// //         .difference(DateTime.utc(d0.year, d0.month, d0.day))
// //         .inDays;

// //     // ---------------- أيام الخطة ----------------
// //     final days = <DateTime>[];
// //     for (var d = d0;
// //         !d.isAfter(lastDate) && days.length < 400;
// //         d = DateTime(d.year, d.month, d.day + 1)) {
// //       days.add(d);
// //     }
// //     if (days.isEmpty) return [];
// //     final dayMinutes = days.map(_minutesForDate).toList();

// //     // ---------------- بناء الوظائف (وظيفة لكل أوردر/صنف) ----------------
// //     final grouped = <String, List<Map<String, dynamic>>>{};
// //     for (final order in _orders) {
// //       if (_gradeCode(order['Class']) != 'G1') continue;
// //       grouped
// //           .putIfAbsent(_canonicalItemCode(order['Items']), () => [])
// //           .add(order);
// //     }

// //     final jCode = <String>[];
// //     final jItem = <Map<String, dynamic>>[];
// //     final jOrders = <List<Map<String, dynamic>>>[];
// //     final jGroups = <Map<String, List<Map<String, dynamic>>>>[];
// //     final jRawNeed = <double>[];
// //     final jRem0 = <double>[];
// //     final jDue = <int>[]; // رقم اليوم (0 = أول يوم في الخطة)
// //     final jKey = <String>[];
// //     final jShip = <DateTime>[]; // تاريخ الشحن الفعلي (للتقرير)
// //     final capacityOf = <String, double>{};

// //     for (final entry in grouped.entries) {
// //       final itemCode = entry.key;
// //       final item = _item(itemCode);
// //       if (item == null) continue;
// //       final capacity = _effectiveCapacity(item);
// //       if (capacity <= 0) continue;

// //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// //       for (final row in entry.value) {
// //         orderGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// //       }

// //       var totalRawNeed = 0.0;
// //       final startIdx = jCode.length;
// //       for (final group in orderGroups.values) {
// //         final rawNeed = _rawNeedForOrder(group);
// //         if (rawNeed <= 0) continue;
// //         totalRawNeed += rawNeed;
// //         final head = group.first;
// //         final shipValue = head['planning_shipping_date'] ?? head['ShippingDate'];
// //         final ship = DateTime.tryParse('$shipValue') ?? lastDate;
// //         jCode.add(itemCode);
// //         jItem.add(item);
// //         jOrders.add(group);
// //         jGroups.add(<String, List<Map<String, dynamic>>>{
// //           _orderGroupKey(head): group,
// //         });
// //         jRawNeed.add(rawNeed);
// //         jRem0.add(rawNeed);
// //         jDue.add(dayNum(ship) - dueOffsetDays);
// //         jKey.add('${head['SubID'] ?? head['Serial'] ?? ''}');
// //         jShip.add(DateTime(ship.year, ship.month, ship.day));
// //       }

// //       // تعديل الخام اليدوي لكل صنف (يُوزَّع نسبياً على أوردرات الصنف).
// //       final adjustedTotal = (_rawEdits[itemCode] ?? totalRawNeed)
// //           .clamp(0, totalRawNeed)
// //           .toDouble();
// //       final factor = totalRawNeed <= 0 ? 0.0 : adjustedTotal / totalRawNeed;
// //       for (var j = startIdx; j < jCode.length; j++) {
// //         jRem0[j] = jRawNeed[j] * factor;
// //       }
// //       capacityOf[itemCode] = capacity;
// //     }
// //     if (jCode.isEmpty) return [];

// //     final jobsByItem = <String, List<int>>{};
// //     for (var j = 0; j < jCode.length; j++) {
// //       jobsByItem.putIfAbsent(jCode[j], () => []).add(j);
// //     }
// //     for (final list in jobsByItem.values) {
// //       list.sort((a, b) {
// //         final c = jDue[a].compareTo(jDue[b]);
// //         return c != 0 ? c : jKey[a].compareTo(jKey[b]);
// //       });
// //     }
// //     final itemCodes = jobsByItem.keys.toList()..sort();
// //     final minDueAll = <String, int>{
// //       for (final c in itemCodes) c: jDue[jobsByItem[c]!.first],
// //     };
// //     // التخزين غير محدود: لا سقف على الخام المقدَّم إنتاجه (سعة الهنجر مُتجاهلة).
// //     const pullCap = double.infinity;

// //     // ====================== المحاكي: يبني خطة كاملة ويقيّمها ======================
// //     // overrides: رقم اليوم -> [الصنف الأول] أو [الأول, الثاني]
// //     // record=false أثناء البحث (أسرع)، وtrue عند بناء الخطة النهائية.
// //     Map<String, dynamic> simulate(Map<int, List<String>> overrides,
// //         {bool record = false}) {
// //       final rem = List<double>.from(jRem0);
// //       final segs = <Map<String, dynamic>>[];
// //       final idleByDay =
// //           List<double>.generate(days.length, (i) => dayMinutes[i].toDouble());
// //       var seq = 1;
// //       var latePen = 0.0;
// //       var lateRaw = 0.0;
// //       var trueLatePen = 0.0;
// //       var trueLateRaw = 0.0;
// //       var earlyPen = 0.0;
// //       var changeoverMin = 0.0;
// //       var firstProdDay = -1;
// //       var lastProdDay = -1;
// //       String? prevLast;
// //       var minutesLeft = 0.0;
// //       String? lastToday;
// //       var producedToday = false;

// //       bool hasDemand(String code, int limit) {
// //         for (final j in jobsByItem[code] ?? const <int>[]) {
// //           if (jDue[j] > limit) break;
// //           if (rem[j] > eps) return true;
// //         }
// //         return false;
// //       }

// //       double demandMinutes(String code, int limit) {
// //         final cap = capacityOf[code] ?? 0;
// //         if (cap <= 0) return 0;
// //         var sum = 0.0;
// //         for (final j in jobsByItem[code] ?? const <int>[]) {
// //           if (jDue[j] > limit) break;
// //           if (rem[j] > eps) sum += rem[j] / cap * 60.0;
// //         }
// //         return sum;
// //       }

// //       int earliestDue(String code, int limit) {
// //         for (final j in jobsByItem[code] ?? const <int>[]) {
// //           if (jDue[j] > limit) break;
// //           if (rem[j] > eps) return jDue[j];
// //         }
// //         return 1 << 30;
// //       }

// //       // أفضلية الوظيفة a على b: أقرب موعد، ثم استمرار آخر صنف، ثم الكود.
// //       bool better(int a, int b) {
// //         if (jDue[a] != jDue[b]) return jDue[a] < jDue[b];
// //         final pa = jCode[a] == prevLast;
// //         final pb = jCode[b] == prevLast;
// //         if (pa != pb) return pa;
// //         final c = jCode[a].compareTo(jCode[b]);
// //         if (c != 0) return c < 0;
// //         return jKey[a].compareTo(jKey[b]) < 0;
// //       }

// //       // يشغّل أوردرات صنف بترتيب الاستحقاق حتى نفاد الوقت/الطلب/السقف.
// //       double runItem(
// //           int di, String code, int limit, int chBefore, double rawCap) {
// //         final cap = capacityOf[code] ?? 0;
// //         if (cap <= 0) return 0;
// //         var produced = 0.0;
// //         var firstSeg = true;
// //         for (final j in jobsByItem[code] ?? const <int>[]) {
// //           if (minutesLeft <= eps || produced >= rawCap - eps) break;
// //           if (jDue[j] > limit) break;
// //           if (rem[j] <= eps) continue;
// //           final availRaw = cap * minutesLeft / 60.0;
// //           var seg = rem[j] < availRaw ? rem[j] : availRaw;
// //           if (seg > rawCap - produced) seg = rawCap - produced;
// //           if (seg <= eps) continue;
// //           final hours = seg / cap;

// //           final lateDays = di - jDue[j];
// //           final shipLate = di - (jDue[j] + dueOffsetDays);
// //           if (shipLate > 0) {
// //             trueLatePen += seg * shipLate;
// //             trueLateRaw += seg;
// //           }
// //           if (lateDays > 0) {
// //             latePen += seg * lateDays;
// //             lateRaw += seg;
// //           } else {
// //             final ahead = -lateDays - _forwardPlanningDays;
// //             if (ahead > 0) earlyPen += seg * ahead;
// //           }

// //           if (record) {
// //             segs.add({
// //               'date': _iso(days[di]),
// //               'sequence': seq++,
// //               'item': jItem[j],
// //               'item_code': code,
// //               'orders': jOrders[j],
// //               'order_groups': jGroups[j],
// //               'raw_need': jRawNeed[j],
// //               'raw': seg,
// //               'hours': hours,
// //               'capacity': cap,
// //               'shortage': 0.0,
// //               'changeover_before_minutes': firstSeg ? chBefore : 0,
// //               'due_day_offset': lateDays, // موجب = متأخر
// //               'ship_date': _iso(jShip[j]),
// //               // 0 = إنتاج يوم الشحن، موجب = إنتاج بعد الشحن، سالب = قبل الشحن
// //               'days_vs_ship': di - (jDue[j] + dueOffsetDays),
// //             });
// //           }
// //           rem[j] -= seg;
// //           if (rem[j] < eps) rem[j] = 0;
// //           minutesLeft -= hours * 60.0;
// //           if (minutesLeft < eps) minutesLeft = 0;
// //           produced += seg;
// //           firstSeg = false;
// //           lastToday = code;
// //           producedToday = true;
// //         }
// //         return produced;
// //       }

// //       for (var di = 0; di < days.length; di++) {
// //         if (dayMinutes[di] <= 0) continue;
// //         minutesLeft = dayMinutes[di].toDouble();
// //         lastToday = null;
// //         producedToday = false;
// //         final windowIdx = di + _forwardPlanningDays;
// //         final pullIdx = windowIdx + extraPullAheadDays;

// //         // ---- اختيار الصنف الأول ----
// //         String? first;
// //         String? overrideSecond;
// //         var usedOverride = false;
// //         final ov = overrides[di];
// //         if (ov != null && ov.isNotEmpty && hasDemand(ov[0], pullIdx)) {
// //           first = ov[0];
// //           overrideSecond = ov.length > 1 && ov[1] != ov[0] ? ov[1] : null;
// //           usedOverride = true;
// //         }
// //         if (first == null) {
// //           var bestJob = -1;
// //           for (final limit in [windowIdx, pullIdx]) {
// //             for (var j = 0; j < jCode.length; j++) {
// //               if (rem[j] <= eps || jDue[j] > limit) continue;
// //               if (bestJob < 0 || better(j, bestJob)) bestJob = j;
// //             }
// //             if (bestJob >= 0) break;
// //           }
// //           if (bestJob < 0) continue; // لا طلب متاح اليوم
// //           first = jCode[bestJob];
// //         }

// //         // ---- (1) الصنف الأول ----
// //         var startCh = 0;
// //         if (chargeChangeoverAcrossDays &&
// //             prevLast != null &&
// //             prevLast != first &&
// //             minutesLeft > _changeover + eps) {
// //           startCh = _changeover;
// //           minutesLeft -= startCh;
// //           changeoverMin += startCh;
// //         }
// //         final inWindow = hasDemand(first, windowIdx);
// //         runItem(di, first, inWindow ? windowIdx : pullIdx, startCh,
// //             inWindow ? double.infinity : pullCap);

// //         // ---- (2) الصنف الثاني (واحد فقط، وبعد تغيير واحد) ----
// //         if (minutesLeft > eps && lastToday != null) {
// //           final running = lastToday!;
// //           final usable = minutesLeft - _changeover;
// //           String? sec;
// //           var secLimit = windowIdx;
// //           if (usedOverride) {
// //             if (overrideSecond != null && overrideSecond != running) {
// //               if (hasDemand(overrideSecond, windowIdx)) {
// //                 sec = overrideSecond;
// //               } else if (hasDemand(overrideSecond, pullIdx)) {
// //                 sec = overrideSecond;
// //                 secLimit = pullIdx;
// //               }
// //               if (usable <= eps) sec = null;
// //             }
// //           } else if (usable > eps) {
// //             var bDue = 0;
// //             var bGain = 0.0;
// //             for (final c in itemCodes) {
// //               if (c == running || !hasDemand(c, windowIdx)) continue;
// //               final dem = demandMinutes(c, windowIdx);
// //               final gain = dem < usable ? dem : usable;
// //               final due = earliestDue(c, windowIdx);
// //               final ok =
// //                   due <= di || gain >= secondItemMinGainFactor * _changeover;
// //               if (!ok) continue;
// //               if (sec == null ||
// //                   due < bDue ||
// //                   (due == bDue && gain > bGain + eps)) {
// //                 sec = c;
// //                 bDue = due;
// //                 bGain = gain;
// //               }
// //             }
// //           }
// //           if (sec != null) {
// //             minutesLeft -= _changeover;
// //             changeoverMin += _changeover;
// //             runItem(di, sec, secLimit, _changeover,
// //                 secLimit == windowIdx ? double.infinity : pullCap);
// //           }
// //         }

// //         // ---- (3) ملء الهادر بتقديم أوردرات من نفس الصنف الجاري ----
// //         if (minutesLeft > eps && lastToday != null) {
// //           runItem(di, lastToday!, pullIdx, 0, pullCap);
// //         }

// //         if (producedToday) {
// //           idleByDay[di] = minutesLeft;
// //           if (firstProdDay < 0) firstProdDay = di;
// //           lastProdDay = di;
// //           prevLast = lastToday;
// //         }
// //       }

// //       // ---- التقييم ----
// //       var idleMin = 0.0; // الهادر الداخلي فقط (بين أول وآخر يوم إنتاج)
// //       if (firstProdDay >= 0) {
// //         for (var d = firstProdDay; d <= lastProdDay; d++) {
// //           if (dayMinutes[d] > 0) idleMin += idleByDay[d];
// //         }
// //       }
// //       var unplannedRaw = 0.0;
// //       var unplannedPen = 0.0;
// //       for (var j = 0; j < rem.length; j++) {
// //         if (rem[j] > eps) {
// //           unplannedRaw += rem[j];
// //           final dl = days.length - jDue[j];
// //           unplannedPen += rem[j] * (dl < 1 ? 1 : dl);
// //         }
// //       }
// //       final score = trueLatePen * trueLatePenaltyPerTonDay +
// //           latePen * latePenaltyPerTonDay +
// //           unplannedPen * unplannedPenaltyPerTonDay +
// //           earlyPen * earlyPenaltyPerTonDay +
// //           idleMin +
// //           changeoverMin;
// //       return <String, dynamic>{
// //         'score': score,
// //         'segs': segs,
// //         'lateRaw': lateRaw,
// //         'trueLateRaw': trueLateRaw,
// //         'unplannedRaw': unplannedRaw,
// //         'idleMin': idleMin,
// //         'changeoverMin': changeoverMin,
// //       };
// //     }

// //     // ====================== البحث المحلي ======================
// //     final baseline = simulate(<int, List<String>>{});
// //     var best = baseline;
// //     var bestOv = <int, List<String>>{};
// //     final sw = Stopwatch()..start();
// //     // جولات: تحسين يوم-يوم، ثم تحسين يومين متجاورين معاً للخروج من الحلول العالقة.
// //     for (var round = 0; round < 3; round++) {
// //     var improved = true;
// //     var pass = 0;
// //     while (improved &&
// //         pass < maxSearchPasses &&
// //         sw.elapsedMilliseconds < searchBudgetMs) {
// //       improved = false;
// //       pass++;
// //       for (var di = 0; di < days.length; di++) {
// //         if (dayMinutes[di] <= 0) continue;
// //         if (sw.elapsedMilliseconds >= searchBudgetMs) break;
// //         final limit = di + _forwardPlanningDays + extraPullAheadDays;
// //         final relevant = itemCodes.where((c) => minDueAll[c]! <= limit).toList()
// //           ..sort((a, b) => minDueAll[a]!.compareTo(minDueAll[b]!));
// //         final top = relevant.length > 8 ? relevant.sublist(0, 8) : relevant;
// //         final alts = <List<String>?>[null];
// //         for (final a in top) {
// //           alts.add([a]);
// //           for (final b in top) {
// //             if (b != a) alts.add([a, b]);
// //           }
// //         }
// //         for (final alt in alts) {
// //           final trial = Map<int, List<String>>.from(bestOv);
// //           if (alt == null) {
// //             if (!trial.containsKey(di)) continue;
// //             trial.remove(di);
// //           } else {
// //             trial[di] = alt;
// //           }
// //           final r = simulate(trial);
// //           if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
// //             best = r;
// //             bestOv = trial;
// //             improved = true;
// //           }
// //         }
// //       }
// //     }

// //     // ---- مرحلة الأزواج: تغيير يومين متجاورين في آن واحد ----
// //     // بعض التحسينات (مثل نقل صنف من يوم ليوم) لا تظهر إلا بتغيير يومين معاً.
// //     List<List<String>?> altsFor(int di, int k) {
// //       final lim = di + _forwardPlanningDays + extraPullAheadDays;
// //       final rel = itemCodes.where((c) => minDueAll[c]! <= lim).toList()
// //         ..sort((a, b) => minDueAll[a]!.compareTo(minDueAll[b]!));
// //       final top = rel.length > k ? rel.sublist(0, k) : rel;
// //       final out = <List<String>?>[null];
// //       for (final a in top) {
// //         out.add([a]);
// //         for (final b in top) {
// //           if (b != a) out.add([a, b]);
// //         }
// //       }
// //       return out;
// //     }

// //     var pairImproved = false;
// //     for (var di = 0; di < days.length; di++) {
// //       if (sw.elapsedMilliseconds >= searchBudgetMs) break;
// //       if (dayMinutes[di] <= 0) continue;
// //       var dj = di + 1;
// //       while (dj < days.length && dayMinutes[dj] <= 0) {
// //         dj++;
// //       }
// //       if (dj >= days.length) break;
// //       final altsA = altsFor(di, 6);
// //       final altsB = altsFor(dj, 6);
// //       for (final a in altsA) {
// //         if (sw.elapsedMilliseconds >= searchBudgetMs) break;
// //         for (final b in altsB) {
// //           final trial = Map<int, List<String>>.from(bestOv);
// //           if (a == null) {
// //             trial.remove(di);
// //           } else {
// //             trial[di] = a;
// //           }
// //           if (b == null) {
// //             trial.remove(dj);
// //           } else {
// //             trial[dj] = b;
// //           }
// //           final r = simulate(trial);
// //           if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
// //             best = r;
// //             bestOv = trial;
// //             pairImproved = true;
// //           }
// //         }
// //       }
// //     }
// //     if (!pairImproved) break;
// //     }

// //     // ====================== الخطة النهائية ======================
// //     final finalRes = simulate(bestOv, record: true);
// //     _planLateRaw = finalRes['lateRaw'] as double;
// //     _planTrueLateRaw = finalRes['trueLateRaw'] as double;

// //     // تفاصيل التأخيرات: لكل (أوردر، صنف، يوم إنتاج) وقع في/بعد يوم الشحن.
// //     final delayAgg = <String, Map<String, dynamic>>{};
// //     for (final seg in (finalRes['segs'] as List<Map<String, dynamic>>)) {
// //       final dv = seg['days_vs_ship'] as int;
// //       if (dv < 0) continue;
// //       final head = (seg['orders'] as List<Map<String, dynamic>>).first;
// //       final serial = '${head['Serial'] ?? head['SubID'] ?? ''}';
// //       final code = '${seg['item_code']}';
// //       final key = '$serial|$code|${seg['date']}';
// //       final row = delayAgg.putIfAbsent(
// //         key,
// //         () => <String, dynamic>{
// //           'serial': serial,
// //           'customer': '${head['CustomerName'] ?? ''}',
// //           'item': '${(seg['item'] as Map<String, dynamic>)['item_name'] ?? code}',
// //           'ship_date': seg['ship_date'],
// //           'work_date': seg['date'],
// //           'days_vs_ship': dv,
// //           'kind': dv == 0 ? 'on_ship_day' : 'after_ship',
// //           'raw': 0.0,
// //           'g1': 0.0,
// //         },
// //       );
// //       row['raw'] = _n(row['raw']) + _n(seg['raw']);
// //       row['g1'] = _n(row['g1']) + _n(seg['raw']) * _gradePct(code, 'G1') / 100;
// //     }
// //     _planDelays = delayAgg.values.toList()
// //       ..sort((a, b) {
// //         final k = '${a['kind']}'.compareTo('${b['kind']}'); // after_ship أولاً
// //         if (k != 0) return k;
// //         final sd = '${a['ship_date']}'.compareTo('${b['ship_date']}');
// //         if (sd != 0) return sd;
// //         final wd = '${a['work_date']}'.compareTo('${b['work_date']}');
// //         if (wd != 0) return wd;
// //         return '${a['serial']}'.compareTo('${b['serial']}');
// //       });
// //     String hrs(double minutes) => (minutes / 60.0).toStringAsFixed(1);
// //     final wasteBefore =
// //         (baseline['idleMin'] as double) + (baseline['changeoverMin'] as double);
// //     final wasteAfter = (finalRes['idleMin'] as double) +
// //         (finalRes['changeoverMin'] as double);
// //     _planSummary = 'الهادر + تغيير الصنف: ${hrs(wasteAfter)} ساعة '
// //         '(قبل البحث المحلي: ${hrs(wasteBefore)} ساعة)';
// //     return finalRes['segs'] as List<Map<String, dynamic>>;
// //   }

// //   double _selectedRawDemand() {
// //     final groups = <String, List<Map<String, dynamic>>>{};
// //     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
// //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// //     }
// //     return groups.values.fold<double>(0, (sum, group) => sum + _rawNeedForOrder(group));
// //   }

// //   Future<void> _createPlan() async {
// //     _orders = _selectedRows();
// //     if (_orders.isEmpty) {
// //       _toast('لا توجد أوردرات مقبولة في الفترة المحددة.');
// //       return;
// //     }
// //     final issues = <String, int>{};
// //     final grade1Orders =
// //         _orders.where((o) => _gradeCode(o['Class']) == 'G1').toList();
// //     if (grade1Orders.isEmpty) {
// //       _toast('لا توجد أوردرات للدرجة الأولى G1 في الفترة المحددة.');
// //       return;
// //     }
// //     // عدد البالتات يُحسب لكل مجموعة (أوردر+صنف) بأقصى قيمة بين صفوفها، تماماً
// //     // كما يفعل جدول الأوردرات والحساب، فلا يُفحص كل صف منفرداً.
// //     final palletGroups = <String, List<Map<String, dynamic>>>{};
// //     for (final o in grade1Orders) {
// //       palletGroups.putIfAbsent(_orderGroupKey(o), () => []).add(o);
// //     }
// //     for (final o in grade1Orders) {
// //       final code = _canonicalItemCode(o['Items']);
// //       if (_item(code) == null) {
// //         issues['الصنف غير معرف: $code'] =
// //             (issues['الصنف غير معرف: $code'] ?? 0) + 1;
// //       } else if (_effectiveCapacity(_item(code)!) <= 0) {
// //         issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] =
// //             (issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] ?? 0) + 1;
// //       } else if (_gradePct(code, 'G1') <= 0) {
// //         issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] =
// //             (issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] ??
// //                     0) +
// //                 1;
// //       } else if (_n(_item(code)?['pallet_weight_kg']) <= 0) {
// //         final msg = 'وزن البالتة غير معرّف للصنف $code';
// //         issues[msg] = (issues[msg] ?? 0) + 1;
// //       } else {
// //         final group = palletGroups[_orderGroupKey(o)] ?? [o];
// //         if (_groupPallets(group) <= 0) {
// //           final isPlan = group.every((r) => _orderStatus(r) == 'خطة');
// //           final msg =
// //               'عدد البالتات = 0 للأوردر ${o['Serial'] ?? o['SubID']} (${o['Items']}) — الحقل المستخدم: ${isPlan ? 'PalletsCount' : 'balance'}';
// //           issues[msg] = (issues[msg] ?? 0) + 1;
// //         }
// //       }
// //     }
// //     if (issues.isNotEmpty) {
// //       final details =
// //           issues.entries.map((e) => '• ${e.key}: ${e.value} صف').join('\n');
// //       await showDialog<void>(
// //         context: context,
// //         builder: (ctx) => AlertDialog(
// //           title: const Text('لا يمكن إنشاء الخطة — بيانات ناقصة'),
// //           content: SingleChildScrollView(child: Text(details)),
// //           actions: [
// //             TextButton(
// //                 onPressed: () => Navigator.pop(ctx),
// //                 child: const Text('إغلاق')),
// //           ],
// //         ),
// //       );
// //       return;
// //     }

// //     final proposal = _makeProposal();
// //     if (mounted) setState(() {});
// //     if (proposal.isEmpty) {
// //       _toast('لا توجد طاقة معرفة أو كميات قابلة للتخطيط.');
// //       return;
// //     }

// //     final requiredRaw = _selectedRawDemand();
// //     final plannedRaw = proposal.fold<double>(0, (sum, s) => sum + _n(s['raw']));
// //     final unplannedRaw = (requiredRaw - plannedRaw).clamp(0, double.infinity);
// //     if (unplannedRaw > 0.05 || _planLateRaw > 0.05) {
// //       final proceed = await showDialog<bool>(
// //         context: context,
// //         builder: (ctx) => AlertDialog(
// //           title: const Text('تنبيه على الخطة المقترحة'),
// //           content: Text(
// //             'الخام المطلوب: ${_fmt(requiredRaw)} طن\n'
// //             'الخام المجدول: ${_fmt(plannedRaw)} طن\n'
// //             'الخام غير المجدول: ${_fmt(unplannedRaw)} طن\n'
// //             'إنتاج يوم الشحن: ${_delayOrdersCount('on_ship_day')} أوردر • ${_fmt(_delayRaw('on_ship_day'))} طن\n'
// //             'إنتاج بعد الشحن: ${_delayOrdersCount('after_ship')} أوردر • ${_fmt(_delayRaw('after_ship'))} طن\n\n'
// //             '$_planSummary\n\n'
// //             'قد يكون السبب محدودية ساعات التشغيل أو الطاقة أو مدة تغيير الأصناف أو عدد أيام الخطة. هل تريد حفظ الخطة المتاحة؟'),
// //           actions: [
// //             if (_planDelays.isNotEmpty)
// //               TextButton(
// //                 onPressed: () {
// //                   Navigator.pop(ctx, false);
// //                   setState(() {});
// //                   _tabs.animateTo(5);
// //                 },
// //                 child: const Text('تفاصيل التأخير'),
// //               ),
// //             TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('مراجعة الخطة')),
// //             FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ الخطة المتاحة')),
// //           ],
// //         ),
// //       );
// //       if (proceed != true) return;
// //     }

// //     setState(() => _saving = true);
// //     try {
// //       final p = await db
// //           .from('citrus_plans')
// //           .insert({
// //             'plan_name': _planName.text.trim().isEmpty
// //                 ? 'خطة تشغيل'
// //                 : _planName.text.trim(),
// //             'date_from': _iso(_from),
// //             'date_to': _iso(_to),
// //             'status': 'proposed',
// //             'planning_mode': 'shipping_date',
// //           })
// //           .select()
// //           .single();
// //       final planId = p['plan_id'];

// //       // ---- قراءة الإعدادات بالتوازي (3 طلبات في رحلة واحدة) ----
// //       final fetched = await Future.wait([
// //         db
// //             .from('citrus_planning_settings')
// //             .select()
// //             .eq('setting_id', true)
// //             .single(),
// //         db.from('citrus_weekday_shifts').select(),
// //         db
// //             .from('citrus_daily_shifts')
// //             .select()
// //             .gte('work_date', _iso(_from))
// //             .lte('work_date', _iso(_to)),
// //       ] as Iterable<Future>);
// //       final settings = fetched[0] as Map<String, dynamic>;
// //       final weekdays = fetched[1];
// //       final daily = fetched[2];
// //       await db.from('citrus_plan_settings_snapshot').insert({
// //         'plan_id': planId,
// //         'changeover_minutes': settings['changeover_minutes'],
// //         'pick_lead_days': settings['pick_lead_days'],
// //         'forward_planning_days': _forwardPlanningDays,
// //         'daily_operating_hours':
// //             settings['daily_operating_hours'] ?? _dailyOperatingHours,
// //         'hangar_capacity_raw_tons': settings['hangar_capacity_raw_tons'],
// //         'weekday_shifts': weekdays,
// //         'daily_shifts': daily,
// //       });

// //       // ---- حفظ مجمّع ----
// //       // كل طلب إلى قاعدة البيانات = رحلة شبكة كاملة. الحفظ المتتالي صفاً صفاً
// //       // (مقطع + خطّان + تخصيص لكل مقطع) كان يعني مئات الرحلات، لذلك تُجمَّع
// //       // الصفوف وتُرسل في دفعات من 200 صف.
// //       Future<void> insertChunks(
// //           String table, List<Map<String, dynamic>> rows) async {
// //         for (var i = 0; i < rows.length; i += 200) {
// //           final end = i + 200 > rows.length ? rows.length : i + 200;
// //           await db.from(table).insert(rows.sublist(i, end));
// //         }
// //       }

// //       final itemRows = <Map<String, dynamic>>[];
// //       for (final item in _items) {
// //         final code = '${item['item_code']}';
// //         final gradeRows = _grades
// //             .where((g) =>
// //                 '${g['item_code']}' == code && '${g['grade_code']}' == 'G1')
// //             .toList();
// //         itemRows.add({
// //           'plan_id': planId,
// //           'item_code': code,
// //           'item_name': item['item_name'],
// //           'line1_raw_tph': item['line1_raw_tph'],
// //           'line2_raw_tph': item['line2_raw_tph'],
// //           'pallet_weight_kg': item['pallet_weight_kg'],
// //           'line1_efficiency_pct': _lineEfficiency(code, 1),
// //           'line2_efficiency_pct': _lineEfficiency(code, 2),
// //           'grade_yields': gradeRows,
// //           'size_yields': <Map<String, dynamic>>[],
// //         });
// //       }
// //       await insertChunks('citrus_plan_item_snapshots', itemRows);

// //       // 1) كل المقاطع دفعة واحدة، ثم نربط segment_id بالترتيب (sequence_no).
// //       final segmentRows = <Map<String, dynamic>>[];
// //       for (final s in proposal) {
// //         final raw = _n(s['raw']);
// //         final code = '${s['item_code']}';
// //         final g1 = _gradePct(code, 'G1');
// //         segmentRows.add({
// //           'plan_id': planId,
// //           'work_date': s['date'],
// //           'sequence_no': s['sequence'],
// //           'item_code': code,
// //           'planned_raw_tons': raw,
// //           'projected_grade1_tons': raw * g1 / 100,
// //           'projected_grade2_tons': 0,
// //           'projected_grade3_tons': 0,
// //           'projected_reject_tons': 0,
// //           'changeover_before_minutes': s['changeover_before_minutes'] ?? 0,
// //         });
// //       }
// //       final segmentIdBySeq = <String, dynamic>{};
// //       for (var i = 0; i < segmentRows.length; i += 200) {
// //         final end = i + 200 > segmentRows.length ? segmentRows.length : i + 200;
// //         final inserted =
// //             await db.from('citrus_plan_segments').insert(segmentRows.sublist(i, end)).select();
// //         for (final r in List<Map<String, dynamic>>.from(inserted as List)) {
// //           segmentIdBySeq['${r['sequence_no']}'] = r['segment_id'];
// //         }
// //       }

// //       // 2) خطوط المقاطع + 3) تخصيصات الأوردرات: تُبنى في الذاكرة ثم تُرسل دفعات.
// //       final lineRows = <Map<String, dynamic>>[];
// //       final allocationRows = <Map<String, dynamic>>[];
// //       for (final s in proposal) {
// //         final item = s['item'] as Map<String, dynamic>;
// //         final raw = _n(s['raw']);
// //         final code = '${s['item_code']}';
// //         final g1 = _gradePct(code, 'G1');
// //         final sid = segmentIdBySeq['${s['sequence']}'];
// //         if (sid == null) {
// //           throw Exception('تعذر ربط المقطع رقم ${s['sequence']} بعد الحفظ');
// //         }
// //         final r1 = _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100;
// //         final r2 = _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// //         final total = r1 + r2;
// //         lineRows.addAll([
// //           {
// //             'segment_id': sid,
// //             'line_no': 1,
// //             'is_running': r1 > 0,
// //             'raw_tph': item['line1_raw_tph'],
// //             'efficiency_pct': _lineEfficiency(code, 1),
// //             'planned_raw_tons': total == 0 ? 0 : raw * r1 / total
// //           },
// //           {
// //             'segment_id': sid,
// //             'line_no': 2,
// //             'is_running': r2 > 0,
// //             'raw_tph': item['line2_raw_tph'],
// //             'efficiency_pct': _lineEfficiency(code, 2),
// //             'planned_raw_tons': total == 0 ? 0 : raw * r2 / total
// //           },
// //         ]);

// //         final groups =
// //             s['order_groups'] as Map<String, List<Map<String, dynamic>>>;
// //         final segmentShare =
// //             _n(s['raw_need']) <= 0 ? 0.0 : raw / _n(s['raw_need']);
// //         for (final group in groups.values) {
// //           if (group.isEmpty) continue;
// //           final o = group.first;
// //           final pallets = _groupPallets(group);
// //           final product = _orderGroupProductTons(group);
// //           final allocatedProduct = product * segmentShare;
// //           final allocatedRaw = g1 <= 0 ? 0.0 : allocatedProduct / (g1 / 100);
// //           allocationRows.add({
// //             'segment_id': sid,
// //             'source_sub_id': o['SubID'],
// //             'source_serial': o['Serial'],
// //             'customer_name': o['CustomerName'],
// //             'shipping_date': (o['planning_shipping_date'] ?? o['ShippingDate']) == null
// //                 ? null
// //                 : '${o['planning_shipping_date'] ?? o['ShippingDate']}'.substring(0, 10),
// //             'item_code': code,
// //             'grade_code': 'G1',
// //             'pack_code': null,
// //             'size_code': null,
// //             'required_pallets': pallets * segmentShare,
// //             'required_product_tons': allocatedProduct,
// //             'allocated_product_tons': allocatedProduct,
// //             'allocated_raw_tons': allocatedRaw,
// //             'priority': 2,
// //             'source_snapshot': {
// //               'rows': group,
// //               'pallets': pallets,
// //               'pallet_weight_kg': _n(item['pallet_weight_kg'])
// //             },
// //           });
// //         }
// //       }
// //       await insertChunks('citrus_plan_segment_lines', lineRows);
// //       await insertChunks('citrus_plan_order_allocations', allocationRows);
// //       await _load();
// //       await _loadPlanDetails('$planId', openPreview: true);
// //       _toast('تم إنشاء الخطة وحفظ تفاصيلها والأوردرات المختارة.\n$_planSummary');
// //     } catch (e) {
// //       _toast('حدث خطأ أثناء إنشاء الخطة: $e');
// //     } finally {
// //       if (mounted) setState(() => _saving = false);
// //     }
// //   }

// //   Future<void> _approve(String id) async {
// //     try {
// //       await db.rpc('citrus_approve_plan', params: {'p_plan_id': id});
// //       await _load();
// //       _toast('تم اعتماد الخطة.');
// //     } catch (e) {
// //       _toast('تعذر اعتماد الخطة: $e');
// //     }
// //   }

// //   Future<double?> _numberDialog(String title, String value) async {
// //     final c = TextEditingController(text: value);
// //     return showDialog<double>(
// //       context: context,
// //       builder: (ctx) => AlertDialog(
// //         title: Text(title),
// //         content: TextField(
// //             controller: c,
// //             keyboardType: const TextInputType.numberWithOptions(decimal: true),
// //             decoration: const InputDecoration(border: OutlineInputBorder())),
// //         actions: [
// //           TextButton(
// //               onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
// //           FilledButton(
// //               onPressed: () => Navigator.pop(ctx, double.tryParse(c.text)),
// //               child: const Text('حفظ')),
// //         ],
// //       ),
// //     );
// //   }

// //   Future<void> _editItem(Map<String, dynamic> item) async {
// //     final code = '${item['item_code']}';
// //     final c1 = TextEditingController(text: '${item['line1_raw_tph']}');
// //     final c2 = TextEditingController(text: '${item['line2_raw_tph']}');
// //     final e1 = TextEditingController(text: '${item['line1_efficiency_pct']}');
// //     final e2 = TextEditingController(text: '${item['line2_efficiency_pct']}');
// //     final palletWeight =
// //         TextEditingController(text: '${item['pallet_weight_kg'] ?? 0}');
// //     final ok = await showDialog<bool>(
// //       context: context,
// //       builder: (ctx) => AlertDialog(
// //         title: Text('طاقة ${item['item_name']} — طن خام/ساعة'),
// //         content: SingleChildScrollView(
// //             child: Column(mainAxisSize: MainAxisSize.min, children: [
// //           TextField(
// //               controller: c1,
// //               keyboardType: TextInputType.number,
// //               decoration: const InputDecoration(labelText: 'طاقة الخط الأول')),
// //           TextField(
// //               controller: e1,
// //               keyboardType: TextInputType.number,
// //               decoration:
// //                   const InputDecoration(labelText: 'كفاءة الخط الأول %')),
// //           TextField(
// //               controller: c2,
// //               keyboardType: TextInputType.number,
// //               decoration: const InputDecoration(labelText: 'طاقة الخط الثاني')),
// //           TextField(
// //               controller: e2,
// //               keyboardType: TextInputType.number,
// //               decoration:
// //                   const InputDecoration(labelText: 'كفاءة الخط الثاني %')),
// //           TextField(
// //               controller: palletWeight,
// //               keyboardType:
// //                   const TextInputType.numberWithOptions(decimal: true),
// //               decoration:
// //                   const InputDecoration(labelText: 'وزن البالتة بالكيلو جرام')),
// //         ])),
// //         actions: [
// //           TextButton(
// //               onPressed: () => Navigator.pop(ctx, false),
// //               child: const Text('إلغاء')),
// //           FilledButton(
// //               onPressed: () => Navigator.pop(ctx, true),
// //               child: const Text('حفظ')),
// //         ],
// //       ),
// //     );
// //     if (ok != true) return;
// //     try {
// //       if (double.tryParse(palletWeight.text) == null ||
// //           double.parse(palletWeight.text) <= 0) {
// //         _toast('يجب إدخال وزن بالتة أكبر من صفر.');
// //         return;
// //       }
// //       await db.from('citrus_item_capacity').update({
// //         'line1_raw_tph': double.parse(c1.text),
// //         'line1_efficiency_pct': double.parse(e1.text),
// //         'line2_raw_tph': double.parse(c2.text),
// //         'line2_efficiency_pct': double.parse(e2.text),
// //         'pallet_weight_kg': double.parse(palletWeight.text),
// //       }).eq('item_code', code);
// //       await _load();
// //     } catch (e) {
// //       _toast('تعذر حفظ الطاقة: $e');
// //     }
// //   }

// //   Future<void> _editGrade1Yield(Map<String, dynamic> item) async {
// //     final code = '${item['item_code']}';
// //     final current = _gradePct(code, 'G1');
// //     final value = await _numberDialog(
// //       'نسبة الدرجة الأولى للصنف ${item['item_name']} (%)',
// //       current.toString(),
// //     );
// //     if (value == null) return;
// //     if (value <= 0 || value > 100) {
// //       _toast('يجب أن تكون نسبة الدرجة الأولى أكبر من صفر ولا تتجاوز 100%.');
// //       return;
// //     }
// //     try {
// //       await db.from('citrus_item_grade_yields').upsert({
// //         'item_code': code,
// //         'grade_code': 'G1',
// //         'grade_name': 'الدرجة الأولى',
// //         'yield_pct': value,
// //       }, onConflict: 'item_code,grade_code');
// //       await _load();
// //     } catch (e) {
// //       _toast('تعذر حفظ نسبة الدرجة الأولى: $e');
// //     }
// //   }

// //   Future<void> _datePick(bool isFrom) async {
// //     final picked = await showDatePicker(
// //         context: context,
// //         initialDate: isFrom ? _from : _to,
// //         firstDate: DateTime(2020),
// //         lastDate: DateTime(2035));
// //     if (picked == null) return;
// //     setState(() {
// //       if (isFrom) {
// //         _from = picked;
// //         if (_to.isBefore(_from)) _to = _from;
// //       } else {
// //         _to = picked;
// //         if (_to.isBefore(_from)) _from = _to;
// //       }
// //     });
// //     await _load();
// //   }

// //   Future<void> _copyTableToExcel(String title, List<String> headers,
// //       List<List<String>> rows, List<String> totals) async {
// //     final buffer = StringBuffer();
// //     buffer.writeln(title);
// //     buffer.writeln(headers.join('\t'));
// //     for (final row in rows) {
// //       buffer.writeln(row.join('\t'));
// //     }
// //     buffer.writeln(totals.join('\t'));
// //     await Clipboard.setData(ClipboardData(text: buffer.toString()));
// //     _toast('تم نسخ الجدول مع الإجمالي. يمكنك لصقه مباشرة في Excel.');
// //   }

// //   Widget _tableToolbar(String title, VoidCallback onCopy) {
// //     return Padding(
// //       padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
// //       child: Row(children: [
// //         Expanded(
// //             child: Text(title,
// //                 style: const TextStyle(
// //                     fontSize: 14, fontWeight: FontWeight.bold))),
// //         OutlinedButton.icon(
// //           onPressed: onCopy,
// //           icon: const Icon(Icons.copy, size: 15),
// //           label: const Text('Excel', style: TextStyle(fontSize: 11)),
// //           style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 8), visualDensity: VisualDensity.compact),
// //         ),
// //       ]),
// //     );
// //   }

// //   Widget _totalCell(String text, {bool numeric = false}) => Padding(
// //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
// //         child: Text(text,
// //             textAlign: numeric ? TextAlign.end : TextAlign.start,
// //             style: const TextStyle(fontWeight: FontWeight.bold)),
// //       );

// //   Future<void> _deletePlan(String id, String name, String status) async {
// //     final confirmed = await showDialog<bool>(
// //       context: context,
// //       builder: (ctx) => AlertDialog(
// //         title: const Text('تأكيد حذف الخطة'),
// //         content: Text(
// //             'هل تريد حذف "$name"؟\\nحالة الخطة: $status\\n\\nسيتم حذف تفاصيل الخطة وتوزيعاتها ونسخ إعداداتها، ولن يتم حذف الأوردرات الأصلية أو الإنتاج الفعلي.'),
// //         actions: [
// //           TextButton(
// //               onPressed: () => Navigator.pop(ctx, false),
// //               child: const Text('إلغاء')),
// //           FilledButton.tonal(
// //               style: FilledButton.styleFrom(foregroundColor: Colors.red),
// //               onPressed: () => Navigator.pop(ctx, true),
// //               child: const Text('حذف نهائي')),
// //         ],
// //       ),
// //     );
// //     if (confirmed != true) return;
// //     try {
// //       await db.rpc('citrus_delete_plan', params: {'p_plan_id': id});
// //       await _load();
// //       _toast('تم حذف الخطة وتفاصيلها التابعة.');
// //     } catch (e) {
// //       _toast('تعذر حذف الخطة: $e\\nتأكد من تنفيذ تحديث SQL المرفق.');
// //     }
// //   }

// //   String _orderSelectionKey(Map<String, dynamic> row) {
// //     final serial = '${row['Serial'] ?? ''}'.trim();
// //     return serial.isNotEmpty ? 'SER:$serial' : 'SUB:${row['SubID'] ?? ''}';
// //   }

// //   List<Map<String, dynamic>> _selectedRows() => _displayOrders
// //       .where((row) => _selectedOrderKeys.contains(_orderSelectionKey(row)))
// //       .toList();

// //   void _toggleOrderSelection(String key, bool selected) {
// //     setState(() {
// //       if (selected) {
// //         _selectedOrderKeys.add(key);
// //       } else {
// //         _selectedOrderKeys.remove(key);
// //       }
// //       _orders = _selectedRows();
// //     });
// //   }

// //   Future<void> _loadPlanDetails(String planId, {bool openPreview = false}) async {
// //     setState(() {
// //       _selectedPlanId = planId;
// //       _planDetailsLoading = true;
// //     });
// //     try {
// //       final rows = await db
// //           .from('citrus_plan_segments')
// //           .select('*, citrus_plan_segment_lines(*), citrus_plan_order_allocations(*)')
// //           .eq('plan_id', planId)
// //           .order('work_date')
// //           .order('sequence_no');
// //       final snapshot = await db
// //           .from('citrus_plan_settings_snapshot')
// //           .select('daily_operating_hours, forward_planning_days')
// //           .eq('plan_id', planId)
// //           .maybeSingle();
// //       if (!mounted) return;
// //       setState(() {
// //         _selectedPlanDailyHours = _n(snapshot?['daily_operating_hours'] ?? _dailyOperatingHours);
// //         _selectedPlanSegments = List<Map<String, dynamic>>.from(rows);
// //         _planDetailsLoading = false;
// //       });
// //       if (openPreview) _tabs.animateTo(4);
// //     } catch (e) {
// //       if (!mounted) return;
// //       setState(() => _planDetailsLoading = false);
// //       _toast('تعذر تحميل تفاصيل الخطة: $e');
// //     }
// //   }

// //   List<Map<String, dynamic>> _filteredOrders() {
// //     return _displayOrders.where((o) {
// //       final status = _orderStatus(o);
// //       final matchesStatus =
// //           _ordersStatusFilter == '__all__' || status == _ordersStatusFilter;
// //       final matchesItem = _ordersItemFilter == '__all__' ||
// //           _canonicalItemCode(o['Items']) == _ordersItemFilter;
// //       return matchesStatus && matchesItem;
// //     }).toList();
// //   }

// //   /// Aggregate Grade 1 demand once per SubID/item group, then roll it up
// //   /// to one visible row per Serial.
// //   Map<String, double> _serialGrade1Totals(
// //       List<Map<String, dynamic>> serialRows) {
// //     final groups = <String, List<Map<String, dynamic>>>{};
// //     for (final row in serialRows) {
// //       if (_gradeCode(row['Class']) != 'G1') continue;
// //       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// //     }

// //     var pallets = 0.0;
// //     var productTons = 0.0;
// //     var rawTons = 0.0;

// //     for (final group in groups.values) {
// //       if (group.isEmpty) continue;
// //       final itemCode = _canonicalItemCode(group.first['Items']);
// //       final groupPallets = _groupPallets(group);
// //       final groupProductTons = _orderGroupProductTons(group);
// //       final yieldPct = _gradePct(itemCode, 'G1');

// //       pallets += groupPallets;
// //       productTons += groupProductTons;
// //       if (yieldPct > 0) rawTons += groupProductTons / (yieldPct / 100);
// //     }

// //     return {
// //       'pallets': pallets,
// //       'product_tons': productTons,
// //       'raw_tons': rawTons,
// //     };
// //   }

// //   List<Map<String, dynamic>> _ordersGroupedBySerial() {
// //     // One visible row per order AND item. Selection remains order-wide, so
// //     // selecting either item row selects the complete customer order.
// //     final grouped = <String, List<Map<String, dynamic>>>{};
// //     for (final row in _filteredOrders()) {
// //       final serial = '${row['Serial'] ?? ''}'.trim();
// //       final orderKey = serial.isEmpty ? 'SUB:${row['SubID'] ?? ''}' : serial;
// //       final itemCode = _canonicalItemCode(row['Items']);
// //       grouped.putIfAbsent('$orderKey|$itemCode', () => []).add(row);
// //     }

// //     return grouped.entries.map((entry) {
// //       final rows = entry.value;
// //       final first = rows.first;
// //       final totals = _serialGrade1Totals(rows);
// //       return <String, dynamic>{
// //         'selection_key': _orderSelectionKey(first),
// //         'selected': _selectedOrderKeys.contains(_orderSelectionKey(first)),
// //         'Serial': first['Serial'] ?? first['SubID'] ?? '',
// //         'CustomerName': first['CustomerName'] ?? '',
// //         'ShippingDate': first['planning_shipping_date'] ?? first['ShippingDate'] ?? '',
// //         'Items': _item(_canonicalItemCode(first['Items']))?['item_name'] ?? first['Items'] ?? '',
// //         'status': _orderStatus(first),
// //         'pallets': totals['pallets']!,
// //         'product_tons': totals['product_tons']!,
// //         'raw_tons': totals['raw_tons']!,
// //       };
// //     }).toList()
// //       ..sort((a, b) {
// //         final serialCompare = '${a['Serial']}'.compareTo('${b['Serial']}');
// //         if (serialCompare != 0) return serialCompare;
// //         return '${a['Items']}'.compareTo('${b['Items']}');
// //       });
// //   }

// //   List<Map<String, dynamic>> _capacityAnalysisRows() {
// //     final grouped = <String, List<Map<String, dynamic>>>{};
// //     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
// //       final code = _canonicalItemCode(row['Items']);
// //       final date = '${row['planning_shipping_date'] ?? row['ShippingDate'] ?? ''}'.substring(0, 10);
// //       grouped.putIfAbsent('$date|$code', () => []).add(row);
// //     }

// //     final demandRows = <Map<String, dynamic>>[];
// //     for (final entry in grouped.entries) {
// //       final rows = entry.value;
// //       if (rows.isEmpty) continue;
// //       final itemCode = _canonicalItemCode(rows.first['Items']);
// //       final item = _item(itemCode);
// //       final capacity = item == null ? 0.0 : _effectiveCapacity(item);
// //       final raw = _rawNeedForOrder(rows);
// //       final date = DateTime.tryParse('${rows.first['planning_shipping_date'] ?? rows.first['ShippingDate']}');
// //       if (date == null || raw <= 0) continue;
// //       final activeLines = item == null ? 0 :
// //           (_n(item['line1_raw_tph']) * _lineEfficiency(itemCode, 1) > 0 ? 1 : 0) +
// //           (_n(item['line2_raw_tph']) * _lineEfficiency(itemCode, 2) > 0 ? 1 : 0);
// //       demandRows.add({
// //         'date': date,
// //         'date_text': _iso(date),
// //         'item_code': itemCode,
// //         'item_name': item?['item_name'] ?? itemCode,
// //         'raw': raw,
// //         'lines': activeLines,
// //         'capacity': capacity,
// //         'hours': capacity <= 0 ? 0.0 : raw / capacity,
// //       });
// //     }

// //     demandRows.sort((a, b) {
// //       final byDate = (a['date'] as DateTime).compareTo(b['date'] as DateTime);
// //       return byDate != 0 ? byDate : '${a['item_code']}'.compareTo('${b['item_code']}');
// //     });

// //     var cumulativeRequired = 0.0;
// //     DateTime? lastDate;
// //     var cumulativeAvailable = 0.0;
// //     for (final row in demandRows) {
// //       cumulativeRequired += _n(row['hours']);
// //       final date = row['date'] as DateTime;
// //       if (lastDate == null || date.isAfter(lastDate)) {
// //         var cursor = lastDate == null
// //             ? DateTime(_from.year, _from.month, _from.day)
// //             : lastDate.add(const Duration(days: 1));
// //         while (!cursor.isAfter(date)) {
// //           if (_minutesForDate(cursor) > 0) cumulativeAvailable += _dailyOperatingHours;
// //           cursor = cursor.add(const Duration(days: 1));
// //         }
// //         lastDate = date;
// //       }
// //       row['cumulative_required'] = cumulativeRequired;
// //       row['cumulative_available'] = cumulativeAvailable;
// //       row['net_available'] = cumulativeAvailable - cumulativeRequired;
// //     }
// //     return demandRows;
// //   }

// //   Widget _capacityAnalysisTab() {
// //     final rows = _capacityAnalysisRows();
// //     final totalRaw = rows.fold<double>(0, (sum, r) => sum + _n(r['raw']));
// //     final totalHours = rows.fold<double>(0, (sum, r) => sum + _n(r['hours']));
// //     final critical = rows.where((r) => _n(r['net_available']) < -0.0001).length;
// //     const headers = [
// //       'تاريخ الشحن', 'الصنف', 'خام مطلوب (طن)', 'عدد الخطوط',
// //       'إجمالي الطاقة (طن/ساعة)', 'الساعات المطلوبة',
// //       'الساعات المطلوبة تراكمي', 'الساعات المتاحة تراكمي',
// //       'صافي الساعات المتاحة',
// //     ];
// //     final copyRows = rows.map((r) => [
// //       '${r['date_text']}', '${r['item_name']}', _fmt(r['raw']),
// //       '${r['lines']}', _fmt(r['capacity']), _fmt(r['hours']),
// //       _fmt(r['cumulative_required']), _fmt(r['cumulative_available']),
// //       _fmt(r['net_available']),
// //     ]).toList();
// //     return Column(children: [
// //       Padding(
// //         padding: const EdgeInsets.all(8),
// //         child: Wrap(spacing: 14, runSpacing: 6, children: [
// //           Text('إجمالي الخام: ${_fmt(totalRaw)} طن', style: const TextStyle(fontWeight: FontWeight.bold)),
// //           Text('إجمالي ساعات الإنتاج: ${_fmt(totalHours)} ساعة', style: const TextStyle(fontWeight: FontWeight.bold)),
// //           Text('عدد نقاط العجز التراكمي: $critical', style: TextStyle(fontWeight: FontWeight.bold, color: critical > 0 ? Colors.red : Colors.green)),
// //         ]),
// //       ),
// //       _tableToolbar('تحليل الطاقة حسب تاريخ الشحن والصنف', () => _copyTableToExcel(
// //         'تحليل الطاقة', headers, copyRows,
// //         ['الإجمالي', '', _fmt(totalRaw), '', '', _fmt(totalHours), '', '', ''],
// //       )),
// //       Expanded(
// //         child: rows.isEmpty
// //             ? const Center(child: Text('حدد الأوردرات أولاً لعرض تحليل الطاقة.'))
// //             : Scrollbar(child: SingleChildScrollView(
// //                 scrollDirection: Axis.vertical,
// //                 child: SingleChildScrollView(
// //                   scrollDirection: Axis.horizontal,
// //                   child: DataTable(
// //                     headingRowColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.surfaceContainerHighest),
// //                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// //                     rows: rows.map((r) {
// //                       final deficit = _n(r['net_available']) < -0.0001;
// //                       return DataRow(
// //                         color: deficit ? const WidgetStatePropertyAll(Color(0x1FFF0000)) : null,
// //                         cells: [
// //                           DataCell(Text('${r['date_text']}')),
// //                           DataCell(Text('${r['item_name']}')),
// //                           DataCell(Text(_fmt(r['raw']))),
// //                           DataCell(Text('${r['lines']}')),
// //                           DataCell(Text(_fmt(r['capacity']))),
// //                           DataCell(Text(_fmt(r['hours']))),
// //                           DataCell(Text(_fmt(r['cumulative_required']))),
// //                           DataCell(Text(_fmt(r['cumulative_available']))),
// //                           DataCell(Text(_fmt(r['net_available']), style: TextStyle(color: deficit ? Colors.red : null, fontWeight: FontWeight.bold))),
// //                         ],
// //                       );
// //                     }).toList(),
// //                   ),
// //                 ),
// //               )),
// //       ),
// //       Padding(
// //         padding: const EdgeInsets.all(8),
// //         child: const Text('القيمة السالبة في صافي الساعات تعني أن الطلب التراكمي حتى تاريخ الشحن أكبر من ساعات التشغيل المتاحة حتى هذا التاريخ. هذا تحليل ضغط الطاقة وليس توزيع خطة التشغيل اليومية.'),
// //       ),
// //     ]);
// //   }

// //   Widget _itemFilter(String value, ValueChanged<String?> onChanged) {
// //     final options = _items
// //         .where((i) => _displayOrders.any((o) =>
// //             _canonicalItemCode(o['Items']) == '${i['item_code']}' &&
// //             _gradeCode(o['Class']) == 'G1'))
// //         .toList();
// //     final valid = options.any((i) => '${i['item_code']}' == value);
// //     return SizedBox(
// //       height: 38,
// //       child: DropdownButtonFormField<String>(
// //         value: value == '__all__' || !valid ? '__all__' : value,
// //         isExpanded: true,
// //         decoration: const InputDecoration(
// //             hintText: 'كل الأصناف',
// //             border: OutlineInputBorder(),
// //             isDense: true,
// //             contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
// //             prefixIcon: Icon(Icons.filter_alt_outlined, size: 17)),
// //         items: [
// //           const DropdownMenuItem(value: '__all__', child: Text('كل الأصناف')),
// //           ...options.map((i) => DropdownMenuItem(
// //               value: '${i['item_code']}', child: Text('${i['item_name']}'))),
// //         ],
// //         onChanged: onChanged,
// //       ),
// //     );
// //   }

// //   Widget _compactDateButton(String label, DateTime date, VoidCallback onTap) {
// //     return OutlinedButton(
// //       onPressed: onTap,
// //       style: OutlinedButton.styleFrom(
// //         minimumSize: const Size(0, 38),
// //         padding: const EdgeInsets.symmetric(horizontal: 8),
// //         visualDensity: VisualDensity.compact,
// //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
// //       ),
// //       child: Text('$label ${_iso(date)}', style: const TextStyle(fontSize: 11)),
// //     );
// //   }

// //   Widget _ordersTab() {
// //     final visibleOrders = _ordersGroupedBySerial();
// //     final totalPallets = visibleOrders.fold<double>(
// //         0, (sum, o) => sum + _n(o['pallets']));
// //     final totalGrade1 = visibleOrders.fold<double>(
// //         0, (sum, o) => sum + _n(o['product_tons']));
// //     final totalRaw = visibleOrders.fold<double>(
// //         0, (sum, o) => sum + _n(o['raw_tons']));
// //     final visibleSelectionKeys = visibleOrders
// //         .map((o) => '${o['selection_key']}')
// //         .toSet();
// //     final selectedCount = visibleOrders
// //         .where((o) => o['selected'] == true)
// //         .map((o) => '${o['selection_key']}')
// //         .toSet()
// //         .length;
// //     final allVisibleSelected =
// //         visibleSelectionKeys.isNotEmpty && selectedCount == visibleSelectionKeys.length;

// //     const headers = [
// //       'تحديد',
// //       'رقم الأوردر',
// //       'العميل',
// //       'الصنف',
// //       'الحالة',
// //       'تاريخ الشحن',
// //       'مطلوب درجة أولى (بالتات)',
// //       'مطلوب درجة أولى (طن)',
// //       'خام مطلوب (طن)',
// //     ];

// //     final copyRows = visibleOrders.map((o) => [
// //       o['selected'] == true ? 'محدد' : 'غير محدد',
// //       '${o['Serial']}',
// //       '${o['CustomerName']}',
// //       '${o['Items']}',
// //       '${o['status']}',
// //       '${o['planning_shipping_date'] ?? o['ShippingDate']}',
// //       _fmt(o['pallets']),
// //       _fmt(o['product_tons']),
// //       _fmt(o['raw_tons']),
// //     ]).toList();

// //     return Column(children: [
// //       // Compact plan controls: dates and plan name share one line.
// //       Padding(
// //         padding: const EdgeInsets.fromLTRB(8, 5, 8, 2),
// //         child: Row(children: [
// //           Expanded(
// //             flex: 3,
// //             child: TextField(
// //               controller: _planName,
// //               style: const TextStyle(fontSize: 13),
// //               decoration: const InputDecoration(
// //                 labelText: 'اسم الخطة', isDense: true,
// //                 contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
// //                 border: OutlineInputBorder(),
// //               ),
// //             ),
// //           ),
// //           const SizedBox(width: 6),
// //           _compactDateButton('من', _from, () => _datePick(true)),
// //           const SizedBox(width: 5),
// //           _compactDateButton('إلى', _to, () => _datePick(false)),
// //         ]),
// //       ),
// //       // Status and item filters share a single compact row.
// //       Padding(
// //         padding: const EdgeInsets.fromLTRB(8, 3, 8, 1),
// //         child: Row(children: [
// //           const Text('الحالة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
// //           const SizedBox(width: 5),
// //           ...[
// //             ('__all__', 'الكل'), ('خطة', 'خطة'),
// //             ('انتظار', 'انتظار'), ('تحت التشغيل', 'تشغيل'),
// //           ].map((entry) => Padding(
// //             padding: const EdgeInsetsDirectional.only(end: 4),
// //             child: ChoiceChip(
// //               label: Text(entry.$2, style: const TextStyle(fontSize: 11)),
// //               visualDensity: VisualDensity.compact,
// //               materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
// //               padding: const EdgeInsets.symmetric(horizontal: 5),
// //               labelPadding: EdgeInsets.zero,
// //               selected: _ordersStatusFilter == entry.$1,
// //               onSelected: (_) => setState(() => _ordersStatusFilter = entry.$1),
// //             ),
// //           )),
// //           const SizedBox(width: 5),
// //           Expanded(child: _itemFilter(_ordersItemFilter,
// //               (v) => setState(() => _ordersItemFilter = v ?? '__all__'))),
// //         ]),
// //       ),
// //       _tableToolbar(
// //         'الأوردرات (${visibleOrders.length}) — المحدد: $selectedCount',
// //         () => _copyTableToExcel('الأوردرات', headers, copyRows,
// //           ['الإجمالي', '', '', '', '', '', _fmt(totalPallets), _fmt(totalGrade1), _fmt(totalRaw)]),
// //       ),
// //       Expanded(
// //         child: visibleOrders.isEmpty
// //             ? const Center(
// //                 child: Text('لا توجد أوردرات تطابق فلاتر العرض المحددة.'))
// //             : Scrollbar(
// //                 child: SingleChildScrollView(
// //                   scrollDirection: Axis.vertical,
// //                   child: SingleChildScrollView(
// //                     scrollDirection: Axis.horizontal,
// //                     child: DataTable(
// //                       headingRowHeight: 38,
// //                       dataRowMinHeight: 34,
// //                       dataRowMaxHeight: 42,
// //                       horizontalMargin: 10,
// //                       columnSpacing: 18,
// //                       headingRowColor: WidgetStatePropertyAll(
// //                           Theme.of(context).colorScheme.surfaceContainerHighest),
// //                       columns: [
// //                         DataColumn(
// //                           label: Checkbox(
// //                             value: allVisibleSelected
// //                                 ? true
// //                                 : selectedCount > 0
// //                                     ? null
// //                                     : false,
// //                             tristate: true,
// //                             onChanged: (v) {
// //                               final keys = visibleOrders
// //                                   .map((o) => '${o['selection_key']}')
// //                                   .toSet();
// //                               setState(() {
// //                                 if (v == true) {
// //                                   _selectedOrderKeys.addAll(keys);
// //                                 } else {
// //                                   _selectedOrderKeys.removeAll(keys);
// //                                 }
// //                                 _orders = _selectedRows();
// //                               });
// //                             },
// //                           ),
// //                         ),
// //                         ...headers.skip(1).map((h) => DataColumn(label: Text(h))),
// //                       ],
// //                       rows: [
// //                         ...visibleOrders.map((o) => DataRow(cells: [
// //                               DataCell(Checkbox(
// //                                 value: o['selected'] == true,
// //                                 onChanged: (v) => _toggleOrderSelection(
// //                                     '${o['selection_key']}', v == true),
// //                               )),
// //                               DataCell(Text('${o['Serial']}')),
// //                               DataCell(Text('${o['CustomerName']}')),
// //                               DataCell(Text('${o['Items']}')),
// //                               DataCell(Text('${o['status']}')),
// //                               DataCell(Text('${o['planning_shipping_date'] ?? o['ShippingDate']}')),
// //                               DataCell(Text(_fmt(o['pallets']))),
// //                               DataCell(Text(_fmt(o['product_tons']))),
// //                               DataCell(Text(_fmt(o['raw_tons']))),
// //                             ])),
// //                         DataRow(
// //                           color: WidgetStatePropertyAll(
// //                               Theme.of(context).colorScheme.surfaceContainerHighest),
// //                           cells: [
// //                             const DataCell(Text('')),
// //                             const DataCell(Text('الإجمالي',
// //                                 style: TextStyle(fontWeight: FontWeight.bold))),
// //                             const DataCell(Text('')),
// //                             const DataCell(Text('')),
// //                             const DataCell(Text('')),
// //                             const DataCell(Text('')),
// //                             DataCell(Text(_fmt(totalPallets))),
// //                             DataCell(Text(_fmt(totalGrade1))),
// //                             DataCell(Text(_fmt(totalRaw))),
// //                           ],
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //       ),
// //       Container(
// //         width: double.infinity,
// //         decoration: BoxDecoration(
// //           color: Theme.of(context).colorScheme.surfaceContainerHighest,
// //           border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
// //         ),
// //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
// //         child: Wrap(
// //           alignment: WrapAlignment.spaceBetween,
// //           spacing: 20,
// //           runSpacing: 6,
// //           children: [
// //             const Text('إجمالي النتائج المعروضة',
// //                 style: TextStyle(fontWeight: FontWeight.bold)),
// //             Text('بالتات: ${_fmt(totalPallets)}',
// //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// //             Text('الدرجة الأولى: ${_fmt(totalGrade1)} طن',
// //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// //             Text('الخام المطلوب: ${_fmt(totalRaw)} طن',
// //                 style: const TextStyle(fontWeight: FontWeight.bold)),
// //           ],
// //         ),
// //       ),
// //       Padding(
// //         padding: const EdgeInsets.fromLTRB(8, 4, 8, 5),
// //         child: SizedBox(
// //           width: double.infinity,
// //           height: 36,
// //           child: FilledButton.icon(
// //             onPressed: _saving ? null : _createPlan,
// //             icon: _saving
// //                 ? const SizedBox(
// //                     width: 18,
// //                     height: 18,
// //                     child: CircularProgressIndicator(strokeWidth: 2))
// //                 : const Icon(Icons.auto_awesome),
// //             label: const Text('إنشاء خطة مقترحة', style: TextStyle(fontSize: 12)),
// //           ),
// //         ),
// //       ),
// //     ]);
// //   }

// //   Widget _settingsTab() {
// //     return ListView(padding: const EdgeInsets.all(10), children: [
// //       ListTile(
// //         title: const Text('ساعات التشغيل اليومية'),
// //         subtitle: Text(
// //             '${_fmt(_dailyOperatingHours, 2)} ساعة يومياً — تُستخدم في حساب الطاقة المتاحة لكل يوم عمل'),
// //         trailing: IconButton(
// //             icon: const Icon(Icons.edit),
// //             onPressed: () async {
// //               final v = await _numberDialog(
// //                   'عدد ساعات التشغيل اليومية', _dailyOperatingHours.toString());
// //               if (v == null) return;
// //               if (v <= 0 || v > 24) {
// //                 _toast('أدخل عدداً أكبر من صفر ولا يتجاوز 24 ساعة.');
// //                 return;
// //               }
// //               try {
// //                 await db.from('citrus_planning_settings').update({
// //                   'daily_operating_hours': v,
// //                 }).eq('setting_id', true);
// //                 setState(() => _dailyOperatingHours = v);
// //                 _toast('تم حفظ ساعات التشغيل اليومية.');
// //               } catch (e) {
// //                 _toast('تعذر حفظ ساعات التشغيل. نفّذ تحديث SQL أولاً: $e');
// //               }
// //             }),
// //       ),
// //       ListTile(
// //         title: const Text('عدد أيام أمامية'),
// //         subtitle: Text('$_forwardPlanningDays يوم — يسمح باستخدام فائض اليوم لتقديم أوردرات قريبة دون تجاوز أولوية مواعيد الشحن الأقرب'),
// //         trailing: IconButton(
// //           icon: const Icon(Icons.edit),
// //           onPressed: () async {
// //             final value = await _numberDialog('عدد أيام أمامية', '$_forwardPlanningDays');
// //             if (value == null) return;
// //             if (value < 0 || value > 60) {
// //               _toast('أدخل قيمة من صفر إلى 60 يوماً.');
// //               return;
// //             }
// //             try {
// //               await db.from('citrus_planning_settings').update({
// //                 'forward_planning_days': value.round(),
// //               }).eq('setting_id', true);
// //               setState(() => _forwardPlanningDays = value.round());
// //               _toast('تم حفظ عدد الأيام الأمامية.');
// //             } catch (e) {
// //               _toast('تعذر حفظ الإعداد. نفّذ تحديث SQL المرفق أولاً: $e');
// //             }
// //           },
// //         ),
// //       ),
// //       ListTile(
// //           title: const Text('مدة تغيير الصنف'),
// //           subtitle: Text('$_changeover دقيقة — يتوقف الخطان معاً'),
// //           trailing: IconButton(
// //               icon: const Icon(Icons.edit),
// //               onPressed: () async {
// //                 final v = await _numberDialog(
// //                     'مدة تغيير الصنف بالدقائق', '$_changeover');
// //                 if (v == null) return;
// //                 await db.from('citrus_planning_settings').update(
// //                     {'changeover_minutes': v.round()}).eq('setting_id', true);
// //                 setState(() => _changeover = v.round());
// //               })),
// //       ListTile(
// //           title: const Text('القطف قبل التشغيل'),
// //           subtitle: Text('$_pickLead يوم'),
// //           trailing: IconButton(
// //               icon: const Icon(Icons.edit),
// //               onPressed: () async {
// //                 final v =
// //                     await _numberDialog('عدد أيام القطف المسبق', '$_pickLead');
// //                 if (v == null) return;
// //                 await db.from('citrus_planning_settings').update(
// //                     {'pick_lead_days': v.round()}).eq('setting_id', true);
// //                 setState(() => _pickLead = v.round());
// //               })),
// //       const Divider(),
// //       const Text('طاقة الأصناف — طن خام/ساعة لكل خط',
// //           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// //       ..._items.map((item) => Card(
// //               child: ListTile(
// //             title: Text('${item['item_name']}'),
// //             subtitle: Text('الخط 1: ${_fmt(item['line1_raw_tph'], 1)}'
// //                 ' • كفاءة ${_fmt(item['line1_efficiency_pct'], 1)}%'
// //                 '\nالخط 2: ${_fmt(item['line2_raw_tph'], 1)}'
// //                 ' • كفاءة ${_fmt(item['line2_efficiency_pct'], 1)}%'
// //                 '\nوزن البالتة: ${_fmt(item['pallet_weight_kg'], 1)} كجم'),
// //             trailing: IconButton(
// //                 icon: const Icon(Icons.edit), onPressed: () => _editItem(item)),
// //           ))),
// //       const Divider(),
// //       const Text('نسبة إنتاج الدرجة الأولى فقط',
// //           style: TextStyle(fontWeight: FontWeight.bold)),
// //       ..._items.map((item) {
// //         final code = '${item['item_code']}';
// //         return ListTile(
// //           dense: true,
// //           title: Text('${item['item_name']}'),
// //           subtitle: const Text('نسبة الدرجة الأولى من الخام'),
// //           trailing: Row(mainAxisSize: MainAxisSize.min, children: [
// //             Text('${_fmt(_gradePct(code, 'G1'), 2)}%'),
// //             IconButton(
// //                 icon: const Icon(Icons.edit),
// //                 onPressed: () => _editGrade1Yield(item)),
// //           ]),
// //         );
// //       }),
// //       const Padding(
// //         padding: EdgeInsets.all(12),
// //         child: Text(
// //             'لا تدخل العبوات أو الأحجام في هذه المرحلة. يتم التخطيط بالطن الخام والطن المتوقع من الدرجة الأولى فقط.'),
// //       ),
// //     ]);
// //   }

// //   Widget _plansTab() {
// //     return ListView(
// //       padding: const EdgeInsets.all(10),
// //       children: _plans.map((p) {
// //         final id = '${p['plan_id']}';
// //         final status = '${p['status']}';
// //         final name = '${p['plan_name']}';
// //         final selected = _selectedPlanId == id;
// //         return Card(
// //           color: selected
// //               ? Theme.of(context).colorScheme.primaryContainer
// //               : null,
// //           child: ListTile(
// //             onTap: () => _loadPlanDetails(id, openPreview: true),
// //             title: Text('$name — إصدار ${p['version_no']}'),
// //             subtitle: Text('${p['date_from']} إلى ${p['date_to']} • $status'),
// //             leading: Icon(
// //               status == 'approved' ? Icons.verified : Icons.event_note,
// //               color: status == 'approved' ? Colors.green : null,
// //             ),
// //             trailing: PopupMenuButton<String>(
// //               onSelected: (v) {
// //                 if (v == 'view') _loadPlanDetails(id, openPreview: true);
// //                 if (v == 'approve') _approve(id);
// //                 if (v == 'delete') _deletePlan(id, name, status);
// //               },
// //               itemBuilder: (_) => [
// //                 const PopupMenuItem(value: 'view', child: Text('عرض الخطة')),
// //                 if (status != 'approved')
// //                   const PopupMenuItem(
// //                       value: 'approve', child: Text('اعتماد الخطة')),
// //                 const PopupMenuItem(
// //                   value: 'delete',
// //                   child: Row(children: [
// //                     Icon(Icons.delete_outline, color: Colors.red),
// //                     SizedBox(width: 8),
// //                     Text('حذف الخطة', style: TextStyle(color: Colors.red)),
// //                   ]),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         );
// //       }).toList(),
// //     );
// //   }

// //   Widget _delaysTab() {
// //     const headers = [
// //       'النوع',
// //       'رقم الأوردر',
// //       'العميل',
// //       'الصنف',
// //       'تاريخ الشحن',
// //       'تاريخ الإنتاج',
// //       'الفرق (يوم)',
// //       'خام (طن)',
// //       'درجة أولى (طن)',
// //     ];
// //     String kindLabel(dynamic kind) =>
// //         kind == 'after_ship' ? 'إنتاج بعد الشحن' : 'إنتاج يوم الشحن';
// //     List<String> cells(Map<String, dynamic> d) => [
// //           kindLabel(d['kind']),
// //           '${d['serial']}',
// //           '${d['customer']}',
// //           '${d['item']}',
// //           '${d['ship_date']}',
// //           '${d['work_date']}',
// //           '${d['days_vs_ship']}',
// //           _fmt(d['raw']),
// //           _fmt(d['g1']),
// //         ];
// //     final totalRaw = _planDelays.fold<double>(0, (sum, d) => sum + _n(d['raw']));
// //     final totalG1 = _planDelays.fold<double>(0, (sum, d) => sum + _n(d['g1']));

// //     Widget summaryCard(String title, String kind, Color color) {
// //       return Expanded(
// //         child: Card(
// //           color: color,
// //           child: Padding(
// //             padding: const EdgeInsets.all(10),
// //             child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
// //               Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
// //               const SizedBox(height: 4),
// //               Text('${_delayOrdersCount(kind)} أوردر'),
// //               Text('${_fmt(_delayRaw(kind))} طن خام'),
// //             ]),
// //           ),
// //         ),
// //       );
// //     }

// //     return Column(children: [
// //       Padding(
// //         padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
// //         child: Row(children: [
// //           summaryCard('إنتاج بعد الشحن (متأخر فعلياً)', 'after_ship',
// //               const Color(0x33FF0000)),
// //           summaryCard('إنتاج يوم الشحن (بدون هامش أمان)', 'on_ship_day',
// //               const Color(0x33FF9800)),
// //         ]),
// //       ),
// //       if (_planSummary.isEmpty)
// //         const Expanded(
// //             child: Center(child: Text('أنشئ خطة مقترحة أولاً لعرض التأخيرات.')))
// //       else if (_planDelays.isEmpty)
// //         const Expanded(
// //             child: Center(
// //                 child: Text('لا توجد تأخيرات: كل الإنتاج قبل يوم الشحن.')))
// //       else ...[
// //         _tableToolbar(
// //           'تفاصيل التأخيرات لآخر خطة مقترحة (${_planDelays.length} سطر)',
// //           () => _copyTableToExcel(
// //             'تفاصيل التأخيرات',
// //             headers,
// //             _planDelays.map(cells).toList(),
// //             ['الإجمالي', '', '', '', '', '', '', _fmt(totalRaw), _fmt(totalG1)],
// //           ),
// //         ),
// //         Expanded(
// //           child: Scrollbar(
// //             child: SingleChildScrollView(
// //               scrollDirection: Axis.vertical,
// //               child: SingleChildScrollView(
// //                 scrollDirection: Axis.horizontal,
// //                 child: DataTable(
// //                   columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// //                   rows: _planDelays.map((d) {
// //                     final after = d['kind'] == 'after_ship';
// //                     return DataRow(
// //                       color: WidgetStatePropertyAll(
// //                           after ? const Color(0x1FFF0000) : const Color(0x1FFF9800)),
// //                       cells: cells(d).map((c) => DataCell(Text(c))).toList(),
// //                     );
// //                   }).toList(),
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ),
// //         Container(
// //           width: double.infinity,
// //           padding: const EdgeInsets.all(10),
// //           color: Theme.of(context).colorScheme.surfaceContainerHighest,
// //           child: const Text(
// //             'الفرق = يوم الإنتاج − يوم الشحن (0 = يوم الشحن نفسه، 1 = بعده بيوم). '
// //             'تُحسب من آخر خطة مقترحة، وتتجدد عند كل إنشاء خطة.',
// //             style: TextStyle(fontSize: 11),
// //           ),
// //         ),
// //       ],
// //     ]);
// //   }

// //   Widget _previewTab() {
// //     final selectedPlan = _plans.cast<Map<String, dynamic>?>().firstWhere(
// //       (p) => p != null && '${p['plan_id']}' == (_selectedPlanId ?? ''),
// //       orElse: () => _plans.isEmpty ? null : _plans.first,
// //     );

// //     final segments = _selectedPlanSegments;
// //     final groupedSegments = <String, List<Map<String, dynamic>>>{};
// //     for (final segment in segments) {
// //       final key = '${segment['work_date']}|${segment['item_code']}';
// //       groupedSegments.putIfAbsent(key, () => []).add(segment);
// //     }
// //     final previewRows = groupedSegments.values.map((parts) {
// //       final first = parts.first;
// //       final allocations = <dynamic>[];
// //       final lineTotals = <int, Map<String, dynamic>>{};
// //       var raw = 0.0;
// //       var grade1 = 0.0;
// //       var productionHours = 0.0;
// //       var changeoverMinutes = 0;
// //       for (final part in parts) {
// //         raw += _n(part['planned_raw_tons']);
// //         grade1 += _n(part['projected_grade1_tons']);
// //         changeoverMinutes += _n(part['changeover_before_minutes']).round();
// //         allocations.addAll(part['citrus_plan_order_allocations'] as List? ?? []);
// //         final partLines = (part['citrus_plan_segment_lines'] as List? ?? []);
// //         var partCapacity = 0.0;
// //         for (final line in partLines) {
// //           partCapacity += _n(line['raw_tph']) * _n(line['efficiency_pct']) / 100;
// //         }
// //         if (partCapacity > 0) productionHours += _n(part['planned_raw_tons']) / partCapacity;
// //         for (final line in partLines) {
// //           final no = _n(line['line_no']).toInt();
// //           final total = lineTotals.putIfAbsent(no, () => {
// //             'line_no': no,
// //             'is_running': false,
// //             'planned_raw_tons': 0.0,
// //           });
// //           total['is_running'] = total['is_running'] == true || line['is_running'] == true;
// //           total['planned_raw_tons'] = _n(total['planned_raw_tons']) + _n(line['planned_raw_tons']);
// //         }
// //       }
// //       final uniqueOrders = allocations
// //           .map((a) => '${a['source_sub_id'] ?? a['source_serial'] ?? ''}')
// //           .where((v) => v.isNotEmpty)
// //           .toSet();
// //       final lines = lineTotals.values.toList()..sort((a, b) => _n(a['line_no']).compareTo(_n(b['line_no'])));
// //       return <String, dynamic>{
// //         'work_date': first['work_date'],
// //         'sequence_no': parts.map((p) => _n(p['sequence_no']).toInt()).reduce((a, b) => a < b ? a : b),
// //         'item_code': first['item_code'],
// //         'raw': raw,
// //         'grade1': grade1,
// //         'production_hours': productionHours,
// //         'order_count': uniqueOrders.length,
// //         'segment_count': parts.length,
// //         'changeover_minutes': changeoverMinutes,
// //         'lines': lines,
// //       };
// //     }).toList()
// //       ..sort((a, b) {
// //         final dateCompare = '${a['work_date']}'.compareTo('${b['work_date']}');
// //         if (dateCompare != 0) return dateCompare;
// //         return _n(a['sequence_no']).compareTo(_n(b['sequence_no']));
// //       });
// //     final dailyProductionHours = <String, double>{};
// //     final dailyChangeoverMinutes = <String, int>{};
// //     for (final row in previewRows) {
// //       final key = '${row['work_date']}';
// //       dailyProductionHours[key] =
// //           (dailyProductionHours[key] ?? 0) + _n(row['production_hours']);
// //       dailyChangeoverMinutes[key] =
// //           (dailyChangeoverMinutes[key] ?? 0) + _n(row['changeover_minutes']).round();
// //     }
// //     for (final row in previewRows) {
// //       final key = '${row['work_date']}';
// //       final dayHours = dailyProductionHours[key] ?? 0;
// //       final changeoverHours = (dailyChangeoverMinutes[key] ?? 0) / 60.0;
// //       row['daily_production_hours'] = dayHours;
// //       row['daily_changeover_hours'] = changeoverHours;
// //       // Shift utilization counts both productive running time and the
// //       // necessary changeover time. With two items, a 30-minute changeover
// //       // is planned time, not idle waste.
// //       final planHours = _selectedPlanDailyHours > 0
// //           ? _selectedPlanDailyHours
// //           : _dailyOperatingHours;
// //       row['daily_utilization_pct'] = planHours <= 0
// //           ? 0
// //           : ((dayHours + changeoverHours) / planHours * 100).clamp(0, 100);
// //       row['daily_productive_pct'] =
// //           planHours <= 0 ? 0 : (dayHours / planHours * 100).clamp(0, 100);
// //       row['idle_hours'] =
// //           (planHours - dayHours - changeoverHours).clamp(0.0, planHours);
// //     }
// //     final totalRaw = previewRows.fold<double>(0, (sum, row) => sum + _n(row['raw']));
// //     final totalGrade1 = previewRows.fold<double>(0, (sum, row) => sum + _n(row['grade1']));
// //     final headers = [
// //       'التاريخ', 'الترتيب', 'الصنف', 'خام مخطط (طن)',
// //       'درجة أولى متوقعة (طن)', 'ساعات إنتاج الصنف', 'استغلال اليوم %', 'إنتاج فعلي %',
// //       'الهادر (ساعة)', 'عدد الأوردرات', 'عدد المقاطع', 'تغيير صنف (دقيقة)', 'الخطوط',
// //     ];
// //     final copyRows = previewRows.map((row) {
// //       final lines = row['lines'] as List<Map<String, dynamic>>;
// //       return [
// //         '${row['work_date']}', '${row['sequence_no']}',
// //         '${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}',
// //         _fmt(row['raw']), _fmt(row['grade1']), _fmt(row['production_hours']),
// //         _fmt(row['daily_utilization_pct']), _fmt(row['daily_productive_pct']),
// //         _fmt(row['idle_hours']),
// //         '${row['order_count']}', '${row['segment_count']}', '${row['changeover_minutes']}',
// //         lines.map((l) => 'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)').join(' / '),
// //       ];
// //     }).toList();

// //     return Column(
// //       children: [
// //         Padding(
// //           padding: const EdgeInsets.all(8),
// //           child: Row(
// //             children: [
// //               Expanded(
// //                 child: Text(
// //                   selectedPlan == null
// //                       ? 'لا توجد خطة محفوظة للمعاينة'
// //                       : 'معاينة: ${selectedPlan['plan_name']} • ${selectedPlan['date_from']} إلى ${selectedPlan['date_to']}',
// //                   style: const TextStyle(fontWeight: FontWeight.bold),
// //                 ),
// //               ),
// //               if (_plans.isNotEmpty)
// //                 DropdownButton<String>(
// //                   value: _plans.any((p) => '${p['plan_id']}' == _selectedPlanId)
// //                       ? _selectedPlanId
// //                       : '${_plans.first['plan_id']}',
// //                   hint: const Text('اختر خطة'),
// //                   items: _plans.map((p) => DropdownMenuItem<String>(
// //                     value: '${p['plan_id']}',
// //                     child: Text('${p['plan_name']}'),
// //                   )).toList(),
// //                   onChanged: (id) {
// //                     if (id != null) _loadPlanDetails(id);
// //                   },
// //                 ),
// //             ],
// //           ),
// //         ),
// //         if (_planDetailsLoading)
// //           const Expanded(child: Center(child: CircularProgressIndicator()))
// //         else if (selectedPlan == null)
// //           const Expanded(child: Center(child: Text('أنشئ خطة أولاً لعرضها هنا.')))
// //         else if (segments.isEmpty)
// //           const Expanded(child: Center(child: Text('لا توجد تفاصيل محفوظة لهذه الخطة.')))
// //         else ...[
// //           _tableToolbar(
// //             'تفاصيل الخطة المجمعة (${previewRows.length} يوم/صنف)',
// //             () => _copyTableToExcel('معاينة الخطة', headers, copyRows, [
// //               'الإجمالي', '', '', _fmt(totalRaw), _fmt(totalGrade1), '', '', '', '', '', '', '', ''
// //             ]),
// //           ),
// //           Expanded(
// //             child: Scrollbar(
// //               child: SingleChildScrollView(
// //                 scrollDirection: Axis.vertical,
// //                 child: SingleChildScrollView(
// //                   scrollDirection: Axis.horizontal,
// //                   child: DataTable(
// //                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// //                     rows: previewRows.map((row) {
// //                       final lines = row['lines'] as List<Map<String, dynamic>>;
// //                       final utilization = _n(row['daily_utilization_pct']);
// //                       return DataRow(
// //                         color: utilization < 98 || utilization > 101
// //                             ? const WidgetStatePropertyAll(Color(0x1FFF0000))
// //                             : null,
// //                         cells: [
// //                         DataCell(Text('${row['work_date']}')),
// //                         DataCell(Text('${row['sequence_no']}')),
// //                         DataCell(Text('${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}')),
// //                         DataCell(Text(_fmt(row['raw']))),
// //                         DataCell(Text(_fmt(row['grade1']))),
// //                         DataCell(Text(_fmt(row['production_hours']))),
// //                         DataCell(Text('${_fmt(row['daily_utilization_pct'])}%')),
// //                         DataCell(Text('${_fmt(row['daily_productive_pct'])}%')),
// //                         DataCell(Text(_fmt(row['idle_hours']))),
// //                         DataCell(Text('${row['order_count']}')),
// //                         DataCell(Text('${row['segment_count']}')),
// //                         DataCell(Text('${row['changeover_minutes']}')),
// //                         DataCell(Text(lines.map((l) =>
// //                           'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)'
// //                         ).join(' / '))),
// //                       ]);
// //                     }).toList(),
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ),
// //           Container(
// //             width: double.infinity,
// //             padding: const EdgeInsets.all(10),
// //             color: Theme.of(context).colorScheme.surfaceContainerHighest,
// //             child: Wrap(
// //               alignment: WrapAlignment.spaceBetween,
// //               children: [
// //                 Text('إجمالي الخام: ${_fmt(totalRaw)} طن',
// //                     style: const TextStyle(fontWeight: FontWeight.bold)),
// //                 Text('إجمالي الدرجة الأولى: ${_fmt(totalGrade1)} طن',
// //                     style: const TextStyle(fontWeight: FontWeight.bold)),
// //                 const Text('استغلال الوردية = (ساعات الإنتاج + وقت تغيير الصنف) ÷ ساعات التشغيل اليومية. الهادر هو الوقت غير المستغل بعد خصم تغيير الصنف.',
// //                     style: TextStyle(fontSize: 11)),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ],
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Directionality(
// //       textDirection: TextDirection.rtl,
// //       child: Scaffold(
// //         appBar: AppBar(
// //           toolbarHeight: 46,
// //           title: const Text('تخطيط إنتاج الموالح', style: TextStyle(fontSize: 16)),
// //           actions: [
// //             IconButton(onPressed: _load, icon: const Icon(Icons.refresh))
// //           ],
// //           bottom: PreferredSize(
// //             preferredSize: const Size.fromHeight(38),
// //             child: SizedBox(height: 38, child: TabBar(
// //               controller: _tabs, isScrollable: true,
// //               labelPadding: const EdgeInsets.symmetric(horizontal: 12),
// //               indicatorSize: TabBarIndicatorSize.label,
// //               tabs: const [
// //                 Tab(height: 36, text: 'الأوردرات'),
// //                 Tab(height: 36, text: 'تحليل الطاقة'),
// //                 Tab(height: 36, text: 'الإعدادات'),
// //                 Tab(height: 36, text: 'الخطط'),
// //                 Tab(height: 36, text: 'المعاينة'),
// //                 Tab(height: 36, text: 'التأخيرات'),
// //               ],
// //             )),
// //           ),
// //         ),
// //         body: _loading
// //             ? const Center(child: CircularProgressIndicator())
// //             : _error != null
// //                 ? Center(
// //                     child: Padding(
// //                         padding: const EdgeInsets.all(16),
// //                         child: Text(_error!, textAlign: TextAlign.center)))
// //                 : TabBarView(controller: _tabs, children: [
// //                     _ordersTab(),
// //                     _capacityAnalysisTab(),
// //                     _settingsTab(),
// //                     _plansTab(),
// //                     _previewTab(),
// //                     _delaysTab(),
// //                   ]),
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart' show DateFormat, NumberFormat;
// import 'package:supabase_flutter/supabase_flutter.dart';

// class CitrusPlanningPage extends StatefulWidget {
//   const CitrusPlanningPage({super.key});

//   @override
//   State<CitrusPlanningPage> createState() => _CitrusPlanningPageState();
// }

// class _CitrusPlanningPageState extends State<CitrusPlanningPage>
//     with SingleTickerProviderStateMixin {
//   final SupabaseClient db = Supabase.instance.client;
//   late final TabController _tabs;

//   bool _loading = false;
//   bool _saving = false;
//   String? _error;

//   DateTime _from = DateTime.now();
//   DateTime _to = DateTime.now().add(const Duration(days: 7));

//   List<Map<String, dynamic>> _orders = []; // Accepted actual orders used by planning engine
//   List<Map<String, dynamic>> _displayOrders = []; // All eligible view8 orders shown in Orders tab
//   List<Map<String, dynamic>> _items = [];
//   List<Map<String, dynamic>> _grades = [];
//   List<Map<String, dynamic>> _plans = [];
//   final Set<String> _selectedOrderKeys = {};
//   String? _selectedPlanId;
//   List<Map<String, dynamic>> _selectedPlanSegments = [];
//   bool _planDetailsLoading = false;
//   List<Map<String, dynamic>> _weekdayShifts = [];
//   List<Map<String, dynamic>> _dailyShifts = [];

//   final Map<String, double> _rawEdits = {};
//   final Map<String, double> _line1EffEdits = {};
//   final Map<String, double> _line2EffEdits = {};
//   final TextEditingController _planName =
//       TextEditingController(text: 'خطة تشغيل');
//   int _changeover = 30;
//   int _pickLead = 1;
//   double _dailyOperatingHours = 9;
//   int _forwardPlanningDays = 3;
//   double _selectedPlanDailyHours = 0;
//   String _ordersItemFilter = '__all__';
//   String _ordersStatusFilter = '__all__';
//   String _previewItemFilter = '__all__';

//   @override
//   void initState() {
//     super.initState();
//     _tabs = TabController(length: 6, vsync: this);
//     _load();
//   }

//   @override
//   void dispose() {
//     _tabs.dispose();
//     _planName.dispose();
//     _capacityScroll.dispose();
//     _ordersScroll.dispose();
//     _delaysScroll.dispose();
//     _previewScroll.dispose();
//     super.dispose();
//   }

//   String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
//   double _n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
//   String _fmt(dynamic v, [int decimals = 2]) =>
//       NumberFormat('#,##0.${'0' * decimals}').format(_n(v));

//   /// The report uses Planning_Orders.workflow_status as the lifecycle source.
//   /// Weekly planning rows keep their explicit 'خطة' status from view8.
//   String _orderStatus(Map<String, dynamic> row) {
//     final viewStatus = '${row['status'] ?? ''}'.trim();
//     final actualOrder = row['ActualOrder'];
//     final isWeeklyPlan = actualOrder == 0 ||
//         actualOrder == false ||
//         '$actualOrder'.trim() == '0' ||
//         viewStatus == 'خطة';
//     if (isWeeklyPlan) return viewStatus;

//     final workflowStatus = '${row['workflow_status'] ?? ''}'.trim();
//     return workflowStatus.isNotEmpty ? workflowStatus : 'انتظار';
//   }

//   void _toast(String message) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context)
//         .showSnackBar(SnackBar(content: Text(message)));
//   }

//   Future<void> _load() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     try {
//       final res = await Future.wait([
//         db
//             .from('view8')
//             .select(
//               'Serial,SubID,ShippingDate,CustomerName,Items,Class,PalletsCount,balance,AcceptedForOperation,status,workflow_status,ActualOrder',
//             )
//             .order('ShippingDate'),
//         db.from('citrus_item_capacity').select().eq('active', true),
//         db.from('citrus_item_grade_yields').select(),
//         db
//             .from('citrus_plans')
//             .select()
//             .order('created_at', ascending: false)
//             .limit(50),
//         db
//             .from('citrus_planning_settings')
//             .select()
//             .eq('setting_id', true)
//             .maybeSingle(),
//         db.from('citrus_weekday_shifts').select(),
//         db
//             .from('citrus_daily_shifts')
//             .select()
//             .gte('work_date', _iso(_from))
//             .lte('work_date', _iso(_to)),
//       ]);

//       final viewRows = List<Map<String, dynamic>>.from(res[0] as List);
//       final orderIds = viewRows.map((r) => r['SubID']).where((v) => v != null).toSet().toList();
//       final adjustedRows = orderIds.isEmpty
//           ? <dynamic>[]
//           : await db.from('Planning_Orders')
//               .select('order_id, adjusted_shipping_date')
//               .inFilter('order_id', orderIds);
//       final adjustedDateById = <String, String>{};
//       for (final item in adjustedRows) {
//         final value = item['adjusted_shipping_date'];
//         if (value != null && '$value'.trim().isNotEmpty) {
//           adjustedDateById['${item['order_id']}'] = '$value'.substring(0, 10);
//         }
//       }
//       for (final row in viewRows) {
//         final isPlan = _orderStatus(row) == 'خطة';
//         final originalDate = '${row['ShippingDate'] ?? ''}';
//         final adjustedDate = adjustedDateById['${row['SubID']}'];
//         row['planning_shipping_date'] = (!isPlan && adjustedDate != null)
//             ? adjustedDate
//             : (originalDate.isEmpty ? null : originalDate.substring(0, 10));
//       }
//       final eligibleRows = viewRows.where((r) {
//         final status = _orderStatus(r);
//         final effectiveDate = DateTime.tryParse('${r['planning_shipping_date'] ?? ''}');
//         final inRange = effectiveDate != null &&
//             !effectiveDate.isBefore(DateTime(_from.year, _from.month, _from.day)) &&
//             !effectiveDate.isAfter(DateTime(_to.year, _to.month, _to.day));
//         return inRange && const {'خطة', 'انتظار', 'تحت التشغيل'}.contains(status);
//       }).toList();

//       // Reject a complete non-plan order when its total required-production
//       // balance is negative. Repeated view8 rows for the same item are counted
//       // once (maximum balance), matching the order-group pallet calculation.
//       final orderGroups = <String, List<Map<String, dynamic>>>{};
//       for (final row in eligibleRows) {
//         orderGroups.putIfAbsent(_orderSelectionKey(row), () => []).add(row);
//       }
//       final rejectedOrderKeys = <String>{};
//       for (final entry in orderGroups.entries) {
//         final rows = entry.value;
//         if (rows.isEmpty || rows.every((r) => _orderStatus(r) == 'خطة')) {
//           continue;
//         }
//         final itemGroups = <String, List<Map<String, dynamic>>>{};
//         for (final row in rows) {
//           itemGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
//         }
//         final totalRequired = itemGroups.values.fold<double>(0, (sum, group) {
//           final values = group.map((r) => _n(r['balance']));
//           return sum + (values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b));
//         });
//         if (totalRequired < 0) rejectedOrderKeys.add(entry.key);
//       }
//       _displayOrders = eligibleRows
//           .where((r) => !rejectedOrderKeys.contains(_orderSelectionKey(r)))
//           .toList();

//       // Planning input is controlled by the user's row selections.
//       final availableKeys = _displayOrders.map(_orderSelectionKey).toSet();
//       _selectedOrderKeys.removeWhere((key) => !availableKeys.contains(key));
//       _orders = _selectedRows();
//       _items = List<Map<String, dynamic>>.from(res[1] as List);
//       _grades = List<Map<String, dynamic>>.from(res[2] as List);
//       // Seed missing item and Grade 1 master keys from the actual order rows.
//       // Existing capacities and percentages are never overwritten.
//       await _syncMasterKeysFromView8();
//       _plans = List<Map<String, dynamic>>.from(res[3] as List);
//       if (_plans.isNotEmpty) {
//         final latestId = '${_plans.first['plan_id']}';
//         if (_selectedPlanId == null ||
//             !_plans.any((p) => '${p['plan_id']}' == _selectedPlanId)) {
//           _selectedPlanId = latestId;
//         }
//         await _loadPlanDetails(_selectedPlanId!);
//       } else {
//         _selectedPlanId = null;
//         _selectedPlanSegments = [];
//       }
//       _weekdayShifts = List<Map<String, dynamic>>.from(res[5] as List);
//       _dailyShifts = List<Map<String, dynamic>>.from(res[6] as List);
//       final settings = res[4] as Map<String, dynamic>?;
//       if (settings != null) {
//         _changeover = (settings['changeover_minutes'] as num?)?.toInt() ?? 30;
//         _pickLead = (settings['pick_lead_days'] as num?)?.toInt() ?? 1;
//         _dailyOperatingHours = _n(settings['daily_operating_hours'] ?? 9);
//         _forwardPlanningDays =
//             (settings['forward_planning_days'] as num?)?.toInt() ?? 3;
//         _hangarCapacityRaw = _n(settings['hangar_capacity_raw_tons']);
//       }
//     } catch (e) {
//       _error =
//           'تعذر تحميل البيانات. تأكد من view8 وأسماء أعمدته وصلاحيات الجداول.\n$e';
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }

//   Future<void> _syncMasterKeysFromView8() async {
//     if (_displayOrders.isEmpty) return;

//     final itemRows = <String, Map<String, dynamic>>{};
//     final gradeRows = <String, Map<String, dynamic>>{};

//     for (final order in _displayOrders) {
//       final sourceValue = '${order['Items'] ?? ''}'.trim();
//       if (sourceValue.isEmpty) continue;
//       final existingItem = _item(sourceValue);
//       final sourceItem =
//           existingItem == null ? sourceValue : '${existingItem['item_code']}';

//       // Reuse an existing master item by code OR name; create only if absent.
//       if (existingItem == null)
//         itemRows.putIfAbsent(
//             sourceItem,
//             () => {
//                   'item_code': sourceItem,
//                   'item_name': sourceValue,
//                   'line1_raw_tph': 0,
//                   'line2_raw_tph': 0,
//                   'pallet_weight_kg': 0,
//                   'line1_efficiency_pct': 100,
//                   'line2_efficiency_pct': 100,
//                   'active': true,
//                   'notes':
//                       'Auto-created from view8; capacity requires configuration.',
//                 });

//       const grade = 'G1';
//       const gradeKeySuffix = '|G1';
//       final gradeKey = '$sourceItem$gradeKeySuffix';
//       gradeRows.putIfAbsent(
//           gradeKey,
//           () => {
//                 'item_code': sourceItem,
//                 'grade_code': grade,
//                 'grade_name': 'الدرجة الأولى',
//                 'yield_pct': 0,
//               });
//     }

//     if (itemRows.isNotEmpty) {
//       await db.from('citrus_item_capacity').upsert(
//             itemRows.values.toList(),
//             onConflict: 'item_code',
//             ignoreDuplicates: true,
//           );
//     }

//     if (gradeRows.isNotEmpty) {
//       await db.from('citrus_item_grade_yields').upsert(
//             gradeRows.values.toList(),
//             onConflict: 'item_code,grade_code',
//             ignoreDuplicates: true,
//           );
//     }

//     // Reload canonical master rows, including any pre-existing configured data.
//     final refreshed = await Future.wait([
//       db.from('citrus_item_capacity').select().eq('active', true),
//       db.from('citrus_item_grade_yields').select(),
//     ]);
//     _items = List<Map<String, dynamic>>.from(refreshed[0] as List);
//     _grades = List<Map<String, dynamic>>.from(refreshed[1] as List);
//   }

//   String _norm(String? value) =>
//       (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

//   Map<String, dynamic>? _item(String codeOrName) {
//     final key = _norm(codeOrName);
//     for (final x in _items) {
//       if (_norm('${x['item_code']}') == key ||
//           _norm('${x['item_name']}') == key) {
//         return x;
//       }
//     }
//     return null;
//   }

//   /// Resolve the order's Items value (which may be item_code OR item_name)
//   /// to the canonical master item_code used by all planning tables.
//   String _canonicalItemCode(dynamic orderItemValue) {
//     final item = _item('${orderItemValue ?? ''}');
//     return item == null
//         ? '${orderItemValue ?? ''}'.trim()
//         : '${item['item_code']}';
//   }

//   String _gradeCode(dynamic value) {
//     final raw = '${value ?? ''}'
//         .trim()
//         .toLowerCase()
//         .replaceAll('_', '')
//         .replaceAll('-', '')
//         .replaceAll(' ', '');
//     // Normalize the actual labels commonly returned by view8, e.g. class1.
//     if (raw == 'g1' ||
//         raw == '1' ||
//         raw == 'class1' ||
//         raw.contains('اول') ||
//         raw.contains('first')) return 'G1';
//     if (raw == 'g2' ||
//         raw == '2' ||
//         raw == 'class2' ||
//         raw.contains('ثان') ||
//         raw.contains('second')) return 'G2';
//     if (raw == 'g3' ||
//         raw == '3' ||
//         raw == 'class3' ||
//         raw.contains('ثال') ||
//         raw.contains('third')) return 'G3';
//     if (raw == 'reject' ||
//         raw == 'classreject' ||
//         raw.contains('رفض') ||
//         raw.contains('مرفوض')) return 'REJECT';
//     return raw.isEmpty ? 'G1' : raw;
//   }

//   double _gradePct(String itemCode, String gradeCode) {
//     for (final g in _grades) {
//       if ('${g['item_code']}' == itemCode && '${g['grade_code']}' == gradeCode)
//         return _n(g['yield_pct']);
//     }
//     return 0;
//   }

//   String _orderGroupKey(Map<String, dynamic> o) =>
//       '${o['SubID'] ?? o['Serial'] ?? ''}|${_canonicalItemCode(o['Items'])}';

//   // For weekly-plan orders use the order quantity. For all other statuses,
//   // use the remaining required-production balance (never the original order qty).
//   // Repeated view8 rows are counted once using the maximum value in the group.
//   double _groupPallets(List<Map<String, dynamic>> rows) {
//     if (rows.isEmpty) return 0;
//     final isPlan = rows.every((row) => _orderStatus(row) == 'خطة');
//     var maximum = double.negativeInfinity;
//     for (final row in rows) {
//       final value = isPlan ? _n(row['PalletsCount']) : _n(row['balance']);
//       if (value > maximum) maximum = value;
//     }
//     return maximum.isFinite ? maximum : 0;
//   }

//   double _orderGroupProductTons(List<Map<String, dynamic>> rows) {
//     if (rows.isEmpty) return 0;
//     final item = _item(_canonicalItemCode(rows.first['Items']));
//     final palletWeightKg = _n(item?['pallet_weight_kg']);
//     return _groupPallets(rows) * palletWeightKg / 1000;
//   }

//   double _orderGrade1Tons(Map<String, dynamic> order) {
//     final key = _orderGroupKey(order);
//     final rows = _orders
//         .where((row) =>
//             _orderGroupKey(row) == key && _gradeCode(row['Class']) == 'G1')
//         .toList();
//     return _orderGroupProductTons(rows.isEmpty ? [order] : rows);
//   }

//   /// Sum each distinct order group once, then convert G1 product tons to raw tons.
//   double _grade1DemandForRows(List<Map<String, dynamic>> rows) {
//     final groups = <String, List<Map<String, dynamic>>>{};
//     for (final row in rows.where((o) => _gradeCode(o['Class']) == 'G1')) {
//       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
//     }
//     return groups.values
//         .fold<double>(0, (sum, group) => sum + _orderGroupProductTons(group));
//   }

//   double _rawNeedForOrder(List<Map<String, dynamic>> rows) {
//     if (rows.isEmpty) return 0;
//     final item = _canonicalItemCode(rows.first['Items']);
//     final grade1Yield = _gradePct(item, 'G1');
//     if (grade1Yield <= 0) return 0;
//     return _grade1DemandForRows(rows) / (grade1Yield / 100);
//   }

//   double _lineEfficiency(String itemCode, int line) {
//     final item = _item(itemCode);
//     if (item == null) return 0;
//     return line == 1
//         ? (_line1EffEdits[itemCode] ?? _n(item['line1_efficiency_pct']))
//         : (_line2EffEdits[itemCode] ?? _n(item['line2_efficiency_pct']));
//   }

//   double _effectiveCapacity(Map<String, dynamic> item) {
//     final code = '${item['item_code']}';
//     return _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100 +
//         _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
//   }

//   int _minutesForDate(DateTime date) {
//     final key = _iso(date);
//     // A date-specific record can mark a day as non-working. Working-day
//     // duration itself is controlled by the manually entered daily hours.
//     for (final row in _dailyShifts) {
//       if ('${row['work_date']}'.substring(0, 10) == key &&
//           row['is_working_day'] != true) return 0;
//     }
//     final weekday = date.weekday % 7; // Sunday=0, Friday=5
//     for (final row in _weekdayShifts) {
//       if (_n(row['weekday']).toInt() == weekday &&
//           row['is_working_day'] != true) return 0;
//     }
//     return (_dailyOperatingHours * 60).round();
//   }

//   int _timeMinutes(String value) {
//     final parts = value.split(':');
//     if (parts.length < 2) return 0;
//     return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
//   }

//   DateTime _nextWorkDate(DateTime date) {
//     var next = date.add(const Duration(days: 1));
//     var guard = 0;
//     while (_minutesForDate(next) <= 0 && guard < 370) {
//       next = next.add(const Duration(days: 1));
//       guard++;
//     }
//     return next;
//   }

//   // ======================================================================
//   //  محرك الجدولة المحسّن — كله داخل هذا الـ State (بدون أي كلاس خارجي)
//   //
//   //  المرحلة 1 (قواعد يومية ذكية):
//   //   • الصنف الأول = الأقرب موعد شحن، وعند التساوي يُفضَّل استمرار آخر صنف.
//   //   • الصنف الثاني لا يُختار إلا إذا كان عاجلاً أو مكسبه ≥ ضعف وقت التغيير.
//   //   • ملء الهادر: لو بقي وقت يُقدَّم إنتاج أوردرات من نفس الصنف الجاري
//   //     (بدون تغيير صنف) بحد أقصى سعة الهنجر وعدد أيام تقديم محدد.
//   //   • فحص التأخير: كل مقطع يُقارن بموعد شحنه، والتأخير يظهر في التنبيه.
//   //   • الأيام تُبنى بـ DateTime(y, m, d+1) لتجنّب خطأ التوقيت الصيفي.
//   //
//   //  المرحلة 2 (بحث محلي):
//   //   • بعد بناء الخطة الجشعة، تُجرَّب بدائل (الصنف الأول/الثاني) لكل يوم،
//   //     وتُحتفظ النسخة الأفضل حسب الدرجة:
//   //       درجة = تأخير + غير مجدول + تقديم زائد + هادر داخلي + دقائق تغيير.
//   //
//   //  المرحلة 3 (حل رياضي MILP) تحتاج Solver خارجي، لذلك غير مضمّنة هنا؛
//   //  البحث المحلي أعلاه هو البديل الذي يعمل داخل التطبيق.
//   // ======================================================================
//   double _hangarCapacityRaw = 0; // طن خام — 0 تعني بدون حد
//   double _planLateRaw = 0; // خام مجدول بعد موعد الجاهزية (قبل الشحن بهامش الأمان)
//   double _planTrueLateRaw = 0; // خام مجدول بعد تاريخ الشحن نفسه
//   String _planSummary = ''; // ملخص التحسين لآخر خطة مقترحة
//   // تفاصيل التأخيرات لآخر خطة مقترحة: إنتاج يوم الشحن / بعد الشحن.
//   List<Map<String, dynamic>> _planDelays = [];
//   final ScrollController _capacityScroll = ScrollController();
//   final ScrollController _ordersScroll = ScrollController();
//   final ScrollController _delaysScroll = ScrollController();
//   final ScrollController _previewScroll = ScrollController();

//   double _delayRaw(String kind) => _planDelays
//       .where((d) => d['kind'] == kind)
//       .fold<double>(0, (sum, d) => sum + _n(d['raw']));

//   int _delayOrdersCount(String kind) => _planDelays
//       .where((d) => d['kind'] == kind)
//       .map((d) => '${d['serial']}')
//       .toSet()
//       .length;

//   List<Map<String, dynamic>> _makeProposal() {
//     // ---------------- معاملات الضبط (عدّلها حسب واقع التشغيل) ----------------
//     const eps = 0.0001;
//     // لا تغيّر الصنف إلا إذا كان الإنتاج المكتسب ≥ هذا المعامل × وقت التغيير.
//     const secondItemMinGainFactor = 2.0;
//     // true = احسب تغيير صنف عند بداية اليوم إن اختلف عن آخر صنف أمس.
//     const chargeChangeoverAcrossDays = false;
//     // أقصى تقديم للإنتاج خارج نافذة _forwardPlanningDays (لملء الهادر).
//     // التخزين المبرّد غير محدود، فلا سقف عملياً (400 = كامل مدى الخطة).
//     const extraPullAheadDays = 400;
//     // هامش الأمان: يجب أن ينتهي الإنتاج قبل تاريخ الشحن بهذا العدد من الأيام
//     // (يُخزَّن في الثلاجات). 1 = يوم كامل احتياطي لمواجهة الأعطال.
//     const dueOffsetDays = 1;
//     const searchBudgetMs = 1500;
//     const maxSearchPasses = 4;
//     const latePenaltyPerTonDay = 1000.0;
//     const unplannedPenaltyPerTonDay = 1000.0;
//     // التأخير عن موعد الشحن الفعلي (وليس عن الهامش فقط) أخطر بكثير.
//     const trueLatePenaltyPerTonDay = 20000.0;
//     // الإنتاج المبكر مرغوب (تخزين مبرّد) فلا يُعاقَب عليه.
//     const earlyPenaltyPerTonDay = 0.0;

//     _planLateRaw = 0;
//     _planTrueLateRaw = 0;
//     _planSummary = '';
//     _planDelays = [];

//     final d0 = DateTime(_from.year, _from.month, _from.day);
//     final lastDate = DateTime(_to.year, _to.month, _to.day);
//     int dayNum(DateTime d) => DateTime.utc(d.year, d.month, d.day)
//         .difference(DateTime.utc(d0.year, d0.month, d0.day))
//         .inDays;

//     // ---------------- أيام الخطة ----------------
//     final days = <DateTime>[];
//     for (var d = d0;
//         !d.isAfter(lastDate) && days.length < 400;
//         d = DateTime(d.year, d.month, d.day + 1)) {
//       days.add(d);
//     }
//     if (days.isEmpty) return [];
//     final dayMinutes = days.map(_minutesForDate).toList();

//     // ---------------- بناء الوظائف (وظيفة لكل أوردر/صنف) ----------------
//     final grouped = <String, List<Map<String, dynamic>>>{};
//     for (final order in _orders) {
//       if (_gradeCode(order['Class']) != 'G1') continue;
//       grouped
//           .putIfAbsent(_canonicalItemCode(order['Items']), () => [])
//           .add(order);
//     }

//     final jCode = <String>[];
//     final jItem = <Map<String, dynamic>>[];
//     final jOrders = <List<Map<String, dynamic>>>[];
//     final jGroups = <Map<String, List<Map<String, dynamic>>>>[];
//     final jRawNeed = <double>[];
//     final jRem0 = <double>[];
//     final jDue = <int>[]; // رقم اليوم (0 = أول يوم في الخطة)
//     final jKey = <String>[];
//     final jShip = <DateTime>[]; // تاريخ الشحن الفعلي (للتقرير)
//     final capacityOf = <String, double>{};

//     for (final entry in grouped.entries) {
//       final itemCode = entry.key;
//       final item = _item(itemCode);
//       if (item == null) continue;
//       final capacity = _effectiveCapacity(item);
//       if (capacity <= 0) continue;

//       final orderGroups = <String, List<Map<String, dynamic>>>{};
//       for (final row in entry.value) {
//         orderGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
//       }

//       var totalRawNeed = 0.0;
//       final startIdx = jCode.length;
//       for (final group in orderGroups.values) {
//         final rawNeed = _rawNeedForOrder(group);
//         if (rawNeed <= 0) continue;
//         totalRawNeed += rawNeed;
//         final head = group.first;
//         final shipValue = head['planning_shipping_date'] ?? head['ShippingDate'];
//         final ship = DateTime.tryParse('$shipValue') ?? lastDate;
//         jCode.add(itemCode);
//         jItem.add(item);
//         jOrders.add(group);
//         jGroups.add(<String, List<Map<String, dynamic>>>{
//           _orderGroupKey(head): group,
//         });
//         jRawNeed.add(rawNeed);
//         jRem0.add(rawNeed);
//         jDue.add(dayNum(ship) - dueOffsetDays);
//         jKey.add('${head['SubID'] ?? head['Serial'] ?? ''}');
//         jShip.add(DateTime(ship.year, ship.month, ship.day));
//       }

//       // تعديل الخام اليدوي لكل صنف (يُوزَّع نسبياً على أوردرات الصنف).
//       final adjustedTotal = (_rawEdits[itemCode] ?? totalRawNeed)
//           .clamp(0, totalRawNeed)
//           .toDouble();
//       final factor = totalRawNeed <= 0 ? 0.0 : adjustedTotal / totalRawNeed;
//       for (var j = startIdx; j < jCode.length; j++) {
//         jRem0[j] = jRawNeed[j] * factor;
//       }
//       capacityOf[itemCode] = capacity;
//     }
//     if (jCode.isEmpty) return [];

//     final jobsByItem = <String, List<int>>{};
//     for (var j = 0; j < jCode.length; j++) {
//       jobsByItem.putIfAbsent(jCode[j], () => []).add(j);
//     }
//     for (final list in jobsByItem.values) {
//       list.sort((a, b) {
//         final c = jDue[a].compareTo(jDue[b]);
//         return c != 0 ? c : jKey[a].compareTo(jKey[b]);
//       });
//     }
//     final itemCodes = jobsByItem.keys.toList()..sort();
//     final minDueAll = <String, int>{
//       for (final c in itemCodes) c: jDue[jobsByItem[c]!.first],
//     };
//     // التخزين غير محدود: لا سقف على الخام المقدَّم إنتاجه (سعة الهنجر مُتجاهلة).
//     const pullCap = double.infinity;

//     // ====================== المحاكي: يبني خطة كاملة ويقيّمها ======================
//     // overrides: رقم اليوم -> [الصنف الأول] أو [الأول, الثاني]
//     // record=false أثناء البحث (أسرع)، وtrue عند بناء الخطة النهائية.
//     Map<String, dynamic> simulate(Map<int, List<String>> overrides,
//         {bool record = false}) {
//       final rem = List<double>.from(jRem0);
//       final segs = <Map<String, dynamic>>[];
//       final idleByDay =
//           List<double>.generate(days.length, (i) => dayMinutes[i].toDouble());
//       var seq = 1;
//       var latePen = 0.0;
//       var lateRaw = 0.0;
//       var trueLatePen = 0.0;
//       var trueLateRaw = 0.0;
//       var earlyPen = 0.0;
//       var changeoverMin = 0.0;
//       var firstProdDay = -1;
//       var lastProdDay = -1;
//       String? prevLast;
//       var minutesLeft = 0.0;
//       String? lastToday;
//       var producedToday = false;

//       bool hasDemand(String code, int limit) {
//         for (final j in jobsByItem[code] ?? const <int>[]) {
//           if (jDue[j] > limit) break;
//           if (rem[j] > eps) return true;
//         }
//         return false;
//       }

//       double demandMinutes(String code, int limit) {
//         final cap = capacityOf[code] ?? 0;
//         if (cap <= 0) return 0;
//         var sum = 0.0;
//         for (final j in jobsByItem[code] ?? const <int>[]) {
//           if (jDue[j] > limit) break;
//           if (rem[j] > eps) sum += rem[j] / cap * 60.0;
//         }
//         return sum;
//       }

//       int earliestDue(String code, int limit) {
//         for (final j in jobsByItem[code] ?? const <int>[]) {
//           if (jDue[j] > limit) break;
//           if (rem[j] > eps) return jDue[j];
//         }
//         return 1 << 30;
//       }

//       // أفضلية الوظيفة a على b: أقرب موعد، ثم استمرار آخر صنف، ثم الكود.
//       bool better(int a, int b) {
//         if (jDue[a] != jDue[b]) return jDue[a] < jDue[b];
//         final pa = jCode[a] == prevLast;
//         final pb = jCode[b] == prevLast;
//         if (pa != pb) return pa;
//         final c = jCode[a].compareTo(jCode[b]);
//         if (c != 0) return c < 0;
//         return jKey[a].compareTo(jKey[b]) < 0;
//       }

//       // يشغّل أوردرات صنف بترتيب الاستحقاق حتى نفاد الوقت/الطلب/السقف.
//       double runItem(
//           int di, String code, int limit, int chBefore, double rawCap) {
//         final cap = capacityOf[code] ?? 0;
//         if (cap <= 0) return 0;
//         var produced = 0.0;
//         var firstSeg = true;
//         for (final j in jobsByItem[code] ?? const <int>[]) {
//           if (minutesLeft <= eps || produced >= rawCap - eps) break;
//           if (jDue[j] > limit) break;
//           if (rem[j] <= eps) continue;
//           final availRaw = cap * minutesLeft / 60.0;
//           var seg = rem[j] < availRaw ? rem[j] : availRaw;
//           if (seg > rawCap - produced) seg = rawCap - produced;
//           if (seg <= eps) continue;
//           final hours = seg / cap;

//           final lateDays = di - jDue[j];
//           final shipLate = di - (jDue[j] + dueOffsetDays);
//           if (shipLate > 0) {
//             trueLatePen += seg * shipLate;
//             trueLateRaw += seg;
//           }
//           if (lateDays > 0) {
//             latePen += seg * lateDays;
//             lateRaw += seg;
//           } else {
//             final ahead = -lateDays - _forwardPlanningDays;
//             if (ahead > 0) earlyPen += seg * ahead;
//           }

//           if (record) {
//             segs.add({
//               'date': _iso(days[di]),
//               'sequence': seq++,
//               'item': jItem[j],
//               'item_code': code,
//               'orders': jOrders[j],
//               'order_groups': jGroups[j],
//               'raw_need': jRawNeed[j],
//               'raw': seg,
//               'hours': hours,
//               'capacity': cap,
//               'shortage': 0.0,
//               'changeover_before_minutes': firstSeg ? chBefore : 0,
//               'due_day_offset': lateDays, // موجب = متأخر
//               'ship_date': _iso(jShip[j]),
//               // 0 = إنتاج يوم الشحن، موجب = إنتاج بعد الشحن، سالب = قبل الشحن
//               'days_vs_ship': di - (jDue[j] + dueOffsetDays),
//             });
//           }
//           rem[j] -= seg;
//           if (rem[j] < eps) rem[j] = 0;
//           minutesLeft -= hours * 60.0;
//           if (minutesLeft < eps) minutesLeft = 0;
//           produced += seg;
//           firstSeg = false;
//           lastToday = code;
//           producedToday = true;
//         }
//         return produced;
//       }

//       for (var di = 0; di < days.length; di++) {
//         if (dayMinutes[di] <= 0) continue;
//         minutesLeft = dayMinutes[di].toDouble();
//         lastToday = null;
//         producedToday = false;
//         final windowIdx = di + _forwardPlanningDays;
//         final pullIdx = windowIdx + extraPullAheadDays;

//         // ---- اختيار الصنف الأول ----
//         String? first;
//         String? overrideSecond;
//         var usedOverride = false;
//         final ov = overrides[di];
//         if (ov != null && ov.isNotEmpty && hasDemand(ov[0], pullIdx)) {
//           first = ov[0];
//           overrideSecond = ov.length > 1 && ov[1] != ov[0] ? ov[1] : null;
//           usedOverride = true;
//         }
//         if (first == null) {
//           var bestJob = -1;
//           for (final limit in [windowIdx, pullIdx]) {
//             for (var j = 0; j < jCode.length; j++) {
//               if (rem[j] <= eps || jDue[j] > limit) continue;
//               if (bestJob < 0 || better(j, bestJob)) bestJob = j;
//             }
//             if (bestJob >= 0) break;
//           }
//           if (bestJob < 0) continue; // لا طلب متاح اليوم
//           first = jCode[bestJob];
//         }

//         // ---- (1) الصنف الأول ----
//         var startCh = 0;
//         if (chargeChangeoverAcrossDays &&
//             prevLast != null &&
//             prevLast != first &&
//             minutesLeft > _changeover + eps) {
//           startCh = _changeover;
//           minutesLeft -= startCh;
//           changeoverMin += startCh;
//         }
//         final inWindow = hasDemand(first, windowIdx);
//         runItem(di, first, inWindow ? windowIdx : pullIdx, startCh,
//             inWindow ? double.infinity : pullCap);

//         // ---- (2) الصنف الثاني (واحد فقط، وبعد تغيير واحد) ----
//         if (minutesLeft > eps && lastToday != null) {
//           final running = lastToday!;
//           final usable = minutesLeft - _changeover;
//           String? sec;
//           var secLimit = windowIdx;
//           if (usedOverride) {
//             if (overrideSecond != null && overrideSecond != running) {
//               if (hasDemand(overrideSecond, windowIdx)) {
//                 sec = overrideSecond;
//               } else if (hasDemand(overrideSecond, pullIdx)) {
//                 sec = overrideSecond;
//                 secLimit = pullIdx;
//               }
//               if (usable <= eps) sec = null;
//             }
//           } else if (usable > eps) {
//             var bDue = 0;
//             var bGain = 0.0;
//             for (final c in itemCodes) {
//               if (c == running || !hasDemand(c, windowIdx)) continue;
//               final dem = demandMinutes(c, windowIdx);
//               final gain = dem < usable ? dem : usable;
//               final due = earliestDue(c, windowIdx);
//               final ok =
//                   due <= di || gain >= secondItemMinGainFactor * _changeover;
//               if (!ok) continue;
//               if (sec == null ||
//                   due < bDue ||
//                   (due == bDue && gain > bGain + eps)) {
//                 sec = c;
//                 bDue = due;
//                 bGain = gain;
//               }
//             }
//           }
//           if (sec != null) {
//             minutesLeft -= _changeover;
//             changeoverMin += _changeover;
//             runItem(di, sec, secLimit, _changeover,
//                 secLimit == windowIdx ? double.infinity : pullCap);
//           }
//         }

//         // ---- (3) ملء الهادر بتقديم أوردرات من نفس الصنف الجاري ----
//         if (minutesLeft > eps && lastToday != null) {
//           runItem(di, lastToday!, pullIdx, 0, pullCap);
//         }

//         if (producedToday) {
//           idleByDay[di] = minutesLeft;
//           if (firstProdDay < 0) firstProdDay = di;
//           lastProdDay = di;
//           prevLast = lastToday;
//         }
//       }

//       // ---- التقييم ----
//       var idleMin = 0.0; // الهادر الداخلي فقط (بين أول وآخر يوم إنتاج)
//       if (firstProdDay >= 0) {
//         for (var d = firstProdDay; d <= lastProdDay; d++) {
//           if (dayMinutes[d] > 0) idleMin += idleByDay[d];
//         }
//       }
//       var unplannedRaw = 0.0;
//       var unplannedPen = 0.0;
//       for (var j = 0; j < rem.length; j++) {
//         if (rem[j] > eps) {
//           unplannedRaw += rem[j];
//           final dl = days.length - jDue[j];
//           unplannedPen += rem[j] * (dl < 1 ? 1 : dl);
//         }
//       }
//       final score = trueLatePen * trueLatePenaltyPerTonDay +
//           latePen * latePenaltyPerTonDay +
//           unplannedPen * unplannedPenaltyPerTonDay +
//           earlyPen * earlyPenaltyPerTonDay +
//           idleMin +
//           changeoverMin;
//       return <String, dynamic>{
//         'score': score,
//         'segs': segs,
//         'lateRaw': lateRaw,
//         'trueLateRaw': trueLateRaw,
//         'unplannedRaw': unplannedRaw,
//         'idleMin': idleMin,
//         'changeoverMin': changeoverMin,
//       };
//     }

//     // ====================== البحث المحلي ======================
//     final baseline = simulate(<int, List<String>>{});
//     var best = baseline;
//     var bestOv = <int, List<String>>{};
//     final sw = Stopwatch()..start();
//     // جولات: تحسين يوم-يوم، ثم تحسين يومين متجاورين معاً للخروج من الحلول العالقة.
//     for (var round = 0; round < 3; round++) {
//     var improved = true;
//     var pass = 0;
//     while (improved &&
//         pass < maxSearchPasses &&
//         sw.elapsedMilliseconds < searchBudgetMs) {
//       improved = false;
//       pass++;
//       for (var di = 0; di < days.length; di++) {
//         if (dayMinutes[di] <= 0) continue;
//         if (sw.elapsedMilliseconds >= searchBudgetMs) break;
//         final limit = di + _forwardPlanningDays + extraPullAheadDays;
//         final relevant = itemCodes.where((c) => minDueAll[c]! <= limit).toList()
//           ..sort((a, b) => minDueAll[a]!.compareTo(minDueAll[b]!));
//         final top = relevant.length > 8 ? relevant.sublist(0, 8) : relevant;
//         final alts = <List<String>?>[null];
//         for (final a in top) {
//           alts.add([a]);
//           for (final b in top) {
//             if (b != a) alts.add([a, b]);
//           }
//         }
//         for (final alt in alts) {
//           final trial = Map<int, List<String>>.from(bestOv);
//           if (alt == null) {
//             if (!trial.containsKey(di)) continue;
//             trial.remove(di);
//           } else {
//             trial[di] = alt;
//           }
//           final r = simulate(trial);
//           if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
//             best = r;
//             bestOv = trial;
//             improved = true;
//           }
//         }
//       }
//     }

//     // ---- مرحلة الأزواج: تغيير يومين متجاورين في آن واحد ----
//     // بعض التحسينات (مثل نقل صنف من يوم ليوم) لا تظهر إلا بتغيير يومين معاً.
//     List<List<String>?> altsFor(int di, int k) {
//       final lim = di + _forwardPlanningDays + extraPullAheadDays;
//       final rel = itemCodes.where((c) => minDueAll[c]! <= lim).toList()
//         ..sort((a, b) => minDueAll[a]!.compareTo(minDueAll[b]!));
//       final top = rel.length > k ? rel.sublist(0, k) : rel;
//       final out = <List<String>?>[null];
//       for (final a in top) {
//         out.add([a]);
//         for (final b in top) {
//           if (b != a) out.add([a, b]);
//         }
//       }
//       return out;
//     }

//     var pairImproved = false;
//     for (var di = 0; di < days.length; di++) {
//       if (sw.elapsedMilliseconds >= searchBudgetMs) break;
//       if (dayMinutes[di] <= 0) continue;
//       var dj = di + 1;
//       while (dj < days.length && dayMinutes[dj] <= 0) {
//         dj++;
//       }
//       if (dj >= days.length) break;
//       final altsA = altsFor(di, 6);
//       final altsB = altsFor(dj, 6);
//       for (final a in altsA) {
//         if (sw.elapsedMilliseconds >= searchBudgetMs) break;
//         for (final b in altsB) {
//           final trial = Map<int, List<String>>.from(bestOv);
//           if (a == null) {
//             trial.remove(di);
//           } else {
//             trial[di] = a;
//           }
//           if (b == null) {
//             trial.remove(dj);
//           } else {
//             trial[dj] = b;
//           }
//           final r = simulate(trial);
//           if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
//             best = r;
//             bestOv = trial;
//             pairImproved = true;
//           }
//         }
//       }
//     }
//     if (!pairImproved) break;
//     }

//     // ====================== الخطة النهائية ======================
//     final finalRes = simulate(bestOv, record: true);
//     _planLateRaw = finalRes['lateRaw'] as double;
//     _planTrueLateRaw = finalRes['trueLateRaw'] as double;

//     // تفاصيل التأخيرات: لكل (أوردر، صنف، يوم إنتاج) وقع في/بعد يوم الشحن.
//     final delayAgg = <String, Map<String, dynamic>>{};
//     for (final seg in (finalRes['segs'] as List<Map<String, dynamic>>)) {
//       final dv = seg['days_vs_ship'] as int;
//       if (dv < 0) continue;
//       final head = (seg['orders'] as List<Map<String, dynamic>>).first;
//       final serial = '${head['Serial'] ?? head['SubID'] ?? ''}';
//       final code = '${seg['item_code']}';
//       final key = '$serial|$code|${seg['date']}';
//       final row = delayAgg.putIfAbsent(
//         key,
//         () => <String, dynamic>{
//           'serial': serial,
//           'customer': '${head['CustomerName'] ?? ''}',
//           'item': '${(seg['item'] as Map<String, dynamic>)['item_name'] ?? code}',
//           'ship_date': seg['ship_date'],
//           'work_date': seg['date'],
//           'days_vs_ship': dv,
//           'kind': dv == 0 ? 'on_ship_day' : 'after_ship',
//           'raw': 0.0,
//           'g1': 0.0,
//         },
//       );
//       row['raw'] = _n(row['raw']) + _n(seg['raw']);
//       row['g1'] = _n(row['g1']) + _n(seg['raw']) * _gradePct(code, 'G1') / 100;
//     }
//     _planDelays = delayAgg.values.toList()
//       ..sort((a, b) {
//         final k = '${a['kind']}'.compareTo('${b['kind']}'); // after_ship أولاً
//         if (k != 0) return k;
//         final sd = '${a['ship_date']}'.compareTo('${b['ship_date']}');
//         if (sd != 0) return sd;
//         final wd = '${a['work_date']}'.compareTo('${b['work_date']}');
//         if (wd != 0) return wd;
//         return '${a['serial']}'.compareTo('${b['serial']}');
//       });
//     String hrs(double minutes) => (minutes / 60.0).toStringAsFixed(1);
//     final wasteBefore =
//         (baseline['idleMin'] as double) + (baseline['changeoverMin'] as double);
//     final wasteAfter = (finalRes['idleMin'] as double) +
//         (finalRes['changeoverMin'] as double);
//     _planSummary = 'الهادر + تغيير الصنف: ${hrs(wasteAfter)} ساعة '
//         '(قبل البحث المحلي: ${hrs(wasteBefore)} ساعة)';
//     return finalRes['segs'] as List<Map<String, dynamic>>;
//   }

//   double _selectedRawDemand() {
//     final groups = <String, List<Map<String, dynamic>>>{};
//     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
//       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
//     }
//     return groups.values.fold<double>(0, (sum, group) => sum + _rawNeedForOrder(group));
//   }

//   Future<void> _createPlan() async {
//     _orders = _selectedRows();
//     if (_orders.isEmpty) {
//       _toast('لا توجد أوردرات مقبولة في الفترة المحددة.');
//       return;
//     }
//     final issues = <String, int>{};
//     final grade1Orders =
//         _orders.where((o) => _gradeCode(o['Class']) == 'G1').toList();
//     if (grade1Orders.isEmpty) {
//       _toast('لا توجد أوردرات للدرجة الأولى G1 في الفترة المحددة.');
//       return;
//     }
//     // عدد البالتات يُحسب لكل مجموعة (أوردر+صنف) بأقصى قيمة بين صفوفها، تماماً
//     // كما يفعل جدول الأوردرات والحساب، فلا يُفحص كل صف منفرداً.
//     final palletGroups = <String, List<Map<String, dynamic>>>{};
//     for (final o in grade1Orders) {
//       palletGroups.putIfAbsent(_orderGroupKey(o), () => []).add(o);
//     }
//     for (final o in grade1Orders) {
//       final code = _canonicalItemCode(o['Items']);
//       if (_item(code) == null) {
//         issues['الصنف غير معرف: $code'] =
//             (issues['الصنف غير معرف: $code'] ?? 0) + 1;
//       } else if (_effectiveCapacity(_item(code)!) <= 0) {
//         issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] =
//             (issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] ?? 0) + 1;
//       } else if (_gradePct(code, 'G1') <= 0) {
//         issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] =
//             (issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] ??
//                     0) +
//                 1;
//       } else if (_n(_item(code)?['pallet_weight_kg']) <= 0) {
//         final msg = 'وزن البالتة غير معرّف للصنف $code';
//         issues[msg] = (issues[msg] ?? 0) + 1;
//       } else {
//         final group = palletGroups[_orderGroupKey(o)] ?? [o];
//         if (_groupPallets(group) <= 0) {
//           final isPlan = group.every((r) => _orderStatus(r) == 'خطة');
//           final msg =
//               'عدد البالتات = 0 للأوردر ${o['Serial'] ?? o['SubID']} (${o['Items']}) — الحقل المستخدم: ${isPlan ? 'PalletsCount' : 'balance'}';
//           issues[msg] = (issues[msg] ?? 0) + 1;
//         }
//       }
//     }
//     if (issues.isNotEmpty) {
//       final details =
//           issues.entries.map((e) => '• ${e.key}: ${e.value} صف').join('\n');
//       await showDialog<void>(
//         context: context,
//         builder: (ctx) => AlertDialog(
//           title: const Text('لا يمكن إنشاء الخطة — بيانات ناقصة'),
//           content: SingleChildScrollView(child: Text(details)),
//           actions: [
//             TextButton(
//                 onPressed: () => Navigator.pop(ctx),
//                 child: const Text('إغلاق')),
//           ],
//         ),
//       );
//       return;
//     }

//     final proposal = _makeProposal();
//     if (mounted) setState(() {});
//     if (proposal.isEmpty) {
//       _toast('لا توجد طاقة معرفة أو كميات قابلة للتخطيط.');
//       return;
//     }

//     final requiredRaw = _selectedRawDemand();
//     final plannedRaw = proposal.fold<double>(0, (sum, s) => sum + _n(s['raw']));
//     final unplannedRaw = (requiredRaw - plannedRaw).clamp(0, double.infinity);
//     if (unplannedRaw > 0.05 || _planLateRaw > 0.05) {
//       final proceed = await showDialog<bool>(
//         context: context,
//         builder: (ctx) => AlertDialog(
//           title: const Text('تنبيه على الخطة المقترحة'),
//           content: Text(
//             'الخام المطلوب: ${_fmt(requiredRaw)} طن\n'
//             'الخام المجدول: ${_fmt(plannedRaw)} طن\n'
//             'الخام غير المجدول: ${_fmt(unplannedRaw)} طن\n'
//             'إنتاج يوم الشحن: ${_delayOrdersCount('on_ship_day')} أوردر • ${_fmt(_delayRaw('on_ship_day'))} طن\n'
//             'إنتاج بعد الشحن: ${_delayOrdersCount('after_ship')} أوردر • ${_fmt(_delayRaw('after_ship'))} طن\n\n'
//             '$_planSummary\n\n'
//             'قد يكون السبب محدودية ساعات التشغيل أو الطاقة أو مدة تغيير الأصناف أو عدد أيام الخطة. هل تريد حفظ الخطة المتاحة؟'),
//           actions: [
//             if (_planDelays.isNotEmpty)
//               TextButton(
//                 onPressed: () {
//                   Navigator.pop(ctx, false);
//                   setState(() {});
//                   _tabs.animateTo(5);
//                 },
//                 child: const Text('تفاصيل التأخير'),
//               ),
//             TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('مراجعة الخطة')),
//             FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ الخطة المتاحة')),
//           ],
//         ),
//       );
//       if (proceed != true) return;
//     }

//     setState(() => _saving = true);
//     try {
//       final p = await db
//           .from('citrus_plans')
//           .insert({
//             'plan_name': _planName.text.trim().isEmpty
//                 ? 'خطة تشغيل'
//                 : _planName.text.trim(),
//             'date_from': _iso(_from),
//             'date_to': _iso(_to),
//             'status': 'proposed',
//             'planning_mode': 'shipping_date',
//           })
//           .select()
//           .single();
//       final planId = p['plan_id'];

//       // ---- قراءة الإعدادات بالتوازي (3 طلبات في رحلة واحدة) ----
//       final fetched = await Future.wait<dynamic>([
//         db
//             .from('citrus_planning_settings')
//             .select()
//             .eq('setting_id', true)
//             .single(),
//         db.from('citrus_weekday_shifts').select(),
//         db
//             .from('citrus_daily_shifts')
//             .select()
//             .gte('work_date', _iso(_from))
//             .lte('work_date', _iso(_to)),
//       ]);
//       final settings = fetched[0] as Map<String, dynamic>;
//       final weekdays = fetched[1];
//       final daily = fetched[2];
//       await db.from('citrus_plan_settings_snapshot').insert({
//         'plan_id': planId,
//         'changeover_minutes': settings['changeover_minutes'],
//         'pick_lead_days': settings['pick_lead_days'],
//         'forward_planning_days': _forwardPlanningDays,
//         'daily_operating_hours':
//             settings['daily_operating_hours'] ?? _dailyOperatingHours,
//         'hangar_capacity_raw_tons': settings['hangar_capacity_raw_tons'],
//         'weekday_shifts': weekdays,
//         'daily_shifts': daily,
//       });

//       // ---- حفظ مجمّع ----
//       // كل طلب إلى قاعدة البيانات = رحلة شبكة كاملة. الحفظ المتتالي صفاً صفاً
//       // (مقطع + خطّان + تخصيص لكل مقطع) كان يعني مئات الرحلات، لذلك تُجمَّع
//       // الصفوف وتُرسل في دفعات من 200 صف.
//       Future<void> insertChunks(
//           String table, List<Map<String, dynamic>> rows) async {
//         for (var i = 0; i < rows.length; i += 200) {
//           final end = i + 200 > rows.length ? rows.length : i + 200;
//           await db.from(table).insert(rows.sublist(i, end));
//         }
//       }

//       final itemRows = <Map<String, dynamic>>[];
//       for (final item in _items) {
//         final code = '${item['item_code']}';
//         final gradeRows = _grades
//             .where((g) =>
//                 '${g['item_code']}' == code && '${g['grade_code']}' == 'G1')
//             .toList();
//         itemRows.add({
//           'plan_id': planId,
//           'item_code': code,
//           'item_name': item['item_name'],
//           'line1_raw_tph': item['line1_raw_tph'],
//           'line2_raw_tph': item['line2_raw_tph'],
//           'pallet_weight_kg': item['pallet_weight_kg'],
//           'line1_efficiency_pct': _lineEfficiency(code, 1),
//           'line2_efficiency_pct': _lineEfficiency(code, 2),
//           'grade_yields': gradeRows,
//           'size_yields': <Map<String, dynamic>>[],
//         });
//       }
//       await insertChunks('citrus_plan_item_snapshots', itemRows);

//       // 1) كل المقاطع دفعة واحدة، ثم نربط segment_id بالترتيب (sequence_no).
//       final segmentRows = <Map<String, dynamic>>[];
//       for (final s in proposal) {
//         final raw = _n(s['raw']);
//         final code = '${s['item_code']}';
//         final g1 = _gradePct(code, 'G1');
//         segmentRows.add({
//           'plan_id': planId,
//           'work_date': s['date'],
//           'sequence_no': s['sequence'],
//           'item_code': code,
//           'planned_raw_tons': raw,
//           'projected_grade1_tons': raw * g1 / 100,
//           'projected_grade2_tons': 0,
//           'projected_grade3_tons': 0,
//           'projected_reject_tons': 0,
//           'changeover_before_minutes': s['changeover_before_minutes'] ?? 0,
//         });
//       }
//       final segmentIdBySeq = <String, dynamic>{};
//       for (var i = 0; i < segmentRows.length; i += 200) {
//         final end = i + 200 > segmentRows.length ? segmentRows.length : i + 200;
//         final inserted =
//             await db.from('citrus_plan_segments').insert(segmentRows.sublist(i, end)).select();
//         for (final r in List<Map<String, dynamic>>.from(inserted as List)) {
//           segmentIdBySeq['${r['sequence_no']}'] = r['segment_id'];
//         }
//       }

//       // 2) خطوط المقاطع + 3) تخصيصات الأوردرات: تُبنى في الذاكرة ثم تُرسل دفعات.
//       final lineRows = <Map<String, dynamic>>[];
//       final allocationRows = <Map<String, dynamic>>[];
//       for (final s in proposal) {
//         final item = s['item'] as Map<String, dynamic>;
//         final raw = _n(s['raw']);
//         final code = '${s['item_code']}';
//         final g1 = _gradePct(code, 'G1');
//         final sid = segmentIdBySeq['${s['sequence']}'];
//         if (sid == null) {
//           throw Exception('تعذر ربط المقطع رقم ${s['sequence']} بعد الحفظ');
//         }
//         final r1 = _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100;
//         final r2 = _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
//         final total = r1 + r2;
//         lineRows.addAll([
//           {
//             'segment_id': sid,
//             'line_no': 1,
//             'is_running': r1 > 0,
//             'raw_tph': item['line1_raw_tph'],
//             'efficiency_pct': _lineEfficiency(code, 1),
//             'planned_raw_tons': total == 0 ? 0 : raw * r1 / total
//           },
//           {
//             'segment_id': sid,
//             'line_no': 2,
//             'is_running': r2 > 0,
//             'raw_tph': item['line2_raw_tph'],
//             'efficiency_pct': _lineEfficiency(code, 2),
//             'planned_raw_tons': total == 0 ? 0 : raw * r2 / total
//           },
//         ]);

//         final groups =
//             s['order_groups'] as Map<String, List<Map<String, dynamic>>>;
//         final segmentShare =
//             _n(s['raw_need']) <= 0 ? 0.0 : raw / _n(s['raw_need']);
//         for (final group in groups.values) {
//           if (group.isEmpty) continue;
//           final o = group.first;
//           final pallets = _groupPallets(group);
//           final product = _orderGroupProductTons(group);
//           final allocatedProduct = product * segmentShare;
//           final allocatedRaw = g1 <= 0 ? 0.0 : allocatedProduct / (g1 / 100);
//           allocationRows.add({
//             'segment_id': sid,
//             'source_sub_id': o['SubID'],
//             'source_serial': o['Serial'],
//             'customer_name': o['CustomerName'],
//             'shipping_date': (o['planning_shipping_date'] ?? o['ShippingDate']) == null
//                 ? null
//                 : '${o['planning_shipping_date'] ?? o['ShippingDate']}'.substring(0, 10),
//             'item_code': code,
//             'grade_code': 'G1',
//             'pack_code': null,
//             'size_code': null,
//             'required_pallets': pallets * segmentShare,
//             'required_product_tons': allocatedProduct,
//             'allocated_product_tons': allocatedProduct,
//             'allocated_raw_tons': allocatedRaw,
//             'priority': 2,
//             'source_snapshot': {
//               'rows': group,
//               'pallets': pallets,
//               'pallet_weight_kg': _n(item['pallet_weight_kg'])
//             },
//           });
//         }
//       }
//       await insertChunks('citrus_plan_segment_lines', lineRows);
//       await insertChunks('citrus_plan_order_allocations', allocationRows);
//       await _load();
//       await _loadPlanDetails('$planId', openPreview: true);
//       _toast('تم إنشاء الخطة وحفظ تفاصيلها والأوردرات المختارة.\n$_planSummary');
//     } catch (e) {
//       _toast('حدث خطأ أثناء إنشاء الخطة: $e');
//     } finally {
//       if (mounted) setState(() => _saving = false);
//     }
//   }

//   Future<void> _approve(String id) async {
//     try {
//       await db.rpc('citrus_approve_plan', params: {'p_plan_id': id});
//       await _load();
//       _toast('تم اعتماد الخطة.');
//     } catch (e) {
//       _toast('تعذر اعتماد الخطة: $e');
//     }
//   }

//   Future<double?> _numberDialog(String title, String value) async {
//     final c = TextEditingController(text: value);
//     return showDialog<double>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: Text(title),
//         content: TextField(
//             controller: c,
//             keyboardType: const TextInputType.numberWithOptions(decimal: true),
//             decoration: const InputDecoration(border: OutlineInputBorder())),
//         actions: [
//           TextButton(
//               onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
//           FilledButton(
//               onPressed: () => Navigator.pop(ctx, double.tryParse(c.text)),
//               child: const Text('حفظ')),
//         ],
//       ),
//     );
//   }

//   Future<void> _editItem(Map<String, dynamic> item) async {
//     final code = '${item['item_code']}';
//     final c1 = TextEditingController(text: '${item['line1_raw_tph']}');
//     final c2 = TextEditingController(text: '${item['line2_raw_tph']}');
//     final e1 = TextEditingController(text: '${item['line1_efficiency_pct']}');
//     final e2 = TextEditingController(text: '${item['line2_efficiency_pct']}');
//     final palletWeight =
//         TextEditingController(text: '${item['pallet_weight_kg'] ?? 0}');
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: Text('طاقة ${item['item_name']} — طن خام/ساعة'),
//         content: SingleChildScrollView(
//             child: Column(mainAxisSize: MainAxisSize.min, children: [
//           TextField(
//               controller: c1,
//               keyboardType: TextInputType.number,
//               decoration: const InputDecoration(labelText: 'طاقة الخط الأول')),
//           TextField(
//               controller: e1,
//               keyboardType: TextInputType.number,
//               decoration:
//                   const InputDecoration(labelText: 'كفاءة الخط الأول %')),
//           TextField(
//               controller: c2,
//               keyboardType: TextInputType.number,
//               decoration: const InputDecoration(labelText: 'طاقة الخط الثاني')),
//           TextField(
//               controller: e2,
//               keyboardType: TextInputType.number,
//               decoration:
//                   const InputDecoration(labelText: 'كفاءة الخط الثاني %')),
//           TextField(
//               controller: palletWeight,
//               keyboardType:
//                   const TextInputType.numberWithOptions(decimal: true),
//               decoration:
//                   const InputDecoration(labelText: 'وزن البالتة بالكيلو جرام')),
//         ])),
//         actions: [
//           TextButton(
//               onPressed: () => Navigator.pop(ctx, false),
//               child: const Text('إلغاء')),
//           FilledButton(
//               onPressed: () => Navigator.pop(ctx, true),
//               child: const Text('حفظ')),
//         ],
//       ),
//     );
//     if (ok != true) return;
//     try {
//       if (double.tryParse(palletWeight.text) == null ||
//           double.parse(palletWeight.text) <= 0) {
//         _toast('يجب إدخال وزن بالتة أكبر من صفر.');
//         return;
//       }
//       await db.from('citrus_item_capacity').update({
//         'line1_raw_tph': double.parse(c1.text),
//         'line1_efficiency_pct': double.parse(e1.text),
//         'line2_raw_tph': double.parse(c2.text),
//         'line2_efficiency_pct': double.parse(e2.text),
//         'pallet_weight_kg': double.parse(palletWeight.text),
//       }).eq('item_code', code);
//       await _load();
//     } catch (e) {
//       _toast('تعذر حفظ الطاقة: $e');
//     }
//   }

//   Future<void> _editGrade1Yield(Map<String, dynamic> item) async {
//     final code = '${item['item_code']}';
//     final current = _gradePct(code, 'G1');
//     final value = await _numberDialog(
//       'نسبة الدرجة الأولى للصنف ${item['item_name']} (%)',
//       current.toString(),
//     );
//     if (value == null) return;
//     if (value <= 0 || value > 100) {
//       _toast('يجب أن تكون نسبة الدرجة الأولى أكبر من صفر ولا تتجاوز 100%.');
//       return;
//     }
//     try {
//       await db.from('citrus_item_grade_yields').upsert({
//         'item_code': code,
//         'grade_code': 'G1',
//         'grade_name': 'الدرجة الأولى',
//         'yield_pct': value,
//       }, onConflict: 'item_code,grade_code');
//       await _load();
//     } catch (e) {
//       _toast('تعذر حفظ نسبة الدرجة الأولى: $e');
//     }
//   }

//   Future<void> _datePick(bool isFrom) async {
//     final picked = await showDatePicker(
//         context: context,
//         initialDate: isFrom ? _from : _to,
//         firstDate: DateTime(2020),
//         lastDate: DateTime(2035));
//     if (picked == null) return;
//     setState(() {
//       if (isFrom) {
//         _from = picked;
//         if (_to.isBefore(_from)) _to = _from;
//       } else {
//         _to = picked;
//         if (_to.isBefore(_from)) _from = _to;
//       }
//     });
//     await _load();
//   }

//   Future<void> _copyTableToExcel(String title, List<String> headers,
//       List<List<String>> rows, List<String> totals) async {
//     final buffer = StringBuffer();
//     buffer.writeln(title);
//     buffer.writeln(headers.join('\t'));
//     for (final row in rows) {
//       buffer.writeln(row.join('\t'));
//     }
//     buffer.writeln(totals.join('\t'));
//     await Clipboard.setData(ClipboardData(text: buffer.toString()));
//     _toast('تم نسخ الجدول مع الإجمالي. يمكنك لصقه مباشرة في Excel.');
//   }

//   Widget _tableToolbar(String title, VoidCallback onCopy) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
//       child: Row(children: [
//         Expanded(
//             child: Text(title,
//                 style: const TextStyle(
//                     fontSize: 14, fontWeight: FontWeight.bold))),
//         OutlinedButton.icon(
//           onPressed: onCopy,
//           icon: const Icon(Icons.copy, size: 15),
//           label: const Text('Excel', style: TextStyle(fontSize: 11)),
//           style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 8), visualDensity: VisualDensity.compact),
//         ),
//       ]),
//     );
//   }

//   Widget _totalCell(String text, {bool numeric = false}) => Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//         child: Text(text,
//             textAlign: numeric ? TextAlign.end : TextAlign.start,
//             style: const TextStyle(fontWeight: FontWeight.bold)),
//       );

//   Future<void> _deletePlan(String id, String name, String status) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('تأكيد حذف الخطة'),
//         content: Text(
//             'هل تريد حذف "$name"؟\\nحالة الخطة: $status\\n\\nسيتم حذف تفاصيل الخطة وتوزيعاتها ونسخ إعداداتها، ولن يتم حذف الأوردرات الأصلية أو الإنتاج الفعلي.'),
//         actions: [
//           TextButton(
//               onPressed: () => Navigator.pop(ctx, false),
//               child: const Text('إلغاء')),
//           FilledButton.tonal(
//               style: FilledButton.styleFrom(foregroundColor: Colors.red),
//               onPressed: () => Navigator.pop(ctx, true),
//               child: const Text('حذف نهائي')),
//         ],
//       ),
//     );
//     if (confirmed != true) return;
//     try {
//       await db.rpc('citrus_delete_plan', params: {'p_plan_id': id});
//       await _load();
//       _toast('تم حذف الخطة وتفاصيلها التابعة.');
//     } catch (e) {
//       _toast('تعذر حذف الخطة: $e\\nتأكد من تنفيذ تحديث SQL المرفق.');
//     }
//   }

//   String _orderSelectionKey(Map<String, dynamic> row) {
//     final serial = '${row['Serial'] ?? ''}'.trim();
//     return serial.isNotEmpty ? 'SER:$serial' : 'SUB:${row['SubID'] ?? ''}';
//   }

//   List<Map<String, dynamic>> _selectedRows() => _displayOrders
//       .where((row) => _selectedOrderKeys.contains(_orderSelectionKey(row)))
//       .toList();

//   void _toggleOrderSelection(String key, bool selected) {
//     setState(() {
//       if (selected) {
//         _selectedOrderKeys.add(key);
//       } else {
//         _selectedOrderKeys.remove(key);
//       }
//       _orders = _selectedRows();
//     });
//   }

//   Future<void> _loadPlanDetails(String planId, {bool openPreview = false}) async {
//     setState(() {
//       _selectedPlanId = planId;
//       _planDetailsLoading = true;
//     });
//     try {
//       final rows = await db
//           .from('citrus_plan_segments')
//           .select('*, citrus_plan_segment_lines(*), citrus_plan_order_allocations(*)')
//           .eq('plan_id', planId)
//           .order('work_date')
//           .order('sequence_no');
//       final snapshot = await db
//           .from('citrus_plan_settings_snapshot')
//           .select('daily_operating_hours, forward_planning_days')
//           .eq('plan_id', planId)
//           .maybeSingle();
//       if (!mounted) return;
//       setState(() {
//         _selectedPlanDailyHours = _n(snapshot?['daily_operating_hours'] ?? _dailyOperatingHours);
//         _selectedPlanSegments = List<Map<String, dynamic>>.from(rows);
//         _planDetailsLoading = false;
//       });
//       if (openPreview) _tabs.animateTo(4);
//     } catch (e) {
//       if (!mounted) return;
//       setState(() => _planDetailsLoading = false);
//       _toast('تعذر تحميل تفاصيل الخطة: $e');
//     }
//   }

//   List<Map<String, dynamic>> _filteredOrders() {
//     return _displayOrders.where((o) {
//       final status = _orderStatus(o);
//       final matchesStatus =
//           _ordersStatusFilter == '__all__' || status == _ordersStatusFilter;
//       final matchesItem = _ordersItemFilter == '__all__' ||
//           _canonicalItemCode(o['Items']) == _ordersItemFilter;
//       return matchesStatus && matchesItem;
//     }).toList();
//   }

//   /// Aggregate Grade 1 demand once per SubID/item group, then roll it up
//   /// to one visible row per Serial.
//   Map<String, double> _serialGrade1Totals(
//       List<Map<String, dynamic>> serialRows) {
//     final groups = <String, List<Map<String, dynamic>>>{};
//     for (final row in serialRows) {
//       if (_gradeCode(row['Class']) != 'G1') continue;
//       groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
//     }

//     var pallets = 0.0;
//     var productTons = 0.0;
//     var rawTons = 0.0;

//     for (final group in groups.values) {
//       if (group.isEmpty) continue;
//       final itemCode = _canonicalItemCode(group.first['Items']);
//       final groupPallets = _groupPallets(group);
//       final groupProductTons = _orderGroupProductTons(group);
//       final yieldPct = _gradePct(itemCode, 'G1');

//       pallets += groupPallets;
//       productTons += groupProductTons;
//       if (yieldPct > 0) rawTons += groupProductTons / (yieldPct / 100);
//     }

//     return {
//       'pallets': pallets,
//       'product_tons': productTons,
//       'raw_tons': rawTons,
//     };
//   }

//   List<Map<String, dynamic>> _ordersGroupedBySerial() {
//     // One visible row per order AND item. Selection remains order-wide, so
//     // selecting either item row selects the complete customer order.
//     final grouped = <String, List<Map<String, dynamic>>>{};
//     for (final row in _filteredOrders()) {
//       final serial = '${row['Serial'] ?? ''}'.trim();
//       final orderKey = serial.isEmpty ? 'SUB:${row['SubID'] ?? ''}' : serial;
//       final itemCode = _canonicalItemCode(row['Items']);
//       grouped.putIfAbsent('$orderKey|$itemCode', () => []).add(row);
//     }

//     return grouped.entries.map((entry) {
//       final rows = entry.value;
//       final first = rows.first;
//       final totals = _serialGrade1Totals(rows);
//       return <String, dynamic>{
//         'selection_key': _orderSelectionKey(first),
//         'selected': _selectedOrderKeys.contains(_orderSelectionKey(first)),
//         'Serial': first['Serial'] ?? first['SubID'] ?? '',
//         'CustomerName': first['CustomerName'] ?? '',
//         'ShippingDate': first['planning_shipping_date'] ?? first['ShippingDate'] ?? '',
//         'Items': _item(_canonicalItemCode(first['Items']))?['item_name'] ?? first['Items'] ?? '',
//         'status': _orderStatus(first),
//         'pallets': totals['pallets']!,
//         'product_tons': totals['product_tons']!,
//         'raw_tons': totals['raw_tons']!,
//       };
//     }).toList()
//       ..sort((a, b) {
//         final serialCompare = '${a['Serial']}'.compareTo('${b['Serial']}');
//         if (serialCompare != 0) return serialCompare;
//         return '${a['Items']}'.compareTo('${b['Items']}');
//       });
//   }

//   List<Map<String, dynamic>> _capacityAnalysisRows() {
//     final grouped = <String, List<Map<String, dynamic>>>{};
//     for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
//       final code = _canonicalItemCode(row['Items']);
//       final date = '${row['planning_shipping_date'] ?? row['ShippingDate'] ?? ''}'.substring(0, 10);
//       grouped.putIfAbsent('$date|$code', () => []).add(row);
//     }

//     final demandRows = <Map<String, dynamic>>[];
//     for (final entry in grouped.entries) {
//       final rows = entry.value;
//       if (rows.isEmpty) continue;
//       final itemCode = _canonicalItemCode(rows.first['Items']);
//       final item = _item(itemCode);
//       final capacity = item == null ? 0.0 : _effectiveCapacity(item);
//       final raw = _rawNeedForOrder(rows);
//       final date = DateTime.tryParse('${rows.first['planning_shipping_date'] ?? rows.first['ShippingDate']}');
//       if (date == null || raw <= 0) continue;
//       final activeLines = item == null ? 0 :
//           (_n(item['line1_raw_tph']) * _lineEfficiency(itemCode, 1) > 0 ? 1 : 0) +
//           (_n(item['line2_raw_tph']) * _lineEfficiency(itemCode, 2) > 0 ? 1 : 0);
//       demandRows.add({
//         'date': date,
//         'date_text': _iso(date),
//         'item_code': itemCode,
//         'item_name': item?['item_name'] ?? itemCode,
//         'raw': raw,
//         'lines': activeLines,
//         'capacity': capacity,
//         'hours': capacity <= 0 ? 0.0 : raw / capacity,
//       });
//     }

//     demandRows.sort((a, b) {
//       final byDate = (a['date'] as DateTime).compareTo(b['date'] as DateTime);
//       return byDate != 0 ? byDate : '${a['item_code']}'.compareTo('${b['item_code']}');
//     });

//     var cumulativeRequired = 0.0;
//     DateTime? lastDate;
//     var cumulativeAvailable = 0.0;
//     for (final row in demandRows) {
//       cumulativeRequired += _n(row['hours']);
//       final date = row['date'] as DateTime;
//       if (lastDate == null || date.isAfter(lastDate)) {
//         var cursor = lastDate == null
//             ? DateTime(_from.year, _from.month, _from.day)
//             : lastDate.add(const Duration(days: 1));
//         while (!cursor.isAfter(date)) {
//           if (_minutesForDate(cursor) > 0) cumulativeAvailable += _dailyOperatingHours;
//           cursor = cursor.add(const Duration(days: 1));
//         }
//         lastDate = date;
//       }
//       row['cumulative_required'] = cumulativeRequired;
//       row['cumulative_available'] = cumulativeAvailable;
//       row['net_available'] = cumulativeAvailable - cumulativeRequired;
//     }
//     return demandRows;
//   }

//   Widget _capacityAnalysisTab() {
//     final rows = _capacityAnalysisRows();
//     final totalRaw = rows.fold<double>(0, (sum, r) => sum + _n(r['raw']));
//     final totalHours = rows.fold<double>(0, (sum, r) => sum + _n(r['hours']));
//     final critical = rows.where((r) => _n(r['net_available']) < -0.0001).length;
//     const headers = [
//       'تاريخ الشحن', 'الصنف', 'خام مطلوب (طن)', 'عدد الخطوط',
//       'إجمالي الطاقة (طن/ساعة)', 'الساعات المطلوبة',
//       'الساعات المطلوبة تراكمي', 'الساعات المتاحة تراكمي',
//       'صافي الساعات المتاحة',
//     ];
//     final copyRows = rows.map((r) => [
//       '${r['date_text']}', '${r['item_name']}', _fmt(r['raw']),
//       '${r['lines']}', _fmt(r['capacity']), _fmt(r['hours']),
//       _fmt(r['cumulative_required']), _fmt(r['cumulative_available']),
//       _fmt(r['net_available']),
//     ]).toList();
//     return Column(children: [
//       Padding(
//         padding: const EdgeInsets.all(8),
//         child: Wrap(spacing: 14, runSpacing: 6, children: [
//           Text('إجمالي الخام: ${_fmt(totalRaw)} طن', style: const TextStyle(fontWeight: FontWeight.bold)),
//           Text('إجمالي ساعات الإنتاج: ${_fmt(totalHours)} ساعة', style: const TextStyle(fontWeight: FontWeight.bold)),
//           Text('عدد نقاط العجز التراكمي: $critical', style: TextStyle(fontWeight: FontWeight.bold, color: critical > 0 ? Colors.red : Colors.green)),
//         ]),
//       ),
//       _tableToolbar('تحليل الطاقة حسب تاريخ الشحن والصنف', () => _copyTableToExcel(
//         'تحليل الطاقة', headers, copyRows,
//         ['الإجمالي', '', _fmt(totalRaw), '', '', _fmt(totalHours), '', '', ''],
//       )),
//       Expanded(
//         child: rows.isEmpty
//             ? const Center(child: Text('حدد الأوردرات أولاً لعرض تحليل الطاقة.'))
//             : Scrollbar(controller: _capacityScroll, child: SingleChildScrollView(
//                 controller: _capacityScroll,
//                 scrollDirection: Axis.vertical,
//                 child: SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: DataTable(
//                     headingRowColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.surfaceContainerHighest),
//                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
//                     rows: rows.map((r) {
//                       final deficit = _n(r['net_available']) < -0.0001;
//                       return DataRow(
//                         color: deficit ? const WidgetStatePropertyAll(Color(0x1FFF0000)) : null,
//                         cells: [
//                           DataCell(Text('${r['date_text']}')),
//                           DataCell(Text('${r['item_name']}')),
//                           DataCell(Text(_fmt(r['raw']))),
//                           DataCell(Text('${r['lines']}')),
//                           DataCell(Text(_fmt(r['capacity']))),
//                           DataCell(Text(_fmt(r['hours']))),
//                           DataCell(Text(_fmt(r['cumulative_required']))),
//                           DataCell(Text(_fmt(r['cumulative_available']))),
//                           DataCell(Text(_fmt(r['net_available']), style: TextStyle(color: deficit ? Colors.red : null, fontWeight: FontWeight.bold))),
//                         ],
//                       );
//                     }).toList(),
//                   ),
//                 ),
//               )),
//       ),
//       Padding(
//         padding: const EdgeInsets.all(8),
//         child: const Text('القيمة السالبة في صافي الساعات تعني أن الطلب التراكمي حتى تاريخ الشحن أكبر من ساعات التشغيل المتاحة حتى هذا التاريخ. هذا تحليل ضغط الطاقة وليس توزيع خطة التشغيل اليومية.'),
//       ),
//     ]);
//   }

//   Widget _itemFilter(String value, ValueChanged<String?> onChanged) {
//     final options = _items
//         .where((i) => _displayOrders.any((o) =>
//             _canonicalItemCode(o['Items']) == '${i['item_code']}' &&
//             _gradeCode(o['Class']) == 'G1'))
//         .toList();
//     final valid = options.any((i) => '${i['item_code']}' == value);
//     return SizedBox(
//       height: 38,
//       child: DropdownButtonFormField<String>(
//         value: value == '__all__' || !valid ? '__all__' : value,
//         isExpanded: true,
//         decoration: const InputDecoration(
//             hintText: 'كل الأصناف',
//             border: OutlineInputBorder(),
//             isDense: true,
//             contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//             prefixIcon: Icon(Icons.filter_alt_outlined, size: 17)),
//         items: [
//           const DropdownMenuItem(value: '__all__', child: Text('كل الأصناف')),
//           ...options.map((i) => DropdownMenuItem(
//               value: '${i['item_code']}', child: Text('${i['item_name']}'))),
//         ],
//         onChanged: onChanged,
//       ),
//     );
//   }

//   Widget _compactDateButton(String label, DateTime date, VoidCallback onTap) {
//     return OutlinedButton(
//       onPressed: onTap,
//       style: OutlinedButton.styleFrom(
//         minimumSize: const Size(0, 38),
//         padding: const EdgeInsets.symmetric(horizontal: 8),
//         visualDensity: VisualDensity.compact,
//         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//       ),
//       child: Text('$label ${_iso(date)}', style: const TextStyle(fontSize: 11)),
//     );
//   }

//   Widget _ordersTab() {
//     final visibleOrders = _ordersGroupedBySerial();
//     final totalPallets = visibleOrders.fold<double>(
//         0, (sum, o) => sum + _n(o['pallets']));
//     final totalGrade1 = visibleOrders.fold<double>(
//         0, (sum, o) => sum + _n(o['product_tons']));
//     final totalRaw = visibleOrders.fold<double>(
//         0, (sum, o) => sum + _n(o['raw_tons']));
//     final visibleSelectionKeys = visibleOrders
//         .map((o) => '${o['selection_key']}')
//         .toSet();
//     final selectedCount = visibleOrders
//         .where((o) => o['selected'] == true)
//         .map((o) => '${o['selection_key']}')
//         .toSet()
//         .length;
//     final allVisibleSelected =
//         visibleSelectionKeys.isNotEmpty && selectedCount == visibleSelectionKeys.length;

//     const headers = [
//       'تحديد',
//       'رقم الأوردر',
//       'العميل',
//       'الصنف',
//       'الحالة',
//       'تاريخ الشحن',
//       'مطلوب درجة أولى (بالتات)',
//       'مطلوب درجة أولى (طن)',
//       'خام مطلوب (طن)',
//     ];

//     final copyRows = visibleOrders.map((o) => [
//       o['selected'] == true ? 'محدد' : 'غير محدد',
//       '${o['Serial']}',
//       '${o['CustomerName']}',
//       '${o['Items']}',
//       '${o['status']}',
//       '${o['planning_shipping_date'] ?? o['ShippingDate']}',
//       _fmt(o['pallets']),
//       _fmt(o['product_tons']),
//       _fmt(o['raw_tons']),
//     ]).toList();

//     return Column(children: [
//       // Compact plan controls: dates and plan name share one line.
//       Padding(
//         padding: const EdgeInsets.fromLTRB(8, 5, 8, 2),
//         child: Row(children: [
//           Expanded(
//             flex: 3,
//             child: TextField(
//               controller: _planName,
//               style: const TextStyle(fontSize: 13),
//               decoration: const InputDecoration(
//                 labelText: 'اسم الخطة', isDense: true,
//                 contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
//                 border: OutlineInputBorder(),
//               ),
//             ),
//           ),
//           const SizedBox(width: 6),
//           _compactDateButton('من', _from, () => _datePick(true)),
//           const SizedBox(width: 5),
//           _compactDateButton('إلى', _to, () => _datePick(false)),
//         ]),
//       ),
//       // Status and item filters share a single compact row.
//       Padding(
//         padding: const EdgeInsets.fromLTRB(8, 3, 8, 1),
//         child: Row(children: [
//           const Text('الحالة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
//           const SizedBox(width: 5),
//           ...[
//             ('__all__', 'الكل'), ('خطة', 'خطة'),
//             ('انتظار', 'انتظار'), ('تحت التشغيل', 'تشغيل'),
//           ].map((entry) => Padding(
//             padding: const EdgeInsetsDirectional.only(end: 4),
//             child: ChoiceChip(
//               label: Text(entry.$2, style: const TextStyle(fontSize: 11)),
//               visualDensity: VisualDensity.compact,
//               materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//               padding: const EdgeInsets.symmetric(horizontal: 5),
//               labelPadding: EdgeInsets.zero,
//               selected: _ordersStatusFilter == entry.$1,
//               onSelected: (_) => setState(() => _ordersStatusFilter = entry.$1),
//             ),
//           )),
//           const SizedBox(width: 5),
//           Expanded(child: _itemFilter(_ordersItemFilter,
//               (v) => setState(() => _ordersItemFilter = v ?? '__all__'))),
//         ]),
//       ),
//       _tableToolbar(
//         'الأوردرات (${visibleOrders.length}) — المحدد: $selectedCount',
//         () => _copyTableToExcel('الأوردرات', headers, copyRows,
//           ['الإجمالي', '', '', '', '', '', _fmt(totalPallets), _fmt(totalGrade1), _fmt(totalRaw)]),
//       ),
//       Expanded(
//         child: visibleOrders.isEmpty
//             ? const Center(
//                 child: Text('لا توجد أوردرات تطابق فلاتر العرض المحددة.'))
//             : Scrollbar(
//                 controller: _ordersScroll,
//                 child: SingleChildScrollView(
//                   controller: _ordersScroll,
//                   scrollDirection: Axis.vertical,
//                   child: SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: DataTable(
//                       headingRowHeight: 38,
//                       dataRowMinHeight: 34,
//                       dataRowMaxHeight: 42,
//                       horizontalMargin: 10,
//                       columnSpacing: 18,
//                       headingRowColor: WidgetStatePropertyAll(
//                           Theme.of(context).colorScheme.surfaceContainerHighest),
//                       columns: [
//                         DataColumn(
//                           label: Checkbox(
//                             value: allVisibleSelected
//                                 ? true
//                                 : selectedCount > 0
//                                     ? null
//                                     : false,
//                             tristate: true,
//                             onChanged: (v) {
//                               final keys = visibleOrders
//                                   .map((o) => '${o['selection_key']}')
//                                   .toSet();
//                               setState(() {
//                                 if (v == true) {
//                                   _selectedOrderKeys.addAll(keys);
//                                 } else {
//                                   _selectedOrderKeys.removeAll(keys);
//                                 }
//                                 _orders = _selectedRows();
//                               });
//                             },
//                           ),
//                         ),
//                         ...headers.skip(1).map((h) => DataColumn(label: Text(h))),
//                       ],
//                       rows: [
//                         ...visibleOrders.map((o) => DataRow(cells: [
//                               DataCell(Checkbox(
//                                 value: o['selected'] == true,
//                                 onChanged: (v) => _toggleOrderSelection(
//                                     '${o['selection_key']}', v == true),
//                               )),
//                               DataCell(Text('${o['Serial']}')),
//                               DataCell(Text('${o['CustomerName']}')),
//                               DataCell(Text('${o['Items']}')),
//                               DataCell(Text('${o['status']}')),
//                               DataCell(Text('${o['planning_shipping_date'] ?? o['ShippingDate']}')),
//                               DataCell(Text(_fmt(o['pallets']))),
//                               DataCell(Text(_fmt(o['product_tons']))),
//                               DataCell(Text(_fmt(o['raw_tons']))),
//                             ])),
//                         DataRow(
//                           color: WidgetStatePropertyAll(
//                               Theme.of(context).colorScheme.surfaceContainerHighest),
//                           cells: [
//                             const DataCell(Text('')),
//                             const DataCell(Text('الإجمالي',
//                                 style: TextStyle(fontWeight: FontWeight.bold))),
//                             const DataCell(Text('')),
//                             const DataCell(Text('')),
//                             const DataCell(Text('')),
//                             const DataCell(Text('')),
//                             DataCell(Text(_fmt(totalPallets))),
//                             DataCell(Text(_fmt(totalGrade1))),
//                             DataCell(Text(_fmt(totalRaw))),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//       ),
//       Container(
//         width: double.infinity,
//         decoration: BoxDecoration(
//           color: Theme.of(context).colorScheme.surfaceContainerHighest,
//           border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
//         ),
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//         child: Wrap(
//           alignment: WrapAlignment.spaceBetween,
//           spacing: 20,
//           runSpacing: 6,
//           children: [
//             const Text('إجمالي النتائج المعروضة',
//                 style: TextStyle(fontWeight: FontWeight.bold)),
//             Text('بالتات: ${_fmt(totalPallets)}',
//                 style: const TextStyle(fontWeight: FontWeight.bold)),
//             Text('الدرجة الأولى: ${_fmt(totalGrade1)} طن',
//                 style: const TextStyle(fontWeight: FontWeight.bold)),
//             Text('الخام المطلوب: ${_fmt(totalRaw)} طن',
//                 style: const TextStyle(fontWeight: FontWeight.bold)),
//           ],
//         ),
//       ),
//       Padding(
//         padding: const EdgeInsets.fromLTRB(8, 4, 8, 5),
//         child: SizedBox(
//           width: double.infinity,
//           height: 36,
//           child: FilledButton.icon(
//             onPressed: _saving ? null : _createPlan,
//             icon: _saving
//                 ? const SizedBox(
//                     width: 18,
//                     height: 18,
//                     child: CircularProgressIndicator(strokeWidth: 2))
//                 : const Icon(Icons.auto_awesome),
//             label: const Text('إنشاء خطة مقترحة', style: TextStyle(fontSize: 12)),
//           ),
//         ),
//       ),
//     ]);
//   }

//   Widget _settingsTab() {
//     return ListView(padding: const EdgeInsets.all(10), children: [
//       ListTile(
//         title: const Text('ساعات التشغيل اليومية'),
//         subtitle: Text(
//             '${_fmt(_dailyOperatingHours, 2)} ساعة يومياً — تُستخدم في حساب الطاقة المتاحة لكل يوم عمل'),
//         trailing: IconButton(
//             icon: const Icon(Icons.edit),
//             onPressed: () async {
//               final v = await _numberDialog(
//                   'عدد ساعات التشغيل اليومية', _dailyOperatingHours.toString());
//               if (v == null) return;
//               if (v <= 0 || v > 24) {
//                 _toast('أدخل عدداً أكبر من صفر ولا يتجاوز 24 ساعة.');
//                 return;
//               }
//               try {
//                 await db.from('citrus_planning_settings').update({
//                   'daily_operating_hours': v,
//                 }).eq('setting_id', true);
//                 setState(() => _dailyOperatingHours = v);
//                 _toast('تم حفظ ساعات التشغيل اليومية.');
//               } catch (e) {
//                 _toast('تعذر حفظ ساعات التشغيل. نفّذ تحديث SQL أولاً: $e');
//               }
//             }),
//       ),
//       ListTile(
//         title: const Text('عدد أيام أمامية'),
//         subtitle: Text('$_forwardPlanningDays يوم — يسمح باستخدام فائض اليوم لتقديم أوردرات قريبة دون تجاوز أولوية مواعيد الشحن الأقرب'),
//         trailing: IconButton(
//           icon: const Icon(Icons.edit),
//           onPressed: () async {
//             final value = await _numberDialog('عدد أيام أمامية', '$_forwardPlanningDays');
//             if (value == null) return;
//             if (value < 0 || value > 60) {
//               _toast('أدخل قيمة من صفر إلى 60 يوماً.');
//               return;
//             }
//             try {
//               await db.from('citrus_planning_settings').update({
//                 'forward_planning_days': value.round(),
//               }).eq('setting_id', true);
//               setState(() => _forwardPlanningDays = value.round());
//               _toast('تم حفظ عدد الأيام الأمامية.');
//             } catch (e) {
//               _toast('تعذر حفظ الإعداد. نفّذ تحديث SQL المرفق أولاً: $e');
//             }
//           },
//         ),
//       ),
//       ListTile(
//           title: const Text('مدة تغيير الصنف'),
//           subtitle: Text('$_changeover دقيقة — يتوقف الخطان معاً'),
//           trailing: IconButton(
//               icon: const Icon(Icons.edit),
//               onPressed: () async {
//                 final v = await _numberDialog(
//                     'مدة تغيير الصنف بالدقائق', '$_changeover');
//                 if (v == null) return;
//                 await db.from('citrus_planning_settings').update(
//                     {'changeover_minutes': v.round()}).eq('setting_id', true);
//                 setState(() => _changeover = v.round());
//               })),
//       ListTile(
//           title: const Text('القطف قبل التشغيل'),
//           subtitle: Text('$_pickLead يوم'),
//           trailing: IconButton(
//               icon: const Icon(Icons.edit),
//               onPressed: () async {
//                 final v =
//                     await _numberDialog('عدد أيام القطف المسبق', '$_pickLead');
//                 if (v == null) return;
//                 await db.from('citrus_planning_settings').update(
//                     {'pick_lead_days': v.round()}).eq('setting_id', true);
//                 setState(() => _pickLead = v.round());
//               })),
//       const Divider(),
//       const Text('طاقة الأصناف — طن خام/ساعة لكل خط',
//           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//       ..._items.map((item) => Card(
//               child: ListTile(
//             title: Text('${item['item_name']}'),
//             subtitle: Text('الخط 1: ${_fmt(item['line1_raw_tph'], 1)}'
//                 ' • كفاءة ${_fmt(item['line1_efficiency_pct'], 1)}%'
//                 '\nالخط 2: ${_fmt(item['line2_raw_tph'], 1)}'
//                 ' • كفاءة ${_fmt(item['line2_efficiency_pct'], 1)}%'
//                 '\nوزن البالتة: ${_fmt(item['pallet_weight_kg'], 1)} كجم'),
//             trailing: IconButton(
//                 icon: const Icon(Icons.edit), onPressed: () => _editItem(item)),
//           ))),
//       const Divider(),
//       const Text('نسبة إنتاج الدرجة الأولى فقط',
//           style: TextStyle(fontWeight: FontWeight.bold)),
//       ..._items.map((item) {
//         final code = '${item['item_code']}';
//         return ListTile(
//           dense: true,
//           title: Text('${item['item_name']}'),
//           subtitle: const Text('نسبة الدرجة الأولى من الخام'),
//           trailing: Row(mainAxisSize: MainAxisSize.min, children: [
//             Text('${_fmt(_gradePct(code, 'G1'), 2)}%'),
//             IconButton(
//                 icon: const Icon(Icons.edit),
//                 onPressed: () => _editGrade1Yield(item)),
//           ]),
//         );
//       }),
//       const Padding(
//         padding: EdgeInsets.all(12),
//         child: Text(
//             'لا تدخل العبوات أو الأحجام في هذه المرحلة. يتم التخطيط بالطن الخام والطن المتوقع من الدرجة الأولى فقط.'),
//       ),
//     ]);
//   }

//   Widget _plansTab() {
//     return ListView(
//       padding: const EdgeInsets.all(10),
//       children: _plans.map((p) {
//         final id = '${p['plan_id']}';
//         final status = '${p['status']}';
//         final name = '${p['plan_name']}';
//         final selected = _selectedPlanId == id;
//         return Card(
//           color: selected
//               ? Theme.of(context).colorScheme.primaryContainer
//               : null,
//           child: ListTile(
//             onTap: () => _loadPlanDetails(id, openPreview: true),
//             title: Text('$name — إصدار ${p['version_no']}'),
//             subtitle: Text('${p['date_from']} إلى ${p['date_to']} • $status'),
//             leading: Icon(
//               status == 'approved' ? Icons.verified : Icons.event_note,
//               color: status == 'approved' ? Colors.green : null,
//             ),
//             trailing: PopupMenuButton<String>(
//               onSelected: (v) {
//                 if (v == 'view') _loadPlanDetails(id, openPreview: true);
//                 if (v == 'approve') _approve(id);
//                 if (v == 'delete') _deletePlan(id, name, status);
//               },
//               itemBuilder: (_) => [
//                 const PopupMenuItem(value: 'view', child: Text('عرض الخطة')),
//                 if (status != 'approved')
//                   const PopupMenuItem(
//                       value: 'approve', child: Text('اعتماد الخطة')),
//                 const PopupMenuItem(
//                   value: 'delete',
//                   child: Row(children: [
//                     Icon(Icons.delete_outline, color: Colors.red),
//                     SizedBox(width: 8),
//                     Text('حذف الخطة', style: TextStyle(color: Colors.red)),
//                   ]),
//                 ),
//               ],
//             ),
//           ),
//         );
//       }).toList(),
//     );
//   }

//   Widget _delaysTab() {
//     const headers = [
//       'النوع',
//       'رقم الأوردر',
//       'العميل',
//       'الصنف',
//       'تاريخ الشحن',
//       'تاريخ الإنتاج',
//       'الفرق (يوم)',
//       'خام (طن)',
//       'درجة أولى (طن)',
//     ];
//     String kindLabel(dynamic kind) =>
//         kind == 'after_ship' ? 'إنتاج بعد الشحن' : 'إنتاج يوم الشحن';
//     List<String> cells(Map<String, dynamic> d) => [
//           kindLabel(d['kind']),
//           '${d['serial']}',
//           '${d['customer']}',
//           '${d['item']}',
//           '${d['ship_date']}',
//           '${d['work_date']}',
//           '${d['days_vs_ship']}',
//           _fmt(d['raw']),
//           _fmt(d['g1']),
//         ];
//     final totalRaw = _planDelays.fold<double>(0, (sum, d) => sum + _n(d['raw']));
//     final totalG1 = _planDelays.fold<double>(0, (sum, d) => sum + _n(d['g1']));

//     Widget summaryCard(String title, String kind, Color color) {
//       return Expanded(
//         child: Card(
//           color: color,
//           child: Padding(
//             padding: const EdgeInsets.all(10),
//             child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 4),
//               Text('${_delayOrdersCount(kind)} أوردر'),
//               Text('${_fmt(_delayRaw(kind))} طن خام'),
//             ]),
//           ),
//         ),
//       );
//     }

//     return Column(children: [
//       Padding(
//         padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
//         child: Row(children: [
//           summaryCard('إنتاج بعد الشحن (متأخر فعلياً)', 'after_ship',
//               const Color(0x33FF0000)),
//           summaryCard('إنتاج يوم الشحن (بدون هامش أمان)', 'on_ship_day',
//               const Color(0x33FF9800)),
//         ]),
//       ),
//       if (_planSummary.isEmpty)
//         const Expanded(
//             child: Center(child: Text('أنشئ خطة مقترحة أولاً لعرض التأخيرات.')))
//       else if (_planDelays.isEmpty)
//         const Expanded(
//             child: Center(
//                 child: Text('لا توجد تأخيرات: كل الإنتاج قبل يوم الشحن.')))
//       else ...[
//         _tableToolbar(
//           'تفاصيل التأخيرات لآخر خطة مقترحة (${_planDelays.length} سطر)',
//           () => _copyTableToExcel(
//             'تفاصيل التأخيرات',
//             headers,
//             _planDelays.map(cells).toList(),
//             ['الإجمالي', '', '', '', '', '', '', _fmt(totalRaw), _fmt(totalG1)],
//           ),
//         ),
//         Expanded(
//           child: Scrollbar(
//             controller: _delaysScroll,
//             child: SingleChildScrollView(
//               controller: _delaysScroll,
//               scrollDirection: Axis.vertical,
//               child: SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: DataTable(
//                   columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
//                   rows: _planDelays.map((d) {
//                     final after = d['kind'] == 'after_ship';
//                     return DataRow(
//                       color: WidgetStatePropertyAll(
//                           after ? const Color(0x1FFF0000) : const Color(0x1FFF9800)),
//                       cells: cells(d).map((c) => DataCell(Text(c))).toList(),
//                     );
//                   }).toList(),
//                 ),
//               ),
//             ),
//           ),
//         ),
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.all(10),
//           color: Theme.of(context).colorScheme.surfaceContainerHighest,
//           child: const Text(
//             'الفرق = يوم الإنتاج − يوم الشحن (0 = يوم الشحن نفسه، 1 = بعده بيوم). '
//             'تُحسب من آخر خطة مقترحة، وتتجدد عند كل إنشاء خطة.',
//             style: TextStyle(fontSize: 11),
//           ),
//         ),
//       ],
//     ]);
//   }

//   Widget _previewTab() {
//     final selectedPlan = _plans.cast<Map<String, dynamic>?>().firstWhere(
//       (p) => p != null && '${p['plan_id']}' == (_selectedPlanId ?? ''),
//       orElse: () => _plans.isEmpty ? null : _plans.first,
//     );

//     final segments = _selectedPlanSegments;
//     final groupedSegments = <String, List<Map<String, dynamic>>>{};
//     for (final segment in segments) {
//       final key = '${segment['work_date']}|${segment['item_code']}';
//       groupedSegments.putIfAbsent(key, () => []).add(segment);
//     }
//     final previewRows = groupedSegments.values.map((parts) {
//       final first = parts.first;
//       final allocations = <dynamic>[];
//       final lineTotals = <int, Map<String, dynamic>>{};
//       var raw = 0.0;
//       var grade1 = 0.0;
//       var productionHours = 0.0;
//       var changeoverMinutes = 0;
//       for (final part in parts) {
//         raw += _n(part['planned_raw_tons']);
//         grade1 += _n(part['projected_grade1_tons']);
//         changeoverMinutes += _n(part['changeover_before_minutes']).round();
//         allocations.addAll(part['citrus_plan_order_allocations'] as List? ?? []);
//         final partLines = (part['citrus_plan_segment_lines'] as List? ?? []);
//         var partCapacity = 0.0;
//         for (final line in partLines) {
//           partCapacity += _n(line['raw_tph']) * _n(line['efficiency_pct']) / 100;
//         }
//         if (partCapacity > 0) productionHours += _n(part['planned_raw_tons']) / partCapacity;
//         for (final line in partLines) {
//           final no = _n(line['line_no']).toInt();
//           final total = lineTotals.putIfAbsent(no, () => {
//             'line_no': no,
//             'is_running': false,
//             'planned_raw_tons': 0.0,
//           });
//           total['is_running'] = total['is_running'] == true || line['is_running'] == true;
//           total['planned_raw_tons'] = _n(total['planned_raw_tons']) + _n(line['planned_raw_tons']);
//         }
//       }
//       final uniqueOrders = allocations
//           .map((a) => '${a['source_sub_id'] ?? a['source_serial'] ?? ''}')
//           .where((v) => v.isNotEmpty)
//           .toSet();
//       final lines = lineTotals.values.toList()..sort((a, b) => _n(a['line_no']).compareTo(_n(b['line_no'])));
//       return <String, dynamic>{
//         'work_date': first['work_date'],
//         'sequence_no': parts.map((p) => _n(p['sequence_no']).toInt()).reduce((a, b) => a < b ? a : b),
//         'item_code': first['item_code'],
//         'raw': raw,
//         'grade1': grade1,
//         'production_hours': productionHours,
//         'order_count': uniqueOrders.length,
//         'segment_count': parts.length,
//         'changeover_minutes': changeoverMinutes,
//         'lines': lines,
//       };
//     }).toList()
//       ..sort((a, b) {
//         final dateCompare = '${a['work_date']}'.compareTo('${b['work_date']}');
//         if (dateCompare != 0) return dateCompare;
//         return _n(a['sequence_no']).compareTo(_n(b['sequence_no']));
//       });
//     final dailyProductionHours = <String, double>{};
//     final dailyChangeoverMinutes = <String, int>{};
//     for (final row in previewRows) {
//       final key = '${row['work_date']}';
//       dailyProductionHours[key] =
//           (dailyProductionHours[key] ?? 0) + _n(row['production_hours']);
//       dailyChangeoverMinutes[key] =
//           (dailyChangeoverMinutes[key] ?? 0) + _n(row['changeover_minutes']).round();
//     }
//     for (final row in previewRows) {
//       final key = '${row['work_date']}';
//       final dayHours = dailyProductionHours[key] ?? 0;
//       final changeoverHours = (dailyChangeoverMinutes[key] ?? 0) / 60.0;
//       row['daily_production_hours'] = dayHours;
//       row['daily_changeover_hours'] = changeoverHours;
//       // Shift utilization counts both productive running time and the
//       // necessary changeover time. With two items, a 30-minute changeover
//       // is planned time, not idle waste.
//       final planHours = _selectedPlanDailyHours > 0
//           ? _selectedPlanDailyHours
//           : _dailyOperatingHours;
//       row['daily_utilization_pct'] = planHours <= 0
//           ? 0
//           : ((dayHours + changeoverHours) / planHours * 100).clamp(0, 100);
//       row['daily_productive_pct'] =
//           planHours <= 0 ? 0 : (dayHours / planHours * 100).clamp(0, 100);
//       row['idle_hours'] =
//           (planHours - dayHours - changeoverHours).clamp(0.0, planHours);
//     }
//     final totalRaw = previewRows.fold<double>(0, (sum, row) => sum + _n(row['raw']));
//     final totalGrade1 = previewRows.fold<double>(0, (sum, row) => sum + _n(row['grade1']));
//     final headers = [
//       'التاريخ', 'الترتيب', 'الصنف', 'خام مخطط (طن)',
//       'درجة أولى متوقعة (طن)', 'ساعات إنتاج الصنف', 'استغلال اليوم %', 'إنتاج فعلي %',
//       'الهادر (ساعة)', 'عدد الأوردرات', 'عدد المقاطع', 'تغيير صنف (دقيقة)', 'الخطوط',
//     ];
//     final copyRows = previewRows.map((row) {
//       final lines = row['lines'] as List<Map<String, dynamic>>;
//       return [
//         '${row['work_date']}', '${row['sequence_no']}',
//         '${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}',
//         _fmt(row['raw']), _fmt(row['grade1']), _fmt(row['production_hours']),
//         _fmt(row['daily_utilization_pct']), _fmt(row['daily_productive_pct']),
//         _fmt(row['idle_hours']),
//         '${row['order_count']}', '${row['segment_count']}', '${row['changeover_minutes']}',
//         lines.map((l) => 'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)').join(' / '),
//       ];
//     }).toList();

//     return Column(
//       children: [
//         Padding(
//           padding: const EdgeInsets.all(8),
//           child: Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   selectedPlan == null
//                       ? 'لا توجد خطة محفوظة للمعاينة'
//                       : 'معاينة: ${selectedPlan['plan_name']} • ${selectedPlan['date_from']} إلى ${selectedPlan['date_to']}',
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//               ),
//               if (_plans.isNotEmpty)
//                 DropdownButton<String>(
//                   value: _plans.any((p) => '${p['plan_id']}' == _selectedPlanId)
//                       ? _selectedPlanId
//                       : '${_plans.first['plan_id']}',
//                   hint: const Text('اختر خطة'),
//                   items: _plans.map((p) => DropdownMenuItem<String>(
//                     value: '${p['plan_id']}',
//                     child: Text('${p['plan_name']}'),
//                   )).toList(),
//                   onChanged: (id) {
//                     if (id != null) _loadPlanDetails(id);
//                   },
//                 ),
//             ],
//           ),
//         ),
//         if (_planDetailsLoading)
//           const Expanded(child: Center(child: CircularProgressIndicator()))
//         else if (selectedPlan == null)
//           const Expanded(child: Center(child: Text('أنشئ خطة أولاً لعرضها هنا.')))
//         else if (segments.isEmpty)
//           const Expanded(child: Center(child: Text('لا توجد تفاصيل محفوظة لهذه الخطة.')))
//         else ...[
//           _tableToolbar(
//             'تفاصيل الخطة المجمعة (${previewRows.length} يوم/صنف)',
//             () => _copyTableToExcel('معاينة الخطة', headers, copyRows, [
//               'الإجمالي', '', '', _fmt(totalRaw), _fmt(totalGrade1), '', '', '', '', '', '', '', ''
//             ]),
//           ),
//           Expanded(
//             child: Scrollbar(
//               controller: _previewScroll,
//               child: SingleChildScrollView(
//                 controller: _previewScroll,
//                 scrollDirection: Axis.vertical,
//                 child: SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: DataTable(
//                     columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
//                     rows: previewRows.map((row) {
//                       final lines = row['lines'] as List<Map<String, dynamic>>;
//                       final utilization = _n(row['daily_utilization_pct']);
//                       return DataRow(
//                         color: utilization < 98 || utilization > 101
//                             ? const WidgetStatePropertyAll(Color(0x1FFF0000))
//                             : null,
//                         cells: [
//                         DataCell(Text('${row['work_date']}')),
//                         DataCell(Text('${row['sequence_no']}')),
//                         DataCell(Text('${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}')),
//                         DataCell(Text(_fmt(row['raw']))),
//                         DataCell(Text(_fmt(row['grade1']))),
//                         DataCell(Text(_fmt(row['production_hours']))),
//                         DataCell(Text('${_fmt(row['daily_utilization_pct'])}%')),
//                         DataCell(Text('${_fmt(row['daily_productive_pct'])}%')),
//                         DataCell(Text(_fmt(row['idle_hours']))),
//                         DataCell(Text('${row['order_count']}')),
//                         DataCell(Text('${row['segment_count']}')),
//                         DataCell(Text('${row['changeover_minutes']}')),
//                         DataCell(Text(lines.map((l) =>
//                           'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)'
//                         ).join(' / '))),
//                       ]);
//                     }).toList(),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(10),
//             color: Theme.of(context).colorScheme.surfaceContainerHighest,
//             child: Wrap(
//               alignment: WrapAlignment.spaceBetween,
//               children: [
//                 Text('إجمالي الخام: ${_fmt(totalRaw)} طن',
//                     style: const TextStyle(fontWeight: FontWeight.bold)),
//                 Text('إجمالي الدرجة الأولى: ${_fmt(totalGrade1)} طن',
//                     style: const TextStyle(fontWeight: FontWeight.bold)),
//                 const Text('استغلال الوردية = (ساعات الإنتاج + وقت تغيير الصنف) ÷ ساعات التشغيل اليومية. الهادر هو الوقت غير المستغل بعد خصم تغيير الصنف.',
//                     style: TextStyle(fontSize: 11)),
//               ],
//             ),
//           ),
//         ],
//       ],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         appBar: AppBar(
//           toolbarHeight: 46,
//           title: const Text('تخطيط إنتاج الموالح', style: TextStyle(fontSize: 16)),
//           actions: [
//             IconButton(onPressed: _load, icon: const Icon(Icons.refresh))
//           ],
//           bottom: PreferredSize(
//             preferredSize: const Size.fromHeight(38),
//             child: SizedBox(height: 38, child: TabBar(
//               controller: _tabs, isScrollable: true,
//               labelPadding: const EdgeInsets.symmetric(horizontal: 12),
//               indicatorSize: TabBarIndicatorSize.label,
//               tabs: const [
//                 Tab(height: 36, text: 'الأوردرات'),
//                 Tab(height: 36, text: 'تحليل الطاقة'),
//                 Tab(height: 36, text: 'الإعدادات'),
//                 Tab(height: 36, text: 'الخطط'),
//                 Tab(height: 36, text: 'المعاينة'),
//                 Tab(height: 36, text: 'التأخيرات'),
//               ],
//             )),
//           ),
//         ),
//         body: _loading
//             ? const Center(child: CircularProgressIndicator())
//             : _error != null
//                 ? Center(
//                     child: Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Text(_error!, textAlign: TextAlign.center)))
//                 : TabBarView(controller: _tabs, children: [
//                     _ordersTab(),
//                     _capacityAnalysisTab(),
//                     _settingsTab(),
//                     _plansTab(),
//                     _previewTab(),
//                     _delaysTab(),
//                   ]),
//       ),
//     );
//   }
// }
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:supabase_flutter/supabase_flutter.dart';

class CitrusPlanningPage extends StatefulWidget {
  const CitrusPlanningPage({super.key});

  @override
  State<CitrusPlanningPage> createState() => _CitrusPlanningPageState();
}

class _CitrusPlanningPageState extends State<CitrusPlanningPage>
    with SingleTickerProviderStateMixin {
  final SupabaseClient db = Supabase.instance.client;
  late final TabController _tabs;

  bool _loading = false;
  bool _saving = false;
  String? _error;

  DateTime _from = DateTime.now();
  DateTime _to = DateTime.now().add(const Duration(days: 7));

  List<Map<String, dynamic>> _orders = []; // Accepted actual orders used by planning engine
  List<Map<String, dynamic>> _displayOrders = []; // All eligible view8 orders shown in Orders tab
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _grades = [];
  List<Map<String, dynamic>> _plans = [];
  final Set<String> _selectedOrderKeys = {};
  String? _selectedPlanId;
  List<Map<String, dynamic>> _selectedPlanSegments = [];
  bool _planDetailsLoading = false;
  List<Map<String, dynamic>> _weekdayShifts = [];
  List<Map<String, dynamic>> _dailyShifts = [];

  final Map<String, double> _rawEdits = {};
  final Map<String, double> _line1EffEdits = {};
  final Map<String, double> _line2EffEdits = {};
  final TextEditingController _planName =
      TextEditingController(text: 'خطة تشغيل');
  int _changeover = 30;
  int _pickLead = 1;
  double _dailyOperatingHours = 9;
  int _forwardPlanningDays = 3;
  double _selectedPlanDailyHours = 0;
  String _ordersItemFilter = '__all__';
  String _ordersStatusFilter = '__all__';
  String _previewItemFilter = '__all__';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 6, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _planName.dispose();
    _capacityScroll.dispose();
    _ordersScroll.dispose();
    _delaysScroll.dispose();
    _previewScroll.dispose();
    super.dispose();
  }

  String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
  double _n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
  String _fmt(dynamic v, [int decimals = 2]) =>
      NumberFormat('#,##0.${'0' * decimals}').format(_n(v));

  /// The report uses Planning_Orders.workflow_status as the lifecycle source.
  /// Weekly planning rows keep their explicit 'خطة' status from view8.
  String _orderStatus(Map<String, dynamic> row) {
    final viewStatus = '${row['status'] ?? ''}'.trim();
    final actualOrder = row['ActualOrder'];
    final isWeeklyPlan = actualOrder == 0 ||
        actualOrder == false ||
        '$actualOrder'.trim() == '0' ||
        viewStatus == 'خطة';
    if (isWeeklyPlan) return viewStatus;

    final workflowStatus = '${row['workflow_status'] ?? ''}'.trim();
    return workflowStatus.isNotEmpty ? workflowStatus : 'انتظار';
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await Future.wait([
        db
            .from('view8')
            .select(
              'Serial,SubID,ShippingDate,CustomerName,Items,Class,PalletsCount,balance,AcceptedForOperation,status,workflow_status,ActualOrder',
            )
            .order('ShippingDate'),
        db.from('citrus_item_capacity').select().eq('active', true),
        db.from('citrus_item_grade_yields').select(),
        db
            .from('citrus_plans')
            .select()
            .order('created_at', ascending: false)
            .limit(50),
        db
            .from('citrus_planning_settings')
            .select()
            .eq('setting_id', true)
            .maybeSingle(),
        db.from('citrus_weekday_shifts').select(),
        db
            .from('citrus_daily_shifts')
            .select()
            .gte('work_date', _iso(_from))
            .lte('work_date', _iso(_to)),
      ]);

      final viewRows = List<Map<String, dynamic>>.from(res[0] as List);
      final orderIds = viewRows.map((r) => r['SubID']).where((v) => v != null).toSet().toList();
      final adjustedRows = orderIds.isEmpty
          ? <dynamic>[]
          : await db.from('Planning_Orders')
              .select('order_id, adjusted_shipping_date')
              .inFilter('order_id', orderIds);
      final adjustedDateById = <String, String>{};
      for (final item in adjustedRows) {
        final value = item['adjusted_shipping_date'];
        if (value != null && '$value'.trim().isNotEmpty) {
          adjustedDateById['${item['order_id']}'] = '$value'.substring(0, 10);
        }
      }
      for (final row in viewRows) {
        final isPlan = _orderStatus(row) == 'خطة';
        final originalDate = '${row['ShippingDate'] ?? ''}';
        final adjustedDate = adjustedDateById['${row['SubID']}'];
        row['planning_shipping_date'] = (!isPlan && adjustedDate != null)
            ? adjustedDate
            : (originalDate.isEmpty ? null : originalDate.substring(0, 10));
      }
      final eligibleRows = viewRows.where((r) {
        final status = _orderStatus(r);
        final effectiveDate = DateTime.tryParse('${r['planning_shipping_date'] ?? ''}');
        final inRange = effectiveDate != null &&
            !effectiveDate.isBefore(DateTime(_from.year, _from.month, _from.day)) &&
            !effectiveDate.isAfter(DateTime(_to.year, _to.month, _to.day));
        return inRange && const {'خطة', 'انتظار', 'تحت التشغيل'}.contains(status);
      }).toList();

      // Reject a complete non-plan order when its total required-production
      // balance is negative. Repeated view8 rows for the same item are counted
      // once (maximum balance), matching the order-group pallet calculation.
      final orderGroups = <String, List<Map<String, dynamic>>>{};
      for (final row in eligibleRows) {
        orderGroups.putIfAbsent(_orderSelectionKey(row), () => []).add(row);
      }
      final rejectedOrderKeys = <String>{};
      for (final entry in orderGroups.entries) {
        final rows = entry.value;
        if (rows.isEmpty || rows.every((r) => _orderStatus(r) == 'خطة')) {
          continue;
        }
        final itemGroups = <String, List<Map<String, dynamic>>>{};
        for (final row in rows) {
          itemGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
        }
        final totalRequired = itemGroups.values.fold<double>(0, (sum, group) {
          final values = group.map((r) => _n(r['balance']));
          return sum + (values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b));
        });
        if (totalRequired < 0) rejectedOrderKeys.add(entry.key);
      }
      _displayOrders = eligibleRows
          .where((r) => !rejectedOrderKeys.contains(_orderSelectionKey(r)))
          .toList();

      // Planning input is controlled by the user's row selections.
      final availableKeys = _displayOrders.map(_orderSelectionKey).toSet();
      _selectedOrderKeys.removeWhere((key) => !availableKeys.contains(key));
      _orders = _selectedRows();
      _items = List<Map<String, dynamic>>.from(res[1] as List);
      _grades = List<Map<String, dynamic>>.from(res[2] as List);
      // Seed missing item and Grade 1 master keys from the actual order rows.
      // Existing capacities and percentages are never overwritten.
      await _syncMasterKeysFromView8();
      _plans = List<Map<String, dynamic>>.from(res[3] as List);
      if (_plans.isNotEmpty) {
        final latestId = '${_plans.first['plan_id']}';
        if (_selectedPlanId == null ||
            !_plans.any((p) => '${p['plan_id']}' == _selectedPlanId)) {
          _selectedPlanId = latestId;
        }
        await _loadPlanDetails(_selectedPlanId!);
      } else {
        _selectedPlanId = null;
        _selectedPlanSegments = [];
      }
      _weekdayShifts = List<Map<String, dynamic>>.from(res[5] as List);
      _dailyShifts = List<Map<String, dynamic>>.from(res[6] as List);
      final settings = res[4] as Map<String, dynamic>?;
      if (settings != null) {
        _changeover = (settings['changeover_minutes'] as num?)?.toInt() ?? 30;
        _pickLead = (settings['pick_lead_days'] as num?)?.toInt() ?? 1;
        _dailyOperatingHours = _n(settings['daily_operating_hours'] ?? 9);
        _forwardPlanningDays =
            (settings['forward_planning_days'] as num?)?.toInt() ?? 3;
        _hangarCapacityRaw = _n(settings['hangar_capacity_raw_tons']);
      }
    } catch (e) {
      _error =
          'تعذر تحميل البيانات. تأكد من view8 وأسماء أعمدته وصلاحيات الجداول.\n$e';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _syncMasterKeysFromView8() async {
    if (_displayOrders.isEmpty) return;

    final itemRows = <String, Map<String, dynamic>>{};
    final gradeRows = <String, Map<String, dynamic>>{};

    for (final order in _displayOrders) {
      final sourceValue = '${order['Items'] ?? ''}'.trim();
      if (sourceValue.isEmpty) continue;
      final existingItem = _item(sourceValue);
      final sourceItem =
          existingItem == null ? sourceValue : '${existingItem['item_code']}';

      // Reuse an existing master item by code OR name; create only if absent.
      if (existingItem == null)
        itemRows.putIfAbsent(
            sourceItem,
            () => {
                  'item_code': sourceItem,
                  'item_name': sourceValue,
                  'line1_raw_tph': 0,
                  'line2_raw_tph': 0,
                  'pallet_weight_kg': 0,
                  'line1_efficiency_pct': 100,
                  'line2_efficiency_pct': 100,
                  'active': true,
                  'notes':
                      'Auto-created from view8; capacity requires configuration.',
                });

      const grade = 'G1';
      const gradeKeySuffix = '|G1';
      final gradeKey = '$sourceItem$gradeKeySuffix';
      gradeRows.putIfAbsent(
          gradeKey,
          () => {
                'item_code': sourceItem,
                'grade_code': grade,
                'grade_name': 'الدرجة الأولى',
                'yield_pct': 0,
              });
    }

    if (itemRows.isNotEmpty) {
      await db.from('citrus_item_capacity').upsert(
            itemRows.values.toList(),
            onConflict: 'item_code',
            ignoreDuplicates: true,
          );
    }

    if (gradeRows.isNotEmpty) {
      await db.from('citrus_item_grade_yields').upsert(
            gradeRows.values.toList(),
            onConflict: 'item_code,grade_code',
            ignoreDuplicates: true,
          );
    }

    // Reload canonical master rows, including any pre-existing configured data.
    final refreshed = await Future.wait([
      db.from('citrus_item_capacity').select().eq('active', true),
      db.from('citrus_item_grade_yields').select(),
    ]);
    _items = List<Map<String, dynamic>>.from(refreshed[0] as List);
    _grades = List<Map<String, dynamic>>.from(refreshed[1] as List);
  }

  String _norm(String? value) =>
      (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  Map<String, dynamic>? _item(String codeOrName) {
    final key = _norm(codeOrName);
    for (final x in _items) {
      if (_norm('${x['item_code']}') == key ||
          _norm('${x['item_name']}') == key) {
        return x;
      }
    }
    return null;
  }

  /// Resolve the order's Items value (which may be item_code OR item_name)
  /// to the canonical master item_code used by all planning tables.
  String _canonicalItemCode(dynamic orderItemValue) {
    final item = _item('${orderItemValue ?? ''}');
    return item == null
        ? '${orderItemValue ?? ''}'.trim()
        : '${item['item_code']}';
  }

  String _gradeCode(dynamic value) {
    final raw = '${value ?? ''}'
        .trim()
        .toLowerCase()
        .replaceAll('_', '')
        .replaceAll('-', '')
        .replaceAll(' ', '');
    // Normalize the actual labels commonly returned by view8, e.g. class1.
    if (raw == 'g1' ||
        raw == '1' ||
        raw == 'class1' ||
        raw.contains('اول') ||
        raw.contains('first')) return 'G1';
    if (raw == 'g2' ||
        raw == '2' ||
        raw == 'class2' ||
        raw.contains('ثان') ||
        raw.contains('second')) return 'G2';
    if (raw == 'g3' ||
        raw == '3' ||
        raw == 'class3' ||
        raw.contains('ثال') ||
        raw.contains('third')) return 'G3';
    if (raw == 'reject' ||
        raw == 'classreject' ||
        raw.contains('رفض') ||
        raw.contains('مرفوض')) return 'REJECT';
    return raw.isEmpty ? 'G1' : raw;
  }

  double _gradePct(String itemCode, String gradeCode) {
    for (final g in _grades) {
      if ('${g['item_code']}' == itemCode && '${g['grade_code']}' == gradeCode)
        return _n(g['yield_pct']);
    }
    return 0;
  }

  String _orderGroupKey(Map<String, dynamic> o) =>
      '${o['SubID'] ?? o['Serial'] ?? ''}|${_canonicalItemCode(o['Items'])}';

  // For weekly-plan orders use the order quantity. For all other statuses,
  // use the remaining required-production balance (never the original order qty).
  // Repeated view8 rows are counted once using the maximum value in the group.
  double _groupPallets(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) return 0;
    final isPlan = rows.every((row) => _orderStatus(row) == 'خطة');
    var maximum = double.negativeInfinity;
    for (final row in rows) {
      final value = isPlan ? _n(row['PalletsCount']) : _n(row['balance']);
      if (value > maximum) maximum = value;
    }
    return maximum.isFinite ? maximum : 0;
  }

  double _orderGroupProductTons(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) return 0;
    final item = _item(_canonicalItemCode(rows.first['Items']));
    final palletWeightKg = _n(item?['pallet_weight_kg']);
    return _groupPallets(rows) * palletWeightKg / 1000;
  }

  double _orderGrade1Tons(Map<String, dynamic> order) {
    final key = _orderGroupKey(order);
    final rows = _orders
        .where((row) =>
            _orderGroupKey(row) == key && _gradeCode(row['Class']) == 'G1')
        .toList();
    return _orderGroupProductTons(rows.isEmpty ? [order] : rows);
  }

  /// Sum each distinct order group once, then convert G1 product tons to raw tons.
  double _grade1DemandForRows(List<Map<String, dynamic>> rows) {
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final row in rows.where((o) => _gradeCode(o['Class']) == 'G1')) {
      groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
    }
    return groups.values
        .fold<double>(0, (sum, group) => sum + _orderGroupProductTons(group));
  }

  double _rawNeedForOrder(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) return 0;
    final item = _canonicalItemCode(rows.first['Items']);
    final grade1Yield = _gradePct(item, 'G1');
    if (grade1Yield <= 0) return 0;
    return _grade1DemandForRows(rows) / (grade1Yield / 100);
  }

  double _lineEfficiency(String itemCode, int line) {
    final item = _item(itemCode);
    if (item == null) return 0;
    return line == 1
        ? (_line1EffEdits[itemCode] ?? _n(item['line1_efficiency_pct']))
        : (_line2EffEdits[itemCode] ?? _n(item['line2_efficiency_pct']));
  }

  double _effectiveCapacity(Map<String, dynamic> item) {
    final code = '${item['item_code']}';
    return _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100 +
        _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
  }

  int _minutesForDate(DateTime date) {
    final key = _iso(date);
    // A date-specific record can mark a day as non-working. Working-day
    // duration itself is controlled by the manually entered daily hours.
    for (final row in _dailyShifts) {
      if ('${row['work_date']}'.substring(0, 10) == key &&
          row['is_working_day'] != true) return 0;
    }
    final weekday = date.weekday % 7; // Sunday=0, Friday=5
    for (final row in _weekdayShifts) {
      if (_n(row['weekday']).toInt() == weekday &&
          row['is_working_day'] != true) return 0;
    }
    return (_dailyOperatingHours * 60).round();
  }

  int _timeMinutes(String value) {
    final parts = value.split(':');
    if (parts.length < 2) return 0;
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }

  DateTime _nextWorkDate(DateTime date) {
    var next = date.add(const Duration(days: 1));
    var guard = 0;
    while (_minutesForDate(next) <= 0 && guard < 370) {
      next = next.add(const Duration(days: 1));
      guard++;
    }
    return next;
  }

  // ======================================================================
  //  محرك الجدولة المحسّن — كله داخل هذا الـ State (بدون أي كلاس خارجي)
  //
  //  المرحلة 1 (قواعد يومية ذكية):
  //   • الصنف الأول = الأقرب موعد شحن، وعند التساوي يُفضَّل استمرار آخر صنف.
  //   • الصنف الثاني لا يُختار إلا إذا كان عاجلاً أو مكسبه ≥ ضعف وقت التغيير.
  //   • ملء الهادر: لو بقي وقت يُقدَّم إنتاج أوردرات من نفس الصنف الجاري
  //     (بدون تغيير صنف) بحد أقصى سعة الهنجر وعدد أيام تقديم محدد.
  //   • فحص التأخير: كل مقطع يُقارن بموعد شحنه، والتأخير يظهر في التنبيه.
  //   • الأيام تُبنى بـ DateTime(y, m, d+1) لتجنّب خطأ التوقيت الصيفي.
  //
  //  المرحلة 2 (بحث محلي):
  //   • بعد بناء الخطة الجشعة، تُجرَّب بدائل (الصنف الأول/الثاني) لكل يوم،
  //     وتُحتفظ النسخة الأفضل حسب الدرجة:
  //       درجة = تأخير + غير مجدول + تقديم زائد + هادر داخلي + دقائق تغيير.
  //
  //  المرحلة 3 (حل رياضي MILP) تحتاج Solver خارجي، لذلك غير مضمّنة هنا؛
  //  البحث المحلي أعلاه هو البديل الذي يعمل داخل التطبيق.
  // ======================================================================
  double _hangarCapacityRaw = 0; // طن خام — 0 تعني بدون حد
  double _planLateRaw = 0; // خام مجدول بعد موعد الجاهزية (قبل الشحن بهامش الأمان)
  double _planTrueLateRaw = 0; // خام مجدول بعد تاريخ الشحن نفسه
  String _planSummary = ''; // ملخص التحسين لآخر خطة مقترحة
  // تفاصيل التأخيرات لآخر خطة مقترحة: إنتاج يوم الشحن / بعد الشحن.
  List<Map<String, dynamic>> _planDelays = [];
  final ScrollController _capacityScroll = ScrollController();
  final ScrollController _ordersScroll = ScrollController();
  final ScrollController _delaysScroll = ScrollController();
  final ScrollController _previewScroll = ScrollController();

  double _delayRaw(String kind) => _planDelays
      .where((d) => d['kind'] == kind)
      .fold<double>(0, (sum, d) => sum + _n(d['raw']));

  int _delayOrdersCount(String kind) => _planDelays
      .where((d) => d['kind'] == kind)
      .map((d) => '${d['serial']}')
      .toSet()
      .length;

  List<Map<String, dynamic>> _makeProposal() {
    // ---------------- معاملات الضبط (عدّلها حسب واقع التشغيل) ----------------
    const eps = 0.0001;
    // لا تغيّر الصنف إلا إذا كان الإنتاج المكتسب ≥ هذا المعامل × وقت التغيير.
    const secondItemMinGainFactor = 2.0;
    // true = احسب تغيير صنف عند بداية اليوم إن اختلف عن آخر صنف أمس.
    const chargeChangeoverAcrossDays = false;
    // أقصى تقديم للإنتاج خارج نافذة _forwardPlanningDays (لملء الهادر).
    // التخزين المبرّد غير محدود، فلا سقف عملياً (400 = كامل مدى الخطة).
    const extraPullAheadDays = 400;
    // هامش الأمان: يجب أن ينتهي الإنتاج قبل تاريخ الشحن بهذا العدد من الأيام
    // (يُخزَّن في الثلاجات). 1 = يوم كامل احتياطي لمواجهة الأعطال.
    const dueOffsetDays = 1;
    const searchBudgetMs = 1500;
    const maxSearchPasses = 4;
    const latePenaltyPerTonDay = 1000.0;
    const unplannedPenaltyPerTonDay = 1000.0;
    // التأخير عن موعد الشحن الفعلي (وليس عن الهامش فقط) أخطر بكثير.
    const trueLatePenaltyPerTonDay = 20000.0;
    // كل أوردر يتأخر عن تاريخ شحنه مكلف بغضّ النظر عن حجمه (فلا يُضحّى بأوردر
    // صغير لمصلحة أوردر كبير)، وكل يوم تأخير إضافي له تكلفة.
    const lateOrderPenalty = 3000000.0;
    const lateOrderDayPenalty = 500000.0;
    // عند التعادل يُفضَّل حماية الأوردر الأقرب شحناً (تكلفة أكبر لتأخيره).
    const lateOrderEarlyShipPenalty = 50000.0;
    // ميزانية البحث المحاكى (بالملّي ثانية) بعد البحث المحلي.
    const saBudgetMs = 3000;
    const saMaxIters = 60000;
    // الإنتاج المبكر مرغوب (تخزين مبرّد) فلا يُعاقَب عليه.
    const earlyPenaltyPerTonDay = 0.0;

    _planLateRaw = 0;
    _planTrueLateRaw = 0;
    _planSummary = '';
    _planDelays = [];

    final d0 = DateTime(_from.year, _from.month, _from.day);
    final lastDate = DateTime(_to.year, _to.month, _to.day);
    int dayNum(DateTime d) => DateTime.utc(d.year, d.month, d.day)
        .difference(DateTime.utc(d0.year, d0.month, d0.day))
        .inDays;

    // ---------------- أيام الخطة ----------------
    final days = <DateTime>[];
    for (var d = d0;
        !d.isAfter(lastDate) && days.length < 400;
        d = DateTime(d.year, d.month, d.day + 1)) {
      days.add(d);
    }
    if (days.isEmpty) return [];
    final dayMinutes = days.map(_minutesForDate).toList();

    // ---------------- بناء الوظائف (وظيفة لكل أوردر/صنف) ----------------
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final order in _orders) {
      if (_gradeCode(order['Class']) != 'G1') continue;
      grouped
          .putIfAbsent(_canonicalItemCode(order['Items']), () => [])
          .add(order);
    }

    final jCode = <String>[];
    final jItem = <Map<String, dynamic>>[];
    final jOrders = <List<Map<String, dynamic>>>[];
    final jGroups = <Map<String, List<Map<String, dynamic>>>>[];
    final jRawNeed = <double>[];
    final jRem0 = <double>[];
    final jDue = <int>[]; // رقم اليوم (0 = أول يوم في الخطة)
    final jKey = <String>[];
    final jShip = <DateTime>[]; // تاريخ الشحن الفعلي (للتقرير)
    final capacityOf = <String, double>{};

    for (final entry in grouped.entries) {
      final itemCode = entry.key;
      final item = _item(itemCode);
      if (item == null) continue;
      final capacity = _effectiveCapacity(item);
      if (capacity <= 0) continue;

      final orderGroups = <String, List<Map<String, dynamic>>>{};
      for (final row in entry.value) {
        orderGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
      }

      var totalRawNeed = 0.0;
      final startIdx = jCode.length;
      for (final group in orderGroups.values) {
        final rawNeed = _rawNeedForOrder(group);
        if (rawNeed <= 0) continue;
        totalRawNeed += rawNeed;
        final head = group.first;
        final shipValue = head['planning_shipping_date'] ?? head['ShippingDate'];
        final ship = DateTime.tryParse('$shipValue') ?? lastDate;
        jCode.add(itemCode);
        jItem.add(item);
        jOrders.add(group);
        jGroups.add(<String, List<Map<String, dynamic>>>{
          _orderGroupKey(head): group,
        });
        jRawNeed.add(rawNeed);
        jRem0.add(rawNeed);
        jDue.add(dayNum(ship) - dueOffsetDays);
        jKey.add('${head['SubID'] ?? head['Serial'] ?? ''}');
        jShip.add(DateTime(ship.year, ship.month, ship.day));
      }

      // تعديل الخام اليدوي لكل صنف (يُوزَّع نسبياً على أوردرات الصنف).
      final adjustedTotal = (_rawEdits[itemCode] ?? totalRawNeed)
          .clamp(0, totalRawNeed)
          .toDouble();
      final factor = totalRawNeed <= 0 ? 0.0 : adjustedTotal / totalRawNeed;
      for (var j = startIdx; j < jCode.length; j++) {
        jRem0[j] = jRawNeed[j] * factor;
      }
      capacityOf[itemCode] = capacity;
    }
    if (jCode.isEmpty) return [];

    final jobsByItem = <String, List<int>>{};
    for (var j = 0; j < jCode.length; j++) {
      jobsByItem.putIfAbsent(jCode[j], () => []).add(j);
    }
    for (final list in jobsByItem.values) {
      list.sort((a, b) {
        final c = jDue[a].compareTo(jDue[b]);
        return c != 0 ? c : jKey[a].compareTo(jKey[b]);
      });
    }
    final itemCodes = jobsByItem.keys.toList()..sort();
    final minDueAll = <String, int>{
      for (final c in itemCodes) c: jDue[jobsByItem[c]!.first],
    };
    // التخزين غير محدود: لا سقف على الخام المقدَّم إنتاجه (سعة الهنجر مُتجاهلة).
    const pullCap = double.infinity;

    // ====================== المحاكي: يبني خطة كاملة ويقيّمها ======================
    // overrides: رقم اليوم -> [الصنف الأول] أو [الأول, الثاني]
    // record=false أثناء البحث (أسرع)، وtrue عند بناء الخطة النهائية.
    Map<String, dynamic> simulate(Map<int, List<String>> overrides,
        {bool record = false}) {
      final rem = List<double>.from(jRem0);
      final finDay = List<int>.filled(jCode.length, -1); // يوم اكتمال كل وظيفة
      final segs = <Map<String, dynamic>>[];
      final idleByDay =
          List<double>.generate(days.length, (i) => dayMinutes[i].toDouble());
      var seq = 1;
      var latePen = 0.0;
      var lateRaw = 0.0;
      var trueLatePen = 0.0;
      var trueLateRaw = 0.0;
      var earlyPen = 0.0;
      var changeoverMin = 0.0;
      var firstProdDay = -1;
      var lastProdDay = -1;
      String? prevLast;
      var minutesLeft = 0.0;
      String? lastToday;
      var producedToday = false;

      bool hasDemand(String code, int limit) {
        for (final j in jobsByItem[code] ?? const <int>[]) {
          if (jDue[j] > limit) break;
          if (rem[j] > eps) return true;
        }
        return false;
      }

      double demandMinutes(String code, int limit) {
        final cap = capacityOf[code] ?? 0;
        if (cap <= 0) return 0;
        var sum = 0.0;
        for (final j in jobsByItem[code] ?? const <int>[]) {
          if (jDue[j] > limit) break;
          if (rem[j] > eps) sum += rem[j] / cap * 60.0;
        }
        return sum;
      }

      int earliestDue(String code, int limit) {
        for (final j in jobsByItem[code] ?? const <int>[]) {
          if (jDue[j] > limit) break;
          if (rem[j] > eps) return jDue[j];
        }
        return 1 << 30;
      }

      // أفضلية الوظيفة a على b: أقرب موعد، ثم استمرار آخر صنف، ثم الكود.
      bool better(int a, int b) {
        if (jDue[a] != jDue[b]) return jDue[a] < jDue[b];
        final pa = jCode[a] == prevLast;
        final pb = jCode[b] == prevLast;
        if (pa != pb) return pa;
        final c = jCode[a].compareTo(jCode[b]);
        if (c != 0) return c < 0;
        return jKey[a].compareTo(jKey[b]) < 0;
      }

      // يشغّل أوردرات صنف بترتيب الاستحقاق حتى نفاد الوقت/الطلب/السقف.
      double runItem(
          int di, String code, int limit, int chBefore, double rawCap) {
        final cap = capacityOf[code] ?? 0;
        if (cap <= 0) return 0;
        var produced = 0.0;
        var firstSeg = true;
        for (final j in jobsByItem[code] ?? const <int>[]) {
          if (minutesLeft <= eps || produced >= rawCap - eps) break;
          if (jDue[j] > limit) break;
          if (rem[j] <= eps) continue;
          final availRaw = cap * minutesLeft / 60.0;
          var seg = rem[j] < availRaw ? rem[j] : availRaw;
          if (seg > rawCap - produced) seg = rawCap - produced;
          if (seg <= eps) continue;
          final hours = seg / cap;

          final lateDays = di - jDue[j];
          final shipLate = di - (jDue[j] + dueOffsetDays);
          if (shipLate > 0) {
            trueLatePen += seg * shipLate;
            trueLateRaw += seg;
          }
          if (lateDays > 0) {
            latePen += seg * lateDays;
            lateRaw += seg;
          } else {
            final ahead = -lateDays - _forwardPlanningDays;
            if (ahead > 0) earlyPen += seg * ahead;
          }

          if (record) {
            segs.add({
              'date': _iso(days[di]),
              'sequence': seq++,
              'item': jItem[j],
              'item_code': code,
              'orders': jOrders[j],
              'order_groups': jGroups[j],
              'raw_need': jRawNeed[j],
              'raw': seg,
              'hours': hours,
              'capacity': cap,
              'shortage': 0.0,
              'changeover_before_minutes': firstSeg ? chBefore : 0,
              'due_day_offset': lateDays, // موجب = متأخر
              'ship_date': _iso(jShip[j]),
              // 0 = إنتاج يوم الشحن، موجب = إنتاج بعد الشحن، سالب = قبل الشحن
              'days_vs_ship': di - (jDue[j] + dueOffsetDays),
            });
          }
          rem[j] -= seg;
          if (rem[j] < eps) {
            rem[j] = 0;
            finDay[j] = di;
          }
          minutesLeft -= hours * 60.0;
          if (minutesLeft < eps) minutesLeft = 0;
          produced += seg;
          firstSeg = false;
          lastToday = code;
          producedToday = true;
        }
        return produced;
      }

      for (var di = 0; di < days.length; di++) {
        if (dayMinutes[di] <= 0) continue;
        minutesLeft = dayMinutes[di].toDouble();
        lastToday = null;
        producedToday = false;
        final windowIdx = di + _forwardPlanningDays;
        final pullIdx = windowIdx + extraPullAheadDays;

        // ---- اختيار الصنف الأول ----
        String? first;
        String? overrideSecond;
        var usedOverride = false;
        var firstUrgent = false; // '!صنف' = شغّل أوردراته المستحقة اليوم فقط
        final ov = overrides[di];
        if (ov != null && ov.isNotEmpty) {
          var f0 = ov[0];
          if (f0.startsWith('!')) {
            firstUrgent = true;
            f0 = f0.substring(1);
          }
          if (hasDemand(f0, pullIdx)) {
            first = f0;
            overrideSecond = ov.length > 1 && ov[1] != f0 ? ov[1] : null;
            usedOverride = true;
          }
        }
        if (first == null) {
          var bestJob = -1;
          for (final limit in [windowIdx, pullIdx]) {
            for (var j = 0; j < jCode.length; j++) {
              if (rem[j] <= eps || jDue[j] > limit) continue;
              if (bestJob < 0 || better(j, bestJob)) bestJob = j;
            }
            if (bestJob >= 0) break;
          }
          if (bestJob < 0) continue; // لا طلب متاح اليوم
          first = jCode[bestJob];
        }

        // ---- (1) الصنف الأول ----
        var startCh = 0;
        if (chargeChangeoverAcrossDays &&
            prevLast != null &&
            prevLast != first &&
            minutesLeft > _changeover + eps) {
          startCh = _changeover;
          minutesLeft -= startCh;
          changeoverMin += startCh;
        }
        final inWindow = hasDemand(first, windowIdx);
        if (firstUrgent && usedOverride && hasDemand(first, di)) {
          // المستحق اليوم فقط، ثم يتحول لصنف آخر (مثلاً Merav 38 طن ثم Fremont).
          runItem(di, first, di, startCh, double.infinity);
        } else {
          runItem(di, first, inWindow ? windowIdx : pullIdx, startCh,
              inWindow ? double.infinity : pullCap);
        }

        // ---- (2) الصنف الثاني (واحد فقط، وبعد تغيير واحد) ----
        if (minutesLeft > eps && lastToday != null) {
          final running = lastToday!;
          final usable = minutesLeft - _changeover;
          String? sec;
          var secLimit = windowIdx;
          if (usedOverride) {
            if (overrideSecond != null && overrideSecond != running) {
              if (hasDemand(overrideSecond, windowIdx)) {
                sec = overrideSecond;
              } else if (hasDemand(overrideSecond, pullIdx)) {
                sec = overrideSecond;
                secLimit = pullIdx;
              }
              if (usable <= eps) sec = null;
            }
          } else if (usable > eps) {
            var bDue = 0;
            var bGain = 0.0;
            for (final c in itemCodes) {
              if (c == running || !hasDemand(c, windowIdx)) continue;
              final dem = demandMinutes(c, windowIdx);
              final gain = dem < usable ? dem : usable;
              final due = earliestDue(c, windowIdx);
              final ok =
                  due <= di || gain >= secondItemMinGainFactor * _changeover;
              if (!ok) continue;
              if (sec == null ||
                  due < bDue ||
                  (due == bDue && gain > bGain + eps)) {
                sec = c;
                bDue = due;
                bGain = gain;
              }
            }
          }
          if (sec != null) {
            minutesLeft -= _changeover;
            changeoverMin += _changeover;
            runItem(di, sec, secLimit, _changeover,
                secLimit == windowIdx ? double.infinity : pullCap);
          }
        }

        // ---- (3) ملء الهادر بتقديم أوردرات من نفس الصنف الجاري ----
        if (minutesLeft > eps && lastToday != null) {
          runItem(di, lastToday!, pullIdx, 0, pullCap);
        }

        if (producedToday) {
          idleByDay[di] = minutesLeft;
          if (firstProdDay < 0) firstProdDay = di;
          lastProdDay = di;
          prevLast = lastToday;
        }
      }

      // ---- التقييم ----
      var idleMin = 0.0; // الهادر الداخلي فقط (بين أول وآخر يوم إنتاج)
      if (firstProdDay >= 0) {
        for (var d = firstProdDay; d <= lastProdDay; d++) {
          if (dayMinutes[d] > 0) idleMin += idleByDay[d];
        }
      }
      var unplannedRaw = 0.0;
      var unplannedPen = 0.0;
      for (var j = 0; j < rem.length; j++) {
        if (rem[j] > eps) {
          unplannedRaw += rem[j];
          final dl = days.length - jDue[j];
          unplannedPen += rem[j] * (dl < 1 ? 1 : dl);
        }
      }
      var lateOrders = 0;
      var lateOrderDays = 0;
      var lateEarlyShip = 0;
      for (var j = 0; j < jCode.length; j++) {
        if (jRem0[j] <= eps) continue;
        final shipIdx = jDue[j] + dueOffsetDays;
        final doneDay = rem[j] > eps ? days.length : finDay[j];
        final ld = doneDay - shipIdx;
        if (ld > 0) {
          lateOrders++;
          lateOrderDays += ld;
          lateEarlyShip += days.length - shipIdx;
        }
      }
      final score = lateEarlyShip * lateOrderEarlyShipPenalty +
          lateOrders * lateOrderPenalty +
          lateOrderDays * lateOrderDayPenalty +
          trueLatePen * trueLatePenaltyPerTonDay +
          latePen * latePenaltyPerTonDay +
          unplannedPen * unplannedPenaltyPerTonDay +
          earlyPen * earlyPenaltyPerTonDay +
          idleMin +
          changeoverMin;
      return <String, dynamic>{
        'score': score,
        'segs': segs,
        'lateRaw': lateRaw,
        'trueLateRaw': trueLateRaw,
        'lateOrders': lateOrders,
        'unplannedRaw': unplannedRaw,
        'idleMin': idleMin,
        'changeoverMin': changeoverMin,
      };
    }

    // ====================== البحث ======================
    final baseline = simulate(<int, List<String>>{});
    var best = baseline;
    var bestOv = <int, List<String>>{};
    final sw = Stopwatch()..start();
    final totalBudgetMs = searchBudgetMs + saBudgetMs;

    // بدائل اليوم: لا شيء | صنف | (صنف، ثانٍ) | (عاجل فقط من الصنف، ثم ثانٍ).
    // "عاجل فقط" يتيح إنتاج أوردر صغير مستحق اليوم ثم الانتقال لصنف كبير،
    // بدل تشغيل كل الصنف أولاً.
    List<List<String>?> altsFor(int di, int k) {
      final lim = di + _forwardPlanningDays + extraPullAheadDays;
      final rel = itemCodes.where((c) => minDueAll[c]! <= lim).toList()
        ..sort((a, b) => minDueAll[a]!.compareTo(minDueAll[b]!));
      final top = rel.length > k ? rel.sublist(0, k) : rel;
      final out = <List<String>?>[null];
      for (final a in top) {
        out.add([a]);
        for (final b in top) {
          if (b == a) continue;
          out.add([a, b]);
          if (minDueAll[a]! <= di) out.add(['!$a', b]);
        }
      }
      return out;
    }

    // مرحلة اليوم الواحد: يجرّب بدائل كل يوم ويحتفظ بالأفضل.
    bool singleStage(int deadlineMs) {
      var any = false;
      var improved = true;
      var pass = 0;
      while (improved &&
          pass < maxSearchPasses &&
          sw.elapsedMilliseconds < deadlineMs) {
        improved = false;
        pass++;
        for (var di = 0; di < days.length; di++) {
          if (dayMinutes[di] <= 0) continue;
          if (sw.elapsedMilliseconds >= deadlineMs) break;
          for (final alt in altsFor(di, 8)) {
            final trial = Map<int, List<String>>.from(bestOv);
            if (alt == null) {
              if (!trial.containsKey(di)) continue;
              trial.remove(di);
            } else {
              trial[di] = alt;
            }
            final r = simulate(trial);
            if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
              best = r;
              bestOv = trial;
              improved = true;
              any = true;
            }
          }
        }
      }
      return any;
    }

    // جولات: يوم-يوم ثم يومان متجاوران معاً (للتحسينات التي تحتاج تغيير يومين).
    for (var round = 0; round < 3; round++) {
      singleStage(searchBudgetMs);
      var pairImproved = false;
      for (var di = 0; di < days.length; di++) {
        if (sw.elapsedMilliseconds >= searchBudgetMs) break;
        if (dayMinutes[di] <= 0) continue;
        var dj = di + 1;
        while (dj < days.length && dayMinutes[dj] <= 0) {
          dj++;
        }
        if (dj >= days.length) break;
        final altsA = altsFor(di, 6);
        final altsB = altsFor(dj, 6);
        for (final a in altsA) {
          if (sw.elapsedMilliseconds >= searchBudgetMs) break;
          for (final b in altsB) {
            final trial = Map<int, List<String>>.from(bestOv);
            if (a == null) {
              trial.remove(di);
            } else {
              trial[di] = a;
            }
            if (b == null) {
              trial.remove(dj);
            } else {
              trial[dj] = b;
            }
            final r = simulate(trial);
            if ((r['score'] as double) < (best['score'] as double) - 1e-6) {
              best = r;
              bestOv = trial;
              pairImproved = true;
            }
          }
        }
      }
      if (!pairImproved) break;
    }

    // ---- التليين المحاكى (Simulated Annealing) ----
    // البحث المحلي يعلق في حلول لا يفكّها تغيير يوم أو يومين، لأن التحسين يحتاج
    // تغييرات متزامنة في أيام عدة. التليين يقبل أحياناً حلاً أسوأ مؤقتاً للعبور.
    final workDays = <int>[
      for (var d = 0; d < days.length; d++)
        if (dayMinutes[d] > 0) d,
    ];
    if (workDays.isNotEmpty && sw.elapsedMilliseconds < totalBudgetMs) {
      var rng = 20260101; // مولّد عشوائي ثابت (Park–Miller) ليكون الناتج متكرراً
      int nextInt(int n) {
        rng = (rng * 48271) % 2147483647;
        return rng % n;
      }

      double nextDouble() {
        rng = (rng * 48271) % 2147483647;
        return rng / 2147483647.0;
      }

      const t0 = 300000.0;
      const t1 = 2000.0;
      final altCache = <int, List<List<String>?>>{};
      var saBest = double.infinity;
      var saBestOv = <int, List<String>>{};
      final saStart = sw.elapsedMilliseconds;
      // تشغيلتان بمولّدين مختلفين: تزيد فرصة العثور على حل أفضل.
      for (var run = 0; run < 2; run++) {
        rng = 20260101 + run * 7919;
        final runStart = saStart + ((totalBudgetMs - saStart) * run) ~/ 2;
        final runEnd = saStart + ((totalBudgetMs - saStart) * (run + 1)) ~/ 2;
        final span = runEnd - runStart > 0 ? runEnd - runStart : 1;
        var cur = <int, List<String>>{};
        var curScore = baseline['score'] as double;
        if (curScore < saBest) {
          saBest = curScore;
          saBestOv = <int, List<String>>{};
        }
        var temp = t0;
        for (var iter = 0; iter < saMaxIters ~/ 2; iter++) {
          if ((iter & 31) == 0) {
            final elapsed = sw.elapsedMilliseconds;
            if (elapsed >= runEnd) break;
            final frac = (elapsed - runStart) / span;
            temp = t0 *
                (math.pow(t1 / t0, frac < 0 ? 0 : (frac > 1 ? 1 : frac))
                    as double);
          }
          final di = workDays[nextInt(workDays.length)];
          final altList = altCache.putIfAbsent(di, () => altsFor(di, 8));
          final alt = altList[nextInt(altList.length)];
          final trial = Map<int, List<String>>.from(cur);
          if (alt == null) {
            if (!trial.containsKey(di)) continue;
            trial.remove(di);
          } else {
            trial[di] = alt;
          }
          final r = simulate(trial);
          final sc = r['score'] as double;
          if (sc < curScore ||
              nextDouble() < math.exp(-(sc - curScore) / temp)) {
            cur = trial;
            curScore = sc;
            if (sc < saBest - 1e-6) {
              saBest = sc;
              saBestOv = trial;
            }
          }
        }
      }
      if (saBest < (best['score'] as double) - 1e-6) {
        bestOv = saBestOv;
        best = simulate(bestOv);
      }
      // صقل نهائي سريع للتفاصيل بعد التليين.
      singleStage(totalBudgetMs + 800);
    }

    // ====================== الخطة النهائية ======================
    final finalRes = simulate(bestOv, record: true);
    _planLateRaw = finalRes['lateRaw'] as double;
    _planTrueLateRaw = finalRes['trueLateRaw'] as double;

    // تفاصيل التأخيرات: لكل (أوردر، صنف، يوم إنتاج) وقع في/بعد يوم الشحن.
    final delayAgg = <String, Map<String, dynamic>>{};
    for (final seg in (finalRes['segs'] as List<Map<String, dynamic>>)) {
      final dv = seg['days_vs_ship'] as int;
      if (dv < 0) continue;
      final head = (seg['orders'] as List<Map<String, dynamic>>).first;
      final serial = '${head['Serial'] ?? head['SubID'] ?? ''}';
      final code = '${seg['item_code']}';
      final key = '$serial|$code|${seg['date']}';
      final row = delayAgg.putIfAbsent(
        key,
        () => <String, dynamic>{
          'serial': serial,
          'customer': '${head['CustomerName'] ?? ''}',
          'item': '${(seg['item'] as Map<String, dynamic>)['item_name'] ?? code}',
          'ship_date': seg['ship_date'],
          'work_date': seg['date'],
          'days_vs_ship': dv,
          'kind': dv == 0 ? 'on_ship_day' : 'after_ship',
          'raw': 0.0,
          'g1': 0.0,
        },
      );
      row['raw'] = _n(row['raw']) + _n(seg['raw']);
      row['g1'] = _n(row['g1']) + _n(seg['raw']) * _gradePct(code, 'G1') / 100;
    }
    _planDelays = delayAgg.values.toList()
      ..sort((a, b) {
        final k = '${a['kind']}'.compareTo('${b['kind']}'); // after_ship أولاً
        if (k != 0) return k;
        final sd = '${a['ship_date']}'.compareTo('${b['ship_date']}');
        if (sd != 0) return sd;
        final wd = '${a['work_date']}'.compareTo('${b['work_date']}');
        if (wd != 0) return wd;
        return '${a['serial']}'.compareTo('${b['serial']}');
      });
    String hrs(double minutes) => (minutes / 60.0).toStringAsFixed(1);
    final wasteBefore =
        (baseline['idleMin'] as double) + (baseline['changeoverMin'] as double);
    final wasteAfter = (finalRes['idleMin'] as double) +
        (finalRes['changeoverMin'] as double);
    _planSummary = 'الهادر + تغيير الصنف: ${hrs(wasteAfter)} ساعة '
        '(قبل البحث: ${hrs(wasteBefore)} ساعة) • '
        'أوردرات متأخرة عن الشحن: ${finalRes['lateOrders']} '
        '(قبل البحث: ${baseline['lateOrders']})';
    return finalRes['segs'] as List<Map<String, dynamic>>;
  }

  double _selectedRawDemand() {
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
      groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
    }
    return groups.values.fold<double>(0, (sum, group) => sum + _rawNeedForOrder(group));
  }

  Future<void> _createPlan() async {
    _orders = _selectedRows();
    if (_orders.isEmpty) {
      _toast('لا توجد أوردرات مقبولة في الفترة المحددة.');
      return;
    }
    final issues = <String, int>{};
    final grade1Orders =
        _orders.where((o) => _gradeCode(o['Class']) == 'G1').toList();
    if (grade1Orders.isEmpty) {
      _toast('لا توجد أوردرات للدرجة الأولى G1 في الفترة المحددة.');
      return;
    }
    // عدد البالتات يُحسب لكل مجموعة (أوردر+صنف) بأقصى قيمة بين صفوفها، تماماً
    // كما يفعل جدول الأوردرات والحساب، فلا يُفحص كل صف منفرداً.
    final palletGroups = <String, List<Map<String, dynamic>>>{};
    for (final o in grade1Orders) {
      palletGroups.putIfAbsent(_orderGroupKey(o), () => []).add(o);
    }
    for (final o in grade1Orders) {
      final code = _canonicalItemCode(o['Items']);
      if (_item(code) == null) {
        issues['الصنف غير معرف: $code'] =
            (issues['الصنف غير معرف: $code'] ?? 0) + 1;
      } else if (_effectiveCapacity(_item(code)!) <= 0) {
        issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] =
            (issues['الطاقة الإنتاجية غير معرفة للصنف: $code'] ?? 0) + 1;
      } else if (_gradePct(code, 'G1') <= 0) {
        issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] =
            (issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] ??
                    0) +
                1;
      } else if (_n(_item(code)?['pallet_weight_kg']) <= 0) {
        final msg = 'وزن البالتة غير معرّف للصنف $code';
        issues[msg] = (issues[msg] ?? 0) + 1;
      } else {
        final group = palletGroups[_orderGroupKey(o)] ?? [o];
        if (_groupPallets(group) <= 0) {
          final isPlan = group.every((r) => _orderStatus(r) == 'خطة');
          final msg =
              'عدد البالتات = 0 للأوردر ${o['Serial'] ?? o['SubID']} (${o['Items']}) — الحقل المستخدم: ${isPlan ? 'PalletsCount' : 'balance'}';
          issues[msg] = (issues[msg] ?? 0) + 1;
        }
      }
    }
    if (issues.isNotEmpty) {
      final details =
          issues.entries.map((e) => '• ${e.key}: ${e.value} صف').join('\n');
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('لا يمكن إنشاء الخطة — بيانات ناقصة'),
          content: SingleChildScrollView(child: Text(details)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إغلاق')),
          ],
        ),
      );
      return;
    }

    final proposal = _makeProposal();
    if (mounted) setState(() {});
    if (proposal.isEmpty) {
      _toast('لا توجد طاقة معرفة أو كميات قابلة للتخطيط.');
      return;
    }

    final requiredRaw = _selectedRawDemand();
    final plannedRaw = proposal.fold<double>(0, (sum, s) => sum + _n(s['raw']));
    final unplannedRaw = (requiredRaw - plannedRaw).clamp(0, double.infinity);
    if (unplannedRaw > 0.05 || _planLateRaw > 0.05) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('تنبيه على الخطة المقترحة'),
          content: Text(
            'الخام المطلوب: ${_fmt(requiredRaw)} طن\n'
            'الخام المجدول: ${_fmt(plannedRaw)} طن\n'
            'الخام غير المجدول: ${_fmt(unplannedRaw)} طن\n'
            'إنتاج يوم الشحن: ${_delayOrdersCount('on_ship_day')} أوردر • ${_fmt(_delayRaw('on_ship_day'))} طن\n'
            'إنتاج بعد الشحن: ${_delayOrdersCount('after_ship')} أوردر • ${_fmt(_delayRaw('after_ship'))} طن\n\n'
            '$_planSummary\n\n'
            'قد يكون السبب محدودية ساعات التشغيل أو الطاقة أو مدة تغيير الأصناف أو عدد أيام الخطة. هل تريد حفظ الخطة المتاحة؟'),
          actions: [
            if (_planDelays.isNotEmpty)
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx, false);
                  setState(() {});
                  _tabs.animateTo(5);
                },
                child: const Text('تفاصيل التأخير'),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('مراجعة الخطة')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ الخطة المتاحة')),
          ],
        ),
      );
      if (proceed != true) return;
    }

    setState(() => _saving = true);
    try {
      final p = await db
          .from('citrus_plans')
          .insert({
            'plan_name': _planName.text.trim().isEmpty
                ? 'خطة تشغيل'
                : _planName.text.trim(),
            'date_from': _iso(_from),
            'date_to': _iso(_to),
            'status': 'proposed',
            'planning_mode': 'shipping_date',
          })
          .select()
          .single();
      final planId = p['plan_id'];

      // ---- قراءة الإعدادات بالتوازي (3 طلبات في رحلة واحدة) ----
      final fetched = await Future.wait<dynamic>([
        db
            .from('citrus_planning_settings')
            .select()
            .eq('setting_id', true)
            .single(),
        db.from('citrus_weekday_shifts').select(),
        db
            .from('citrus_daily_shifts')
            .select()
            .gte('work_date', _iso(_from))
            .lte('work_date', _iso(_to)),
      ]);
      final settings = fetched[0] as Map<String, dynamic>;
      final weekdays = fetched[1];
      final daily = fetched[2];
      await db.from('citrus_plan_settings_snapshot').insert({
        'plan_id': planId,
        'changeover_minutes': settings['changeover_minutes'],
        'pick_lead_days': settings['pick_lead_days'],
        'forward_planning_days': _forwardPlanningDays,
        'daily_operating_hours':
            settings['daily_operating_hours'] ?? _dailyOperatingHours,
        'hangar_capacity_raw_tons': settings['hangar_capacity_raw_tons'],
        'weekday_shifts': weekdays,
        'daily_shifts': daily,
      });

      // ---- حفظ مجمّع ----
      // كل طلب إلى قاعدة البيانات = رحلة شبكة كاملة. الحفظ المتتالي صفاً صفاً
      // (مقطع + خطّان + تخصيص لكل مقطع) كان يعني مئات الرحلات، لذلك تُجمَّع
      // الصفوف وتُرسل في دفعات من 200 صف.
      Future<void> insertChunks(
          String table, List<Map<String, dynamic>> rows) async {
        for (var i = 0; i < rows.length; i += 200) {
          final end = i + 200 > rows.length ? rows.length : i + 200;
          await db.from(table).insert(rows.sublist(i, end));
        }
      }

      final itemRows = <Map<String, dynamic>>[];
      for (final item in _items) {
        final code = '${item['item_code']}';
        final gradeRows = _grades
            .where((g) =>
                '${g['item_code']}' == code && '${g['grade_code']}' == 'G1')
            .toList();
        itemRows.add({
          'plan_id': planId,
          'item_code': code,
          'item_name': item['item_name'],
          'line1_raw_tph': item['line1_raw_tph'],
          'line2_raw_tph': item['line2_raw_tph'],
          'pallet_weight_kg': item['pallet_weight_kg'],
          'line1_efficiency_pct': _lineEfficiency(code, 1),
          'line2_efficiency_pct': _lineEfficiency(code, 2),
          'grade_yields': gradeRows,
          'size_yields': <Map<String, dynamic>>[],
        });
      }
      await insertChunks('citrus_plan_item_snapshots', itemRows);

      // 1) كل المقاطع دفعة واحدة، ثم نربط segment_id بالترتيب (sequence_no).
      final segmentRows = <Map<String, dynamic>>[];
      for (final s in proposal) {
        final raw = _n(s['raw']);
        final code = '${s['item_code']}';
        final g1 = _gradePct(code, 'G1');
        segmentRows.add({
          'plan_id': planId,
          'work_date': s['date'],
          'sequence_no': s['sequence'],
          'item_code': code,
          'planned_raw_tons': raw,
          'projected_grade1_tons': raw * g1 / 100,
          'projected_grade2_tons': 0,
          'projected_grade3_tons': 0,
          'projected_reject_tons': 0,
          'changeover_before_minutes': s['changeover_before_minutes'] ?? 0,
        });
      }
      final segmentIdBySeq = <String, dynamic>{};
      for (var i = 0; i < segmentRows.length; i += 200) {
        final end = i + 200 > segmentRows.length ? segmentRows.length : i + 200;
        final inserted =
            await db.from('citrus_plan_segments').insert(segmentRows.sublist(i, end)).select();
        for (final r in List<Map<String, dynamic>>.from(inserted as List)) {
          segmentIdBySeq['${r['sequence_no']}'] = r['segment_id'];
        }
      }

      // 2) خطوط المقاطع + 3) تخصيصات الأوردرات: تُبنى في الذاكرة ثم تُرسل دفعات.
      final lineRows = <Map<String, dynamic>>[];
      final allocationRows = <Map<String, dynamic>>[];
      for (final s in proposal) {
        final item = s['item'] as Map<String, dynamic>;
        final raw = _n(s['raw']);
        final code = '${s['item_code']}';
        final g1 = _gradePct(code, 'G1');
        final sid = segmentIdBySeq['${s['sequence']}'];
        if (sid == null) {
          throw Exception('تعذر ربط المقطع رقم ${s['sequence']} بعد الحفظ');
        }
        final r1 = _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100;
        final r2 = _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
        final total = r1 + r2;
        lineRows.addAll([
          {
            'segment_id': sid,
            'line_no': 1,
            'is_running': r1 > 0,
            'raw_tph': item['line1_raw_tph'],
            'efficiency_pct': _lineEfficiency(code, 1),
            'planned_raw_tons': total == 0 ? 0 : raw * r1 / total
          },
          {
            'segment_id': sid,
            'line_no': 2,
            'is_running': r2 > 0,
            'raw_tph': item['line2_raw_tph'],
            'efficiency_pct': _lineEfficiency(code, 2),
            'planned_raw_tons': total == 0 ? 0 : raw * r2 / total
          },
        ]);

        final groups =
            s['order_groups'] as Map<String, List<Map<String, dynamic>>>;
        final segmentShare =
            _n(s['raw_need']) <= 0 ? 0.0 : raw / _n(s['raw_need']);
        for (final group in groups.values) {
          if (group.isEmpty) continue;
          final o = group.first;
          final pallets = _groupPallets(group);
          final product = _orderGroupProductTons(group);
          final allocatedProduct = product * segmentShare;
          final allocatedRaw = g1 <= 0 ? 0.0 : allocatedProduct / (g1 / 100);
          allocationRows.add({
            'segment_id': sid,
            'source_sub_id': o['SubID'],
            'source_serial': o['Serial'],
            'customer_name': o['CustomerName'],
            'shipping_date': (o['planning_shipping_date'] ?? o['ShippingDate']) == null
                ? null
                : '${o['planning_shipping_date'] ?? o['ShippingDate']}'.substring(0, 10),
            'item_code': code,
            'grade_code': 'G1',
            'pack_code': null,
            'size_code': null,
            'required_pallets': pallets * segmentShare,
            'required_product_tons': allocatedProduct,
            'allocated_product_tons': allocatedProduct,
            'allocated_raw_tons': allocatedRaw,
            'priority': 2,
            'source_snapshot': {
              'rows': group,
              'pallets': pallets,
              'pallet_weight_kg': _n(item['pallet_weight_kg'])
            },
          });
        }
      }
      await insertChunks('citrus_plan_segment_lines', lineRows);
      await insertChunks('citrus_plan_order_allocations', allocationRows);
      await _load();
      await _loadPlanDetails('$planId', openPreview: true);
      _toast('تم إنشاء الخطة وحفظ تفاصيلها والأوردرات المختارة.\n$_planSummary');
    } catch (e) {
      _toast('حدث خطأ أثناء إنشاء الخطة: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _approve(String id) async {
    try {
      await db.rpc('citrus_approve_plan', params: {'p_plan_id': id});
      await _load();
      _toast('تم اعتماد الخطة.');
    } catch (e) {
      _toast('تعذر اعتماد الخطة: $e');
    }
  }

  Future<double?> _numberDialog(String title, String value) async {
    final c = TextEditingController(text: value);
    return showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
            controller: c,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(border: OutlineInputBorder())),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, double.tryParse(c.text)),
              child: const Text('حفظ')),
        ],
      ),
    );
  }

  Future<void> _editItem(Map<String, dynamic> item) async {
    final code = '${item['item_code']}';
    final c1 = TextEditingController(text: '${item['line1_raw_tph']}');
    final c2 = TextEditingController(text: '${item['line2_raw_tph']}');
    final e1 = TextEditingController(text: '${item['line1_efficiency_pct']}');
    final e2 = TextEditingController(text: '${item['line2_efficiency_pct']}');
    final palletWeight =
        TextEditingController(text: '${item['pallet_weight_kg'] ?? 0}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('طاقة ${item['item_name']} — طن خام/ساعة'),
        content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: c1,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'طاقة الخط الأول')),
          TextField(
              controller: e1,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'كفاءة الخط الأول %')),
          TextField(
              controller: c2,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'طاقة الخط الثاني')),
          TextField(
              controller: e2,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'كفاءة الخط الثاني %')),
          TextField(
              controller: palletWeight,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration:
                  const InputDecoration(labelText: 'وزن البالتة بالكيلو جرام')),
        ])),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حفظ')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      if (double.tryParse(palletWeight.text) == null ||
          double.parse(palletWeight.text) <= 0) {
        _toast('يجب إدخال وزن بالتة أكبر من صفر.');
        return;
      }
      await db.from('citrus_item_capacity').update({
        'line1_raw_tph': double.parse(c1.text),
        'line1_efficiency_pct': double.parse(e1.text),
        'line2_raw_tph': double.parse(c2.text),
        'line2_efficiency_pct': double.parse(e2.text),
        'pallet_weight_kg': double.parse(palletWeight.text),
      }).eq('item_code', code);
      await _load();
    } catch (e) {
      _toast('تعذر حفظ الطاقة: $e');
    }
  }

  Future<void> _editGrade1Yield(Map<String, dynamic> item) async {
    final code = '${item['item_code']}';
    final current = _gradePct(code, 'G1');
    final value = await _numberDialog(
      'نسبة الدرجة الأولى للصنف ${item['item_name']} (%)',
      current.toString(),
    );
    if (value == null) return;
    if (value <= 0 || value > 100) {
      _toast('يجب أن تكون نسبة الدرجة الأولى أكبر من صفر ولا تتجاوز 100%.');
      return;
    }
    try {
      await db.from('citrus_item_grade_yields').upsert({
        'item_code': code,
        'grade_code': 'G1',
        'grade_name': 'الدرجة الأولى',
        'yield_pct': value,
      }, onConflict: 'item_code,grade_code');
      await _load();
    } catch (e) {
      _toast('تعذر حفظ نسبة الدرجة الأولى: $e');
    }
  }

  Future<void> _datePick(bool isFrom) async {
    final picked = await showDatePicker(
        context: context,
        initialDate: isFrom ? _from : _to,
        firstDate: DateTime(2020),
        lastDate: DateTime(2035));
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _from = picked;
        if (_to.isBefore(_from)) _to = _from;
      } else {
        _to = picked;
        if (_to.isBefore(_from)) _from = _to;
      }
    });
    await _load();
  }

  Future<void> _copyTableToExcel(String title, List<String> headers,
      List<List<String>> rows, List<String> totals) async {
    final buffer = StringBuffer();
    buffer.writeln(title);
    buffer.writeln(headers.join('\t'));
    for (final row in rows) {
      buffer.writeln(row.join('\t'));
    }
    buffer.writeln(totals.join('\t'));
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    _toast('تم نسخ الجدول مع الإجمالي. يمكنك لصقه مباشرة في Excel.');
  }

  Widget _tableToolbar(String title, VoidCallback onCopy) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
      child: Row(children: [
        Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold))),
        OutlinedButton.icon(
          onPressed: onCopy,
          icon: const Icon(Icons.copy, size: 15),
          label: const Text('Excel', style: TextStyle(fontSize: 11)),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 8), visualDensity: VisualDensity.compact),
        ),
      ]),
    );
  }

  Widget _totalCell(String text, {bool numeric = false}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Text(text,
            textAlign: numeric ? TextAlign.end : TextAlign.start,
            style: const TextStyle(fontWeight: FontWeight.bold)),
      );

  Future<void> _deletePlan(String id, String name, String status) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد حذف الخطة'),
        content: Text(
            'هل تريد حذف "$name"؟\\nحالة الخطة: $status\\n\\nسيتم حذف تفاصيل الخطة وتوزيعاتها ونسخ إعداداتها، ولن يتم حذف الأوردرات الأصلية أو الإنتاج الفعلي.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          FilledButton.tonal(
              style: FilledButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف نهائي')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await db.rpc('citrus_delete_plan', params: {'p_plan_id': id});
      await _load();
      _toast('تم حذف الخطة وتفاصيلها التابعة.');
    } catch (e) {
      _toast('تعذر حذف الخطة: $e\\nتأكد من تنفيذ تحديث SQL المرفق.');
    }
  }

  String _orderSelectionKey(Map<String, dynamic> row) {
    final serial = '${row['Serial'] ?? ''}'.trim();
    return serial.isNotEmpty ? 'SER:$serial' : 'SUB:${row['SubID'] ?? ''}';
  }

  List<Map<String, dynamic>> _selectedRows() => _displayOrders
      .where((row) => _selectedOrderKeys.contains(_orderSelectionKey(row)))
      .toList();

  void _toggleOrderSelection(String key, bool selected) {
    setState(() {
      if (selected) {
        _selectedOrderKeys.add(key);
      } else {
        _selectedOrderKeys.remove(key);
      }
      _orders = _selectedRows();
    });
  }

  Future<void> _loadPlanDetails(String planId, {bool openPreview = false}) async {
    setState(() {
      _selectedPlanId = planId;
      _planDetailsLoading = true;
    });
    try {
      final rows = await db
          .from('citrus_plan_segments')
          .select('*, citrus_plan_segment_lines(*), citrus_plan_order_allocations(*)')
          .eq('plan_id', planId)
          .order('work_date')
          .order('sequence_no');
      final snapshot = await db
          .from('citrus_plan_settings_snapshot')
          .select('daily_operating_hours, forward_planning_days')
          .eq('plan_id', planId)
          .maybeSingle();
      if (!mounted) return;
      setState(() {
        _selectedPlanDailyHours = _n(snapshot?['daily_operating_hours'] ?? _dailyOperatingHours);
        _selectedPlanSegments = List<Map<String, dynamic>>.from(rows);
        _planDetailsLoading = false;
      });
      if (openPreview) _tabs.animateTo(4);
    } catch (e) {
      if (!mounted) return;
      setState(() => _planDetailsLoading = false);
      _toast('تعذر تحميل تفاصيل الخطة: $e');
    }
  }

  List<Map<String, dynamic>> _filteredOrders() {
    return _displayOrders.where((o) {
      final status = _orderStatus(o);
      final matchesStatus =
          _ordersStatusFilter == '__all__' || status == _ordersStatusFilter;
      final matchesItem = _ordersItemFilter == '__all__' ||
          _canonicalItemCode(o['Items']) == _ordersItemFilter;
      return matchesStatus && matchesItem;
    }).toList();
  }

  /// Aggregate Grade 1 demand once per SubID/item group, then roll it up
  /// to one visible row per Serial.
  Map<String, double> _serialGrade1Totals(
      List<Map<String, dynamic>> serialRows) {
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final row in serialRows) {
      if (_gradeCode(row['Class']) != 'G1') continue;
      groups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
    }

    var pallets = 0.0;
    var productTons = 0.0;
    var rawTons = 0.0;

    for (final group in groups.values) {
      if (group.isEmpty) continue;
      final itemCode = _canonicalItemCode(group.first['Items']);
      final groupPallets = _groupPallets(group);
      final groupProductTons = _orderGroupProductTons(group);
      final yieldPct = _gradePct(itemCode, 'G1');

      pallets += groupPallets;
      productTons += groupProductTons;
      if (yieldPct > 0) rawTons += groupProductTons / (yieldPct / 100);
    }

    return {
      'pallets': pallets,
      'product_tons': productTons,
      'raw_tons': rawTons,
    };
  }

  List<Map<String, dynamic>> _ordersGroupedBySerial() {
    // One visible row per order AND item. Selection remains order-wide, so
    // selecting either item row selects the complete customer order.
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final row in _filteredOrders()) {
      final serial = '${row['Serial'] ?? ''}'.trim();
      final orderKey = serial.isEmpty ? 'SUB:${row['SubID'] ?? ''}' : serial;
      final itemCode = _canonicalItemCode(row['Items']);
      grouped.putIfAbsent('$orderKey|$itemCode', () => []).add(row);
    }

    return grouped.entries.map((entry) {
      final rows = entry.value;
      final first = rows.first;
      final totals = _serialGrade1Totals(rows);
      return <String, dynamic>{
        'selection_key': _orderSelectionKey(first),
        'selected': _selectedOrderKeys.contains(_orderSelectionKey(first)),
        'Serial': first['Serial'] ?? first['SubID'] ?? '',
        'CustomerName': first['CustomerName'] ?? '',
        'ShippingDate': first['planning_shipping_date'] ?? first['ShippingDate'] ?? '',
        'Items': _item(_canonicalItemCode(first['Items']))?['item_name'] ?? first['Items'] ?? '',
        'status': _orderStatus(first),
        'pallets': totals['pallets']!,
        'product_tons': totals['product_tons']!,
        'raw_tons': totals['raw_tons']!,
      };
    }).toList()
      ..sort((a, b) {
        final serialCompare = '${a['Serial']}'.compareTo('${b['Serial']}');
        if (serialCompare != 0) return serialCompare;
        return '${a['Items']}'.compareTo('${b['Items']}');
      });
  }

  List<Map<String, dynamic>> _capacityAnalysisRows() {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final row in _orders.where((o) => _gradeCode(o['Class']) == 'G1')) {
      final code = _canonicalItemCode(row['Items']);
      final date = '${row['planning_shipping_date'] ?? row['ShippingDate'] ?? ''}'.substring(0, 10);
      grouped.putIfAbsent('$date|$code', () => []).add(row);
    }

    final demandRows = <Map<String, dynamic>>[];
    for (final entry in grouped.entries) {
      final rows = entry.value;
      if (rows.isEmpty) continue;
      final itemCode = _canonicalItemCode(rows.first['Items']);
      final item = _item(itemCode);
      final capacity = item == null ? 0.0 : _effectiveCapacity(item);
      final raw = _rawNeedForOrder(rows);
      final date = DateTime.tryParse('${rows.first['planning_shipping_date'] ?? rows.first['ShippingDate']}');
      if (date == null || raw <= 0) continue;
      final activeLines = item == null ? 0 :
          (_n(item['line1_raw_tph']) * _lineEfficiency(itemCode, 1) > 0 ? 1 : 0) +
          (_n(item['line2_raw_tph']) * _lineEfficiency(itemCode, 2) > 0 ? 1 : 0);
      demandRows.add({
        'date': date,
        'date_text': _iso(date),
        'item_code': itemCode,
        'item_name': item?['item_name'] ?? itemCode,
        'raw': raw,
        'lines': activeLines,
        'capacity': capacity,
        'hours': capacity <= 0 ? 0.0 : raw / capacity,
      });
    }

    demandRows.sort((a, b) {
      final byDate = (a['date'] as DateTime).compareTo(b['date'] as DateTime);
      return byDate != 0 ? byDate : '${a['item_code']}'.compareTo('${b['item_code']}');
    });

    var cumulativeRequired = 0.0;
    DateTime? lastDate;
    var cumulativeAvailable = 0.0;
    for (final row in demandRows) {
      cumulativeRequired += _n(row['hours']);
      final date = row['date'] as DateTime;
      if (lastDate == null || date.isAfter(lastDate)) {
        var cursor = lastDate == null
            ? DateTime(_from.year, _from.month, _from.day)
            : lastDate.add(const Duration(days: 1));
        while (!cursor.isAfter(date)) {
          if (_minutesForDate(cursor) > 0) cumulativeAvailable += _dailyOperatingHours;
          cursor = cursor.add(const Duration(days: 1));
        }
        lastDate = date;
      }
      row['cumulative_required'] = cumulativeRequired;
      row['cumulative_available'] = cumulativeAvailable;
      row['net_available'] = cumulativeAvailable - cumulativeRequired;
    }
    return demandRows;
  }

  Widget _capacityAnalysisTab() {
    final rows = _capacityAnalysisRows();
    final totalRaw = rows.fold<double>(0, (sum, r) => sum + _n(r['raw']));
    final totalHours = rows.fold<double>(0, (sum, r) => sum + _n(r['hours']));
    final critical = rows.where((r) => _n(r['net_available']) < -0.0001).length;
    const headers = [
      'تاريخ الشحن', 'الصنف', 'خام مطلوب (طن)', 'عدد الخطوط',
      'إجمالي الطاقة (طن/ساعة)', 'الساعات المطلوبة',
      'الساعات المطلوبة تراكمي', 'الساعات المتاحة تراكمي',
      'صافي الساعات المتاحة',
    ];
    final copyRows = rows.map((r) => [
      '${r['date_text']}', '${r['item_name']}', _fmt(r['raw']),
      '${r['lines']}', _fmt(r['capacity']), _fmt(r['hours']),
      _fmt(r['cumulative_required']), _fmt(r['cumulative_available']),
      _fmt(r['net_available']),
    ]).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(8),
        child: Wrap(spacing: 14, runSpacing: 6, children: [
          Text('إجمالي الخام: ${_fmt(totalRaw)} طن', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('إجمالي ساعات الإنتاج: ${_fmt(totalHours)} ساعة', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('عدد نقاط العجز التراكمي: $critical', style: TextStyle(fontWeight: FontWeight.bold, color: critical > 0 ? Colors.red : Colors.green)),
        ]),
      ),
      _tableToolbar('تحليل الطاقة حسب تاريخ الشحن والصنف', () => _copyTableToExcel(
        'تحليل الطاقة', headers, copyRows,
        ['الإجمالي', '', _fmt(totalRaw), '', '', _fmt(totalHours), '', '', ''],
      )),
      Expanded(
        child: rows.isEmpty
            ? const Center(child: Text('حدد الأوردرات أولاً لعرض تحليل الطاقة.'))
            : Scrollbar(controller: _capacityScroll, child: SingleChildScrollView(
                controller: _capacityScroll,
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.surfaceContainerHighest),
                    columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
                    rows: rows.map((r) {
                      final deficit = _n(r['net_available']) < -0.0001;
                      return DataRow(
                        color: deficit ? const WidgetStatePropertyAll(Color(0x1FFF0000)) : null,
                        cells: [
                          DataCell(Text('${r['date_text']}')),
                          DataCell(Text('${r['item_name']}')),
                          DataCell(Text(_fmt(r['raw']))),
                          DataCell(Text('${r['lines']}')),
                          DataCell(Text(_fmt(r['capacity']))),
                          DataCell(Text(_fmt(r['hours']))),
                          DataCell(Text(_fmt(r['cumulative_required']))),
                          DataCell(Text(_fmt(r['cumulative_available']))),
                          DataCell(Text(_fmt(r['net_available']), style: TextStyle(color: deficit ? Colors.red : null, fontWeight: FontWeight.bold))),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              )),
      ),
      Padding(
        padding: const EdgeInsets.all(8),
        child: const Text('القيمة السالبة في صافي الساعات تعني أن الطلب التراكمي حتى تاريخ الشحن أكبر من ساعات التشغيل المتاحة حتى هذا التاريخ. هذا تحليل ضغط الطاقة وليس توزيع خطة التشغيل اليومية.'),
      ),
    ]);
  }

  Widget _itemFilter(String value, ValueChanged<String?> onChanged) {
    final options = _items
        .where((i) => _displayOrders.any((o) =>
            _canonicalItemCode(o['Items']) == '${i['item_code']}' &&
            _gradeCode(o['Class']) == 'G1'))
        .toList();
    final valid = options.any((i) => '${i['item_code']}' == value);
    return SizedBox(
      height: 38,
      child: DropdownButtonFormField<String>(
        value: value == '__all__' || !valid ? '__all__' : value,
        isExpanded: true,
        decoration: const InputDecoration(
            hintText: 'كل الأصناف',
            border: OutlineInputBorder(),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            prefixIcon: Icon(Icons.filter_alt_outlined, size: 17)),
        items: [
          const DropdownMenuItem(value: '__all__', child: Text('كل الأصناف')),
          ...options.map((i) => DropdownMenuItem(
              value: '${i['item_code']}', child: Text('${i['item_name']}'))),
        ],
        onChanged: onChanged,
      ),
    );
  }

  Widget _compactDateButton(String label, DateTime date, VoidCallback onTap) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text('$label ${_iso(date)}', style: const TextStyle(fontSize: 11)),
    );
  }

  Widget _ordersTab() {
    final visibleOrders = _ordersGroupedBySerial();
    final totalPallets = visibleOrders.fold<double>(
        0, (sum, o) => sum + _n(o['pallets']));
    final totalGrade1 = visibleOrders.fold<double>(
        0, (sum, o) => sum + _n(o['product_tons']));
    final totalRaw = visibleOrders.fold<double>(
        0, (sum, o) => sum + _n(o['raw_tons']));
    final visibleSelectionKeys = visibleOrders
        .map((o) => '${o['selection_key']}')
        .toSet();
    final selectedCount = visibleOrders
        .where((o) => o['selected'] == true)
        .map((o) => '${o['selection_key']}')
        .toSet()
        .length;
    final allVisibleSelected =
        visibleSelectionKeys.isNotEmpty && selectedCount == visibleSelectionKeys.length;

    const headers = [
      'تحديد',
      'رقم الأوردر',
      'العميل',
      'الصنف',
      'الحالة',
      'تاريخ الشحن',
      'مطلوب درجة أولى (بالتات)',
      'مطلوب درجة أولى (طن)',
      'خام مطلوب (طن)',
    ];

    final copyRows = visibleOrders.map((o) => [
      o['selected'] == true ? 'محدد' : 'غير محدد',
      '${o['Serial']}',
      '${o['CustomerName']}',
      '${o['Items']}',
      '${o['status']}',
      '${o['planning_shipping_date'] ?? o['ShippingDate']}',
      _fmt(o['pallets']),
      _fmt(o['product_tons']),
      _fmt(o['raw_tons']),
    ]).toList();

    return Column(children: [
      // Compact plan controls: dates and plan name share one line.
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 2),
        child: Row(children: [
          Expanded(
            flex: 3,
            child: TextField(
              controller: _planName,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'اسم الخطة', isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 6),
          _compactDateButton('من', _from, () => _datePick(true)),
          const SizedBox(width: 5),
          _compactDateButton('إلى', _to, () => _datePick(false)),
        ]),
      ),
      // Status and item filters share a single compact row.
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 3, 8, 1),
        child: Row(children: [
          const Text('الحالة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(width: 5),
          ...[
            ('__all__', 'الكل'), ('خطة', 'خطة'),
            ('انتظار', 'انتظار'), ('تحت التشغيل', 'تشغيل'),
          ].map((entry) => Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: ChoiceChip(
              label: Text(entry.$2, style: const TextStyle(fontSize: 11)),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              labelPadding: EdgeInsets.zero,
              selected: _ordersStatusFilter == entry.$1,
              onSelected: (_) => setState(() => _ordersStatusFilter = entry.$1),
            ),
          )),
          const SizedBox(width: 5),
          Expanded(child: _itemFilter(_ordersItemFilter,
              (v) => setState(() => _ordersItemFilter = v ?? '__all__'))),
        ]),
      ),
      _tableToolbar(
        'الأوردرات (${visibleOrders.length}) — المحدد: $selectedCount',
        () => _copyTableToExcel('الأوردرات', headers, copyRows,
          ['الإجمالي', '', '', '', '', '', _fmt(totalPallets), _fmt(totalGrade1), _fmt(totalRaw)]),
      ),
      Expanded(
        child: visibleOrders.isEmpty
            ? const Center(
                child: Text('لا توجد أوردرات تطابق فلاتر العرض المحددة.'))
            : Scrollbar(
                controller: _ordersScroll,
                child: SingleChildScrollView(
                  controller: _ordersScroll,
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowHeight: 38,
                      dataRowMinHeight: 34,
                      dataRowMaxHeight: 42,
                      horizontalMargin: 10,
                      columnSpacing: 18,
                      headingRowColor: WidgetStatePropertyAll(
                          Theme.of(context).colorScheme.surfaceContainerHighest),
                      columns: [
                        DataColumn(
                          label: Checkbox(
                            value: allVisibleSelected
                                ? true
                                : selectedCount > 0
                                    ? null
                                    : false,
                            tristate: true,
                            onChanged: (v) {
                              final keys = visibleOrders
                                  .map((o) => '${o['selection_key']}')
                                  .toSet();
                              setState(() {
                                if (v == true) {
                                  _selectedOrderKeys.addAll(keys);
                                } else {
                                  _selectedOrderKeys.removeAll(keys);
                                }
                                _orders = _selectedRows();
                              });
                            },
                          ),
                        ),
                        ...headers.skip(1).map((h) => DataColumn(label: Text(h))),
                      ],
                      rows: [
                        ...visibleOrders.map((o) => DataRow(cells: [
                              DataCell(Checkbox(
                                value: o['selected'] == true,
                                onChanged: (v) => _toggleOrderSelection(
                                    '${o['selection_key']}', v == true),
                              )),
                              DataCell(Text('${o['Serial']}')),
                              DataCell(Text('${o['CustomerName']}')),
                              DataCell(Text('${o['Items']}')),
                              DataCell(Text('${o['status']}')),
                              DataCell(Text('${o['planning_shipping_date'] ?? o['ShippingDate']}')),
                              DataCell(Text(_fmt(o['pallets']))),
                              DataCell(Text(_fmt(o['product_tons']))),
                              DataCell(Text(_fmt(o['raw_tons']))),
                            ])),
                        DataRow(
                          color: WidgetStatePropertyAll(
                              Theme.of(context).colorScheme.surfaceContainerHighest),
                          cells: [
                            const DataCell(Text('')),
                            const DataCell(Text('الإجمالي',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                            const DataCell(Text('')),
                            const DataCell(Text('')),
                            const DataCell(Text('')),
                            const DataCell(Text('')),
                            DataCell(Text(_fmt(totalPallets))),
                            DataCell(Text(_fmt(totalGrade1))),
                            DataCell(Text(_fmt(totalRaw))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
      Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 20,
          runSpacing: 6,
          children: [
            const Text('إجمالي النتائج المعروضة',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text('بالتات: ${_fmt(totalPallets)}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('الدرجة الأولى: ${_fmt(totalGrade1)} طن',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('الخام المطلوب: ${_fmt(totalRaw)} طن',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 5),
        child: SizedBox(
          width: double.infinity,
          height: 36,
          child: FilledButton.icon(
            onPressed: _saving ? null : _createPlan,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.auto_awesome),
            label: const Text('إنشاء خطة مقترحة', style: TextStyle(fontSize: 12)),
          ),
        ),
      ),
    ]);
  }

  Widget _settingsTab() {
    return ListView(padding: const EdgeInsets.all(10), children: [
      ListTile(
        title: const Text('ساعات التشغيل اليومية'),
        subtitle: Text(
            '${_fmt(_dailyOperatingHours, 2)} ساعة يومياً — تُستخدم في حساب الطاقة المتاحة لكل يوم عمل'),
        trailing: IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final v = await _numberDialog(
                  'عدد ساعات التشغيل اليومية', _dailyOperatingHours.toString());
              if (v == null) return;
              if (v <= 0 || v > 24) {
                _toast('أدخل عدداً أكبر من صفر ولا يتجاوز 24 ساعة.');
                return;
              }
              try {
                await db.from('citrus_planning_settings').update({
                  'daily_operating_hours': v,
                }).eq('setting_id', true);
                setState(() => _dailyOperatingHours = v);
                _toast('تم حفظ ساعات التشغيل اليومية.');
              } catch (e) {
                _toast('تعذر حفظ ساعات التشغيل. نفّذ تحديث SQL أولاً: $e');
              }
            }),
      ),
      ListTile(
        title: const Text('عدد أيام أمامية'),
        subtitle: Text('$_forwardPlanningDays يوم — يسمح باستخدام فائض اليوم لتقديم أوردرات قريبة دون تجاوز أولوية مواعيد الشحن الأقرب'),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () async {
            final value = await _numberDialog('عدد أيام أمامية', '$_forwardPlanningDays');
            if (value == null) return;
            if (value < 0 || value > 60) {
              _toast('أدخل قيمة من صفر إلى 60 يوماً.');
              return;
            }
            try {
              await db.from('citrus_planning_settings').update({
                'forward_planning_days': value.round(),
              }).eq('setting_id', true);
              setState(() => _forwardPlanningDays = value.round());
              _toast('تم حفظ عدد الأيام الأمامية.');
            } catch (e) {
              _toast('تعذر حفظ الإعداد. نفّذ تحديث SQL المرفق أولاً: $e');
            }
          },
        ),
      ),
      ListTile(
          title: const Text('مدة تغيير الصنف'),
          subtitle: Text('$_changeover دقيقة — يتوقف الخطان معاً'),
          trailing: IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final v = await _numberDialog(
                    'مدة تغيير الصنف بالدقائق', '$_changeover');
                if (v == null) return;
                await db.from('citrus_planning_settings').update(
                    {'changeover_minutes': v.round()}).eq('setting_id', true);
                setState(() => _changeover = v.round());
              })),
      ListTile(
          title: const Text('القطف قبل التشغيل'),
          subtitle: Text('$_pickLead يوم'),
          trailing: IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final v =
                    await _numberDialog('عدد أيام القطف المسبق', '$_pickLead');
                if (v == null) return;
                await db.from('citrus_planning_settings').update(
                    {'pick_lead_days': v.round()}).eq('setting_id', true);
                setState(() => _pickLead = v.round());
              })),
      const Divider(),
      const Text('طاقة الأصناف — طن خام/ساعة لكل خط',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ..._items.map((item) => Card(
              child: ListTile(
            title: Text('${item['item_name']}'),
            subtitle: Text('الخط 1: ${_fmt(item['line1_raw_tph'], 1)}'
                ' • كفاءة ${_fmt(item['line1_efficiency_pct'], 1)}%'
                '\nالخط 2: ${_fmt(item['line2_raw_tph'], 1)}'
                ' • كفاءة ${_fmt(item['line2_efficiency_pct'], 1)}%'
                '\nوزن البالتة: ${_fmt(item['pallet_weight_kg'], 1)} كجم'),
            trailing: IconButton(
                icon: const Icon(Icons.edit), onPressed: () => _editItem(item)),
          ))),
      const Divider(),
      const Text('نسبة إنتاج الدرجة الأولى فقط',
          style: TextStyle(fontWeight: FontWeight.bold)),
      ..._items.map((item) {
        final code = '${item['item_code']}';
        return ListTile(
          dense: true,
          title: Text('${item['item_name']}'),
          subtitle: const Text('نسبة الدرجة الأولى من الخام'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('${_fmt(_gradePct(code, 'G1'), 2)}%'),
            IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _editGrade1Yield(item)),
          ]),
        );
      }),
      const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
            'لا تدخل العبوات أو الأحجام في هذه المرحلة. يتم التخطيط بالطن الخام والطن المتوقع من الدرجة الأولى فقط.'),
      ),
    ]);
  }

  Widget _plansTab() {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: _plans.map((p) {
        final id = '${p['plan_id']}';
        final status = '${p['status']}';
        final name = '${p['plan_name']}';
        final selected = _selectedPlanId == id;
        return Card(
          color: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : null,
          child: ListTile(
            onTap: () => _loadPlanDetails(id, openPreview: true),
            title: Text('$name — إصدار ${p['version_no']}'),
            subtitle: Text('${p['date_from']} إلى ${p['date_to']} • $status'),
            leading: Icon(
              status == 'approved' ? Icons.verified : Icons.event_note,
              color: status == 'approved' ? Colors.green : null,
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'view') _loadPlanDetails(id, openPreview: true);
                if (v == 'approve') _approve(id);
                if (v == 'delete') _deletePlan(id, name, status);
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'view', child: Text('عرض الخطة')),
                if (status != 'approved')
                  const PopupMenuItem(
                      value: 'approve', child: Text('اعتماد الخطة')),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    Icon(Icons.delete_outline, color: Colors.red),
                    SizedBox(width: 8),
                    Text('حذف الخطة', style: TextStyle(color: Colors.red)),
                  ]),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _delaysTab() {
    const headers = [
      'النوع',
      'رقم الأوردر',
      'العميل',
      'الصنف',
      'تاريخ الشحن',
      'تاريخ الإنتاج',
      'الفرق (يوم)',
      'خام (طن)',
      'درجة أولى (طن)',
    ];
    String kindLabel(dynamic kind) =>
        kind == 'after_ship' ? 'إنتاج بعد الشحن' : 'إنتاج يوم الشحن';
    List<String> cells(Map<String, dynamic> d) => [
          kindLabel(d['kind']),
          '${d['serial']}',
          '${d['customer']}',
          '${d['item']}',
          '${d['ship_date']}',
          '${d['work_date']}',
          '${d['days_vs_ship']}',
          _fmt(d['raw']),
          _fmt(d['g1']),
        ];
    final totalRaw = _planDelays.fold<double>(0, (sum, d) => sum + _n(d['raw']));
    final totalG1 = _planDelays.fold<double>(0, (sum, d) => sum + _n(d['g1']));

    Widget summaryCard(String title, String kind, Color color) {
      return Expanded(
        child: Card(
          color: color,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('${_delayOrdersCount(kind)} أوردر'),
              Text('${_fmt(_delayRaw(kind))} طن خام'),
            ]),
          ),
        ),
      );
    }

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
        child: Row(children: [
          summaryCard('إنتاج بعد الشحن (متأخر فعلياً)', 'after_ship',
              const Color(0x33FF0000)),
          summaryCard('إنتاج يوم الشحن (بدون هامش أمان)', 'on_ship_day',
              const Color(0x33FF9800)),
        ]),
      ),
      if (_planSummary.isEmpty)
        const Expanded(
            child: Center(child: Text('أنشئ خطة مقترحة أولاً لعرض التأخيرات.')))
      else if (_planDelays.isEmpty)
        const Expanded(
            child: Center(
                child: Text('لا توجد تأخيرات: كل الإنتاج قبل يوم الشحن.')))
      else ...[
        _tableToolbar(
          'تفاصيل التأخيرات لآخر خطة مقترحة (${_planDelays.length} سطر)',
          () => _copyTableToExcel(
            'تفاصيل التأخيرات',
            headers,
            _planDelays.map(cells).toList(),
            ['الإجمالي', '', '', '', '', '', '', _fmt(totalRaw), _fmt(totalG1)],
          ),
        ),
        Expanded(
          child: Scrollbar(
            controller: _delaysScroll,
            child: SingleChildScrollView(
              controller: _delaysScroll,
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
                  rows: _planDelays.map((d) {
                    final after = d['kind'] == 'after_ship';
                    return DataRow(
                      color: WidgetStatePropertyAll(
                          after ? const Color(0x1FFF0000) : const Color(0x1FFF9800)),
                      cells: cells(d).map((c) => DataCell(Text(c))).toList(),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: const Text(
            'الفرق = يوم الإنتاج − يوم الشحن (0 = يوم الشحن نفسه، 1 = بعده بيوم). '
            'تُحسب من آخر خطة مقترحة، وتتجدد عند كل إنشاء خطة.',
            style: TextStyle(fontSize: 11),
          ),
        ),
      ],
    ]);
  }

  Widget _previewTab() {
    final selectedPlan = _plans.cast<Map<String, dynamic>?>().firstWhere(
      (p) => p != null && '${p['plan_id']}' == (_selectedPlanId ?? ''),
      orElse: () => _plans.isEmpty ? null : _plans.first,
    );

    final segments = _selectedPlanSegments;
    final groupedSegments = <String, List<Map<String, dynamic>>>{};
    for (final segment in segments) {
      final key = '${segment['work_date']}|${segment['item_code']}';
      groupedSegments.putIfAbsent(key, () => []).add(segment);
    }
    final previewRows = groupedSegments.values.map((parts) {
      final first = parts.first;
      final allocations = <dynamic>[];
      final lineTotals = <int, Map<String, dynamic>>{};
      var raw = 0.0;
      var grade1 = 0.0;
      var productionHours = 0.0;
      var changeoverMinutes = 0;
      for (final part in parts) {
        raw += _n(part['planned_raw_tons']);
        grade1 += _n(part['projected_grade1_tons']);
        changeoverMinutes += _n(part['changeover_before_minutes']).round();
        allocations.addAll(part['citrus_plan_order_allocations'] as List? ?? []);
        final partLines = (part['citrus_plan_segment_lines'] as List? ?? []);
        var partCapacity = 0.0;
        for (final line in partLines) {
          partCapacity += _n(line['raw_tph']) * _n(line['efficiency_pct']) / 100;
        }
        if (partCapacity > 0) productionHours += _n(part['planned_raw_tons']) / partCapacity;
        for (final line in partLines) {
          final no = _n(line['line_no']).toInt();
          final total = lineTotals.putIfAbsent(no, () => {
            'line_no': no,
            'is_running': false,
            'planned_raw_tons': 0.0,
          });
          total['is_running'] = total['is_running'] == true || line['is_running'] == true;
          total['planned_raw_tons'] = _n(total['planned_raw_tons']) + _n(line['planned_raw_tons']);
        }
      }
      final uniqueOrders = allocations
          .map((a) => '${a['source_sub_id'] ?? a['source_serial'] ?? ''}')
          .where((v) => v.isNotEmpty)
          .toSet();
      final lines = lineTotals.values.toList()..sort((a, b) => _n(a['line_no']).compareTo(_n(b['line_no'])));
      return <String, dynamic>{
        'work_date': first['work_date'],
        'sequence_no': parts.map((p) => _n(p['sequence_no']).toInt()).reduce((a, b) => a < b ? a : b),
        'item_code': first['item_code'],
        'raw': raw,
        'grade1': grade1,
        'production_hours': productionHours,
        'order_count': uniqueOrders.length,
        'segment_count': parts.length,
        'changeover_minutes': changeoverMinutes,
        'lines': lines,
      };
    }).toList()
      ..sort((a, b) {
        final dateCompare = '${a['work_date']}'.compareTo('${b['work_date']}');
        if (dateCompare != 0) return dateCompare;
        return _n(a['sequence_no']).compareTo(_n(b['sequence_no']));
      });
    final dailyProductionHours = <String, double>{};
    final dailyChangeoverMinutes = <String, int>{};
    for (final row in previewRows) {
      final key = '${row['work_date']}';
      dailyProductionHours[key] =
          (dailyProductionHours[key] ?? 0) + _n(row['production_hours']);
      dailyChangeoverMinutes[key] =
          (dailyChangeoverMinutes[key] ?? 0) + _n(row['changeover_minutes']).round();
    }
    for (final row in previewRows) {
      final key = '${row['work_date']}';
      final dayHours = dailyProductionHours[key] ?? 0;
      final changeoverHours = (dailyChangeoverMinutes[key] ?? 0) / 60.0;
      row['daily_production_hours'] = dayHours;
      row['daily_changeover_hours'] = changeoverHours;
      // Shift utilization counts both productive running time and the
      // necessary changeover time. With two items, a 30-minute changeover
      // is planned time, not idle waste.
      final planHours = _selectedPlanDailyHours > 0
          ? _selectedPlanDailyHours
          : _dailyOperatingHours;
      row['daily_utilization_pct'] = planHours <= 0
          ? 0
          : ((dayHours + changeoverHours) / planHours * 100).clamp(0, 100);
      row['daily_productive_pct'] =
          planHours <= 0 ? 0 : (dayHours / planHours * 100).clamp(0, 100);
      row['idle_hours'] =
          (planHours - dayHours - changeoverHours).clamp(0.0, planHours);
    }
    final totalRaw = previewRows.fold<double>(0, (sum, row) => sum + _n(row['raw']));
    final totalGrade1 = previewRows.fold<double>(0, (sum, row) => sum + _n(row['grade1']));
    final headers = [
      'التاريخ', 'الترتيب', 'الصنف', 'خام مخطط (طن)',
      'درجة أولى متوقعة (طن)', 'ساعات إنتاج الصنف', 'استغلال اليوم %', 'إنتاج فعلي %',
      'الهادر (ساعة)', 'عدد الأوردرات', 'عدد المقاطع', 'تغيير صنف (دقيقة)', 'الخطوط',
    ];
    final copyRows = previewRows.map((row) {
      final lines = row['lines'] as List<Map<String, dynamic>>;
      return [
        '${row['work_date']}', '${row['sequence_no']}',
        '${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}',
        _fmt(row['raw']), _fmt(row['grade1']), _fmt(row['production_hours']),
        _fmt(row['daily_utilization_pct']), _fmt(row['daily_productive_pct']),
        _fmt(row['idle_hours']),
        '${row['order_count']}', '${row['segment_count']}', '${row['changeover_minutes']}',
        lines.map((l) => 'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)').join(' / '),
      ];
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  selectedPlan == null
                      ? 'لا توجد خطة محفوظة للمعاينة'
                      : 'معاينة: ${selectedPlan['plan_name']} • ${selectedPlan['date_from']} إلى ${selectedPlan['date_to']}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              if (_plans.isNotEmpty)
                DropdownButton<String>(
                  value: _plans.any((p) => '${p['plan_id']}' == _selectedPlanId)
                      ? _selectedPlanId
                      : '${_plans.first['plan_id']}',
                  hint: const Text('اختر خطة'),
                  items: _plans.map((p) => DropdownMenuItem<String>(
                    value: '${p['plan_id']}',
                    child: Text('${p['plan_name']}'),
                  )).toList(),
                  onChanged: (id) {
                    if (id != null) _loadPlanDetails(id);
                  },
                ),
            ],
          ),
        ),
        if (_planDetailsLoading)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else if (selectedPlan == null)
          const Expanded(child: Center(child: Text('أنشئ خطة أولاً لعرضها هنا.')))
        else if (segments.isEmpty)
          const Expanded(child: Center(child: Text('لا توجد تفاصيل محفوظة لهذه الخطة.')))
        else ...[
          _tableToolbar(
            'تفاصيل الخطة المجمعة (${previewRows.length} يوم/صنف)',
            () => _copyTableToExcel('معاينة الخطة', headers, copyRows, [
              'الإجمالي', '', '', _fmt(totalRaw), _fmt(totalGrade1), '', '', '', '', '', '', '', ''
            ]),
          ),
          Expanded(
            child: Scrollbar(
              controller: _previewScroll,
              child: SingleChildScrollView(
                controller: _previewScroll,
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
                    rows: previewRows.map((row) {
                      final lines = row['lines'] as List<Map<String, dynamic>>;
                      final utilization = _n(row['daily_utilization_pct']);
                      return DataRow(
                        color: utilization < 98 || utilization > 101
                            ? const WidgetStatePropertyAll(Color(0x1FFF0000))
                            : null,
                        cells: [
                        DataCell(Text('${row['work_date']}')),
                        DataCell(Text('${row['sequence_no']}')),
                        DataCell(Text('${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}')),
                        DataCell(Text(_fmt(row['raw']))),
                        DataCell(Text(_fmt(row['grade1']))),
                        DataCell(Text(_fmt(row['production_hours']))),
                        DataCell(Text('${_fmt(row['daily_utilization_pct'])}%')),
                        DataCell(Text('${_fmt(row['daily_productive_pct'])}%')),
                        DataCell(Text(_fmt(row['idle_hours']))),
                        DataCell(Text('${row['order_count']}')),
                        DataCell(Text('${row['segment_count']}')),
                        DataCell(Text('${row['changeover_minutes']}')),
                        DataCell(Text(lines.map((l) =>
                          'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'} (${_fmt(l['planned_raw_tons'])} طن)'
                        ).join(' / '))),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text('إجمالي الخام: ${_fmt(totalRaw)} طن',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('إجمالي الدرجة الأولى: ${_fmt(totalGrade1)} طن',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const Text('استغلال الوردية = (ساعات الإنتاج + وقت تغيير الصنف) ÷ ساعات التشغيل اليومية. الهادر هو الوقت غير المستغل بعد خصم تغيير الصنف.',
                    style: TextStyle(fontSize: 11)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 46,
          title: const Text('تخطيط إنتاج الموالح', style: TextStyle(fontSize: 16)),
          actions: [
            IconButton(onPressed: _load, icon: const Icon(Icons.refresh))
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(38),
            child: SizedBox(height: 38, child: TabBar(
              controller: _tabs, isScrollable: true,
              labelPadding: const EdgeInsets.symmetric(horizontal: 12),
              indicatorSize: TabBarIndicatorSize.label,
              tabs: const [
                Tab(height: 36, text: 'الأوردرات'),
                Tab(height: 36, text: 'تحليل الطاقة'),
                Tab(height: 36, text: 'الإعدادات'),
                Tab(height: 36, text: 'الخطط'),
                Tab(height: 36, text: 'المعاينة'),
                Tab(height: 36, text: 'التأخيرات'),
              ],
            )),
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(_error!, textAlign: TextAlign.center)))
                : TabBarView(controller: _tabs, children: [
                    _ordersTab(),
                    _capacityAnalysisTab(),
                    _settingsTab(),
                    _plansTab(),
                    _previewTab(),
                    _delaysTab(),
                  ]),
      ),
    );
  }
}