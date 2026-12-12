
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
// // //   String _ordersItemFilter = '__all__';
// // //   String _ordersStatusFilter = '__all__';
// // //   String _previewItemFilter = '__all__';

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _tabs = TabController(length: 4, vsync: this);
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

// // //   List<Map<String, dynamic>> _makeProposal() {
// // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // //     for (final o in _orders) {
// // //       if (_gradeCode(o['Class']) != 'G1') continue;
// // //       final code = _canonicalItemCode(o['Items']);
// // //       grouped.putIfAbsent(code, () => []).add(o);
// // //     }

// // //     DateTime earliestShip(String code) {
// // //       final dates = grouped[code]!
// // //           .map((o) => DateTime.tryParse('${o['planning_shipping_date'] ?? o['ShippingDate']}') ?? _to)
// // //           .toList()
// // //         ..sort();
// // //       return dates.first;
// // //     }

// // //     final itemCodes = grouped.keys.toList()
// // //       ..sort((a, b) => earliestShip(a).compareTo(earliestShip(b)));

// // //     final result = <Map<String, dynamic>>[];
// // //     var day = DateTime(_from.year, _from.month, _from.day);
// // //     var sequence = 1;
// // //     var minutesLeft = _minutesForDate(day);
// // //     String? previousItem;

// // //     for (final itemCode in itemCodes) {
// // //       final item = _item(itemCode);
// // //       if (item == null) continue;
// // //       final capacity = _effectiveCapacity(item);
// // //       if (capacity <= 0) continue;

// // //       final rows = grouped[itemCode]!;
// // //       final orderGroups = <String, List<Map<String, dynamic>>>{};
// // //       for (final row in rows) {
// // //         orderGroups.putIfAbsent(_orderGroupKey(row), () => []).add(row);
// // //       }

// // //       var totalRawNeed = 0.0;
// // //       for (final group in orderGroups.values) {
// // //         totalRawNeed += _rawNeedForOrder(group);
// // //       }
// // //       if (totalRawNeed <= 0) continue;

// // //       // Manual edit is a total target for this item, distributed over days.
// // //       var remainingRaw = (_rawEdits[itemCode] ?? totalRawNeed)
// // //           .clamp(0, totalRawNeed)
// // //           .toDouble();
// // //       var shortagePending =
// // //           (totalRawNeed - remainingRaw).clamp(0, double.infinity);

// // //       // Both lines stop together for one changeover between different items.
// // //       if (previousItem != null && previousItem != itemCode) {
// // //         minutesLeft -= _changeover;
// // //       }

// // //       var guard = 0;
// // //       while (remainingRaw > 0.0001 && guard < 370) {
// // //         guard++;
// // //         if (minutesLeft <= 0) {
// // //           day = _nextWorkDate(day);
// // //           minutesLeft = _minutesForDate(day);
// // //           continue;
// // //         }

// // //         final dayCapacity = capacity * minutesLeft / 60;
// // //         if (dayCapacity <= 0) {
// // //           day = _nextWorkDate(day);
// // //           minutesLeft = _minutesForDate(day);
// // //           continue;
// // //         }

// // //         final rawForSegment =
// // //             remainingRaw < dayCapacity ? remainingRaw : dayCapacity;
// // //         final hours = rawForSegment / capacity;

// // //         result.add({
// // //           'date': _iso(day),
// // //           'sequence': sequence++,
// // //           'item': item,
// // //           'item_code': itemCode,
// // //           'orders': rows,
// // //           'order_groups': orderGroups,
// // //           'raw_need': totalRawNeed,
// // //           'raw': rawForSegment,
// // //           'hours': hours,
// // //           'capacity': capacity,
// // //           'shortage': shortagePending,
// // //         });

// // //         shortagePending =
// // //             0; // Count item shortage once, not on every daily segment.
// // //         remainingRaw -= rawForSegment;
// // //         minutesLeft -= (hours * 60).ceil();

// // //         if (remainingRaw > 0.0001) {
// // //           day = _nextWorkDate(day);
// // //           minutesLeft = _minutesForDate(day);
// // //         }
// // //       }

// // //       previousItem = itemCode;
// // //     }
// // //     return result;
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
// // //     for (final o in grade1Orders) {
// // //       final code = _canonicalItemCode(o['Items']);
// // //       if (_item(code) == null) {
// // //         issues['الصنف غير معرف: $code'] =
// // //             (issues['الصنف غير معرف: $code'] ?? 0) + 1;
// // //       } else if (_gradePct(code, 'G1') <= 0) {
// // //         issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] =
// // //             (issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] ??
// // //                     0) +
// // //                 1;
// // //       } else if (_n(_item(code)?['pallet_weight_kg']) <= 0 ||
// // //           _groupPallets([o]) <= 0) {
// // //         issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] =
// // //             (issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] ??
// // //                     0) +
// // //                 1;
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
// // //     if (proposal.isEmpty) {
// // //       _toast('لا توجد طاقة معرفة أو كميات قابلة للتخطيط.');
// // //       return;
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
// // //               'changeover_before_minutes': s['sequence'] == 1 ? 0 : _changeover,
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
// // //       _toast('تم إنشاء الخطة وحفظ تفاصيلها والأوردرات المختارة.');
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
// // //       if (!mounted) return;
// // //       setState(() {
// // //         _selectedPlanSegments = List<Map<String, dynamic>>.from(rows);
// // //         _planDetailsLoading = false;
// // //       });
// // //       if (openPreview) _tabs.animateTo(3);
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
// // //     final grouped = <String, List<Map<String, dynamic>>>{};
// // //     for (final row in _filteredOrders()) {
// // //       final serial = '${row['Serial'] ?? ''}'.trim();
// // //       final key = serial.isEmpty ? 'SUB:${row['SubID'] ?? ''}' : serial;
// // //       grouped.putIfAbsent(key, () => []).add(row);
// // //     }

// // //     return grouped.entries.map((entry) {
// // //       final rows = entry.value;
// // //       final first = rows.first;
// // //       final statuses = rows
// // //           .map(_orderStatus)
// // //           .where((v) => v.isNotEmpty)
// // //           .toSet()
// // //           .toList();
// // //       final items = rows
// // //           .map((r) => '${_item(_canonicalItemCode(r['Items']))?['item_name'] ?? r['Items'] ?? ''}')
// // //           .where((v) => v.trim().isNotEmpty)
// // //           .toSet()
// // //           .toList();
// // //       final totals = _serialGrade1Totals(rows);

// // //       return <String, dynamic>{
// // //         'selection_key': _orderSelectionKey(first),
// // //         'selected': _selectedOrderKeys.contains(_orderSelectionKey(first)),
// // //         'Serial': first['Serial'] ?? first['SubID'] ?? '',
// // //         'CustomerName': first['CustomerName'] ?? '',
// // //         'ShippingDate': first['planning_shipping_date'] ?? first['ShippingDate'] ?? '',
// // //         'Items': items.join('، '),
// // //         'status': statuses.join('، '),
// // //         'pallets': totals['pallets']!,
// // //         'product_tons': totals['product_tons']!,
// // //         'raw_tons': totals['raw_tons']!,
// // //       };
// // //     }).toList();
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
// // //     final selectedCount = visibleOrders.where((o) => o['selected'] == true).length;
// // //     final allVisibleSelected =
// // //         visibleOrders.isNotEmpty && selectedCount == visibleOrders.length;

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

// // //   Widget _previewTab() {
// // //     final selectedPlan = _plans.cast<Map<String, dynamic>?>().firstWhere(
// // //       (p) => p != null && '${p['plan_id']}' == (_selectedPlanId ?? ''),
// // //       orElse: () => _plans.isEmpty ? null : _plans.first,
// // //     );

// // //     final segments = _selectedPlanSegments;
// // //     final totalRaw = segments.fold<double>(
// // //         0, (sum, row) => sum + _n(row['planned_raw_tons']));
// // //     final totalGrade1 = segments.fold<double>(
// // //         0, (sum, row) => sum + _n(row['projected_grade1_tons']));
// // //     final headers = [
// // //       'التاريخ',
// // //       'الترتيب',
// // //       'الصنف',
// // //       'خام مخطط (طن)',
// // //       'درجة أولى متوقعة (طن)',
// // //       'عدد الأوردرات',
// // //       'الخطوط',
// // //     ];
// // //     final copyRows = segments.map((row) {
// // //       final lines = (row['citrus_plan_segment_lines'] as List? ?? []);
// // //       final allocations = (row['citrus_plan_order_allocations'] as List? ?? []);
// // //       return [
// // //         '${row['work_date']}',
// // //         '${row['sequence_no']}',
// // //         '${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}',
// // //         _fmt(row['planned_raw_tons']),
// // //         _fmt(row['projected_grade1_tons']),
// // //         '${allocations.length}',
// // //         lines.map((l) => 'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'}').join(' / '),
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
// // //             'تفاصيل الخطة (${segments.length} فترة)',
// // //             () => _copyTableToExcel('معاينة الخطة', headers, copyRows, [
// // //               'الإجمالي', '', '', _fmt(totalRaw), _fmt(totalGrade1), '', ''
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
// // //                     rows: segments.map((row) {
// // //                       final lines = (row['citrus_plan_segment_lines'] as List? ?? []);
// // //                       final allocations = (row['citrus_plan_order_allocations'] as List? ?? []);
// // //                       return DataRow(cells: [
// // //                         DataCell(Text('${row['work_date']}')),
// // //                         DataCell(Text('${row['sequence_no']}')),
// // //                         DataCell(Text('${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}')),
// // //                         DataCell(Text(_fmt(row['planned_raw_tons']))),
// // //                         DataCell(Text(_fmt(row['projected_grade1_tons']))),
// // //                         DataCell(Text('${allocations.length}')),
// // //                         DataCell(Text(lines.map((l) =>
// // //                           'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'}'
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
// // //                 Tab(height: 36, text: 'الإعدادات'),
// // //                 Tab(height: 36, text: 'الخطط'),
// // //                 Tab(height: 36, text: 'المعاينة'),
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
// // //                     _settingsTab(),
// // //                     _plansTab(),
// // //                     _previewTab(),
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
// //   String _ordersItemFilter = '__all__';
// //   String _ordersStatusFilter = '__all__';
// //   String _previewItemFilter = '__all__';

// //   @override
// //   void initState() {
// //     super.initState();
// //     _tabs = TabController(length: 4, vsync: this);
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

// //   List<Map<String, dynamic>> _makeProposal() {
// //     // Build independent order-group demands. This allows each group to retain
// //     // its own shipping deadline instead of spreading every segment over all
// //     // orders of the same item.
// //     final grouped = <String, List<Map<String, dynamic>>>{};
// //     for (final order in _orders) {
// //       if (_gradeCode(order['Class']) != 'G1') continue;
// //       final code = _canonicalItemCode(order['Items']);
// //       grouped.putIfAbsent(code, () => []).add(order);
// //     }

// //     DateTime shippingDate(Map<String, dynamic> order) {
// //       final value = order['planning_shipping_date'] ?? order['ShippingDate'];
// //       return DateTime.tryParse('$value') ?? _to;
// //     }

// //     final jobs = <Map<String, dynamic>>[];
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
// //       final groupJobs = <Map<String, dynamic>>[];
// //       for (final group in orderGroups.values) {
// //         final rawNeed = _rawNeedForOrder(group);
// //         if (rawNeed <= 0) continue;
// //         totalRawNeed += rawNeed;
// //         groupJobs.add({
// //           'item': item,
// //           'item_code': itemCode,
// //           'orders': group,
// //           'order_groups': <String, List<Map<String, dynamic>>>{
// //             _orderGroupKey(group.first): group,
// //           },
// //           'raw_need': rawNeed,
// //           'remaining_raw': rawNeed,
// //           'capacity': capacity,
// //           'shipping_date': shippingDate(group.first),
// //         });
// //       }

// //       // A manual item adjustment is applied proportionally to its order
// //       // groups, while raw_need remains the original amount for correct
// //       // allocation ratios when the plan is saved.
// //       final adjustedTotal = (_rawEdits[itemCode] ?? totalRawNeed)
// //           .clamp(0, totalRawNeed)
// //           .toDouble();
// //       final factor = totalRawNeed <= 0 ? 0.0 : adjustedTotal / totalRawNeed;
// //       for (final job in groupJobs) {
// //         job['remaining_raw'] = _n(job['raw_need']) * factor;
// //       }
// //       jobs.addAll(groupJobs);
// //     }

// //     jobs.sort((a, b) {
// //       final dateCompare =
// //           (a['shipping_date'] as DateTime).compareTo(b['shipping_date'] as DateTime);
// //       if (dateCompare != 0) return dateCompare;
// //       return '${a['item_code']}'.compareTo('${b['item_code']}');
// //     });

// //     final result = <Map<String, dynamic>>[];
// //     var day = DateTime(_from.year, _from.month, _from.day);
// //     var sequence = 1;
// //     String? previousItem;

// //     // Plan day by day. Each working day is filled from the closest shipping
// //     // deadline first; when that order group is completed, later deadlines can
// //     // use the remaining capacity of the same day.
// //     while (!day.isAfter(DateTime(_to.year, _to.month, _to.day))) {
// //       var minutesLeft = _minutesForDate(day);
// //       if (minutesLeft <= 0) {
// //         day = _nextWorkDate(day);
// //         continue;
// //       }

// //       var dayGuard = 0;
// //       while (minutesLeft > 0 && dayGuard < 1000) {
// //         dayGuard++;
// //         final candidates = jobs.where((job) {
// //           return _n(job['remaining_raw']) > 0.0001 &&
// //               !(job['shipping_date'] as DateTime).isBefore(day);
// //         }).toList()
// //           ..sort((a, b) {
// //             final dateCompare = (a['shipping_date'] as DateTime)
// //                 .compareTo(b['shipping_date'] as DateTime);
// //             if (dateCompare != 0) return dateCompare;
// //             return '${a['item_code']}'.compareTo('${b['item_code']}');
// //           });

// //         if (candidates.isEmpty) break;

// //         // Prefer continuing the currently running item when it has another
// //         // eligible order group, avoiding an unnecessary changeover.
// //         Map<String, dynamic> job = candidates.first;
// //         if (previousItem != null) {
// //           final continuing = candidates.where(
// //               (candidate) => '${candidate['item_code']}' == previousItem);
// //           if (continuing.isNotEmpty) job = continuing.first;
// //         }

// //         final itemCode = '${job['item_code']}';
// //         var changeoverBefore = 0;
// //         if (previousItem != null && previousItem != itemCode) {
// //           changeoverBefore = _changeover;
// //           if (minutesLeft <= changeoverBefore) break;
// //           minutesLeft -= changeoverBefore;
// //         }

// //         final capacity = _n(job['capacity']);
// //         if (capacity <= 0) break;
// //         final availableRaw = capacity * minutesLeft / 60;
// //         final remainingRaw = _n(job['remaining_raw']);
// //         final rawForSegment = remainingRaw < availableRaw
// //             ? remainingRaw
// //             : availableRaw;
// //         if (rawForSegment <= 0.0001) break;

// //         final hours = rawForSegment / capacity;
// //         final usedMinutes = (hours * 60).ceil();
// //         final group = job['orders'] as List<Map<String, dynamic>>;
// //         result.add({
// //           'date': _iso(day),
// //           'sequence': sequence++,
// //           'item': job['item'],
// //           'item_code': itemCode,
// //           'orders': group,
// //           'order_groups': job['order_groups'],
// //           'raw_need': job['raw_need'],
// //           'raw': rawForSegment,
// //           'hours': hours,
// //           'capacity': capacity,
// //           'shortage': 0.0,
// //           'changeover_before_minutes': changeoverBefore,
// //         });

// //         job['remaining_raw'] = remainingRaw - rawForSegment;
// //         minutesLeft -= usedMinutes;
// //         previousItem = itemCode;
// //       }

// //       day = day.add(const Duration(days: 1));
// //       // Skip non-working dates on the next outer iteration without changing
// //       // the date range or accidentally scheduling beyond the selected period.
// //     }

// //     return result;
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
// //     for (final o in grade1Orders) {
// //       final code = _canonicalItemCode(o['Items']);
// //       if (_item(code) == null) {
// //         issues['الصنف غير معرف: $code'] =
// //             (issues['الصنف غير معرف: $code'] ?? 0) + 1;
// //       } else if (_gradePct(code, 'G1') <= 0) {
// //         issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] =
// //             (issues['نسبة استخلاص الدرجة الأولى G1 غير معرفة للصنف $code'] ??
// //                     0) +
// //                 1;
// //       } else if (_n(_item(code)?['pallet_weight_kg']) <= 0 ||
// //           _groupPallets([o]) <= 0) {
// //         issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] =
// //             (issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] ??
// //                     0) +
// //                 1;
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
// //     if (proposal.isEmpty) {
// //       _toast('لا توجد طاقة معرفة أو كميات قابلة للتخطيط.');
// //       return;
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

// //       final settings = await db
// //           .from('citrus_planning_settings')
// //           .select()
// //           .eq('setting_id', true)
// //           .single();
// //       final weekdays = await db.from('citrus_weekday_shifts').select();
// //       final daily = await db
// //           .from('citrus_daily_shifts')
// //           .select()
// //           .gte('work_date', _iso(_from))
// //           .lte('work_date', _iso(_to));
// //       await db.from('citrus_plan_settings_snapshot').insert({
// //         'plan_id': planId,
// //         'changeover_minutes': settings['changeover_minutes'],
// //         'pick_lead_days': settings['pick_lead_days'],
// //         'daily_operating_hours':
// //             settings['daily_operating_hours'] ?? _dailyOperatingHours,
// //         'hangar_capacity_raw_tons': settings['hangar_capacity_raw_tons'],
// //         'weekday_shifts': weekdays,
// //         'daily_shifts': daily,
// //       });

// //       for (final item in _items) {
// //         final code = '${item['item_code']}';
// //         final gradeRows = _grades
// //             .where((g) =>
// //                 '${g['item_code']}' == code && '${g['grade_code']}' == 'G1')
// //             .toList();
// //         await db.from('citrus_plan_item_snapshots').insert({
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

// //       for (final s in proposal) {
// //         final item = s['item'] as Map<String, dynamic>;
// //         final raw = _n(s['raw']);
// //         final code = '${s['item_code']}';
// //         final g1 = _gradePct(code, 'G1');
// //         final segment = await db
// //             .from('citrus_plan_segments')
// //             .insert({
// //               'plan_id': planId,
// //               'work_date': s['date'],
// //               'sequence_no': s['sequence'],
// //               'item_code': code,
// //               'planned_raw_tons': raw,
// //               'projected_grade1_tons': raw * g1 / 100,
// //               'projected_grade2_tons': 0,
// //               'projected_grade3_tons': 0,
// //               'projected_reject_tons': 0,
// //               'changeover_before_minutes': s['changeover_before_minutes'] ?? 0,
// //             })
// //             .select()
// //             .single();

// //         final sid = segment['segment_id'];
// //         final r1 = _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100;
// //         final r2 = _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
// //         final total = r1 + r2;
// //         await db.from('citrus_plan_segment_lines').insert([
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
// //           await db.from('citrus_plan_order_allocations').insert({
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
// //       await _load();
// //       await _loadPlanDetails('$planId', openPreview: true);
// //       _toast('تم إنشاء الخطة وحفظ تفاصيلها والأوردرات المختارة.');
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
// //       if (!mounted) return;
// //       setState(() {
// //         _selectedPlanSegments = List<Map<String, dynamic>>.from(rows);
// //         _planDetailsLoading = false;
// //       });
// //       if (openPreview) _tabs.animateTo(3);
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
// //     final grouped = <String, List<Map<String, dynamic>>>{};
// //     for (final row in _filteredOrders()) {
// //       final serial = '${row['Serial'] ?? ''}'.trim();
// //       final key = serial.isEmpty ? 'SUB:${row['SubID'] ?? ''}' : serial;
// //       grouped.putIfAbsent(key, () => []).add(row);
// //     }

// //     return grouped.entries.map((entry) {
// //       final rows = entry.value;
// //       final first = rows.first;
// //       final statuses = rows
// //           .map(_orderStatus)
// //           .where((v) => v.isNotEmpty)
// //           .toSet()
// //           .toList();
// //       final items = rows
// //           .map((r) => '${_item(_canonicalItemCode(r['Items']))?['item_name'] ?? r['Items'] ?? ''}')
// //           .where((v) => v.trim().isNotEmpty)
// //           .toSet()
// //           .toList();
// //       final totals = _serialGrade1Totals(rows);

// //       return <String, dynamic>{
// //         'selection_key': _orderSelectionKey(first),
// //         'selected': _selectedOrderKeys.contains(_orderSelectionKey(first)),
// //         'Serial': first['Serial'] ?? first['SubID'] ?? '',
// //         'CustomerName': first['CustomerName'] ?? '',
// //         'ShippingDate': first['planning_shipping_date'] ?? first['ShippingDate'] ?? '',
// //         'Items': items.join('، '),
// //         'status': statuses.join('، '),
// //         'pallets': totals['pallets']!,
// //         'product_tons': totals['product_tons']!,
// //         'raw_tons': totals['raw_tons']!,
// //       };
// //     }).toList();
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
// //     final selectedCount = visibleOrders.where((o) => o['selected'] == true).length;
// //     final allVisibleSelected =
// //         visibleOrders.isNotEmpty && selectedCount == visibleOrders.length;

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

// //   Widget _previewTab() {
// //     final selectedPlan = _plans.cast<Map<String, dynamic>?>().firstWhere(
// //       (p) => p != null && '${p['plan_id']}' == (_selectedPlanId ?? ''),
// //       orElse: () => _plans.isEmpty ? null : _plans.first,
// //     );

// //     final segments = _selectedPlanSegments;
// //     final totalRaw = segments.fold<double>(
// //         0, (sum, row) => sum + _n(row['planned_raw_tons']));
// //     final totalGrade1 = segments.fold<double>(
// //         0, (sum, row) => sum + _n(row['projected_grade1_tons']));
// //     final headers = [
// //       'التاريخ',
// //       'الترتيب',
// //       'الصنف',
// //       'خام مخطط (طن)',
// //       'درجة أولى متوقعة (طن)',
// //       'عدد الأوردرات',
// //       'الخطوط',
// //     ];
// //     final copyRows = segments.map((row) {
// //       final lines = (row['citrus_plan_segment_lines'] as List? ?? []);
// //       final allocations = (row['citrus_plan_order_allocations'] as List? ?? []);
// //       return [
// //         '${row['work_date']}',
// //         '${row['sequence_no']}',
// //         '${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}',
// //         _fmt(row['planned_raw_tons']),
// //         _fmt(row['projected_grade1_tons']),
// //         '${allocations.length}',
// //         lines.map((l) => 'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'}').join(' / '),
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
// //             'تفاصيل الخطة (${segments.length} فترة)',
// //             () => _copyTableToExcel('معاينة الخطة', headers, copyRows, [
// //               'الإجمالي', '', '', _fmt(totalRaw), _fmt(totalGrade1), '', ''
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
// //                     rows: segments.map((row) {
// //                       final lines = (row['citrus_plan_segment_lines'] as List? ?? []);
// //                       final allocations = (row['citrus_plan_order_allocations'] as List? ?? []);
// //                       return DataRow(cells: [
// //                         DataCell(Text('${row['work_date']}')),
// //                         DataCell(Text('${row['sequence_no']}')),
// //                         DataCell(Text('${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}')),
// //                         DataCell(Text(_fmt(row['planned_raw_tons']))),
// //                         DataCell(Text(_fmt(row['projected_grade1_tons']))),
// //                         DataCell(Text('${allocations.length}')),
// //                         DataCell(Text(lines.map((l) =>
// //                           'خط ${l['line_no']}: ${l['is_running'] == true ? 'يعمل' : 'متوقف'}'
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
// //                 Tab(height: 36, text: 'الإعدادات'),
// //                 Tab(height: 36, text: 'الخطط'),
// //                 Tab(height: 36, text: 'المعاينة'),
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
// //                     _settingsTab(),
// //                     _plansTab(),
// //                     _previewTab(),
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
//   double _selectedPlanDailyHours = 0;
//   List<Map<String, dynamic>> _weekdayShifts = [];
//   List<Map<String, dynamic>> _dailyShifts = [];

//   final Map<String, double> _rawEdits = {};
//   final Map<String, double> _line1EffEdits = {};
//   final Map<String, double> _line2EffEdits = {};
//   final TextEditingController _planName =
//       TextEditingController(text: 'خطة تشغيل');
//   int _changeover = 30;
//   int _pickLead = 1;
//   int _forwardPlanningDays = 3;
//   double _dailyOperatingHours = 9;
//   String _ordersItemFilter = '__all__';
//   String _ordersStatusFilter = '__all__';
//   String _previewItemFilter = '__all__';

//   @override
//   void initState() {
//     super.initState();
//     _tabs = TabController(length: 5, vsync: this);
//     _load();
//   }

//   @override
//   void dispose() {
//     _tabs.dispose();
//     _planName.dispose();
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
//         _forwardPlanningDays =
//             (settings['forward_planning_days'] as num?)?.toInt() ?? 3;
//         _dailyOperatingHours = _n(settings['daily_operating_hours'] ?? 9);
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

//   List<Map<String, dynamic>> _makeProposal() {
//     // Each order/item pair is a separate job so its own shipping deadline is
//     // respected. This is the same aggregation used in the user's worksheet.
//     final grouped = <String, List<Map<String, dynamic>>>{};
//     for (final order in _orders) {
//       if (_gradeCode(order['Class']) != 'G1') continue;
//       final code = _canonicalItemCode(order['Items']);
//       grouped.putIfAbsent(code, () => []).add(order);
//     }

//     DateTime shippingDate(Map<String, dynamic> order) {
//       final value = order['planning_shipping_date'] ?? order['ShippingDate'];
//       return DateTime.tryParse('$value') ?? _to;
//     }

//     final jobs = <Map<String, dynamic>>[];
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
//       final itemJobs = <Map<String, dynamic>>[];
//       for (final group in orderGroups.values) {
//         final rawNeed = _rawNeedForOrder(group);
//         if (rawNeed <= 0) continue;
//         totalRawNeed += rawNeed;
//         itemJobs.add({
//           'item': item,
//           'item_code': itemCode,
//           'orders': group,
//           'order_groups': <String, List<Map<String, dynamic>>>{
//             _orderGroupKey(group.first): group,
//           },
//           'raw_need': rawNeed,
//           'remaining_raw': rawNeed,
//           'capacity': capacity,
//           'shipping_date': shippingDate(group.first),
//         });
//       }

//       // Keep the existing manual item target, distributing any reduction
//       // proportionally among this item's order groups.
//       final adjustedTotal = (_rawEdits[itemCode] ?? totalRawNeed)
//           .clamp(0, totalRawNeed)
//           .toDouble();
//       final factor = totalRawNeed <= 0 ? 0.0 : adjustedTotal / totalRawNeed;
//       for (final job in itemJobs) {
//         job['remaining_raw'] = _n(job['raw_need']) * factor;
//       }
//       jobs.addAll(itemJobs);
//     }

//     jobs.sort((a, b) {
//       final dateCompare = (a['shipping_date'] as DateTime)
//           .compareTo(b['shipping_date'] as DateTime);
//       if (dateCompare != 0) return dateCompare;
//       return '${a['item_code']}'.compareTo('${b['item_code']}');
//     });

//     final result = <Map<String, dynamic>>[];
//     var day = DateTime(_from.year, _from.month, _from.day);
//     var sequence = 1;
//     String? previousItem;

//     // Forward-looking scheduling: first protect the closest shipping dates.
//     // Only when today's urgent work is exhausted may later orders inside the
//     // configured look-ahead window consume spare hours. This avoids filling
//     // the day with distant work while a nearer deadline is waiting.
//     while (!day.isAfter(DateTime(_to.year, _to.month, _to.day))) {
//       var minutesLeft = _minutesForDate(day);
//       if (minutesLeft <= 0) {
//         day = day.add(const Duration(days: 1));
//         continue;
//       }

//       final lookAheadEnd = day.add(Duration(days: _forwardPlanningDays));
//       var dayGuard = 0;
//       while (minutesLeft > 0 && dayGuard < 1000) {
//         dayGuard++;
//         final candidates = jobs.where((job) {
//           final remaining = _n(job['remaining_raw']);
//           final deadline = job['shipping_date'] as DateTime;
//           // Overdue orders remain highest priority; future orders are only
//           // pulled forward within the configured number of calendar days.
//           return remaining > 0.0001 && !deadline.isAfter(lookAheadEnd);
//         }).toList()
//           ..sort((a, b) {
//             final dateCompare = (a['shipping_date'] as DateTime)
//                 .compareTo(b['shipping_date'] as DateTime);
//             if (dateCompare != 0) return dateCompare;
//             // At the same deadline, continue the current item to reduce
//             // unnecessary changeovers without bypassing an earlier deadline.
//             final aSame = '${a['item_code']}' == previousItem ? 0 : 1;
//             final bSame = '${b['item_code']}' == previousItem ? 0 : 1;
//             if (aSame != bSame) return aSame.compareTo(bSame);
//             return '${a['item_code']}'.compareTo('${b['item_code']}');
//           });

//         if (candidates.isEmpty) break;
//         final job = candidates.first;
//         final itemCode = '${job['item_code']}';
//         var changeoverBefore = 0;
//         if (previousItem != null && previousItem != itemCode) {
//           changeoverBefore = _changeover;
//           if (minutesLeft <= changeoverBefore) break;
//           minutesLeft -= changeoverBefore;
//         }

//         final capacity = _n(job['capacity']);
//         if (capacity <= 0) break;
//         final availableRaw = capacity * minutesLeft / 60;
//         final remainingRaw = _n(job['remaining_raw']);
//         final rawForSegment = remainingRaw < availableRaw
//             ? remainingRaw
//             : availableRaw;
//         if (rawForSegment <= 0.0001) break;

//         final hours = rawForSegment / capacity;
//         final usedMinutes = (hours * 60).ceil();
//         final group = job['orders'] as List<Map<String, dynamic>>;
//         result.add({
//           'date': _iso(day),
//           'sequence': sequence++,
//           'item': job['item'],
//           'item_code': itemCode,
//           'orders': group,
//           'order_groups': job['order_groups'],
//           'raw_need': job['raw_need'],
//           'raw': rawForSegment,
//           'hours': hours,
//           'capacity': capacity,
//           'shortage': 0.0,
//           'changeover_before_minutes': changeoverBefore,
//         });

//         job['remaining_raw'] = remainingRaw - rawForSegment;
//         minutesLeft -= usedMinutes;
//         previousItem = itemCode;
//       }
//       day = day.add(const Duration(days: 1));
//     }
//     return result;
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
//       } else if (_n(_item(code)?['pallet_weight_kg']) <= 0 ||
//           _groupPallets([o]) <= 0) {
//         issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] =
//             (issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] ??
//                     0) +
//                 1;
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
//     if (proposal.isEmpty) {
//       _toast('لا توجد طاقة معرفة أو كميات قابلة للتخطيط.');
//       return;
//     }

//     final requiredRaw = _selectedRawDemand();
//     final plannedRaw = proposal.fold<double>(0, (sum, s) => sum + _n(s['raw']));
//     final unplannedRaw = (requiredRaw - plannedRaw).clamp(0, double.infinity);
//     if (unplannedRaw > 0.05) {
//       final proceed = await showDialog<bool>(
//         context: context,
//         builder: (ctx) => AlertDialog(
//           title: const Text('تنبيه: الخطة لا تغطي كامل الخام المطلوب'),
//           content: Text(
//             'الخام المطلوب: ${_fmt(requiredRaw)} طن\n'
//             'الخام المجدول: ${_fmt(plannedRaw)} طن\n'
//             'الخام غير المجدول: ${_fmt(unplannedRaw)} طن\n\n'
//             'قد يكون السبب محدودية ساعات التشغيل أو الطاقة أو مدة تغيير الأصناف أو عدد أيام الخطة. هل تريد حفظ الخطة المتاحة؟'),
//           actions: [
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

//       final settings = await db
//           .from('citrus_planning_settings')
//           .select()
//           .eq('setting_id', true)
//           .single();
//       final weekdays = await db.from('citrus_weekday_shifts').select();
//       final daily = await db
//           .from('citrus_daily_shifts')
//           .select()
//           .gte('work_date', _iso(_from))
//           .lte('work_date', _iso(_to));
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

//       for (final item in _items) {
//         final code = '${item['item_code']}';
//         final gradeRows = _grades
//             .where((g) =>
//                 '${g['item_code']}' == code && '${g['grade_code']}' == 'G1')
//             .toList();
//         await db.from('citrus_plan_item_snapshots').insert({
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

//       for (final s in proposal) {
//         final item = s['item'] as Map<String, dynamic>;
//         final raw = _n(s['raw']);
//         final code = '${s['item_code']}';
//         final g1 = _gradePct(code, 'G1');
//         final segment = await db
//             .from('citrus_plan_segments')
//             .insert({
//               'plan_id': planId,
//               'work_date': s['date'],
//               'sequence_no': s['sequence'],
//               'item_code': code,
//               'planned_raw_tons': raw,
//               'projected_grade1_tons': raw * g1 / 100,
//               'projected_grade2_tons': 0,
//               'projected_grade3_tons': 0,
//               'projected_reject_tons': 0,
//               'changeover_before_minutes': s['changeover_before_minutes'] ?? 0,
//             })
//             .select()
//             .single();

//         final sid = segment['segment_id'];
//         final r1 = _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100;
//         final r2 = _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
//         final total = r1 + r2;
//         await db.from('citrus_plan_segment_lines').insert([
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
//           await db.from('citrus_plan_order_allocations').insert({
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
//       await _load();
//       await _loadPlanDetails('$planId', openPreview: true);
//       _toast('تم إنشاء الخطة وحفظ تفاصيلها والأوردرات المختارة.');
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
//           .select('daily_operating_hours')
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
//             : Scrollbar(child: SingleChildScrollView(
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
//                 child: SingleChildScrollView(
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
//     for (final row in previewRows) {
//       final key = '${row['work_date']}';
//       dailyProductionHours[key] = (dailyProductionHours[key] ?? 0) + _n(row['production_hours']);
//     }
//     for (final row in previewRows) {
//       final dayHours = dailyProductionHours['${row['work_date']}'] ?? 0;
//       row['daily_production_hours'] = dayHours;
//       final planHours = _selectedPlanDailyHours > 0 ? _selectedPlanDailyHours : _dailyOperatingHours;
//       row['daily_utilization_pct'] = planHours <= 0 ? 0 : dayHours / planHours * 100;
//     }
//     final totalRaw = previewRows.fold<double>(0, (sum, row) => sum + _n(row['raw']));
//     final totalGrade1 = previewRows.fold<double>(0, (sum, row) => sum + _n(row['grade1']));
//     final headers = [
//       'التاريخ', 'الترتيب', 'الصنف', 'خام مخطط (طن)',
//       'درجة أولى متوقعة (طن)', 'ساعات إنتاج الصنف', 'استغلال اليوم %', 'عدد الأوردرات', 'عدد المقاطع', 'تغيير صنف (دقيقة)', 'الخطوط',
//     ];
//     final copyRows = previewRows.map((row) {
//       final lines = row['lines'] as List<Map<String, dynamic>>;
//       return [
//         '${row['work_date']}', '${row['sequence_no']}',
//         '${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}',
//         _fmt(row['raw']), _fmt(row['grade1']), _fmt(row['production_hours']), _fmt(row['daily_utilization_pct']), '${row['order_count']}',
//         '${row['segment_count']}', '${row['changeover_minutes']}',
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
//               'الإجمالي', '', '', _fmt(totalRaw), _fmt(totalGrade1), '', '', '', '', '', ''
//             ]),
//           ),
//           Expanded(
//             child: Scrollbar(
//               child: SingleChildScrollView(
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
//                 const Text('استغلال اليوم = مجموع (خام الصنف ÷ طاقته الفعلية طن/ساعة) ÷ ساعات التشغيل اليومية. اللون الأحمر يعني أقل من 98% أو أعلى من 101%.',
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
//                   ]),
//       ),
//     );
//   }
// }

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
    _tabs = TabController(length: 5, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _planName.dispose();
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

  List<Map<String, dynamic>> _makeProposal() {
    // Build one job per order/item group so each order keeps its own deadline.
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final order in _orders) {
      if (_gradeCode(order['Class']) != 'G1') continue;
      final code = _canonicalItemCode(order['Items']);
      grouped.putIfAbsent(code, () => []).add(order);
    }

    DateTime shippingDate(Map<String, dynamic> order) {
      final value = order['planning_shipping_date'] ?? order['ShippingDate'];
      return DateTime.tryParse('$value') ?? _to;
    }

    final jobs = <Map<String, dynamic>>[];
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
      final itemJobs = <Map<String, dynamic>>[];
      for (final group in orderGroups.values) {
        final rawNeed = _rawNeedForOrder(group);
        if (rawNeed <= 0) continue;
        totalRawNeed += rawNeed;
        itemJobs.add({
          'item': item,
          'item_code': itemCode,
          'orders': group,
          'order_groups': <String, List<Map<String, dynamic>>>{
            _orderGroupKey(group.first): group,
          },
          'raw_need': rawNeed,
          'remaining_raw': rawNeed,
          'capacity': capacity,
          'shipping_date': shippingDate(group.first),
        });
      }

      final adjustedTotal = (_rawEdits[itemCode] ?? totalRawNeed)
          .clamp(0, totalRawNeed)
          .toDouble();
      final factor = totalRawNeed <= 0 ? 0.0 : adjustedTotal / totalRawNeed;
      for (final job in itemJobs) {
        job['remaining_raw'] = _n(job['raw_need']) * factor;
      }
      jobs.addAll(itemJobs);
    }

    jobs.sort((a, b) {
      final dateCompare = (a['shipping_date'] as DateTime)
          .compareTo(b['shipping_date'] as DateTime);
      if (dateCompare != 0) return dateCompare;
      return '${a['item_code']}'.compareTo('${b['item_code']}');
    });

    final result = <Map<String, dynamic>>[];
    var day = DateTime(_from.year, _from.month, _from.day);
    var sequence = 1;

    // Daily policy:
    // 1) Prefer one item for the entire day.
    // 2) If that item's eligible demand cannot use the remaining day, allow
    //    exactly one second item, after one changeover.
    // 3) Never schedule a third item on the same day.
    // 4) Do not intentionally leave idle time when eligible demand exists.
    while (!day.isAfter(DateTime(_to.year, _to.month, _to.day))) {
      final dailyMinutes = _minutesForDate(day);
      if (dailyMinutes <= 0) {
        day = day.add(const Duration(days: 1));
        continue;
      }

      final lookAheadEnd = day.add(Duration(days: _forwardPlanningDays));
      final eligibleJobs = jobs.where((job) {
        return _n(job['remaining_raw']) > 0.0001 &&
            !(job['shipping_date'] as DateTime).isAfter(lookAheadEnd);
      }).toList()
        ..sort((a, b) {
          final dateCompare = (a['shipping_date'] as DateTime)
              .compareTo(b['shipping_date'] as DateTime);
          if (dateCompare != 0) return dateCompare;
          return '${a['item_code']}'.compareTo('${b['item_code']}');
        });

      if (eligibleJobs.isEmpty) {
        day = day.add(const Duration(days: 1));
        continue;
      }

      var minutesLeft = dailyMinutes.toDouble();
      String? firstItemCode;
      String? secondItemCode;

      void scheduleJobsForItem(String itemCode) {
        final itemJobs = eligibleJobs
            .where((job) => '${job['item_code']}' == itemCode &&
                _n(job['remaining_raw']) > 0.0001)
            .toList()
          ..sort((a, b) {
            final dateCompare = (a['shipping_date'] as DateTime)
                .compareTo(b['shipping_date'] as DateTime);
            if (dateCompare != 0) return dateCompare;
            return '${a['orders'].first['SubID'] ?? a['orders'].first['Serial']}'
                .compareTo(
                    '${b['orders'].first['SubID'] ?? b['orders'].first['Serial']}');
          });

        for (final job in itemJobs) {
          if (minutesLeft <= 0.0001) break;
          final capacity = _n(job['capacity']);
          if (capacity <= 0) continue;
          final availableRaw = capacity * minutesLeft / 60.0;
          final remainingRaw = _n(job['remaining_raw']);
          final rawForSegment =
              remainingRaw < availableRaw ? remainingRaw : availableRaw;
          if (rawForSegment <= 0.0001) continue;

          final hours = rawForSegment / capacity;
          final usedMinutes = hours * 60.0;
          final group = job['orders'] as List<Map<String, dynamic>>;
          result.add({
            'date': _iso(day),
            'sequence': sequence++,
            'item': job['item'],
            'item_code': itemCode,
            'orders': group,
            'order_groups': job['order_groups'],
            'raw_need': job['raw_need'],
            'raw': rawForSegment,
            'hours': hours,
            'capacity': capacity,
            'shortage': 0.0,
            'changeover_before_minutes':
                result.isNotEmpty && result.last['date'] == _iso(day) &&
                        result.last['item_code'] != itemCode
                    ? _changeover
                    : 0,
          });
          job['remaining_raw'] = remainingRaw - rawForSegment;
          minutesLeft -= usedMinutes;
          if (minutesLeft < 0.0001) minutesLeft = 0;
        }
      }

      // The first item is always the item with the earliest shipping deadline.
      firstItemCode = '${eligibleJobs.first['item_code']}';
      scheduleJobsForItem(firstItemCode);

      // If the first item has finished and there is still useful time, choose
      // only one second item. Prefer the nearest deadline; among equally
      // urgent alternatives, choose the item that fills the most of the
      // remaining time after the single changeover.
      if (minutesLeft > 0.0001) {
        final secondCandidates = <Map<String, dynamic>>[];
        final seen = <String>{firstItemCode};
        for (final job in eligibleJobs) {
          final code = '${job['item_code']}';
          if (seen.add(code) && _n(job['remaining_raw']) > 0.0001) {
            final capacity = _n(job['capacity']);
            if (capacity <= 0) continue;
            final usableMinutes =
                (minutesLeft - _changeover).clamp(0.0, minutesLeft);
            final totalItemRaw = eligibleJobs
                .where((x) => '${x['item_code']}' == code)
                .fold<double>(0, (sum, x) => sum + _n(x['remaining_raw']));
            final demandMinutes = totalItemRaw / capacity * 60.0;
            secondCandidates.add({
              'item_code': code,
              'shipping_date': job['shipping_date'],
              'fill_minutes': demandMinutes < usableMinutes
                  ? demandMinutes
                  : usableMinutes,
            });
          }
        }

        if (secondCandidates.isNotEmpty && minutesLeft > _changeover) {
          secondCandidates.sort((a, b) {
            final dateCompare = (a['shipping_date'] as DateTime)
                .compareTo(b['shipping_date'] as DateTime);
            if (dateCompare != 0) return dateCompare;
            final fillCompare = _n(b['fill_minutes'])
                .compareTo(_n(a['fill_minutes']));
            if (fillCompare != 0) return fillCompare;
            return '${a['item_code']}'.compareTo('${b['item_code']}');
          });
          secondItemCode = '${secondCandidates.first['item_code']}';

          // Record the one permitted changeover explicitly as a time cost.
          minutesLeft -= _changeover;
          scheduleJobsForItem(secondItemCode);
        }
      }

      day = day.add(const Duration(days: 1));
    }

    return result;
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
      } else if (_n(_item(code)?['pallet_weight_kg']) <= 0 ||
          _groupPallets([o]) <= 0) {
        issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] =
            (issues['عدد البالتات أو وزن البالتة غير صالح للأوردر ${o['Serial'] ?? o['SubID']}'] ??
                    0) +
                1;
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
    if (proposal.isEmpty) {
      _toast('لا توجد طاقة معرفة أو كميات قابلة للتخطيط.');
      return;
    }

    final requiredRaw = _selectedRawDemand();
    final plannedRaw = proposal.fold<double>(0, (sum, s) => sum + _n(s['raw']));
    final unplannedRaw = (requiredRaw - plannedRaw).clamp(0, double.infinity);
    if (unplannedRaw > 0.05) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('تنبيه: الخطة لا تغطي كامل الخام المطلوب'),
          content: Text(
            'الخام المطلوب: ${_fmt(requiredRaw)} طن\n'
            'الخام المجدول: ${_fmt(plannedRaw)} طن\n'
            'الخام غير المجدول: ${_fmt(unplannedRaw)} طن\n\n'
            'قد يكون السبب محدودية ساعات التشغيل أو الطاقة أو مدة تغيير الأصناف أو عدد أيام الخطة. هل تريد حفظ الخطة المتاحة؟'),
          actions: [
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

      final settings = await db
          .from('citrus_planning_settings')
          .select()
          .eq('setting_id', true)
          .single();
      final weekdays = await db.from('citrus_weekday_shifts').select();
      final daily = await db
          .from('citrus_daily_shifts')
          .select()
          .gte('work_date', _iso(_from))
          .lte('work_date', _iso(_to));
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

      for (final item in _items) {
        final code = '${item['item_code']}';
        final gradeRows = _grades
            .where((g) =>
                '${g['item_code']}' == code && '${g['grade_code']}' == 'G1')
            .toList();
        await db.from('citrus_plan_item_snapshots').insert({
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

      for (final s in proposal) {
        final item = s['item'] as Map<String, dynamic>;
        final raw = _n(s['raw']);
        final code = '${s['item_code']}';
        final g1 = _gradePct(code, 'G1');
        final segment = await db
            .from('citrus_plan_segments')
            .insert({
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
            })
            .select()
            .single();

        final sid = segment['segment_id'];
        final r1 = _n(item['line1_raw_tph']) * _lineEfficiency(code, 1) / 100;
        final r2 = _n(item['line2_raw_tph']) * _lineEfficiency(code, 2) / 100;
        final total = r1 + r2;
        await db.from('citrus_plan_segment_lines').insert([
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
          await db.from('citrus_plan_order_allocations').insert({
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
      await _load();
      await _loadPlanDetails('$planId', openPreview: true);
      _toast('تم إنشاء الخطة وحفظ تفاصيلها والأوردرات المختارة.');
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
            : Scrollbar(child: SingleChildScrollView(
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
                child: SingleChildScrollView(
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
      row['idle_hours'] =
          (planHours - dayHours - changeoverHours).clamp(0.0, planHours);
    }
    final totalRaw = previewRows.fold<double>(0, (sum, row) => sum + _n(row['raw']));
    final totalGrade1 = previewRows.fold<double>(0, (sum, row) => sum + _n(row['grade1']));
    final headers = [
      'التاريخ', 'الترتيب', 'الصنف', 'خام مخطط (طن)',
      'درجة أولى متوقعة (طن)', 'ساعات إنتاج الصنف', 'استغلال اليوم %',
      'الهادر (ساعة)', 'عدد الأوردرات', 'عدد المقاطع', 'تغيير صنف (دقيقة)', 'الخطوط',
    ];
    final copyRows = previewRows.map((row) {
      final lines = row['lines'] as List<Map<String, dynamic>>;
      return [
        '${row['work_date']}', '${row['sequence_no']}',
        '${_item('${row['item_code']}')?['item_name'] ?? row['item_code']}',
        _fmt(row['raw']), _fmt(row['grade1']), _fmt(row['production_hours']),
        _fmt(row['daily_utilization_pct']), _fmt(row['idle_hours']),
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
              'الإجمالي', '', '', _fmt(totalRaw), _fmt(totalGrade1), '', '', '', '', '', ''
            ]),
          ),
          Expanded(
            child: Scrollbar(
              child: SingleChildScrollView(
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
                  ]),
      ),
    );
  }
}
