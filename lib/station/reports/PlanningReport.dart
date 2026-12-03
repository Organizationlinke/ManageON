
// // // // // // // import 'package:flutter/material.dart';
// // // // // // // import 'package:intl/intl.dart' as intl;
// // // // // // // import 'package:manageon/global.dart';
// // // // // // // import 'package:manageon/station/Operation/OperationReportsScreen.dart';
// // // // // // // import 'package:supabase_flutter/supabase_flutter.dart';
// // // // // // // import 'package:shared_preferences/shared_preferences.dart';

// // // // // // // class PlanninReportScreen extends StatefulWidget {
// // // // // // //   const PlanninReportScreen({super.key});

// // // // // // //   @override
// // // // // // //   State<PlanninReportScreen> createState() => _FarzaReportScreenState();
// // // // // // // }

// // // // // // // class _FarzaReportScreenState extends State<PlanninReportScreen> {
// // // // // // //   final supabase = Supabase.instance.client;

// // // // // // //   DateTime fromDate = DateTime(2026, 11, 1);
// // // // // // //   DateTime toDate = DateTime.now();
  
// // // // // // //   // فلتر الحالة
// // // // // // //   String? statusFilter; 

// // // // // // //   final Map<String, String> textColumnsMap = {
// // // // // // //     'Date': 'التاريخ',
// // // // // // //     'ShippingDate': 'تاريخ الشحن',
// // // // // // //     'Country': 'الدولة',
// // // // // // //     'Count': 'الحجم',
// // // // // // //     'CTNType': 'نوع الكرتون',
// // // // // // //     'CTNWeight': 'وزن الكرتون',
// // // // // // //     'Brand': 'الماركه',
// // // // // // //     'Serial': 'رقم الطلبية',
// // // // // // //   };

// // // // // // //   final Map<String, String> numericColumnsMap = {
// // // // // // //     'PalletsCount': 'كمية الطلبية',
// // // // // // //     'Production_Pallet': 'كمية الانتاج',
// // // // // // //     'Shipping_Pallet': 'كمية المشحون',
// // // // // // //     'balance': 'مطلوب انتاجه',
// // // // // // //   };

// // // // // // //   List<String> selectedTextCols = [];
// // // // // // //   List<String> selectedNumCols = [];

// // // // // // //   List rawReportData = []; // البيانات الخام من السيرفر
// // // // // // //   List mergedData = [];   // البيانات بعد الدمج
// // // // // // //   List filteredData = []; // البيانات بعد الفلترة النهائية
// // // // // // //   bool loading = false;

// // // // // // //   Map<String, List<String>> activeFilters = {};

// // // // // // //   @override
// // // // // // //   void initState() {
// // // // // // //     super.initState();
// // // // // // //     _loadSavedColumns().then((_) {
// // // // // // //       loadReport();
// // // // // // //     });
// // // // // // //   }

// // // // // // //   Future<void> _loadSavedColumns() async {
// // // // // // //     final prefs = await SharedPreferences.getInstance();
// // // // // // //     setState(() {
// // // // // // //       selectedTextCols = prefs.getStringList('selectedTextCols') ?? [];
// // // // // // //       selectedNumCols = prefs.getStringList('selectedNumCols') ?? [];
// // // // // // //     });
// // // // // // //   }

// // // // // // //   Future<void> _saveColumns() async {
// // // // // // //     final prefs = await SharedPreferences.getInstance();
// // // // // // //     await prefs.setStringList('selectedTextCols', selectedTextCols);
// // // // // // //     await prefs.setStringList('selectedNumCols', selectedNumCols);
// // // // // // //   }

// // // // // // //   String formatNum(dynamic v, {bool isMoney = true}) {
// // // // // // //     if (v == null) return isMoney ? '0.00' : '0';
// // // // // // //     final formatter = intl.NumberFormat.decimalPattern();
// // // // // // //     if (isMoney) {
// // // // // // //       formatter.minimumFractionDigits = 2;
// // // // // // //       formatter.maximumFractionDigits = 2;
// // // // // // //     }
// // // // // // //     return formatter.format(v is num ? v : double.tryParse(v.toString()) ?? 0);
// // // // // // //   }

// // // // // // //   Future<void> loadReport() async {
// // // // // // //     setState(() => loading = true);
// // // // // // //     try {
// // // // // // //       // نرسل الـ status دائماً ضمن الـ group_columns للسيرفر لكي يعيد لنا البيانات موزعة حسب الحالة
// // // // // // //       // ثم نقوم نحن بالدمج أو الفلترة برمجياً لتجنب خطأ الـ RPC
// // // // // // //       List<String> rpcGroupCols = List.from(selectedTextCols);
// // // // // // //       if (!rpcGroupCols.contains('status')) rpcGroupCols.add('status');

// // // // // // //       final res = await supabase.rpc(
// // // // // // //         'get_planning_report',
// // // // // // //         params: {
// // // // // // //           'p_date_from': intl.DateFormat('yyyy-MM-dd').format(fromDate),
// // // // // // //           'p_date_to': intl.DateFormat('yyyy-MM-dd').format(toDate),
// // // // // // //           'p_crop_name': null, 
// // // // // // //           'p_crop_class': null,
// // // // // // //           'p_group_columns': rpcGroupCols,
// // // // // // //           'p_sum_columns': selectedNumCols,
// // // // // // //         },
// // // // // // //       );
      
// // // // // // //       setState(() {
// // // // // // //         rawReportData = List.from(res);
// // // // // // //         _processAndMergeData();
// // // // // // //         loading = false;
// // // // // // //       });
// // // // // // //     } catch (e) {
// // // // // // //       setState(() => loading = false);
// // // // // // //       if (mounted) {
// // // // // // //         ScaffoldMessenger.of(context).showSnackBar(
// // // // // // //           SnackBar(content: Text('خطأ في تحميل التقرير: $e')),
// // // // // // //         );
// // // // // // //       }
// // // // // // //     }
// // // // // // //   }

// // // // // // //   // دالة دمج الأسطر المتشابهة وجمع القيم الرقمية مع مراعاة فلتر الحالة
// // // // // // //   void _processAndMergeData() {
// // // // // // //     Map<String, Map<String, dynamic>> grouped = {};

// // // // // // //     for (var row in rawReportData) {
// // // // // // //       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
      
// // // // // // //       // إذا كان هناك فلتر حالة مختار، نتجاهل أي سطر لا يطابق هذه الحالة قبل الدمج
// // // // // // //       if (statusFilter != null && extra['status'] != statusFilter) {
// // // // // // //         continue;
// // // // // // //       }

// // // // // // //       // ننشئ "مفتاح فريد" للسطر بناءً على الأعمدة النصية المختارة (بدون الحالة)
// // // // // // //       String groupKey = "${row['crop_name']}_${row['class']}";
// // // // // // //       for (var col in selectedTextCols) {
// // // // // // //         if (col != 'status') {
// // // // // // //           groupKey += "_${extra[col] ?? ''}";
// // // // // // //         }
// // // // // // //       }

// // // // // // //       if (!grouped.containsKey(groupKey)) {
// // // // // // //         grouped[groupKey] = {
// // // // // // //           'crop_name': row['crop_name'],
// // // // // // //           'class': row['class'],
// // // // // // //           'net_weight': (row['net_weight'] ?? 0) as num,
// // // // // // //           'extra_columns': Map<String, dynamic>.from(extra),
// // // // // // //         };
// // // // // // //       } else {
// // // // // // //         grouped[groupKey]!['net_weight'] += (row['net_weight'] ?? 0) as num;
        
// // // // // // //         Map<String, dynamic> existingExtra = grouped[groupKey]!['extra_columns'];
// // // // // // //         for (var numCol in selectedNumCols) {
// // // // // // //           num val = num.tryParse(extra[numCol]?.toString() ?? '0') ?? 0;
// // // // // // //           num current = num.tryParse(existingExtra[numCol]?.toString() ?? '0') ?? 0;
// // // // // // //           existingExtra[numCol] = current + val;
// // // // // // //         }
// // // // // // //       }
// // // // // // //     }

// // // // // // //     mergedData = grouped.values.toList();
// // // // // // //     _applyLocalFilters();
// // // // // // //   }

// // // // // // //   void _applyLocalFilters() {
// // // // // // //     setState(() {
// // // // // // //       filteredData = mergedData.where((row) {
// // // // // // //         bool match = true;
// // // // // // //         final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};

// // // // // // //         activeFilters.forEach((colKey, selectedValues) {
// // // // // // //           if (selectedValues.isNotEmpty) {
// // // // // // //             String rowValue = "";
// // // // // // //             if (colKey == 'crop_name') {
// // // // // // //               rowValue = row['crop_name']?.toString() ?? "";
// // // // // // //             } else if (colKey == 'class') {
// // // // // // //               rowValue = row['class']?.toString() ?? "";
// // // // // // //             } else {
// // // // // // //               rowValue = extra[colKey]?.toString() ?? "";
// // // // // // //             }
// // // // // // //             if (!selectedValues.contains(rowValue)) match = false;
// // // // // // //           }
// // // // // // //         });
        
// // // // // // //         return match;
// // // // // // //       }).toList();
// // // // // // //     });
// // // // // // //   }

// // // // // // //   num get currentTotalWeight => filteredData.fold(0, (s, e) => s + (e['net_weight'] ?? 0));

// // // // // // //   num sumNumericColumn(String columnName) {
// // // // // // //     if (filteredData.isEmpty) return 0;
// // // // // // //     return filteredData.fold(0, (s, e) {
// // // // // // //       final extra = e['extra_columns'] as Map<String, dynamic>? ?? {};
// // // // // // //       final val = extra[columnName];
// // // // // // //       return s + (val is num ? val : (double.tryParse(val?.toString() ?? '0') ?? 0));
// // // // // // //     });
// // // // // // //   }

// // // // // // //   void _showFilterDialog(String title, String colKey) {
// // // // // // //     Set<String> uniqueValues = {};
// // // // // // //     for (var row in mergedData) {
// // // // // // //       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
// // // // // // //       if (colKey == 'crop_name') uniqueValues.add(row['crop_name']?.toString() ?? "");
// // // // // // //       else if (colKey == 'class') uniqueValues.add(row['class']?.toString() ?? "");
// // // // // // //       else uniqueValues.add(extra[colKey]?.toString() ?? "");
// // // // // // //     }
    
// // // // // // //     List<String> sortedList = uniqueValues.where((v) => v.isNotEmpty).toList()..sort();
// // // // // // //     List<String> tempSelected = List.from(activeFilters[colKey] ?? []);
// // // // // // //     String dialogSearchQuery = "";

// // // // // // //     showDialog(
// // // // // // //       context: context,
// // // // // // //       builder: (context) => StatefulBuilder(
// // // // // // //         builder: (context, setDialogState) {
// // // // // // //           List<String> filteredList = sortedList
// // // // // // //               .where((item) => item.toLowerCase().contains(dialogSearchQuery.toLowerCase()))
// // // // // // //               .toList();

// // // // // // //           return AlertDialog(
// // // // // // //             title: Text('فلترة $title'),
// // // // // // //             content: SizedBox(
// // // // // // //               width: double.maxFinite,
// // // // // // //               child: Column(
// // // // // // //                 mainAxisSize: MainAxisSize.min,
// // // // // // //                 children: [
// // // // // // //                   TextField(
// // // // // // //                     decoration: const InputDecoration(
// // // // // // //                       hintText: 'بحث داخل القائمة...',
// // // // // // //                       prefixIcon: Icon(Icons.search),
// // // // // // //                       border: OutlineInputBorder(),
// // // // // // //                     ),
// // // // // // //                     onChanged: (v) => setDialogState(() => dialogSearchQuery = v),
// // // // // // //                   ),
// // // // // // //                   const SizedBox(height: 10),
// // // // // // //                   ConstrainedBox(
// // // // // // //                     constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
// // // // // // //                     child: ListView.builder(
// // // // // // //                       shrinkWrap: true,
// // // // // // //                       itemCount: filteredList.length,
// // // // // // //                       itemBuilder: (context, index) {
// // // // // // //                         final val = filteredList[index];
// // // // // // //                         return CheckboxListTile(
// // // // // // //                           title: Text(val),
// // // // // // //                           value: tempSelected.contains(val),
// // // // // // //                           onChanged: (checked) {
// // // // // // //                             setDialogState(() {
// // // // // // //                               if (checked!) tempSelected.add(val);
// // // // // // //                               else tempSelected.remove(val);
// // // // // // //                             });
// // // // // // //                           },
// // // // // // //                         );
// // // // // // //                       },
// // // // // // //                     ),
// // // // // // //                   ),
// // // // // // //                 ],
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //             actions: [
// // // // // // //               TextButton(
// // // // // // //                 onPressed: () {
// // // // // // //                   setState(() {
// // // // // // //                     activeFilters[colKey] = [];
// // // // // // //                     _applyLocalFilters();
// // // // // // //                   });
// // // // // // //                   Navigator.pop(context);
// // // // // // //                 },
// // // // // // //                 child: const Text('إلغاء الكل', style: TextStyle(color: Colors.red)),
// // // // // // //               ),
// // // // // // //               ElevatedButton(
// // // // // // //                 onPressed: () {
// // // // // // //                   setState(() {
// // // // // // //                     activeFilters[colKey] = tempSelected;
// // // // // // //                     _applyLocalFilters();
// // // // // // //                   });
// // // // // // //                   Navigator.pop(context);
// // // // // // //                 },
// // // // // // //                 child: const Text('تطبيق'),
// // // // // // //               ),
// // // // // // //             ],
// // // // // // //           );
// // // // // // //         },
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _buildFilterHeader(String title, String colKey) {
// // // // // // //     bool isFiltered = activeFilters[colKey]?.isNotEmpty ?? false;
// // // // // // //     return InkWell(
// // // // // // //       onTap: () => _showFilterDialog(title, colKey),
// // // // // // //       child: Row(
// // // // // // //         mainAxisSize: MainAxisSize.min,
// // // // // // //         children: [
// // // // // // //           Text(title),
// // // // // // //           Icon(Icons.filter_alt, size: 16, color: isFiltered ? Colors.blue : Colors.grey[400]),
// // // // // // //         ],
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   @override
// // // // // // //   Widget build(BuildContext context) {
// // // // // // //     return Directionality(
// // // // // // //       textDirection: TextDirection.rtl,
// // // // // // //       child: Scaffold(
// // // // // // //         backgroundColor: Colors.grey[100],
// // // // // // //         appBar: AppBar(
// // // // // // //           title: const Text('تقرير التخطيط '),
// // // // // // //           centerTitle: true,
// // // // // // //           actions: [
// // // // // // //             IconButton(icon: const Icon(Icons.refresh), onPressed: loadReport)
// // // // // // //           ],
// // // // // // //         ),
// // // // // // //         body: Column(
// // // // // // //           children: [
// // // // // // //             _filtersSection(),
// // // // // // //             // _summaryCards(),
// // // // // // //             Expanded(
// // // // // // //               child: loading
// // // // // // //                   ? const Center(child: CircularProgressIndicator())
// // // // // // //                   : _tableSection(),
// // // // // // //             ),
// // // // // // //           ],
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _filtersSection() {
// // // // // // //     return Card(
// // // // // // //       margin: const EdgeInsets.all(12),
// // // // // // //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
// // // // // // //       child: Padding(
// // // // // // //         padding: const EdgeInsets.all(12),
// // // // // // //         child: Column(
// // // // // // //           children: [
// // // // // // //             Row(
// // // // // // //               children: [
// // // // // // //                 const Text('الحالة: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
// // // // // // //                 Expanded(
// // // // // // //                   child: SingleChildScrollView(
// // // // // // //                     scrollDirection: Axis.horizontal,
// // // // // // //                     child: Row(
// // // // // // //                       children: ['انتظار', 'تحت التشغيل', 'انتهي'].map((s) {
// // // // // // //                         return Padding(
// // // // // // //                           padding: const EdgeInsets.symmetric(horizontal: 4),
// // // // // // //                           child: ChoiceChip(
// // // // // // //                             label: Text(s, style: const TextStyle(fontSize: 11)),
// // // // // // //                             selected: statusFilter == s,
// // // // // // //                             onSelected: (selected) {
// // // // // // //                               setState(() {
// // // // // // //                                 statusFilter = selected ? s : null;
// // // // // // //                                 // نقوم بإعادة معالجة البيانات الموجودة أصلاً
// // // // // // //                                 _processAndMergeData();
// // // // // // //                               });
// // // // // // //                             },
// // // // // // //                           ),
// // // // // // //                         );
// // // // // // //                       }).toList(),
// // // // // // //                     ),
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //                 IconButton.filledTonal(
// // // // // // //                   onPressed: _showColumnsOptions,
// // // // // // //                   icon: const Icon(Icons.view_column_rounded),
// // // // // // //                 ),
// // // // // // //               ],
// // // // // // //             ),
// // // // // // //             const Divider(height: 20),
// // // // // // //             Row(
// // // // // // //               mainAxisAlignment: MainAxisAlignment.spaceAround,
// // // // // // //               children: [
// // // // // // //                 _dateItem('من', fromDate, () async {
// // // // // // //                   final picked = await showDatePicker(context: context, initialDate: fromDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
// // // // // // //                   if (picked != null) setState(() { fromDate = picked; loadReport(); });
// // // // // // //                 }),
// // // // // // //                 _dateItem('إلى', toDate, () async {
// // // // // // //                   final picked = await showDatePicker(context: context, initialDate: toDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
// // // // // // //                   if (picked != null) setState(() { toDate = picked; loadReport(); });
// // // // // // //                 }),
// // // // // // //                 TextButton.icon(
// // // // // // //                   onPressed: () {
// // // // // // //                     setState(() {
// // // // // // //                       activeFilters.clear();
// // // // // // //                       statusFilter = null;
// // // // // // //                       _processAndMergeData();
// // // // // // //                     });
// // // // // // //                   },
// // // // // // //                   icon: const Icon(Icons.filter_alt_off, size: 16,color: color_cancel,),
// // // // // // //                   label: const Text('مسح', style: TextStyle(fontSize: 12)),
// // // // // // //                 ),
// // // // // // //                  TextButton.icon(
// // // // // // //                   onPressed: () {
// // // // // // //                     setState(() {
// // // // // // //                 Navigator.of(context).push(
// // // // // // //                             MaterialPageRoute(
// // // // // // //                                 builder: (context) =>
// // // // // // //                                      const ReportsScreen()
                                 
// // // // // // //                           ));
// // // // // // //                     });
// // // // // // //                   },
// // // // // // //                   icon: const Icon(Icons.auto_mode, size: 16,color: color_finish,),
// // // // // // //                   label: const Text('التشغيل', style: TextStyle(fontSize: 12)),
// // // // // // //                 )

               
// // // // // // //               ],
// // // // // // //             ),
// // // // // // //           ],
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _summaryCards() {
// // // // // // //     return Padding(
// // // // // // //       padding: const EdgeInsets.symmetric(horizontal: 12),
// // // // // // //       child: Row(
// // // // // // //         children: [
// // // // // // //           _cardInfo('إجمالي الوزن المعروض', formatNum(currentTotalWeight), Colors.teal),
// // // // // // //         ],
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _cardInfo(String title, String value, Color color) {
// // // // // // //     return Expanded(
// // // // // // //       child: Card(
// // // // // // //         color: color.withOpacity(0.05),
// // // // // // //         elevation: 0,
// // // // // // //         shape: RoundedRectangleBorder(side: BorderSide(color: color.withOpacity(0.2)), borderRadius: BorderRadius.circular(10)),
// // // // // // //         child: Padding(
// // // // // // //           padding: const EdgeInsets.all(10),
// // // // // // //           child: Column(
// // // // // // //             children: [
// // // // // // //               Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
// // // // // // //               Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
// // // // // // //             ],
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _tableSection() {
// // // // // // //     if (filteredData.isEmpty && !loading) return const Center(child: Padding(
// // // // // // //       padding: EdgeInsets.all(20.0),
// // // // // // //       child: Text('لا توجد بيانات تطابق الاختيارات'),
// // // // // // //     ));
    
// // // // // // //     return Card(
// // // // // // //       margin: const EdgeInsets.all(12),
// // // // // // //       clipBehavior: Clip.antiAlias,
// // // // // // //       child: Scrollbar(
// // // // // // //         thumbVisibility: true,
// // // // // // //         child: SingleChildScrollView(
// // // // // // //           scrollDirection: Axis.vertical,
// // // // // // //           child: SingleChildScrollView(
// // // // // // //             scrollDirection: Axis.horizontal,
// // // // // // //             child: DataTable(
// // // // // // //               headingRowColor: WidgetStateProperty.all(Colors.blueGrey[50]),
// // // // // // //               columnSpacing: 20,
// // // // // // //               horizontalMargin: 15,
// // // // // // //               columns: [
// // // // // // //                 DataColumn(label: _buildFilterHeader('الصنف', 'crop_name')),
// // // // // // //                 DataColumn(label: _buildFilterHeader('الدرجة', 'class')),
// // // // // // //                 const DataColumn(label: Text('الوزن الكلي')),
// // // // // // //                 ...selectedTextCols.where((c) => c != 'status').map((c) => DataColumn(label: _buildFilterHeader(textColumnsMap[c] ?? c, c))),
// // // // // // //                 ...selectedNumCols.map((c) => DataColumn(label: Text(numericColumnsMap[c] ?? c))),
// // // // // // //               ],
// // // // // // //               rows: [
// // // // // // //                 ...filteredData.map((row) {
// // // // // // //                   final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
// // // // // // //                   return DataRow(cells: [
// // // // // // //                     DataCell(Text(row['crop_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500))),
// // // // // // //                     DataCell(Text(row['class'] ?? '')),
// // // // // // //                     DataCell(Text(formatNum(row['net_weight']))),
// // // // // // //                     ...selectedTextCols.where((c) => c != 'status').map((c) => DataCell(Text(extra[c]?.toString() ?? '-'))),
// // // // // // //                     ...selectedNumCols.map((c) => DataCell(Text(formatNum(extra[c])))),
// // // // // // //                   ]);
// // // // // // //                 }),
// // // // // // //                 // سطر الإجمالي النهائي
// // // // // // //                 DataRow(
// // // // // // //                   color: WidgetStateProperty.all(Colors.amber[50]),
// // // // // // //                   cells: [
// // // // // // //                     const DataCell(Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.bold))),
// // // // // // //                     const DataCell(Text('')),
// // // // // // //                     DataCell(Text(formatNum(currentTotalWeight), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
// // // // // // //                     ...selectedTextCols.where((c) => c != 'status').map((_) => const DataCell(Text(''))),
// // // // // // //                     ...selectedNumCols.map((c) => DataCell(
// // // // // // //                       Text(formatNum(sumNumericColumn(c)), style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // // //                     )),
// // // // // // //                   ],
// // // // // // //                 ),
// // // // // // //               ],
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   void _showColumnsOptions() {
// // // // // // //     showDialog(
// // // // // // //       context: context,
// // // // // // //       builder: (context) => StatefulBuilder(
// // // // // // //         builder: (context, setLocal) => AlertDialog(
// // // // // // //           title: const Text('إعدادات الأعمدة'),
// // // // // // //           content: SingleChildScrollView(
// // // // // // //             child: Column(
// // // // // // //               mainAxisSize: MainAxisSize.min,
// // // // // // //               children: [
// // // // // // //                 ...textColumnsMap.entries.map((entry) => CheckboxListTile(
// // // // // // //                   title: Text(entry.value),
// // // // // // //                   value: selectedTextCols.contains(entry.key),
// // // // // // //                   onChanged: (v) => setLocal(() => v! ? selectedTextCols.add(entry.key) : selectedTextCols.remove(entry.key)),
// // // // // // //                 )),
// // // // // // //                 const Divider(),
// // // // // // //                 ...numericColumnsMap.entries.map((entry) => CheckboxListTile(
// // // // // // //                   title: Text(entry.value),
// // // // // // //                   value: selectedNumCols.contains(entry.key),
// // // // // // //                   onChanged: (v) => setLocal(() => v! ? selectedNumCols.add(entry.key) : selectedNumCols.remove(entry.key)),
// // // // // // //                 )),
// // // // // // //               ],
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //           actions: [
// // // // // // //             ElevatedButton(onPressed: () { _saveColumns(); Navigator.pop(context); loadReport(); }, child: const Text('تطبيق')),
// // // // // // //           ],
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _dateItem(String label, DateTime value, VoidCallback onPick) {
// // // // // // //     return InkWell(
// // // // // // //       onTap: onPick,
// // // // // // //       child: Column(
// // // // // // //         children: [
// // // // // // //           Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
// // // // // // //           Text(intl.DateFormat('yyyy-MM-dd').format(value), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
// // // // // // //         ],
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }
// // // // // // // }

// // // // // // import 'package:flutter/material.dart';
// // // // // // import 'package:intl/intl.dart' as intl;
// // // // // // import 'package:manageon/global.dart';
// // // // // // import 'package:manageon/station/Operation/OperationReportsScreen.dart';
// // // // // // import 'package:supabase_flutter/supabase_flutter.dart';
// // // // // // import 'package:shared_preferences/shared_preferences.dart';

// // // // // // class PlanninReportScreen extends StatefulWidget {
// // // // // //   const PlanninReportScreen({super.key});

// // // // // //   @override
// // // // // //   State<PlanninReportScreen> createState() => _FarzaReportScreenState();
// // // // // // }

// // // // // // class _FarzaReportScreenState extends State<PlanninReportScreen> {
// // // // // //   final supabase = Supabase.instance.client;

// // // // // //   DateTime fromDate = DateTime(2026, 11, 1);
// // // // // //   DateTime toDate = DateTime.now();
  
// // // // // //   // فلتر الحالة
// // // // // //   String? statusFilter; 

// // // // // //   final Map<String, String> textColumnsMap = {
// // // // // //     'Date': 'التاريخ',
// // // // // //     'ShippingDate': 'تاريخ الشحن',
// // // // // //     'Country': 'الدولة',
// // // // // //     'Count': 'الحجم',
// // // // // //     'CTNType': 'نوع الكرتون',
// // // // // //     'CTNWeight': 'وزن الكرتون',
// // // // // //     'Brand': 'الماركه',
// // // // // //     'Serial': 'رقم الطلبية',
// // // // // //   };

// // // // // //   final Map<String, String> numericColumnsMap = {
// // // // // //     'PalletsCount': 'كمية الطلبية',
// // // // // //     'Production_Pallet': 'كمية الانتاج',
// // // // // //     'Shipping_Pallet': 'كمية المشحون',
// // // // // //     'accepted_quantity': 'كمية الطلبية المقبولة',
// // // // // //     'balance': 'مطلوب إنتاجه',
// // // // // //     'required_shipping': 'مطلوب شحنه',
// // // // // //   };

// // // // // //   // أعمدة تُجمع دائماً لحساب المؤشرات حتى لو كانت مخفية من إعدادات العرض.
// // // // // //   static const List<String> _requiredSumColumns = [
// // // // // //     'accepted_quantity',
// // // // // //     'Production_Pallet',
// // // // // //     'Shipping_Pallet',
// // // // // //     'balance',
// // // // // //     'required_shipping',
// // // // // //   ];

// // // // // //   List<String> selectedTextCols = [];
// // // // // //   List<String> selectedNumCols = [];

// // // // // //   List rawReportData = []; // البيانات الخام من السيرفر
// // // // // //   List mergedData = [];   // البيانات بعد الدمج
// // // // // //   List filteredData = []; // البيانات بعد الفلترة النهائية
// // // // // //   bool loading = false;

// // // // // //   Map<String, List<String>> activeFilters = {};

// // // // // //   @override
// // // // // //   void initState() {
// // // // // //     super.initState();
// // // // // //     _loadSavedColumns().then((_) {
// // // // // //       loadReport();
// // // // // //     });
// // // // // //   }

// // // // // //   Future<void> _loadSavedColumns() async {
// // // // // //     final prefs = await SharedPreferences.getInstance();
// // // // // //     setState(() {
// // // // // //       selectedTextCols = prefs.getStringList('selectedTextCols') ?? [];
// // // // // //       selectedNumCols = prefs.getStringList('selectedNumCols') ?? [];
// // // // // //     });
// // // // // //   }

// // // // // //   Future<void> _saveColumns() async {
// // // // // //     final prefs = await SharedPreferences.getInstance();
// // // // // //     await prefs.setStringList('selectedTextCols', selectedTextCols);
// // // // // //     await prefs.setStringList('selectedNumCols', selectedNumCols);
// // // // // //   }

// // // // // //   String formatNum(dynamic v, {bool isMoney = true}) {
// // // // // //     if (v == null) return isMoney ? '0.00' : '0';
// // // // // //     final formatter = intl.NumberFormat.decimalPattern();
// // // // // //     if (isMoney) {
// // // // // //       formatter.minimumFractionDigits = 2;
// // // // // //       formatter.maximumFractionDigits = 2;
// // // // // //     }
// // // // // //     return formatter.format(v is num ? v : double.tryParse(v.toString()) ?? 0);
// // // // // //   }

// // // // // //   Future<void> loadReport() async {
// // // // // //     setState(() => loading = true);
// // // // // //     try {
// // // // // //       // نرسل الـ status دائماً ضمن الـ group_columns للسيرفر لكي يعيد لنا البيانات موزعة حسب الحالة
// // // // // //       // ثم نقوم نحن بالدمج أو الفلترة برمجياً لتجنب خطأ الـ RPC
// // // // // //       // Serial يظل عمود رقم الطلبية الظاهر، أما SubID فيُستخدم داخلياً داخل قاعدة البيانات.
// // // // // //       // نطلب الحالتين دائماً حتى يعمل فلتر الحالة وانتهاء الإنتاج قبل الدمج.
// // // // // //       List<String> rpcGroupCols = List.from(selectedTextCols);
// // // // // //       if (!rpcGroupCols.contains('status')) rpcGroupCols.add('status');
// // // // // //       if (!rpcGroupCols.contains('production_finished')) {
// // // // // //         rpcGroupCols.add('production_finished');
// // // // // //       }

// // // // // //       // نرسل أعمدة الحساب الأساسية حتى لو لم يختر المستخدم إظهارها.
// // // // // //       final rpcSumCols = <String>{
// // // // // //         ...selectedNumCols,
// // // // // //         ..._requiredSumColumns,
// // // // // //       }.toList();

// // // // // //       final res = await supabase.rpc(
// // // // // //         'get_planning_report',
// // // // // //         params: {
// // // // // //           'p_date_from': intl.DateFormat('yyyy-MM-dd').format(fromDate),
// // // // // //           'p_date_to': intl.DateFormat('yyyy-MM-dd').format(toDate),
// // // // // //           'p_crop_name': null, 
// // // // // //           'p_crop_class': null,
// // // // // //           'p_group_columns': rpcGroupCols,
// // // // // //           'p_sum_columns': rpcSumCols,
// // // // // //         },
// // // // // //       );
      
// // // // // //       setState(() {
// // // // // //         rawReportData = List.from(res);
// // // // // //         _processAndMergeData();
// // // // // //         loading = false;
// // // // // //       });
// // // // // //     } catch (e) {
// // // // // //       setState(() => loading = false);
// // // // // //       if (mounted) {
// // // // // //         ScaffoldMessenger.of(context).showSnackBar(
// // // // // //           SnackBar(content: Text('خطأ في تحميل التقرير: $e')),
// // // // // //         );
// // // // // //       }
// // // // // //     }
// // // // // //   }

// // // // // //   // دالة دمج الأسطر المتشابهة وجمع القيم الرقمية مع مراعاة فلتر الحالة
// // // // // //   void _processAndMergeData() {
// // // // // //     Map<String, Map<String, dynamic>> grouped = {};

// // // // // //     for (var row in rawReportData) {
// // // // // //       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
      
// // // // // //       // فلتر الحالات التشغيلية يعتمد على status، أما (انتهى إنتاج) فيعتمد على Boolean مستقل.
// // // // // //       if (statusFilter == 'انتهى إنتاج') {
// // // // // //         if (extra['production_finished'] != true) continue;
// // // // // //       } else if (statusFilter != null && extra['status'] != statusFilter) {
// // // // // //         continue;
// // // // // //       }

// // // // // //       // ننشئ "مفتاح فريد" للسطر بناءً على الأعمدة النصية المختارة (بدون الحالة)
// // // // // //       String groupKey = "${row['crop_name']}_${row['class']}";
// // // // // //       for (var col in selectedTextCols) {
// // // // // //         if (col != 'status') {
// // // // // //           groupKey += "_${extra[col] ?? ''}";
// // // // // //         }
// // // // // //       }

// // // // // //       if (!grouped.containsKey(groupKey)) {
// // // // // //         grouped[groupKey] = {
// // // // // //           'crop_name': row['crop_name'],
// // // // // //           'class': row['class'],
// // // // // //           'net_weight': (row['net_weight'] ?? 0) as num,
// // // // // //           'extra_columns': Map<String, dynamic>.from(extra),
// // // // // //         };
// // // // // //       } else {
// // // // // //         grouped[groupKey]!['net_weight'] += (row['net_weight'] ?? 0) as num;
        
// // // // // //         Map<String, dynamic> existingExtra = grouped[groupKey]!['extra_columns'];
// // // // // //         for (var numCol in {...selectedNumCols, ..._requiredSumColumns}) {
// // // // // //           num val = num.tryParse(extra[numCol]?.toString() ?? '0') ?? 0;
// // // // // //           num current = num.tryParse(existingExtra[numCol]?.toString() ?? '0') ?? 0;
// // // // // //           existingExtra[numCol] = current + val;
// // // // // //         }
// // // // // //       }
// // // // // //     }

// // // // // //     mergedData = grouped.values.toList();
// // // // // //     _applyLocalFilters();
// // // // // //   }

// // // // // //   void _applyLocalFilters() {
// // // // // //     setState(() {
// // // // // //       filteredData = mergedData.where((row) {
// // // // // //         bool match = true;
// // // // // //         final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};

// // // // // //         activeFilters.forEach((colKey, selectedValues) {
// // // // // //           if (selectedValues.isNotEmpty) {
// // // // // //             String rowValue = "";
// // // // // //             if (colKey == 'crop_name') {
// // // // // //               rowValue = row['crop_name']?.toString() ?? "";
// // // // // //             } else if (colKey == 'class') {
// // // // // //               rowValue = row['class']?.toString() ?? "";
// // // // // //             } else {
// // // // // //               rowValue = extra[colKey]?.toString() ?? "";
// // // // // //             }
// // // // // //             if (!selectedValues.contains(rowValue)) match = false;
// // // // // //           }
// // // // // //         });
        
// // // // // //         return match;
// // // // // //       }).toList();
// // // // // //     });
// // // // // //   }

// // // // // //   num get currentTotalWeight => filteredData.fold(0, (s, e) => s + (e['net_weight'] ?? 0));

// // // // // //   num sumNumericColumn(String columnName) {
// // // // // //     if (filteredData.isEmpty) return 0;
// // // // // //     return filteredData.fold(0, (s, e) {
// // // // // //       final extra = e['extra_columns'] as Map<String, dynamic>? ?? {};
// // // // // //       final val = extra[columnName];
// // // // // //       return s + (val is num ? val : (double.tryParse(val?.toString() ?? '0') ?? 0));
// // // // // //     });
// // // // // //   }

// // // // // //   void _showFilterDialog(String title, String colKey) {
// // // // // //     Set<String> uniqueValues = {};
// // // // // //     for (var row in mergedData) {
// // // // // //       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
// // // // // //       if (colKey == 'crop_name') uniqueValues.add(row['crop_name']?.toString() ?? "");
// // // // // //       else if (colKey == 'class') uniqueValues.add(row['class']?.toString() ?? "");
// // // // // //       else uniqueValues.add(extra[colKey]?.toString() ?? "");
// // // // // //     }
    
// // // // // //     List<String> sortedList = uniqueValues.where((v) => v.isNotEmpty).toList()..sort();
// // // // // //     List<String> tempSelected = List.from(activeFilters[colKey] ?? []);
// // // // // //     String dialogSearchQuery = "";

// // // // // //     showDialog(
// // // // // //       context: context,
// // // // // //       builder: (context) => StatefulBuilder(
// // // // // //         builder: (context, setDialogState) {
// // // // // //           List<String> filteredList = sortedList
// // // // // //               .where((item) => item.toLowerCase().contains(dialogSearchQuery.toLowerCase()))
// // // // // //               .toList();

// // // // // //           return AlertDialog(
// // // // // //             title: Text('فلترة $title'),
// // // // // //             content: SizedBox(
// // // // // //               width: double.maxFinite,
// // // // // //               child: Column(
// // // // // //                 mainAxisSize: MainAxisSize.min,
// // // // // //                 children: [
// // // // // //                   TextField(
// // // // // //                     decoration: const InputDecoration(
// // // // // //                       hintText: 'بحث داخل القائمة...',
// // // // // //                       prefixIcon: Icon(Icons.search),
// // // // // //                       border: OutlineInputBorder(),
// // // // // //                     ),
// // // // // //                     onChanged: (v) => setDialogState(() => dialogSearchQuery = v),
// // // // // //                   ),
// // // // // //                   const SizedBox(height: 10),
// // // // // //                   ConstrainedBox(
// // // // // //                     constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
// // // // // //                     child: ListView.builder(
// // // // // //                       shrinkWrap: true,
// // // // // //                       itemCount: filteredList.length,
// // // // // //                       itemBuilder: (context, index) {
// // // // // //                         final val = filteredList[index];
// // // // // //                         return CheckboxListTile(
// // // // // //                           title: Text(val),
// // // // // //                           value: tempSelected.contains(val),
// // // // // //                           onChanged: (checked) {
// // // // // //                             setDialogState(() {
// // // // // //                               if (checked!) tempSelected.add(val);
// // // // // //                               else tempSelected.remove(val);
// // // // // //                             });
// // // // // //                           },
// // // // // //                         );
// // // // // //                       },
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //             ),
// // // // // //             actions: [
// // // // // //               TextButton(
// // // // // //                 onPressed: () {
// // // // // //                   setState(() {
// // // // // //                     activeFilters[colKey] = [];
// // // // // //                     _applyLocalFilters();
// // // // // //                   });
// // // // // //                   Navigator.pop(context);
// // // // // //                 },
// // // // // //                 child: const Text('إلغاء الكل', style: TextStyle(color: Colors.red)),
// // // // // //               ),
// // // // // //               ElevatedButton(
// // // // // //                 onPressed: () {
// // // // // //                   setState(() {
// // // // // //                     activeFilters[colKey] = tempSelected;
// // // // // //                     _applyLocalFilters();
// // // // // //                   });
// // // // // //                   Navigator.pop(context);
// // // // // //                 },
// // // // // //                 child: const Text('تطبيق'),
// // // // // //               ),
// // // // // //             ],
// // // // // //           );
// // // // // //         },
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _buildFilterHeader(String title, String colKey) {
// // // // // //     bool isFiltered = activeFilters[colKey]?.isNotEmpty ?? false;
// // // // // //     return InkWell(
// // // // // //       onTap: () => _showFilterDialog(title, colKey),
// // // // // //       child: Row(
// // // // // //         mainAxisSize: MainAxisSize.min,
// // // // // //         children: [
// // // // // //           Text(title),
// // // // // //           Icon(Icons.filter_alt, size: 16, color: isFiltered ? Colors.blue : Colors.grey[400]),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     return Directionality(
// // // // // //       textDirection: TextDirection.rtl,
// // // // // //       child: Scaffold(
// // // // // //         backgroundColor: Colors.grey[100],
// // // // // //         appBar: AppBar(
// // // // // //           title: const Text('تقرير التخطيط '),
// // // // // //           centerTitle: true,
// // // // // //           actions: [
// // // // // //             IconButton(icon: const Icon(Icons.refresh), onPressed: loadReport)
// // // // // //           ],
// // // // // //         ),
// // // // // //         body: Column(
// // // // // //           children: [
// // // // // //             _filtersSection(),
// // // // // //             // _summaryCards(),
// // // // // //             Expanded(
// // // // // //               child: loading
// // // // // //                   ? const Center(child: CircularProgressIndicator())
// // // // // //                   : _tableSection(),
// // // // // //             ),
// // // // // //           ],
// // // // // //         ),
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _filtersSection() {
// // // // // //     return Card(
// // // // // //       margin: const EdgeInsets.all(12),
// // // // // //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
// // // // // //       child: Padding(
// // // // // //         padding: const EdgeInsets.all(12),
// // // // // //         child: Column(
// // // // // //           children: [
// // // // // //             Row(
// // // // // //               children: [
// // // // // //                 const Text('الحالة: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
// // // // // //                 Expanded(
// // // // // //                   child: SingleChildScrollView(
// // // // // //                     scrollDirection: Axis.horizontal,
// // // // // //                     child: Row(
// // // // // //                       children: ['انتظار', 'تحت التشغيل', 'انتهي', 'انتهى إنتاج'].map((s) {
// // // // // //                         return Padding(
// // // // // //                           padding: const EdgeInsets.symmetric(horizontal: 4),
// // // // // //                           child: ChoiceChip(
// // // // // //                             label: Text(s, style: const TextStyle(fontSize: 11)),
// // // // // //                             selected: statusFilter == s,
// // // // // //                             onSelected: (selected) {
// // // // // //                               setState(() {
// // // // // //                                 statusFilter = selected ? s : null;
// // // // // //                                 // نقوم بإعادة معالجة البيانات الموجودة أصلاً
// // // // // //                                 _processAndMergeData();
// // // // // //                               });
// // // // // //                             },
// // // // // //                           ),
// // // // // //                         );
// // // // // //                       }).toList(),
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                 ),
// // // // // //                 IconButton.filledTonal(
// // // // // //                   onPressed: _showColumnsOptions,
// // // // // //                   icon: const Icon(Icons.view_column_rounded),
// // // // // //                 ),
// // // // // //               ],
// // // // // //             ),
// // // // // //             const Divider(height: 20),
// // // // // //             Row(
// // // // // //               mainAxisAlignment: MainAxisAlignment.spaceAround,
// // // // // //               children: [
// // // // // //                 _dateItem('من', fromDate, () async {
// // // // // //                   final picked = await showDatePicker(context: context, initialDate: fromDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
// // // // // //                   if (picked != null) setState(() { fromDate = picked; loadReport(); });
// // // // // //                 }),
// // // // // //                 _dateItem('إلى', toDate, () async {
// // // // // //                   final picked = await showDatePicker(context: context, initialDate: toDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
// // // // // //                   if (picked != null) setState(() { toDate = picked; loadReport(); });
// // // // // //                 }),
// // // // // //                 TextButton.icon(
// // // // // //                   onPressed: () {
// // // // // //                     setState(() {
// // // // // //                       activeFilters.clear();
// // // // // //                       statusFilter = null;
// // // // // //                       _processAndMergeData();
// // // // // //                     });
// // // // // //                   },
// // // // // //                   icon: const Icon(Icons.filter_alt_off, size: 16,color: color_cancel,),
// // // // // //                   label: const Text('مسح', style: TextStyle(fontSize: 12)),
// // // // // //                 ),
// // // // // //                  TextButton.icon(
// // // // // //                   onPressed: () {
// // // // // //                     setState(() {
// // // // // //                 Navigator.of(context).push(
// // // // // //                             MaterialPageRoute(
// // // // // //                                 builder: (context) =>
// // // // // //                                      const ReportsScreen()
                                 
// // // // // //                           ));
// // // // // //                     });
// // // // // //                   },
// // // // // //                   icon: const Icon(Icons.auto_mode, size: 16,color: color_finish,),
// // // // // //                   label: const Text('التشغيل', style: TextStyle(fontSize: 12)),
// // // // // //                 )

               
// // // // // //               ],
// // // // // //             ),
// // // // // //           ],
// // // // // //         ),
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _summaryCards() {
// // // // // //     return Padding(
// // // // // //       padding: const EdgeInsets.symmetric(horizontal: 12),
// // // // // //       child: Row(
// // // // // //         children: [
// // // // // //           _cardInfo('إجمالي الوزن المعروض', formatNum(currentTotalWeight), Colors.teal),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _cardInfo(String title, String value, Color color) {
// // // // // //     return Expanded(
// // // // // //       child: Card(
// // // // // //         color: color.withOpacity(0.05),
// // // // // //         elevation: 0,
// // // // // //         shape: RoundedRectangleBorder(side: BorderSide(color: color.withOpacity(0.2)), borderRadius: BorderRadius.circular(10)),
// // // // // //         child: Padding(
// // // // // //           padding: const EdgeInsets.all(10),
// // // // // //           child: Column(
// // // // // //             children: [
// // // // // //               Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
// // // // // //               Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
// // // // // //             ],
// // // // // //           ),
// // // // // //         ),
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _tableSection() {
// // // // // //     if (filteredData.isEmpty && !loading) return const Center(child: Padding(
// // // // // //       padding: EdgeInsets.all(20.0),
// // // // // //       child: Text('لا توجد بيانات تطابق الاختيارات'),
// // // // // //     ));
    
// // // // // //     return Card(
// // // // // //       margin: const EdgeInsets.all(12),
// // // // // //       clipBehavior: Clip.antiAlias,
// // // // // //       child: Scrollbar(
// // // // // //         thumbVisibility: true,
// // // // // //         child: SingleChildScrollView(
// // // // // //           scrollDirection: Axis.vertical,
// // // // // //           child: SingleChildScrollView(
// // // // // //             scrollDirection: Axis.horizontal,
// // // // // //             child: DataTable(
// // // // // //               headingRowColor: WidgetStateProperty.all(Colors.blueGrey[50]),
// // // // // //               columnSpacing: 20,
// // // // // //               horizontalMargin: 15,
// // // // // //               columns: [
// // // // // //                 DataColumn(label: _buildFilterHeader('الصنف', 'crop_name')),
// // // // // //                 DataColumn(label: _buildFilterHeader('الدرجة', 'class')),
// // // // // //                 const DataColumn(label: Text('الوزن الكلي')),
// // // // // //                 ...selectedTextCols.where((c) => c != 'status').map((c) => DataColumn(label: _buildFilterHeader(textColumnsMap[c] ?? c, c))),
// // // // // //                 ...selectedNumCols.map((c) => DataColumn(label: Text(numericColumnsMap[c] ?? c))),
// // // // // //               ],
// // // // // //               rows: [
// // // // // //                 ...filteredData.map((row) {
// // // // // //                   final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
// // // // // //                   return DataRow(cells: [
// // // // // //                     DataCell(Text(row['crop_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500))),
// // // // // //                     DataCell(Text(row['class'] ?? '')),
// // // // // //                     DataCell(Text(formatNum(row['net_weight']))),
// // // // // //                     ...selectedTextCols.where((c) => c != 'status').map((c) => DataCell(Text(extra[c]?.toString() ?? '-'))),
// // // // // //                     ...selectedNumCols.map((c) => DataCell(Text(formatNum(extra[c])))),
// // // // // //                   ]);
// // // // // //                 }),
// // // // // //                 // سطر الإجمالي النهائي
// // // // // //                 DataRow(
// // // // // //                   color: WidgetStateProperty.all(Colors.amber[50]),
// // // // // //                   cells: [
// // // // // //                     const DataCell(Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.bold))),
// // // // // //                     const DataCell(Text('')),
// // // // // //                     DataCell(Text(formatNum(currentTotalWeight), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
// // // // // //                     ...selectedTextCols.where((c) => c != 'status').map((_) => const DataCell(Text(''))),
// // // // // //                     ...selectedNumCols.map((c) => DataCell(
// // // // // //                       Text(formatNum(sumNumericColumn(c)), style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // // //                     )),
// // // // // //                   ],
// // // // // //                 ),
// // // // // //               ],
// // // // // //             ),
// // // // // //           ),
// // // // // //         ),
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   void _showColumnsOptions() {
// // // // // //     showDialog(
// // // // // //       context: context,
// // // // // //       builder: (context) => StatefulBuilder(
// // // // // //         builder: (context, setLocal) => AlertDialog(
// // // // // //           title: const Text('إعدادات الأعمدة'),
// // // // // //           content: SingleChildScrollView(
// // // // // //             child: Column(
// // // // // //               mainAxisSize: MainAxisSize.min,
// // // // // //               children: [
// // // // // //                 ...textColumnsMap.entries.map((entry) => CheckboxListTile(
// // // // // //                   title: Text(entry.value),
// // // // // //                   value: selectedTextCols.contains(entry.key),
// // // // // //                   onChanged: (v) => setLocal(() => v! ? selectedTextCols.add(entry.key) : selectedTextCols.remove(entry.key)),
// // // // // //                 )),
// // // // // //                 const Divider(),
// // // // // //                 ...numericColumnsMap.entries.map((entry) => CheckboxListTile(
// // // // // //                   title: Text(entry.value),
// // // // // //                   value: selectedNumCols.contains(entry.key),
// // // // // //                   onChanged: (v) => setLocal(() => v! ? selectedNumCols.add(entry.key) : selectedNumCols.remove(entry.key)),
// // // // // //                 )),
// // // // // //               ],
// // // // // //             ),
// // // // // //           ),
// // // // // //           actions: [
// // // // // //             ElevatedButton(onPressed: () { _saveColumns(); Navigator.pop(context); loadReport(); }, child: const Text('تطبيق')),
// // // // // //           ],
// // // // // //         ),
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _dateItem(String label, DateTime value, VoidCallback onPick) {
// // // // // //     return InkWell(
// // // // // //       onTap: onPick,
// // // // // //       child: Column(
// // // // // //         children: [
// // // // // //           Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
// // // // // //           Text(intl.DateFormat('yyyy-MM-dd').format(value), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }
// // // // // // }


// // // // // import 'package:flutter/material.dart';
// // // // // import 'package:intl/intl.dart' as intl;
// // // // // import 'package:manageon/global.dart';
// // // // // import 'package:manageon/station/Operation/OperationReportsScreen.dart';
// // // // // import 'package:supabase_flutter/supabase_flutter.dart';
// // // // // import 'package:shared_preferences/shared_preferences.dart';

// // // // // class PlanninReportScreen extends StatefulWidget {
// // // // //   const PlanninReportScreen({super.key});

// // // // //   @override
// // // // //   State<PlanninReportScreen> createState() => _FarzaReportScreenState();
// // // // // }

// // // // // class _FarzaReportScreenState extends State<PlanninReportScreen> {
// // // // //   final supabase = Supabase.instance.client;
// // // // //   final ScrollController _verticalScrollController = ScrollController();

// // // // //   @override
// // // // //   void dispose() {
// // // // //     _verticalScrollController.dispose();
// // // // //     super.dispose();
// // // // //   }

// // // // //   DateTime fromDate = DateTime(2026, 11, 1);
// // // // //   DateTime toDate = DateTime.now();
  
// // // // //   // فلتر الحالة
// // // // //   String? statusFilter; 

// // // // //   final Map<String, String> textColumnsMap = {
// // // // //     'Date': 'التاريخ',
// // // // //     'ShippingDate': 'تاريخ الشحن',
// // // // //     'Country': 'الدولة',
// // // // //     'Count': 'الحجم',
// // // // //     'CTNType': 'نوع الكرتون',
// // // // //     'CTNWeight': 'وزن الكرتون',
// // // // //     'Brand': 'الماركه',
// // // // //     'Serial': 'رقم الطلبية',
// // // // //   };

// // // // //   final Map<String, String> numericColumnsMap = {
// // // // //     'PalletsCount': 'كمية الطلبية',
// // // // //     'Production_Pallet': 'كمية الانتاج',
// // // // //     'Shipping_Pallet': 'كمية المشحون',
// // // // //     'accepted_quantity': 'كمية الطلبية المقبولة',
// // // // //     'balance': 'مطلوب إنتاجه',
// // // // //     'required_shipping': 'مطلوب شحنه',
// // // // //   };

// // // // //   // أعمدة تُجمع دائماً لحساب المؤشرات حتى لو كانت مخفية من إعدادات العرض.
// // // // //   static const List<String> _requiredSumColumns = [
// // // // //     'accepted_quantity',
// // // // //     'Production_Pallet',
// // // // //     'Shipping_Pallet',
// // // // //     'balance',
// // // // //     'required_shipping',
// // // // //   ];

// // // // //   List<String> selectedTextCols = [];
// // // // //   List<String> selectedNumCols = [];

// // // // //   List rawReportData = []; // البيانات الخام من السيرفر
// // // // //   List mergedData = [];   // البيانات بعد الدمج
// // // // //   List filteredData = []; // البيانات بعد الفلترة النهائية
// // // // //   bool loading = false;

// // // // //   Map<String, List<String>> activeFilters = {};

// // // // //   @override
// // // // //   void initState() {
// // // // //     super.initState();
// // // // //     _loadSavedColumns().then((_) {
// // // // //       loadReport();
// // // // //     });
// // // // //   }

// // // // //   Future<void> _loadSavedColumns() async {
// // // // //     final prefs = await SharedPreferences.getInstance();
// // // // //     setState(() {
// // // // //       selectedTextCols = prefs.getStringList('selectedTextCols') ?? [];
// // // // //       selectedNumCols = prefs.getStringList('selectedNumCols') ?? [];
// // // // //     });
// // // // //   }

// // // // //   Future<void> _saveColumns() async {
// // // // //     final prefs = await SharedPreferences.getInstance();
// // // // //     await prefs.setStringList('selectedTextCols', selectedTextCols);
// // // // //     await prefs.setStringList('selectedNumCols', selectedNumCols);
// // // // //   }

// // // // //   String formatNum(dynamic v, {bool isMoney = true}) {
// // // // //     if (v == null) return isMoney ? '0.00' : '0';
// // // // //     final formatter = intl.NumberFormat.decimalPattern();
// // // // //     if (isMoney) {
// // // // //       formatter.minimumFractionDigits = 2;
// // // // //       formatter.maximumFractionDigits = 2;
// // // // //     }
// // // // //     return formatter.format(v is num ? v : double.tryParse(v.toString()) ?? 0);
// // // // //   }

// // // // //   Future<void> loadReport() async {
// // // // //     setState(() => loading = true);
// // // // //     try {
// // // // //       // نرسل الـ status دائماً ضمن الـ group_columns للسيرفر لكي يعيد لنا البيانات موزعة حسب الحالة
// // // // //       // ثم نقوم نحن بالدمج أو الفلترة برمجياً لتجنب خطأ الـ RPC
// // // // //       // Serial يظل عمود رقم الطلبية الظاهر، أما SubID فيُستخدم داخلياً داخل قاعدة البيانات.
// // // // //       // نطلب الحالتين دائماً حتى يعمل فلتر الحالة وانتهاء الإنتاج قبل الدمج.
// // // // //       List<String> rpcGroupCols = List.from(selectedTextCols);
// // // // //       if (!rpcGroupCols.contains('status')) rpcGroupCols.add('status');
// // // // //       if (!rpcGroupCols.contains('production_finished')) {
// // // // //         rpcGroupCols.add('production_finished');
// // // // //       }
// // // // //       // نطلب Serial وSubID داخلياً لتوفير إجراءات على مستوى الطلبية،
// // // // //       // دون إجبار المستخدم على إظهارهما كأعمدة في التقرير.
// // // // //       if (!rpcGroupCols.contains('Serial')) rpcGroupCols.add('Serial');
// // // // //       if (!rpcGroupCols.contains('SubID')) rpcGroupCols.add('SubID');

// // // // //       // نرسل أعمدة الحساب الأساسية حتى لو لم يختر المستخدم إظهارها.
// // // // //       final rpcSumCols = <String>{
// // // // //         ...selectedNumCols,
// // // // //         ..._requiredSumColumns,
// // // // //       }.toList();

// // // // //       final res = await supabase.rpc(
// // // // //         'get_planning_report',
// // // // //         params: {
// // // // //           'p_date_from': intl.DateFormat('yyyy-MM-dd').format(fromDate),
// // // // //           'p_date_to': intl.DateFormat('yyyy-MM-dd').format(toDate),
// // // // //           'p_crop_name': null, 
// // // // //           'p_crop_class': null,
// // // // //           'p_group_columns': rpcGroupCols,
// // // // //           'p_sum_columns': rpcSumCols,
// // // // //         },
// // // // //       );
      
// // // // //       setState(() {
// // // // //         rawReportData = List.from(res);
// // // // //         _processAndMergeData();
// // // // //         loading = false;
// // // // //       });
// // // // //     } catch (e) {
// // // // //       setState(() => loading = false);
// // // // //       if (mounted) {
// // // // //         ScaffoldMessenger.of(context).showSnackBar(
// // // // //           SnackBar(content: Text('خطأ في تحميل التقرير: $e')),
// // // // //         );
// // // // //       }
// // // // //     }
// // // // //   }

// // // // //   void _addOrderReference(Map<String, dynamic> target, Map<String, dynamic> extra) {
// // // // //     final serial = extra['Serial']?.toString();
// // // // //     final subId = extra['SubID'];
// // // // //     if (serial == null || serial.isEmpty || subId == null) return;
// // // // //     final refs = (target['_orderRefs'] as List<Map<String, dynamic>>?) ?? <Map<String, dynamic>>[];
// // // // //     final exists = refs.any((r) => r['SubID'].toString() == subId.toString());
// // // // //     if (!exists) {
// // // // //       refs.add({'Serial': serial, 'SubID': subId});
// // // // //       target['_orderRefs'] = refs;
// // // // //     }
// // // // //   }

// // // // //   // دالة دمج الأسطر المتشابهة وجمع القيم الرقمية مع مراعاة فلتر الحالة
// // // // //   void _processAndMergeData() {
// // // // //     Map<String, Map<String, dynamic>> grouped = {};

// // // // //     for (var row in rawReportData) {
// // // // //       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
      
// // // // //       // فلتر الحالات التشغيلية يعتمد على status، أما (انتهى إنتاج) فيعتمد على Boolean مستقل.
// // // // //       if (statusFilter == 'انتهى إنتاج') {
// // // // //         if (extra['production_finished'] != true) continue;
// // // // //       } else if (statusFilter != null && extra['status'] != statusFilter) {
// // // // //         continue;
// // // // //       }

// // // // //       // ننشئ "مفتاح فريد" للسطر بناءً على الأعمدة النصية المختارة (بدون الحالة)
// // // // //       String groupKey = "${row['crop_name']}_${row['class']}";
// // // // //       for (var col in selectedTextCols) {
// // // // //         if (col != 'status') {
// // // // //           groupKey += "_${extra[col] ?? ''}";
// // // // //         }
// // // // //       }

// // // // //       if (!grouped.containsKey(groupKey)) {
// // // // //         grouped[groupKey] = {
// // // // //           'crop_name': row['crop_name'],
// // // // //           'class': row['class'],
// // // // //           'net_weight': (row['net_weight'] ?? 0) as num,
// // // // //           'extra_columns': Map<String, dynamic>.from(extra),
// // // // //           '_orderRefs': <Map<String, dynamic>>[],
// // // // //         };
// // // // //       } else {
// // // // //         grouped[groupKey]!['net_weight'] += (row['net_weight'] ?? 0) as num;
        
// // // // //         Map<String, dynamic> existingExtra = grouped[groupKey]!['extra_columns'];
// // // // //         for (var numCol in {...selectedNumCols, ..._requiredSumColumns}) {
// // // // //           num val = num.tryParse(extra[numCol]?.toString() ?? '0') ?? 0;
// // // // //           num current = num.tryParse(existingExtra[numCol]?.toString() ?? '0') ?? 0;
// // // // //           existingExtra[numCol] = current + val;
// // // // //         }
// // // // //       }
// // // // //       _addOrderReference(grouped[groupKey]!, extra);
// // // // //     }

// // // // //     mergedData = grouped.values.toList();
// // // // //     _applyLocalFilters();
// // // // //   }

// // // // //   void _applyLocalFilters() {
// // // // //     setState(() {
// // // // //       filteredData = mergedData.where((row) {
// // // // //         bool match = true;
// // // // //         final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};

// // // // //         activeFilters.forEach((colKey, selectedValues) {
// // // // //           if (selectedValues.isNotEmpty) {
// // // // //             String rowValue = "";
// // // // //             if (colKey == 'crop_name') {
// // // // //               rowValue = row['crop_name']?.toString() ?? "";
// // // // //             } else if (colKey == 'class') {
// // // // //               rowValue = row['class']?.toString() ?? "";
// // // // //             } else {
// // // // //               rowValue = extra[colKey]?.toString() ?? "";
// // // // //             }
// // // // //             if (!selectedValues.contains(rowValue)) match = false;
// // // // //           }
// // // // //         });
        
// // // // //         return match;
// // // // //       }).toList();
// // // // //     });
// // // // //   }

// // // // //   num get currentTotalWeight => filteredData.fold(0, (s, e) => s + (e['net_weight'] ?? 0));

// // // // //   num sumNumericColumn(String columnName) {
// // // // //     if (filteredData.isEmpty) return 0;
// // // // //     return filteredData.fold(0, (s, e) {
// // // // //       final extra = e['extra_columns'] as Map<String, dynamic>? ?? {};
// // // // //       final val = extra[columnName];
// // // // //       return s + (val is num ? val : (double.tryParse(val?.toString() ?? '0') ?? 0));
// // // // //     });
// // // // //   }

// // // // //   void _showFilterDialog(String title, String colKey) {
// // // // //     Set<String> uniqueValues = {};
// // // // //     for (var row in mergedData) {
// // // // //       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
// // // // //       if (colKey == 'crop_name') uniqueValues.add(row['crop_name']?.toString() ?? "");
// // // // //       else if (colKey == 'class') uniqueValues.add(row['class']?.toString() ?? "");
// // // // //       else uniqueValues.add(extra[colKey]?.toString() ?? "");
// // // // //     }
    
// // // // //     List<String> sortedList = uniqueValues.where((v) => v.isNotEmpty).toList()..sort();
// // // // //     List<String> tempSelected = List.from(activeFilters[colKey] ?? []);
// // // // //     String dialogSearchQuery = "";

// // // // //     showDialog(
// // // // //       context: context,
// // // // //       builder: (context) => StatefulBuilder(
// // // // //         builder: (context, setDialogState) {
// // // // //           List<String> filteredList = sortedList
// // // // //               .where((item) => item.toLowerCase().contains(dialogSearchQuery.toLowerCase()))
// // // // //               .toList();

// // // // //           return AlertDialog(
// // // // //             title: Text('فلترة $title'),
// // // // //             content: SizedBox(
// // // // //               width: double.maxFinite,
// // // // //               child: Column(
// // // // //                 mainAxisSize: MainAxisSize.min,
// // // // //                 children: [
// // // // //                   TextField(
// // // // //                     decoration: const InputDecoration(
// // // // //                       hintText: 'بحث داخل القائمة...',
// // // // //                       prefixIcon: Icon(Icons.search),
// // // // //                       border: OutlineInputBorder(),
// // // // //                     ),
// // // // //                     onChanged: (v) => setDialogState(() => dialogSearchQuery = v),
// // // // //                   ),
// // // // //                   const SizedBox(height: 10),
// // // // //                   ConstrainedBox(
// // // // //                     constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
// // // // //                     child: ListView.builder(
// // // // //                       shrinkWrap: true,
// // // // //                       itemCount: filteredList.length,
// // // // //                       itemBuilder: (context, index) {
// // // // //                         final val = filteredList[index];
// // // // //                         return CheckboxListTile(
// // // // //                           title: Text(val),
// // // // //                           value: tempSelected.contains(val),
// // // // //                           onChanged: (checked) {
// // // // //                             setDialogState(() {
// // // // //                               if (checked!) tempSelected.add(val);
// // // // //                               else tempSelected.remove(val);
// // // // //                             });
// // // // //                           },
// // // // //                         );
// // // // //                       },
// // // // //                     ),
// // // // //                   ),
// // // // //                 ],
// // // // //               ),
// // // // //             ),
// // // // //             actions: [
// // // // //               TextButton(
// // // // //                 onPressed: () {
// // // // //                   setState(() {
// // // // //                     activeFilters[colKey] = [];
// // // // //                     _applyLocalFilters();
// // // // //                   });
// // // // //                   Navigator.pop(context);
// // // // //                 },
// // // // //                 child: const Text('إلغاء الكل', style: TextStyle(color: Colors.red)),
// // // // //               ),
// // // // //               ElevatedButton(
// // // // //                 onPressed: () {
// // // // //                   setState(() {
// // // // //                     activeFilters[colKey] = tempSelected;
// // // // //                     _applyLocalFilters();
// // // // //                   });
// // // // //                   Navigator.pop(context);
// // // // //                 },
// // // // //                 child: const Text('تطبيق'),
// // // // //               ),
// // // // //             ],
// // // // //           );
// // // // //         },
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   Future<void> _runOrderAction(Map<String, dynamic> row, String action) async {
// // // // //     final refs = (row['_orderRefs'] as List<Map<String, dynamic>>?) ?? [];
// // // // //     final serials = refs.map((e) => e['Serial'].toString()).toSet().toList()..sort();
// // // // //     if (serials.isEmpty) {
// // // // //       ScaffoldMessenger.of(context).showSnackBar(
// // // // //         const SnackBar(content: Text('لا يوجد رقم طلبية مرتبط بهذا الصف')),
// // // // //       );
// // // // //       return;
// // // // //     }

// // // // //     String? selectedSerial;
// // // // //     if (serials.length == 1) {
// // // // //       selectedSerial = serials.first;
// // // // //     } else {
// // // // //       selectedSerial = await showDialog<String>(
// // // // //         context: context,
// // // // //         builder: (dialogContext) => AlertDialog(
// // // // //           title: const Text('اختر رقم الطلبية'),
// // // // //           content: SizedBox(
// // // // //             width: 320,
// // // // //             child: ListView(shrinkWrap: true, children: serials.map((serial) => ListTile(
// // // // //               title: Text(serial),
// // // // //               onTap: () => Navigator.pop(dialogContext, serial),
// // // // //             )).toList()),
// // // // //           ),
// // // // //         ),
// // // // //       );
// // // // //     }
// // // // //     if (selectedSerial == null || !mounted) return;

// // // // //     if (action == 'edit') {
// // // // //       final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
// // // // //         builder: (_) => _OrderAcceptedQuantityScreen(
// // // // //           supabase: supabase,
// // // // //           serial: selectedSerial!,
// // // // //         ),
// // // // //       ));
// // // // //       if (saved == true && mounted) loadReport();
// // // // //     } else {
// // // // //       await _toggleProductionFinished(selectedSerial);
// // // // //     }
// // // // //   }

// // // // //   Future<void> _toggleProductionFinished(String serial) async {
// // // // //     try {
// // // // //       final orderLines = await supabase
// // // // //           .from('Stations_ActualSalesOrders')
// // // // //           .select('SubID')
// // // // //           .eq('Serial', serial);
// // // // //       final ids = orderLines.map((e) => e['SubID']).where((e) => e != null).toSet().toList();
// // // // //       if (ids.isEmpty) throw Exception('لا توجد أسطر مرتبطة بالطلبية');

// // // // //       final planningRows = await supabase
// // // // //           .from('Planning_Orders')
// // // // //           .select('order_id, production_finished')
// // // // //           .inFilter('order_id', ids);
// // // // //       final states = planningRows.map((e) => e['production_finished'] == true).toList();
// // // // //       final allFinished = states.length == ids.length && states.every((v) => v);
// // // // //       await _setProductionFinished(serial, !allFinished);
// // // // //     } catch (e) {
// // // // //       if (!mounted) return;
// // // // //       ScaffoldMessenger.of(context).showSnackBar(
// // // // //         SnackBar(content: Text('تعذر قراءة حالة الإنتاج: $e')),
// // // // //       );
// // // // //     }
// // // // //   }

// // // // //   Future<void> _setProductionFinished(String serial, bool finished) async {
// // // // //     try {
// // // // //       final orderLines = await supabase
// // // // //           .from('Stations_ActualSalesOrders')
// // // // //           .select('SubID, PalletsCount')
// // // // //           .eq('Serial', serial);

// // // // //       if (orderLines.isEmpty) {
// // // // //         throw Exception('لم يتم العثور على أسطر الطلبية $serial');
// // // // //       }

// // // // //       for (final line in orderLines) {
// // // // //         final subId = line['SubID'];
// // // // //         if (subId == null) continue;
// // // // //         final updated = await supabase
// // // // //             .from('Planning_Orders')
// // // // //             .update({'production_finished': finished})
// // // // //             .eq('order_id', subId)
// // // // //             .select('order_id');

// // // // //         // احتياطاً إذا لم ينشئ التريجر السجل لأي سبب.
// // // // //         if (updated.isEmpty) {
// // // // //           await supabase.from('Planning_Orders').insert({
// // // // //             'order_id': subId,
// // // // //             'production_finished': finished,
// // // // //             'accepted_quantity': (line['PalletsCount'] as num?)?.toDouble() ?? 0,
// // // // //           });
// // // // //         }
// // // // //       }

// // // // //       if (!mounted) return;
// // // // //       ScaffoldMessenger.of(context).showSnackBar(SnackBar(
// // // // //         content: Text(finished ? 'تم تغيير حالة الطلبية إلى انتهى إنتاج' : 'تمت إعادة الطلبية إلى تحت التشغيل'),
// // // // //       ));
// // // // //       await loadReport();
// // // // //     } catch (e) {
// // // // //       if (!mounted) return;
// // // // //       ScaffoldMessenger.of(context).showSnackBar(
// // // // //         SnackBar(content: Text('تعذر تحديث حالة الإنتاج: $e')),
// // // // //       );
// // // // //     }
// // // // //   }

// // // // //   Widget _orderActionsCell(Map<String, dynamic> row) {
// // // // //     return Row(mainAxisSize: MainAxisSize.min, children: [
// // // // //       TextButton.icon(
// // // // //         onPressed: () => _runOrderAction(row, 'toggle'),
// // // // //         icon: const Icon(Icons.change_circle_outlined, color: Colors.teal, size: 18),
// // // // //         label: const Text('حالة الإنتاج'),
// // // // //       ),
// // // // //       TextButton.icon(
// // // // //         onPressed: () => _runOrderAction(row, 'edit'),
// // // // //         icon: const Icon(Icons.edit_note_rounded, color: Colors.blue, size: 18),
// // // // //         label: const Text('تعديل المقبول'),
// // // // //       ),
// // // // //     ]);
// // // // //   }

// // // // //   Widget _buildFilterHeader(String title, String colKey) {
// // // // //     bool isFiltered = activeFilters[colKey]?.isNotEmpty ?? false;
// // // // //     return InkWell(
// // // // //       onTap: () => _showFilterDialog(title, colKey),
// // // // //       child: Row(
// // // // //         mainAxisSize: MainAxisSize.min,
// // // // //         children: [
// // // // //           Text(title),
// // // // //           Icon(Icons.filter_alt, size: 16, color: isFiltered ? Colors.blue : Colors.grey[400]),
// // // // //         ],
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   @override
// // // // //   Widget build(BuildContext context) {
// // // // //     return Directionality(
// // // // //       textDirection: TextDirection.rtl,
// // // // //       child: Scaffold(
// // // // //         backgroundColor: Colors.grey[100],
// // // // //         appBar: AppBar(
// // // // //           title: const Text('تقرير التخطيط '),
// // // // //           centerTitle: true,
// // // // //           actions: [
// // // // //             IconButton(icon: const Icon(Icons.refresh), onPressed: loadReport)
// // // // //           ],
// // // // //         ),
// // // // //         body: Column(
// // // // //           children: [
// // // // //             _filtersSection(),
// // // // //             // _summaryCards(),
// // // // //             Expanded(
// // // // //               child: loading
// // // // //                   ? const Center(child: CircularProgressIndicator())
// // // // //                   : _tableSection(),
// // // // //             ),
// // // // //           ],
// // // // //         ),
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   Widget _filtersSection() {
// // // // //     return Card(
// // // // //       margin: const EdgeInsets.all(12),
// // // // //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
// // // // //       child: Padding(
// // // // //         padding: const EdgeInsets.all(12),
// // // // //         child: Column(
// // // // //           children: [
// // // // //             Row(
// // // // //               children: [
// // // // //                 const Text('الحالة: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
// // // // //                 Expanded(
// // // // //                   child: SingleChildScrollView(
// // // // //                     scrollDirection: Axis.horizontal,
// // // // //                     child: Row(
// // // // //                       children: ['انتظار', 'تحت التشغيل', 'انتهي', 'انتهى إنتاج'].map((s) {
// // // // //                         return Padding(
// // // // //                           padding: const EdgeInsets.symmetric(horizontal: 4),
// // // // //                           child: ChoiceChip(
// // // // //                             label: Text(s, style: const TextStyle(fontSize: 11)),
// // // // //                             selected: statusFilter == s,
// // // // //                             onSelected: (selected) {
// // // // //                               setState(() {
// // // // //                                 statusFilter = selected ? s : null;
// // // // //                                 // نقوم بإعادة معالجة البيانات الموجودة أصلاً
// // // // //                                 _processAndMergeData();
// // // // //                               });
// // // // //                             },
// // // // //                           ),
// // // // //                         );
// // // // //                       }).toList(),
// // // // //                     ),
// // // // //                   ),
// // // // //                 ),
// // // // //                 IconButton.filledTonal(
// // // // //                   onPressed: _showColumnsOptions,
// // // // //                   icon: const Icon(Icons.view_column_rounded),
// // // // //                 ),
// // // // //               ],
// // // // //             ),
// // // // //             const Divider(height: 20),
// // // // //             Row(
// // // // //               mainAxisAlignment: MainAxisAlignment.spaceAround,
// // // // //               children: [
// // // // //                 _dateItem('من', fromDate, () async {
// // // // //                   final picked = await showDatePicker(context: context, initialDate: fromDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
// // // // //                   if (picked != null) setState(() { fromDate = picked; loadReport(); });
// // // // //                 }),
// // // // //                 _dateItem('إلى', toDate, () async {
// // // // //                   final picked = await showDatePicker(context: context, initialDate: toDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
// // // // //                   if (picked != null) setState(() { toDate = picked; loadReport(); });
// // // // //                 }),
// // // // //                 TextButton.icon(
// // // // //                   onPressed: () {
// // // // //                     setState(() {
// // // // //                       activeFilters.clear();
// // // // //                       statusFilter = null;
// // // // //                       _processAndMergeData();
// // // // //                     });
// // // // //                   },
// // // // //                   icon: const Icon(Icons.filter_alt_off, size: 16,color: color_cancel,),
// // // // //                   label: const Text('مسح', style: TextStyle(fontSize: 12)),
// // // // //                 ),
// // // // //                  TextButton.icon(
// // // // //                   onPressed: () {
// // // // //                     setState(() {
// // // // //                 Navigator.of(context).push(
// // // // //                             MaterialPageRoute(
// // // // //                                 builder: (context) =>
// // // // //                                      const ReportsScreen()
                                 
// // // // //                           ));
// // // // //                     });
// // // // //                   },
// // // // //                   icon: const Icon(Icons.auto_mode, size: 16,color: color_finish,),
// // // // //                   label: const Text('التشغيل', style: TextStyle(fontSize: 12)),
// // // // //                 )

               
// // // // //               ],
// // // // //             ),
// // // // //           ],
// // // // //         ),
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   Widget _summaryCards() {
// // // // //     return Padding(
// // // // //       padding: const EdgeInsets.symmetric(horizontal: 12),
// // // // //       child: Row(
// // // // //         children: [
// // // // //           _cardInfo('إجمالي الوزن المعروض', formatNum(currentTotalWeight), Colors.teal),
// // // // //         ],
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   Widget _cardInfo(String title, String value, Color color) {
// // // // //     return Expanded(
// // // // //       child: Card(
// // // // //         color: color.withOpacity(0.05),
// // // // //         elevation: 0,
// // // // //         shape: RoundedRectangleBorder(side: BorderSide(color: color.withOpacity(0.2)), borderRadius: BorderRadius.circular(10)),
// // // // //         child: Padding(
// // // // //           padding: const EdgeInsets.all(10),
// // // // //           child: Column(
// // // // //             children: [
// // // // //               Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
// // // // //               Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
// // // // //             ],
// // // // //           ),
// // // // //         ),
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   Widget _tableSection() {
// // // // //     if (filteredData.isEmpty && !loading) return const Center(child: Padding(
// // // // //       padding: EdgeInsets.all(20.0),
// // // // //       child: Text('لا توجد بيانات تطابق الاختيارات'),
// // // // //     ));
    
// // // // //     return Card(
// // // // //       margin: const EdgeInsets.all(12),
// // // // //       clipBehavior: Clip.antiAlias,
// // // // //       child: Scrollbar(
// // // // //         controller: _verticalScrollController,
// // // // //         thumbVisibility: true,
// // // // //         child: SingleChildScrollView(
// // // // //           controller: _verticalScrollController,
// // // // //           primary: false,
// // // // //           scrollDirection: Axis.vertical,
// // // // //           child: SingleChildScrollView(
// // // // //             scrollDirection: Axis.horizontal,
// // // // //             child: DataTable(
// // // // //               headingRowColor: WidgetStateProperty.all(Colors.blueGrey[50]),
// // // // //               columnSpacing: 20,
// // // // //               horizontalMargin: 15,
// // // // //               columns: [
// // // // //                 DataColumn(label: _buildFilterHeader('الصنف', 'crop_name')),
// // // // //                 DataColumn(label: _buildFilterHeader('الدرجة', 'class')),
// // // // //                 const DataColumn(label: Text('الوزن الكلي')),
// // // // //                 const DataColumn(label: Text('إجراءات الطلبية')),
// // // // //                 ...selectedTextCols.where((c) => c != 'status').map((c) => DataColumn(label: _buildFilterHeader(textColumnsMap[c] ?? c, c))),
// // // // //                 ...selectedNumCols.map((c) => DataColumn(label: Text(numericColumnsMap[c] ?? c))),
// // // // //               ],
// // // // //               rows: [
// // // // //                 ...filteredData.map((row) {
// // // // //                   final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
// // // // //                   return DataRow(cells: [
// // // // //                     DataCell(Text(row['crop_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500))),
// // // // //                     DataCell(Text(row['class'] ?? '')),
// // // // //                     DataCell(Text(formatNum(row['net_weight']))),
// // // // //                     DataCell(_orderActionsCell(row)),
// // // // //                     ...selectedTextCols.where((c) => c != 'status').map((c) => DataCell(Text(extra[c]?.toString() ?? '-'))),
// // // // //                     ...selectedNumCols.map((c) => DataCell(Text(formatNum(extra[c])))),
// // // // //                   ]);
// // // // //                 }),
// // // // //                 // سطر الإجمالي النهائي
// // // // //                 DataRow(
// // // // //                   color: WidgetStateProperty.all(Colors.amber[50]),
// // // // //                   cells: [
// // // // //                     const DataCell(Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.bold))),
// // // // //                     const DataCell(Text('')),
// // // // //                     DataCell(Text(formatNum(currentTotalWeight), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
// // // // //                     const DataCell(Text('')),
// // // // //                     ...selectedTextCols.where((c) => c != 'status').map((_) => const DataCell(Text(''))),
// // // // //                     ...selectedNumCols.map((c) => DataCell(
// // // // //                       Text(formatNum(sumNumericColumn(c)), style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // //                     )),
// // // // //                   ],
// // // // //                 ),
// // // // //               ],
// // // // //             ),
// // // // //           ),
// // // // //         ),
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   void _showColumnsOptions() {
// // // // //     showDialog(
// // // // //       context: context,
// // // // //       builder: (context) => StatefulBuilder(
// // // // //         builder: (context, setLocal) => AlertDialog(
// // // // //           title: const Text('إعدادات الأعمدة'),
// // // // //           content: SingleChildScrollView(
// // // // //             child: Column(
// // // // //               mainAxisSize: MainAxisSize.min,
// // // // //               children: [
// // // // //                 ...textColumnsMap.entries.map((entry) => CheckboxListTile(
// // // // //                   title: Text(entry.value),
// // // // //                   value: selectedTextCols.contains(entry.key),
// // // // //                   onChanged: (v) => setLocal(() => v! ? selectedTextCols.add(entry.key) : selectedTextCols.remove(entry.key)),
// // // // //                 )),
// // // // //                 const Divider(),
// // // // //                 ...numericColumnsMap.entries.map((entry) => CheckboxListTile(
// // // // //                   title: Text(entry.value),
// // // // //                   value: selectedNumCols.contains(entry.key),
// // // // //                   onChanged: (v) => setLocal(() => v! ? selectedNumCols.add(entry.key) : selectedNumCols.remove(entry.key)),
// // // // //                 )),
// // // // //               ],
// // // // //             ),
// // // // //           ),
// // // // //           actions: [
// // // // //             ElevatedButton(onPressed: () { _saveColumns(); Navigator.pop(context); loadReport(); }, child: const Text('تطبيق')),
// // // // //           ],
// // // // //         ),
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   Widget _dateItem(String label, DateTime value, VoidCallback onPick) {
// // // // //     return InkWell(
// // // // //       onTap: onPick,
// // // // //       child: Column(
// // // // //         children: [
// // // // //           Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
// // // // //           Text(intl.DateFormat('yyyy-MM-dd').format(value), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
// // // // //         ],
// // // // //       ),
// // // // //     );
// // // // //   }
// // // // // }

// // // // // class _OrderAcceptedQuantityScreen extends StatefulWidget {
// // // // //   final SupabaseClient supabase;
// // // // //   final String serial;

// // // // //   const _OrderAcceptedQuantityScreen({
// // // // //     required this.supabase,
// // // // //     required this.serial,
// // // // //   });

// // // // //   @override
// // // // //   State<_OrderAcceptedQuantityScreen> createState() => _OrderAcceptedQuantityScreenState();
// // // // // }

// // // // // class _OrderAcceptedQuantityScreenState extends State<_OrderAcceptedQuantityScreen> {
// // // // //   bool loading = true;
// // // // //   bool saving = false;
// // // // //   List<Map<String, dynamic>> rows = [];
// // // // //   final Map<String, TextEditingController> controllers = {};
// // // // //   final Map<String, double> originalValues = {};

// // // // //   @override
// // // // //   void initState() {
// // // // //     super.initState();
// // // // //     _loadOrderLines();
// // // // //   }

// // // // //   @override
// // // // //   void dispose() {
// // // // //     for (final controller in controllers.values) {
// // // // //       controller.dispose();
// // // // //     }
// // // // //     super.dispose();
// // // // //   }

// // // // //   Future<void> _loadOrderLines() async {
// // // // //     try {
// // // // //       final result = await widget.supabase
// // // // //           .from('Stations_ActualSalesOrders')
// // // // //           .select('Serial, SubID, Items, Class, Count, CTNWeight, CTNType, Brand, PalletsCount')
// // // // //           .eq('Serial', widget.serial)
// // // // //           .order('SubID');

// // // // //       final ids = result.map((r) => r['SubID']).where((id) => id != null).toList();
// // // // //       List<dynamic> planningRows = [];
// // // // //       if (ids.isNotEmpty) {
// // // // //         planningRows = await widget.supabase
// // // // //             .from('Planning_Orders')
// // // // //             .select('order_id, accepted_quantity')
// // // // //             .inFilter('order_id', ids);
// // // // //       }
// // // // //       final acceptedById = <String, double>{};
// // // // //       for (final item in planningRows) {
// // // // //         acceptedById[item['order_id'].toString()] = (item['accepted_quantity'] as num?)?.toDouble() ?? 0;
// // // // //       }

// // // // //       rows = result.map<Map<String, dynamic>>((source) {
// // // // //         final row = Map<String, dynamic>.from(source);
// // // // //         final id = row['SubID'].toString();
// // // // //         final accepted = acceptedById[id] ?? (row['PalletsCount'] as num?)?.toDouble() ?? 0;
// // // // //         row['accepted_quantity'] = accepted;
// // // // //         controllers[id] = TextEditingController(text: accepted.toString());
// // // // //         originalValues[id] = accepted;
// // // // //         return row;
// // // // //       }).toList();

// // // // //       if (mounted) setState(() => loading = false);
// // // // //     } catch (e) {
// // // // //       if (mounted) {
// // // // //         setState(() => loading = false);
// // // // //         ScaffoldMessenger.of(context).showSnackBar(
// // // // //           SnackBar(content: Text('خطأ في تحميل تفاصيل الطلبية: $e')),
// // // // //         );
// // // // //       }
// // // // //     }
// // // // //   }

// // // // //   Future<void> _save() async {
// // // // //     if (saving) return;
// // // // //     final changes = <Map<String, dynamic>>[];
// // // // //     for (final row in rows) {
// // // // //       final id = row['SubID'].toString();
// // // // //       final value = double.tryParse(controllers[id]!.text.trim());
// // // // //       if (value == null || value < 0) {
// // // // //         ScaffoldMessenger.of(context).showSnackBar(
// // // // //           const SnackBar(content: Text('يرجى إدخال كمية صحيحة أكبر من أو تساوي صفر')),
// // // // //         );
// // // // //         return;
// // // // //       }
// // // // //       if ((value - (originalValues[id] ?? 0)).abs() > 0.000001) {
// // // // //         changes.add({'id': row['SubID'], 'value': value, 'source': row});
// // // // //       }
// // // // //     }

// // // // //     setState(() => saving = true);
// // // // //     try {
// // // // //       for (final change in changes) {
// // // // //         final updated = await widget.supabase
// // // // //             .from('Planning_Orders')
// // // // //             .update({'accepted_quantity': change['value']})
// // // // //             .eq('order_id', change['id'])
// // // // //             .select('order_id');
// // // // //         if (updated.isEmpty) {
// // // // //           await widget.supabase.from('Planning_Orders').insert({
// // // // //             'order_id': change['id'],
// // // // //             'accepted_quantity': change['value'],
// // // // //           });
// // // // //         }
// // // // //       }
// // // // //       if (!mounted) return;
// // // // //       ScaffoldMessenger.of(context).showSnackBar(
// // // // //         SnackBar(content: Text('تم حفظ ${changes.length} تعديل')),
// // // // //       );
// // // // //       Navigator.pop(context, true);
// // // // //     } catch (e) {
// // // // //       if (mounted) {
// // // // //         setState(() => saving = false);
// // // // //         ScaffoldMessenger.of(context).showSnackBar(
// // // // //           SnackBar(content: Text('تعذر حفظ الكميات: $e')),
// // // // //         );
// // // // //       }
// // // // //     }
// // // // //   }

// // // // //   String _value(dynamic value) => value?.toString() ?? '-';

// // // // //   @override
// // // // //   Widget build(BuildContext context) {
// // // // //     return Directionality(
// // // // //       textDirection: TextDirection.rtl,
// // // // //       child: Scaffold(
// // // // //         appBar: AppBar(
// // // // //           title: Text('تعديل الكمية المقبولة - ${widget.serial}'),
// // // // //           actions: [
// // // // //             IconButton(
// // // // //               tooltip: 'حفظ التعديلات',
// // // // //               onPressed: loading || saving ? null : _save,
// // // // //               icon: saving
// // // // //                   ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
// // // // //                   : const Icon(Icons.save),
// // // // //             ),
// // // // //           ],
// // // // //         ),
// // // // //         body: loading
// // // // //             ? const Center(child: CircularProgressIndicator())
// // // // //             : rows.isEmpty
// // // // //                 ? const Center(child: Text('لا توجد أسطر لهذه الطلبية'))
// // // // //                 : Column(
// // // // //                     children: [
// // // // //                       Padding(
// // // // //                         padding: const EdgeInsets.all(12),
// // // // //                         child: Align(
// // // // //                           alignment: Alignment.centerRight,
// // // // //                           child: Text('رقم الطلبية: ${widget.serial}  |  عدد الأسطر: ${rows.length}',
// // // // //                               style: const TextStyle(fontWeight: FontWeight.bold)),
// // // // //                         ),
// // // // //                       ),
// // // // //                       Expanded(
// // // // //                         child: SingleChildScrollView(
// // // // //                           child: SingleChildScrollView(
// // // // //                             scrollDirection: Axis.horizontal,
// // // // //                             child: DataTable(
// // // // //                               columns: const [
// // // // //                                 DataColumn(label: Text('السريال')),
// // // // //                                 DataColumn(label: Text('الصنف')),
// // // // //                                 DataColumn(label: Text('الدرجة')),
// // // // //                                 DataColumn(label: Text('الحجم')),
// // // // //                                 DataColumn(label: Text('وزن الكرتونة')),
// // // // //                                 DataColumn(label: Text('نوع الكرتونة')),
// // // // //                                 DataColumn(label: Text('البراند')),
// // // // //                                 DataColumn(label: Text('كمية الطلبية')),
// // // // //                                 DataColumn(label: Text('الكمية المقبولة')),
// // // // //                               ],
// // // // //                               rows: rows.map((row) {
// // // // //                                 final id = row['SubID'].toString();
// // // // //                                 return DataRow(cells: [
// // // // //                                   DataCell(Text(_value(row['Serial']))),
// // // // //                                   DataCell(Text(_value(row['Items']))),
// // // // //                                   DataCell(Text(_value(row['Class']))),
// // // // //                                   DataCell(Text(_value(row['Count']))),
// // // // //                                   DataCell(Text(_value(row['CTNWeight']))),
// // // // //                                   DataCell(Text(_value(row['CTNType']))),
// // // // //                                   DataCell(Text(_value(row['Brand']))),
// // // // //                                   DataCell(Text(_value(row['PalletsCount']))),
// // // // //                                   DataCell(SizedBox(
// // // // //                                     width: 125,
// // // // //                                     child: TextField(
// // // // //                                       controller: controllers[id],
// // // // //                                       keyboardType: const TextInputType.numberWithOptions(decimal: true),
// // // // //                                       decoration: const InputDecoration(
// // // // //                                         isDense: true,
// // // // //                                         border: OutlineInputBorder(),
// // // // //                                       ),
// // // // //                                     ),
// // // // //                                   )),
// // // // //                                 ]);
// // // // //                               }).toList(),
// // // // //                             ),
// // // // //                           ),
// // // // //                         ),
// // // // //                       ),
// // // // //                     ],
// // // // //                   ),
// // // // //       ),
// // // // //     );
// // // // //   }
// // // // // }

// // // // import 'package:flutter/material.dart';
// // // // import 'package:intl/intl.dart' as intl;
// // // // import 'package:manageon/global.dart';
// // // // import 'package:manageon/station/Operation/OperationReportsScreen.dart';
// // // // import 'package:supabase_flutter/supabase_flutter.dart';
// // // // import 'package:shared_preferences/shared_preferences.dart';

// // // // class PlanninReportScreen extends StatefulWidget {
// // // //   const PlanninReportScreen({super.key});

// // // //   @override
// // // //   State<PlanninReportScreen> createState() => _FarzaReportScreenState();
// // // // }

// // // // class _FarzaReportScreenState extends State<PlanninReportScreen> {
// // // //   final supabase = Supabase.instance.client;
// // // //   final ScrollController _verticalScrollController = ScrollController();

// // // //   @override
// // // //   void dispose() {
// // // //     _verticalScrollController.dispose();
// // // //     super.dispose();
// // // //   }

// // // //   DateTime fromDate = DateTime(2026, 11, 1);
// // // //   DateTime toDate = DateTime.now();
  
// // // //   // فلتر الحالة
// // // //   String? statusFilter; 

// // // //   final Map<String, String> textColumnsMap = {
// // // //     'Date': 'التاريخ',
// // // //     'ShippingDate': 'تاريخ الشحن',
// // // //     'Country': 'الدولة',
// // // //     'Count': 'الحجم',
// // // //     'CTNType': 'نوع الكرتون',
// // // //     'CTNWeight': 'وزن الكرتون',
// // // //     'Brand': 'الماركه',
// // // //     'Serial': 'رقم الطلبية',
// // // //   };

// // // //   final Map<String, String> numericColumnsMap = {
// // // //     'PalletsCount': 'كمية الطلبية',
// // // //     'Production_Pallet': 'كمية الانتاج',
// // // //     'Shipping_Pallet': 'كمية المشحون',
// // // //     'accepted_quantity': 'كمية الطلبية المقبولة',
// // // //     'balance': 'مطلوب إنتاجه',
// // // //     'required_shipping': 'مطلوب شحنه',
// // // //     'production_shipping_balance': 'الرصيد',
// // // //   };

// // // //   // أعمدة تُجمع دائماً لحساب المؤشرات حتى لو كانت مخفية من إعدادات العرض.
// // // //   static const List<String> _requiredSumColumns = [
// // // //     'accepted_quantity',
// // // //     'Production_Pallet',
// // // //     'Shipping_Pallet',
// // // //     'balance',
// // // //     'required_shipping',
// // // //     'production_shipping_balance',
// // // //   ];

// // // //   List<String> selectedTextCols = [];
// // // //   List<String> selectedNumCols = [];

// // // //   List rawReportData = []; // البيانات الخام من السيرفر
// // // //   List mergedData = [];   // البيانات بعد الدمج
// // // //   List filteredData = []; // البيانات بعد الفلترة النهائية
// // // //   bool loading = false;

// // // //   Map<String, List<String>> activeFilters = {};

// // // //   @override
// // // //   void initState() {
// // // //     super.initState();
// // // //     _loadSavedColumns().then((_) {
// // // //       loadReport();
// // // //     });
// // // //   }

// // // //   Future<void> _loadSavedColumns() async {
// // // //     final prefs = await SharedPreferences.getInstance();
// // // //     setState(() {
// // // //       selectedTextCols = prefs.getStringList('selectedTextCols') ?? [];
// // // //       selectedNumCols = prefs.getStringList('selectedNumCols') ?? [];
// // // //     });
// // // //   }

// // // //   Future<void> _saveColumns() async {
// // // //     final prefs = await SharedPreferences.getInstance();
// // // //     await prefs.setStringList('selectedTextCols', selectedTextCols);
// // // //     await prefs.setStringList('selectedNumCols', selectedNumCols);
// // // //   }

// // // //   String formatNum(dynamic v, {bool isMoney = true}) {
// // // //     if (v == null) return isMoney ? '0.00' : '0';
// // // //     final formatter = intl.NumberFormat.decimalPattern();
// // // //     if (isMoney) {
// // // //       formatter.minimumFractionDigits = 2;
// // // //       formatter.maximumFractionDigits = 2;
// // // //     }
// // // //     return formatter.format(v is num ? v : double.tryParse(v.toString()) ?? 0);
// // // //   }

// // // //   Future<void> loadReport() async {
// // // //     setState(() => loading = true);
// // // //     try {
// // // //       // نرسل الـ status دائماً ضمن الـ group_columns للسيرفر لكي يعيد لنا البيانات موزعة حسب الحالة
// // // //       // ثم نقوم نحن بالدمج أو الفلترة برمجياً لتجنب خطأ الـ RPC
// // // //       // Serial يظل عمود رقم الطلبية الظاهر، أما SubID فيُستخدم داخلياً داخل قاعدة البيانات.
// // // //       // نطلب الحالتين دائماً حتى يعمل فلتر الحالة وانتهاء الإنتاج قبل الدمج.
// // // //       List<String> rpcGroupCols = List.from(selectedTextCols);
// // // //       if (!rpcGroupCols.contains('status')) rpcGroupCols.add('status');
// // // //       if (!rpcGroupCols.contains('production_finished')) {
// // // //         rpcGroupCols.add('production_finished');
// // // //       }
// // // //       // نطلب Serial وSubID داخلياً لتوفير إجراءات على مستوى الطلبية،
// // // //       // دون إجبار المستخدم على إظهارهما كأعمدة في التقرير.
// // // //       if (!rpcGroupCols.contains('Serial')) rpcGroupCols.add('Serial');
// // // //       if (!rpcGroupCols.contains('SubID')) rpcGroupCols.add('SubID');

// // // //       // نرسل أعمدة الحساب الأساسية حتى لو لم يختر المستخدم إظهارها.
// // // //       final rpcSumCols = <String>{
// // // //         ...selectedNumCols,
// // // //         ..._requiredSumColumns,
// // // //       }.toList();

// // // //       final res = await supabase.rpc(
// // // //         'get_planning_report',
// // // //         params: {
// // // //           'p_date_from': intl.DateFormat('yyyy-MM-dd').format(fromDate),
// // // //           'p_date_to': intl.DateFormat('yyyy-MM-dd').format(toDate),
// // // //           'p_crop_name': null, 
// // // //           'p_crop_class': null,
// // // //           'p_group_columns': rpcGroupCols,
// // // //           'p_sum_columns': rpcSumCols,
// // // //         },
// // // //       );
      
// // // //       setState(() {
// // // //         rawReportData = List.from(res);
// // // //         _processAndMergeData();
// // // //         loading = false;
// // // //       });
// // // //     } catch (e) {
// // // //       setState(() => loading = false);
// // // //       if (mounted) {
// // // //         ScaffoldMessenger.of(context).showSnackBar(
// // // //           SnackBar(content: Text('خطأ في تحميل التقرير: $e')),
// // // //         );
// // // //       }
// // // //     }
// // // //   }

// // // //   void _addOrderReference(Map<String, dynamic> target, Map<String, dynamic> extra) {
// // // //     final serial = extra['Serial']?.toString();
// // // //     final subId = extra['SubID'];
// // // //     if (serial == null || serial.isEmpty || subId == null) return;
// // // //     final refs = (target['_orderRefs'] as List<Map<String, dynamic>>?) ?? <Map<String, dynamic>>[];
// // // //     final exists = refs.any((r) => r['SubID'].toString() == subId.toString());
// // // //     if (!exists) {
// // // //       refs.add({'Serial': serial, 'SubID': subId});
// // // //       target['_orderRefs'] = refs;
// // // //     }
// // // //   }

// // // //   // دالة دمج الأسطر المتشابهة وجمع القيم الرقمية مع مراعاة فلتر الحالة
// // // //   void _processAndMergeData() {
// // // //     Map<String, Map<String, dynamic>> grouped = {};

// // // //     for (var row in rawReportData) {
// // // //       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
      
// // // //       // فلتر الحالات التشغيلية يعتمد على status، أما (انتهى إنتاج) فيعتمد على Boolean مستقل.
// // // //       if (statusFilter == 'انتهى إنتاج') {
// // // //         if (extra['production_finished'] != true) continue;
// // // //       } else if (statusFilter != null && extra['status'] != statusFilter) {
// // // //         continue;
// // // //       }

// // // //       // ننشئ "مفتاح فريد" للسطر بناءً على الأعمدة النصية المختارة (بدون الحالة)
// // // //       String groupKey = "${row['crop_name']}_${row['class']}";
// // // //       for (var col in selectedTextCols) {
// // // //         if (col != 'status') {
// // // //           groupKey += "_${extra[col] ?? ''}";
// // // //         }
// // // //       }

// // // //       if (!grouped.containsKey(groupKey)) {
// // // //         grouped[groupKey] = {
// // // //           'crop_name': row['crop_name'],
// // // //           'class': row['class'],
// // // //           'net_weight': (row['net_weight'] ?? 0) as num,
// // // //           'extra_columns': Map<String, dynamic>.from(extra),
// // // //           '_orderRefs': <Map<String, dynamic>>[],
// // // //         };
// // // //       } else {
// // // //         grouped[groupKey]!['net_weight'] += (row['net_weight'] ?? 0) as num;
        
// // // //         Map<String, dynamic> existingExtra = grouped[groupKey]!['extra_columns'];
// // // //         for (var numCol in {...selectedNumCols, ..._requiredSumColumns}) {
// // // //           num val = num.tryParse(extra[numCol]?.toString() ?? '0') ?? 0;
// // // //           num current = num.tryParse(existingExtra[numCol]?.toString() ?? '0') ?? 0;
// // // //           existingExtra[numCol] = current + val;
// // // //         }
// // // //       }
// // // //       _addOrderReference(grouped[groupKey]!, extra);
// // // //     }

// // // //     mergedData = grouped.values.toList();
// // // //     _applyLocalFilters();
// // // //   }

// // // //   void _applyLocalFilters() {
// // // //     setState(() {
// // // //       filteredData = mergedData.where((row) {
// // // //         bool match = true;
// // // //         final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};

// // // //         activeFilters.forEach((colKey, selectedValues) {
// // // //           if (selectedValues.isNotEmpty) {
// // // //             String rowValue = "";
// // // //             if (colKey == 'crop_name') {
// // // //               rowValue = row['crop_name']?.toString() ?? "";
// // // //             } else if (colKey == 'class') {
// // // //               rowValue = row['class']?.toString() ?? "";
// // // //             } else {
// // // //               rowValue = extra[colKey]?.toString() ?? "";
// // // //             }
// // // //             if (!selectedValues.contains(rowValue)) match = false;
// // // //           }
// // // //         });
        
// // // //         return match;
// // // //       }).toList();
// // // //     });
// // // //   }

// // // //   num get currentTotalWeight => filteredData.fold(0, (s, e) => s + (e['net_weight'] ?? 0));

// // // //   num sumNumericColumn(String columnName) {
// // // //     if (filteredData.isEmpty) return 0;
// // // //     return filteredData.fold(0, (s, e) {
// // // //       final extra = e['extra_columns'] as Map<String, dynamic>? ?? {};
// // // //       final val = extra[columnName];
// // // //       return s + (val is num ? val : (double.tryParse(val?.toString() ?? '0') ?? 0));
// // // //     });
// // // //   }

// // // //   void _showFilterDialog(String title, String colKey) {
// // // //     Set<String> uniqueValues = {};
// // // //     for (var row in mergedData) {
// // // //       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
// // // //       if (colKey == 'crop_name') uniqueValues.add(row['crop_name']?.toString() ?? "");
// // // //       else if (colKey == 'class') uniqueValues.add(row['class']?.toString() ?? "");
// // // //       else uniqueValues.add(extra[colKey]?.toString() ?? "");
// // // //     }
    
// // // //     List<String> sortedList = uniqueValues.where((v) => v.isNotEmpty).toList()..sort();
// // // //     List<String> tempSelected = List.from(activeFilters[colKey] ?? []);
// // // //     String dialogSearchQuery = "";

// // // //     showDialog(
// // // //       context: context,
// // // //       builder: (context) => StatefulBuilder(
// // // //         builder: (context, setDialogState) {
// // // //           List<String> filteredList = sortedList
// // // //               .where((item) => item.toLowerCase().contains(dialogSearchQuery.toLowerCase()))
// // // //               .toList();

// // // //           return AlertDialog(
// // // //             title: Text('فلترة $title'),
// // // //             content: SizedBox(
// // // //               width: double.maxFinite,
// // // //               child: Column(
// // // //                 mainAxisSize: MainAxisSize.min,
// // // //                 children: [
// // // //                   TextField(
// // // //                     decoration: const InputDecoration(
// // // //                       hintText: 'بحث داخل القائمة...',
// // // //                       prefixIcon: Icon(Icons.search),
// // // //                       border: OutlineInputBorder(),
// // // //                     ),
// // // //                     onChanged: (v) => setDialogState(() => dialogSearchQuery = v),
// // // //                   ),
// // // //                   const SizedBox(height: 10),
// // // //                   ConstrainedBox(
// // // //                     constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
// // // //                     child: ListView.builder(
// // // //                       shrinkWrap: true,
// // // //                       itemCount: filteredList.length,
// // // //                       itemBuilder: (context, index) {
// // // //                         final val = filteredList[index];
// // // //                         return CheckboxListTile(
// // // //                           title: Text(val),
// // // //                           value: tempSelected.contains(val),
// // // //                           onChanged: (checked) {
// // // //                             setDialogState(() {
// // // //                               if (checked!) tempSelected.add(val);
// // // //                               else tempSelected.remove(val);
// // // //                             });
// // // //                           },
// // // //                         );
// // // //                       },
// // // //                     ),
// // // //                   ),
// // // //                 ],
// // // //               ),
// // // //             ),
// // // //             actions: [
// // // //               TextButton(
// // // //                 onPressed: () {
// // // //                   setState(() {
// // // //                     activeFilters[colKey] = [];
// // // //                     _applyLocalFilters();
// // // //                   });
// // // //                   Navigator.pop(context);
// // // //                 },
// // // //                 child: const Text('إلغاء الكل', style: TextStyle(color: Colors.red)),
// // // //               ),
// // // //               ElevatedButton(
// // // //                 onPressed: () {
// // // //                   setState(() {
// // // //                     activeFilters[colKey] = tempSelected;
// // // //                     _applyLocalFilters();
// // // //                   });
// // // //                   Navigator.pop(context);
// // // //                 },
// // // //                 child: const Text('تطبيق'),
// // // //               ),
// // // //             ],
// // // //           );
// // // //         },
// // // //       ),
// // // //     );
// // // //   }

// // // //   Future<void> _runOrderAction(Map<String, dynamic> row, String action) async {
// // // //     final refs = (row['_orderRefs'] as List<Map<String, dynamic>>?) ?? [];
// // // //     final serials = refs.map((e) => e['Serial'].toString()).toSet().toList()..sort();
// // // //     if (serials.isEmpty) {
// // // //       ScaffoldMessenger.of(context).showSnackBar(
// // // //         const SnackBar(content: Text('لا يوجد رقم طلبية مرتبط بهذا الصف')),
// // // //       );
// // // //       return;
// // // //     }

// // // //     String? selectedSerial;
// // // //     if (serials.length == 1) {
// // // //       selectedSerial = serials.first;
// // // //     } else {
// // // //       selectedSerial = await showDialog<String>(
// // // //         context: context,
// // // //         builder: (dialogContext) => AlertDialog(
// // // //           title: const Text('اختر رقم الطلبية'),
// // // //           content: SizedBox(
// // // //             width: 320,
// // // //             child: ListView(shrinkWrap: true, children: serials.map((serial) => ListTile(
// // // //               title: Text(serial),
// // // //               onTap: () => Navigator.pop(dialogContext, serial),
// // // //             )).toList()),
// // // //           ),
// // // //         ),
// // // //       );
// // // //     }
// // // //     if (selectedSerial == null || !mounted) return;

// // // //     if (action == 'edit') {
// // // //       final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
// // // //         builder: (_) => _OrderAcceptedQuantityScreen(
// // // //           supabase: supabase,
// // // //           serial: selectedSerial!,
// // // //         ),
// // // //       ));
// // // //       if (saved == true && mounted) loadReport();
// // // //     } else {
// // // //       await _toggleProductionFinished(selectedSerial);
// // // //     }
// // // //   }

// // // //   Future<void> _toggleProductionFinished(String serial) async {
// // // //     try {
// // // //       final orderLines = await supabase
// // // //           .from('Stations_ActualSalesOrders')
// // // //           .select('SubID')
// // // //           .eq('Serial', serial);
// // // //       final ids = orderLines.map((e) => e['SubID']).where((e) => e != null).toSet().toList();
// // // //       if (ids.isEmpty) throw Exception('لا توجد أسطر مرتبطة بالطلبية');

// // // //       final planningRows = await supabase
// // // //           .from('Planning_Orders')
// // // //           .select('order_id, production_finished')
// // // //           .inFilter('order_id', ids);
// // // //       final states = planningRows.map((e) => e['production_finished'] == true).toList();
// // // //       final allFinished = states.length == ids.length && states.every((v) => v);
// // // //       await _setProductionFinished(serial, !allFinished);
// // // //     } catch (e) {
// // // //       if (!mounted) return;
// // // //       ScaffoldMessenger.of(context).showSnackBar(
// // // //         SnackBar(content: Text('تعذر قراءة حالة الإنتاج: $e')),
// // // //       );
// // // //     }
// // // //   }

// // // //   Future<void> _setProductionFinished(String serial, bool finished) async {
// // // //     try {
// // // //       final orderLines = await supabase
// // // //           .from('Stations_ActualSalesOrders')
// // // //           .select('SubID, PalletsCount')
// // // //           .eq('Serial', serial);

// // // //       if (orderLines.isEmpty) {
// // // //         throw Exception('لم يتم العثور على أسطر الطلبية $serial');
// // // //       }

// // // //       for (final line in orderLines) {
// // // //         final subId = line['SubID'];
// // // //         if (subId == null) continue;
// // // //         final updated = await supabase
// // // //             .from('Planning_Orders')
// // // //             .update({'production_finished': finished})
// // // //             .eq('order_id', subId)
// // // //             .select('order_id');

// // // //         // احتياطاً إذا لم ينشئ التريجر السجل لأي سبب.
// // // //         if (updated.isEmpty) {
// // // //           await supabase.from('Planning_Orders').insert({
// // // //             'order_id': subId,
// // // //             'production_finished': finished,
// // // //             'accepted_quantity': (line['PalletsCount'] as num?)?.toDouble() ?? 0,
// // // //           });
// // // //         }
// // // //       }

// // // //       if (!mounted) return;
// // // //       ScaffoldMessenger.of(context).showSnackBar(SnackBar(
// // // //         content: Text(finished ? 'تم تغيير حالة الطلبية إلى انتهى إنتاج' : 'تمت إعادة الطلبية إلى تحت التشغيل'),
// // // //       ));
// // // //       await loadReport();
// // // //     } catch (e) {
// // // //       if (!mounted) return;
// // // //       ScaffoldMessenger.of(context).showSnackBar(
// // // //         SnackBar(content: Text('تعذر تحديث حالة الإنتاج: $e')),
// // // //       );
// // // //     }
// // // //   }

// // // //   Widget _orderActionsCell(Map<String, dynamic> row) {
// // // //     return Row(mainAxisSize: MainAxisSize.min, children: [
// // // //       TextButton.icon(
// // // //         onPressed: () => _runOrderAction(row, 'toggle'),
// // // //         icon: const Icon(Icons.change_circle_outlined, color: Colors.teal, size: 18),
// // // //         label: const Text('حالة الإنتاج'),
// // // //       ),
// // // //       TextButton.icon(
// // // //         onPressed: () => _runOrderAction(row, 'edit'),
// // // //         icon: const Icon(Icons.edit_note_rounded, color: Colors.blue, size: 18),
// // // //         label: const Text('تعديل المقبول'),
// // // //       ),
// // // //     ]);
// // // //   }

// // // //   Widget _buildFilterHeader(String title, String colKey) {
// // // //     bool isFiltered = activeFilters[colKey]?.isNotEmpty ?? false;
// // // //     return InkWell(
// // // //       onTap: () => _showFilterDialog(title, colKey),
// // // //       child: Row(
// // // //         mainAxisSize: MainAxisSize.min,
// // // //         children: [
// // // //           Text(title),
// // // //           Icon(Icons.filter_alt, size: 16, color: isFiltered ? Colors.blue : Colors.grey[400]),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     return Directionality(
// // // //       textDirection: TextDirection.rtl,
// // // //       child: Scaffold(
// // // //         backgroundColor: Colors.grey[100],
// // // //         appBar: AppBar(
// // // //           title: const Text('تقرير التخطيط '),
// // // //           centerTitle: true,
// // // //           actions: [
// // // //             IconButton(icon: const Icon(Icons.refresh), onPressed: loadReport)
// // // //           ],
// // // //         ),
// // // //         body: Column(
// // // //           children: [
// // // //             _filtersSection(),
// // // //             // _summaryCards(),
// // // //             Expanded(
// // // //               child: loading
// // // //                   ? const Center(child: CircularProgressIndicator())
// // // //                   : _tableSection(),
// // // //             ),
// // // //           ],
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _filtersSection() {
// // // //     return Card(
// // // //       margin: const EdgeInsets.all(12),
// // // //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
// // // //       child: Padding(
// // // //         padding: const EdgeInsets.all(12),
// // // //         child: Column(
// // // //           children: [
// // // //             Row(
// // // //               children: [
// // // //                 const Text('الحالة: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
// // // //                 Expanded(
// // // //                   child: SingleChildScrollView(
// // // //                     scrollDirection: Axis.horizontal,
// // // //                     child: Row(
// // // //                       children: ['انتظار', 'تحت التشغيل', 'انتهي', 'انتهى إنتاج'].map((s) {
// // // //                         return Padding(
// // // //                           padding: const EdgeInsets.symmetric(horizontal: 4),
// // // //                           child: ChoiceChip(
// // // //                             label: Text(s, style: const TextStyle(fontSize: 11)),
// // // //                             selected: statusFilter == s,
// // // //                             onSelected: (selected) {
// // // //                               setState(() {
// // // //                                 statusFilter = selected ? s : null;
// // // //                                 // نقوم بإعادة معالجة البيانات الموجودة أصلاً
// // // //                                 _processAndMergeData();
// // // //                               });
// // // //                             },
// // // //                           ),
// // // //                         );
// // // //                       }).toList(),
// // // //                     ),
// // // //                   ),
// // // //                 ),
// // // //                 IconButton.filledTonal(
// // // //                   onPressed: _showColumnsOptions,
// // // //                   icon: const Icon(Icons.view_column_rounded),
// // // //                 ),
// // // //               ],
// // // //             ),
// // // //             const Divider(height: 20),
// // // //             Row(
// // // //               mainAxisAlignment: MainAxisAlignment.spaceAround,
// // // //               children: [
// // // //                 _dateItem('من', fromDate, () async {
// // // //                   final picked = await showDatePicker(context: context, initialDate: fromDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
// // // //                   if (picked != null) setState(() { fromDate = picked; loadReport(); });
// // // //                 }),
// // // //                 _dateItem('إلى', toDate, () async {
// // // //                   final picked = await showDatePicker(context: context, initialDate: toDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
// // // //                   if (picked != null) setState(() { toDate = picked; loadReport(); });
// // // //                 }),
// // // //                 TextButton.icon(
// // // //                   onPressed: () {
// // // //                     setState(() {
// // // //                       activeFilters.clear();
// // // //                       statusFilter = null;
// // // //                       _processAndMergeData();
// // // //                     });
// // // //                   },
// // // //                   icon: const Icon(Icons.filter_alt_off, size: 16,color: color_cancel,),
// // // //                   label: const Text('مسح', style: TextStyle(fontSize: 12)),
// // // //                 ),
// // // //                  TextButton.icon(
// // // //                   onPressed: () {
// // // //                     setState(() {
// // // //                 Navigator.of(context).push(
// // // //                             MaterialPageRoute(
// // // //                                 builder: (context) =>
// // // //                                      const ReportsScreen()
                                 
// // // //                           ));
// // // //                     });
// // // //                   },
// // // //                   icon: const Icon(Icons.auto_mode, size: 16,color: color_finish,),
// // // //                   label: const Text('التشغيل', style: TextStyle(fontSize: 12)),
// // // //                 )

               
// // // //               ],
// // // //             ),
// // // //           ],
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _summaryCards() {
// // // //     return Padding(
// // // //       padding: const EdgeInsets.symmetric(horizontal: 12),
// // // //       child: Row(
// // // //         children: [
// // // //           _cardInfo('إجمالي الوزن المعروض', formatNum(currentTotalWeight), Colors.teal),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _cardInfo(String title, String value, Color color) {
// // // //     return Expanded(
// // // //       child: Card(
// // // //         color: color.withOpacity(0.05),
// // // //         elevation: 0,
// // // //         shape: RoundedRectangleBorder(side: BorderSide(color: color.withOpacity(0.2)), borderRadius: BorderRadius.circular(10)),
// // // //         child: Padding(
// // // //           padding: const EdgeInsets.all(10),
// // // //           child: Column(
// // // //             children: [
// // // //               Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
// // // //               Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
// // // //             ],
// // // //           ),
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }

// // // //   Color _calculatedColumnColor(String column) {
// // // //     switch (column) {
// // // //       case 'balance':
// // // //         return Colors.blue;
// // // //       case 'required_shipping':
// // // //         return Colors.deepOrange;
// // // //       case 'production_shipping_balance':
// // // //         return Colors.teal;
// // // //       default:
// // // //         return Colors.transparent;
// // // //     }
// // // //   }

// // // //   DataCell _numericDataCell(String column, dynamic value, {bool bold = false}) {
// // // //     final color = _calculatedColumnColor(column);
// // // //     final isCalculated = color != Colors.transparent;
// // // //     return DataCell(
// // // //       Container(
// // // //         alignment: Alignment.center,
// // // //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
// // // //         decoration: isCalculated
// // // //             ? BoxDecoration(
// // // //                 color: color.withOpacity(0.10),
// // // //                 borderRadius: BorderRadius.circular(8),
// // // //                 border: Border.all(color: color.withOpacity(0.28)),
// // // //               )
// // // //             : null,
// // // //         child: Text(
// // // //           formatNum(value),
// // // //           style: TextStyle(
// // // //             color: isCalculated ? color : null,
// // // //             fontWeight: bold || isCalculated ? FontWeight.bold : FontWeight.normal,
// // // //           ),
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _tableSection() {
// // // //     if (filteredData.isEmpty && !loading) return const Center(child: Padding(
// // // //       padding: EdgeInsets.all(20.0),
// // // //       child: Text('لا توجد بيانات تطابق الاختيارات'),
// // // //     ));
    
// // // //     return Card(
// // // //       margin: const EdgeInsets.all(12),
// // // //       clipBehavior: Clip.antiAlias,
// // // //       child: Scrollbar(
// // // //         controller: _verticalScrollController,
// // // //         thumbVisibility: true,
// // // //         child: SingleChildScrollView(
// // // //           controller: _verticalScrollController,
// // // //           primary: false,
// // // //           scrollDirection: Axis.vertical,
// // // //           child: SingleChildScrollView(
// // // //             scrollDirection: Axis.horizontal,
// // // //             child: DataTable(
// // // //               headingRowColor: WidgetStateProperty.all(Colors.blueGrey[50]),
// // // //               columnSpacing: 20,
// // // //               horizontalMargin: 15,
// // // //               columns: [
// // // //                 DataColumn(label: _buildFilterHeader('الصنف', 'crop_name')),
// // // //                 DataColumn(label: _buildFilterHeader('الدرجة', 'class')),
// // // //                 const DataColumn(label: Text('الوزن الكلي')),
// // // //                 const DataColumn(label: Text('إجراءات الطلبية')),
// // // //                 ...selectedTextCols.where((c) => c != 'status').map((c) => DataColumn(label: _buildFilterHeader(textColumnsMap[c] ?? c, c))),
// // // //                 ...selectedNumCols.map((c) => DataColumn(label: Text(numericColumnsMap[c] ?? c))),
// // // //               ],
// // // //               rows: [
// // // //                 ...filteredData.map((row) {
// // // //                   final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
// // // //                   return DataRow(cells: [
// // // //                     DataCell(Text(row['crop_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500))),
// // // //                     DataCell(Text(row['class'] ?? '')),
// // // //                     DataCell(Text(formatNum(row['net_weight']))),
// // // //                     DataCell(_orderActionsCell(row)),
// // // //                     ...selectedTextCols.where((c) => c != 'status').map((c) => DataCell(Text(extra[c]?.toString() ?? '-'))),
// // // //                     ...selectedNumCols.map((c) => _numericDataCell(c, extra[c])),
// // // //                   ]);
// // // //                 }),
// // // //                 // سطر الإجمالي النهائي
// // // //                 DataRow(
// // // //                   color: WidgetStateProperty.all(Colors.amber[50]),
// // // //                   cells: [
// // // //                     const DataCell(Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.bold))),
// // // //                     const DataCell(Text('')),
// // // //                     DataCell(Text(formatNum(currentTotalWeight), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
// // // //                     const DataCell(Text('')),
// // // //                     ...selectedTextCols.where((c) => c != 'status').map((_) => const DataCell(Text(''))),
// // // //                     ...selectedNumCols.map((c) => _numericDataCell(c, sumNumericColumn(c), bold: true)),
// // // //                   ],
// // // //                 ),
// // // //               ],
// // // //             ),
// // // //           ),
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }

// // // //   void _showColumnsOptions() {
// // // //     showDialog(
// // // //       context: context,
// // // //       builder: (context) => StatefulBuilder(
// // // //         builder: (context, setLocal) => AlertDialog(
// // // //           title: const Text('إعدادات الأعمدة'),
// // // //           content: SingleChildScrollView(
// // // //             child: Column(
// // // //               mainAxisSize: MainAxisSize.min,
// // // //               children: [
// // // //                 ...textColumnsMap.entries.map((entry) => CheckboxListTile(
// // // //                   title: Text(entry.value),
// // // //                   value: selectedTextCols.contains(entry.key),
// // // //                   onChanged: (v) => setLocal(() => v! ? selectedTextCols.add(entry.key) : selectedTextCols.remove(entry.key)),
// // // //                 )),
// // // //                 const Divider(),
// // // //                 ...numericColumnsMap.entries.map((entry) => CheckboxListTile(
// // // //                   title: Text(entry.value),
// // // //                   value: selectedNumCols.contains(entry.key),
// // // //                   onChanged: (v) => setLocal(() => v! ? selectedNumCols.add(entry.key) : selectedNumCols.remove(entry.key)),
// // // //                 )),
// // // //               ],
// // // //             ),
// // // //           ),
// // // //           actions: [
// // // //             ElevatedButton(onPressed: () { _saveColumns(); Navigator.pop(context); loadReport(); }, child: const Text('تطبيق')),
// // // //           ],
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _dateItem(String label, DateTime value, VoidCallback onPick) {
// // // //     return InkWell(
// // // //       onTap: onPick,
// // // //       child: Column(
// // // //         children: [
// // // //           Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
// // // //           Text(intl.DateFormat('yyyy-MM-dd').format(value), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }
// // // // }

// // // // class _OrderAcceptedQuantityScreen extends StatefulWidget {
// // // //   final SupabaseClient supabase;
// // // //   final String serial;

// // // //   const _OrderAcceptedQuantityScreen({
// // // //     required this.supabase,
// // // //     required this.serial,
// // // //   });

// // // //   @override
// // // //   State<_OrderAcceptedQuantityScreen> createState() => _OrderAcceptedQuantityScreenState();
// // // // }

// // // // class _OrderAcceptedQuantityScreenState extends State<_OrderAcceptedQuantityScreen> {
// // // //   bool loading = true;
// // // //   bool saving = false;
// // // //   List<Map<String, dynamic>> rows = [];
// // // //   final Map<String, TextEditingController> controllers = {};
// // // //   final Map<String, double> originalValues = {};

// // // //   @override
// // // //   void initState() {
// // // //     super.initState();
// // // //     _loadOrderLines();
// // // //   }

// // // //   @override
// // // //   void dispose() {
// // // //     for (final controller in controllers.values) {
// // // //       controller.dispose();
// // // //     }
// // // //     super.dispose();
// // // //   }

// // // //   Future<void> _loadOrderLines() async {
// // // //     try {
// // // //       final result = await widget.supabase
// // // //           .from('Stations_ActualSalesOrders')
// // // //           .select('Serial, SubID, Items, Class, Count, CTNWeight, CTNType, Brand, PalletsCount')
// // // //           .eq('Serial', widget.serial)
// // // //           .order('SubID');

// // // //       final ids = result.map((r) => r['SubID']).where((id) => id != null).toList();
// // // //       List<dynamic> planningRows = [];
// // // //       if (ids.isNotEmpty) {
// // // //         planningRows = await widget.supabase
// // // //             .from('Planning_Orders')
// // // //             .select('order_id, accepted_quantity')
// // // //             .inFilter('order_id', ids);
// // // //       }
// // // //       final acceptedById = <String, double>{};
// // // //       for (final item in planningRows) {
// // // //         acceptedById[item['order_id'].toString()] = (item['accepted_quantity'] as num?)?.toDouble() ?? 0;
// // // //       }

// // // //       rows = result.map<Map<String, dynamic>>((source) {
// // // //         final row = Map<String, dynamic>.from(source);
// // // //         final id = row['SubID'].toString();
// // // //         final accepted = acceptedById[id] ?? (row['PalletsCount'] as num?)?.toDouble() ?? 0;
// // // //         row['accepted_quantity'] = accepted;
// // // //         controllers[id] = TextEditingController(text: accepted.toString());
// // // //         originalValues[id] = accepted;
// // // //         return row;
// // // //       }).toList();

// // // //       if (mounted) setState(() => loading = false);
// // // //     } catch (e) {
// // // //       if (mounted) {
// // // //         setState(() => loading = false);
// // // //         ScaffoldMessenger.of(context).showSnackBar(
// // // //           SnackBar(content: Text('خطأ في تحميل تفاصيل الطلبية: $e')),
// // // //         );
// // // //       }
// // // //     }
// // // //   }

// // // //   Future<void> _save() async {
// // // //     if (saving) return;
// // // //     final changes = <Map<String, dynamic>>[];
// // // //     for (final row in rows) {
// // // //       final id = row['SubID'].toString();
// // // //       final value = double.tryParse(controllers[id]!.text.trim());
// // // //       if (value == null || value < 0) {
// // // //         ScaffoldMessenger.of(context).showSnackBar(
// // // //           const SnackBar(content: Text('يرجى إدخال كمية صحيحة أكبر من أو تساوي صفر')),
// // // //         );
// // // //         return;
// // // //       }
// // // //       if ((value - (originalValues[id] ?? 0)).abs() > 0.000001) {
// // // //         changes.add({'id': row['SubID'], 'value': value, 'source': row});
// // // //       }
// // // //     }

// // // //     setState(() => saving = true);
// // // //     try {
// // // //       for (final change in changes) {
// // // //         final updated = await widget.supabase
// // // //             .from('Planning_Orders')
// // // //             .update({'accepted_quantity': change['value']})
// // // //             .eq('order_id', change['id'])
// // // //             .select('order_id');
// // // //         if (updated.isEmpty) {
// // // //           await widget.supabase.from('Planning_Orders').insert({
// // // //             'order_id': change['id'],
// // // //             'accepted_quantity': change['value'],
// // // //           });
// // // //         }
// // // //       }
// // // //       if (!mounted) return;
// // // //       ScaffoldMessenger.of(context).showSnackBar(
// // // //         SnackBar(content: Text('تم حفظ ${changes.length} تعديل')),
// // // //       );
// // // //       Navigator.pop(context, true);
// // // //     } catch (e) {
// // // //       if (mounted) {
// // // //         setState(() => saving = false);
// // // //         ScaffoldMessenger.of(context).showSnackBar(
// // // //           SnackBar(content: Text('تعذر حفظ الكميات: $e')),
// // // //         );
// // // //       }
// // // //     }
// // // //   }

// // // //   String _formatEditNumber(num value) => intl.NumberFormat('#,##0.##').format(value);

// // // //   Widget _editSummary(String title, String value) {
// // // //     return Column(
// // // //       crossAxisAlignment: CrossAxisAlignment.start,
// // // //       children: [
// // // //         Text(title, style: const TextStyle(fontSize: 11, color: Colors.black54)),
// // // //         Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
// // // //       ],
// // // //     );
// // // //   }

// // // //   Widget _detailItem(String label, dynamic value) {
// // // //     return Container(
// // // //       constraints: const BoxConstraints(minWidth: 105),
// // // //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// // // //       decoration: BoxDecoration(
// // // //         color: Colors.grey.withOpacity(0.07),
// // // //         borderRadius: BorderRadius.circular(9),
// // // //       ),
// // // //       child: Column(
// // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // //         mainAxisSize: MainAxisSize.min,
// // // //         children: [
// // // //           Text(label, style: const TextStyle(fontSize: 10, color: Colors.black54)),
// // // //           const SizedBox(height: 3),
// // // //           Text(_value(value), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _buildOrderLineCard(Map<String, dynamic> row, int index) {
// // // //     final id = row['SubID'].toString();
// // // //     final orderQty = (row['PalletsCount'] as num?)?.toDouble() ?? 0;
// // // //     return Card(
// // // //       elevation: 1,
// // // //       margin: EdgeInsets.zero,
// // // //       shape: RoundedRectangleBorder(
// // // //         borderRadius: BorderRadius.circular(14),
// // // //         side: BorderSide(color: Colors.grey.withOpacity(0.18)),
// // // //       ),
// // // //       child: Padding(
// // // //         padding: const EdgeInsets.all(13),
// // // //         child: Column(
// // // //           crossAxisAlignment: CrossAxisAlignment.start,
// // // //           children: [
// // // //             Row(
// // // //               children: [
// // // //                 CircleAvatar(
// // // //                   radius: 15,
// // // //                   backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.10),
// // // //                   child: Text('${index + 1}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 12)),
// // // //                 ),
// // // //                 const SizedBox(width: 9),
// // // //                 Expanded(
// // // //                   child: Text(
// // // //                     '${_value(row['Items'])} - ${_value(row['Class'])}',
// // // //                     style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
// // // //                   ),
// // // //                 ),
// // // //                 Text('SubID: $id', style: const TextStyle(fontSize: 10, color: Colors.black45)),
// // // //               ],
// // // //             ),
// // // //             const SizedBox(height: 12),
// // // //             Wrap(
// // // //               spacing: 8,
// // // //               runSpacing: 8,
// // // //               children: [
// // // //                 _detailItem('الحجم', row['Count']),
// // // //                 _detailItem('وزن الكرتونة', row['CTNWeight']),
// // // //                 _detailItem('نوع الكرتونة', row['CTNType']),
// // // //                 _detailItem('البراند', row['Brand']),
// // // //                 _detailItem('كمية الطلبية', _formatEditNumber(orderQty)),
// // // //               ],
// // // //             ),
// // // //             const SizedBox(height: 12),
// // // //             Container(
// // // //               padding: const EdgeInsets.all(11),
// // // //               decoration: BoxDecoration(
// // // //                 color: Colors.teal.withOpacity(0.07),
// // // //                 borderRadius: BorderRadius.circular(11),
// // // //                 border: Border.all(color: Colors.teal.withOpacity(0.22)),
// // // //               ),
// // // //               child: Row(
// // // //                 children: [
// // // //                   const Expanded(
// // // //                     child: Column(
// // // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // // //                       children: [
// // // //                         Text('الكمية المقبولة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
// // // //                         SizedBox(height: 3),
// // // //                         Text('يمكن تعديلها بشكل مستقل لهذا السطر', style: TextStyle(fontSize: 10, color: Colors.black54)),
// // // //                       ],
// // // //                     ),
// // // //                   ),
// // // //                   SizedBox(
// // // //                     width: 135,
// // // //                     child: TextField(
// // // //                       controller: controllers[id],
// // // //                       textAlign: TextAlign.center,
// // // //                       keyboardType: const TextInputType.numberWithOptions(decimal: true),
// // // //                       decoration: InputDecoration(
// // // //                         isDense: true,
// // // //                         filled: true,
// // // //                         fillColor: Theme.of(context).cardColor,
// // // //                         suffixText: 'كمية',
// // // //                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
// // // //                         contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
// // // //                       ),
// // // //                     ),
// // // //                   ),
// // // //                 ],
// // // //               ),
// // // //             ),
// // // //           ],
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }

// // // //   String _value(dynamic value) => value?.toString() ?? '-';

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     return Directionality(
// // // //       textDirection: TextDirection.rtl,
// // // //       child: Scaffold(
// // // //         appBar: AppBar(
// // // //           title: Text('تعديل الكمية المقبولة - ${widget.serial}'),
// // // //           actions: [
// // // //             IconButton(
// // // //               tooltip: 'حفظ التعديلات',
// // // //               onPressed: loading || saving ? null : _save,
// // // //               icon: saving
// // // //                   ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
// // // //                   : const Icon(Icons.save),
// // // //             ),
// // // //           ],
// // // //         ),
// // // //         body: loading
// // // //             ? const Center(child: CircularProgressIndicator())
// // // //             : rows.isEmpty
// // // //                 ? const Center(child: Text('لا توجد أسطر لهذه الطلبية'))
// // // //                 : Column(
// // // //                     children: [
// // // //                       Container(
// // // //                         width: double.infinity,
// // // //                         margin: const EdgeInsets.fromLTRB(12, 12, 12, 6),
// // // //                         padding: const EdgeInsets.all(14),
// // // //                         decoration: BoxDecoration(
// // // //                           color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.45),
// // // //                           borderRadius: BorderRadius.circular(14),
// // // //                         ),
// // // //                         child: Wrap(
// // // //                           alignment: WrapAlignment.spaceBetween,
// // // //                           crossAxisAlignment: WrapCrossAlignment.center,
// // // //                           spacing: 12,
// // // //                           runSpacing: 8,
// // // //                           children: [
// // // //                             Column(
// // // //                               crossAxisAlignment: CrossAxisAlignment.start,
// // // //                               children: [
// // // //                                 const Text('رقم الطلبية', style: TextStyle(fontSize: 12, color: Colors.black54)),
// // // //                                 Text(widget.serial, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// // // //                               ],
// // // //                             ),
// // // //                             _editSummary('عدد الأسطر', rows.length.toString()),
// // // //                             _editSummary('إجمالي كمية الطلبية', _formatEditNumber(rows.fold<double>(0, (sum, row) => sum + ((row['PalletsCount'] as num?)?.toDouble() ?? 0)))),
// // // //                           ],
// // // //                         ),
// // // //                       ),
// // // //                       Expanded(
// // // //                         child: ListView.separated(
// // // //                           padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
// // // //                           itemCount: rows.length,
// // // //                           separatorBuilder: (_, __) => const SizedBox(height: 10),
// // // //                           itemBuilder: (context, index) => _buildOrderLineCard(rows[index], index),
// // // //                         ),
// // // //                       ),
// // // //                       SafeArea(
// // // //                         top: false,
// // // //                         child: Container(
// // // //                           width: double.infinity,
// // // //                           padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
// // // //                           decoration: BoxDecoration(
// // // //                             color: Theme.of(context).cardColor,
// // // //                             boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8, offset: const Offset(0, -2))],
// // // //                           ),
// // // //                           child: ElevatedButton.icon(
// // // //                             onPressed: saving ? null : _save,
// // // //                             icon: saving
// // // //                                 ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
// // // //                                 : const Icon(Icons.save_outlined),
// // // //                             label: Text(saving ? 'جارٍ الحفظ...' : 'حفظ التعديلات'),
// // // //                             style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
// // // //                           ),
// // // //                         ),
// // // //                       ),
// // // //                     ],
// // // //                   ),
// // // //       ),
// // // //     );
// // // //   }
// // // // }

// // // import 'package:flutter/material.dart';
// // // import 'package:intl/intl.dart' as intl;
// // // import 'package:manageon/global.dart';
// // // import 'package:manageon/station/Operation/OperationReportsScreen.dart';
// // // import 'package:supabase_flutter/supabase_flutter.dart';
// // // import 'package:shared_preferences/shared_preferences.dart';

// // // class PlanninReportScreen extends StatefulWidget {
// // //   const PlanninReportScreen({super.key});

// // //   @override
// // //   State<PlanninReportScreen> createState() => _FarzaReportScreenState();
// // // }

// // // class _FarzaReportScreenState extends State<PlanninReportScreen> {
// // //   final supabase = Supabase.instance.client;
// // //   final ScrollController _verticalScrollController = ScrollController();

// // //   @override
// // //   void dispose() {
// // //     _verticalScrollController.dispose();
// // //     super.dispose();
// // //   }

// // //   DateTime fromDate = DateTime(2026, 11, 1);
// // //   DateTime toDate = DateTime.now();
  
// // //   // فلتر الحالة
// // //   String? statusFilter; 

// // //   final Map<String, String> textColumnsMap = {
// // //     'Date': 'التاريخ',
// // //     'ShippingDate': 'تاريخ الشحن',
// // //     'Country': 'الدولة',
// // //     'Count': 'الحجم',
// // //     'CTNType': 'نوع الكرتون',
// // //     'CTNWeight': 'وزن الكرتون',
// // //     'Brand': 'الماركه',
// // //     'Serial': 'رقم الطلبية',
// // //   };

// // //   final Map<String, String> numericColumnsMap = {
// // //     'PalletsCount': 'كمية الطلبية',
// // //     'Production_Pallet': 'كمية الانتاج',
// // //     'Shipping_Pallet': 'كمية المشحون',
// // //     'accepted_quantity': 'كمية الطلبية المقبولة',
// // //     'balance': 'مطلوب إنتاجه',
// // //     'required_shipping': 'مطلوب شحنه',
// // //     'production_shipping_balance': 'الرصيد',
// // //   };

// // //   // أعمدة تُجمع دائماً لحساب المؤشرات حتى لو كانت مخفية من إعدادات العرض.
// // //   static const List<String> _requiredSumColumns = [
// // //     'accepted_quantity',
// // //     'Production_Pallet',
// // //     'Shipping_Pallet',
// // //     'balance',
// // //     'required_shipping',
// // //     'production_shipping_balance',
// // //   ];

// // //   List<String> selectedTextCols = [];
// // //   List<String> selectedNumCols = [];

// // //   List rawReportData = []; // البيانات الخام من السيرفر
// // //   List mergedData = [];   // البيانات بعد الدمج
// // //   List filteredData = []; // البيانات بعد الفلترة النهائية
// // //   bool loading = false;

// // //   Map<String, List<String>> activeFilters = {};

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadSavedColumns().then((_) {
// // //       loadReport();
// // //     });
// // //   }

// // //   Future<void> _loadSavedColumns() async {
// // //     final prefs = await SharedPreferences.getInstance();
// // //     setState(() {
// // //       selectedTextCols = prefs.getStringList('selectedTextCols') ?? [];
// // //       selectedNumCols = prefs.getStringList('selectedNumCols') ?? [];
// // //     });
// // //   }

// // //   Future<void> _saveColumns() async {
// // //     final prefs = await SharedPreferences.getInstance();
// // //     await prefs.setStringList('selectedTextCols', selectedTextCols);
// // //     await prefs.setStringList('selectedNumCols', selectedNumCols);
// // //   }

// // //   String formatNum(dynamic v, {bool isMoney = true}) {
// // //     if (v == null) return isMoney ? '0.00' : '0';
// // //     final formatter = intl.NumberFormat.decimalPattern();
// // //     if (isMoney) {
// // //       formatter.minimumFractionDigits = 2;
// // //       formatter.maximumFractionDigits = 2;
// // //     }
// // //     return formatter.format(v is num ? v : double.tryParse(v.toString()) ?? 0);
// // //   }

// // //   Future<void> loadReport() async {
// // //     setState(() => loading = true);
// // //     try {
// // //       // نرسل الـ status دائماً ضمن الـ group_columns للسيرفر لكي يعيد لنا البيانات موزعة حسب الحالة
// // //       // ثم نقوم نحن بالدمج أو الفلترة برمجياً لتجنب خطأ الـ RPC
// // //       // Serial يظل عمود رقم الطلبية الظاهر، أما SubID فيُستخدم داخلياً داخل قاعدة البيانات.
// // //       // نطلب الحالتين دائماً حتى يعمل فلتر الحالة وانتهاء الإنتاج قبل الدمج.
// // //       List<String> rpcGroupCols = List.from(selectedTextCols);
// // //       if (!rpcGroupCols.contains('status')) rpcGroupCols.add('status');
// // //       if (!rpcGroupCols.contains('production_finished')) {
// // //         rpcGroupCols.add('production_finished');
// // //       }
// // //       // نطلب Serial وSubID داخلياً لتوفير إجراءات على مستوى الطلبية،
// // //       // دون إجبار المستخدم على إظهارهما كأعمدة في التقرير.
// // //       if (!rpcGroupCols.contains('Serial')) rpcGroupCols.add('Serial');
// // //       if (!rpcGroupCols.contains('SubID')) rpcGroupCols.add('SubID');

// // //       // نرسل أعمدة الحساب الأساسية حتى لو لم يختر المستخدم إظهارها.
// // //       final rpcSumCols = <String>{
// // //         ...selectedNumCols,
// // //         ..._requiredSumColumns,
// // //       }.toList();

// // //       final res = await supabase.rpc(
// // //         'get_planning_report',
// // //         params: {
// // //           'p_date_from': intl.DateFormat('yyyy-MM-dd').format(fromDate),
// // //           'p_date_to': intl.DateFormat('yyyy-MM-dd').format(toDate),
// // //           'p_crop_name': null, 
// // //           'p_crop_class': null,
// // //           'p_group_columns': rpcGroupCols,
// // //           'p_sum_columns': rpcSumCols,
// // //         },
// // //       );
      
// // //       setState(() {
// // //         rawReportData = List.from(res);
// // //         _processAndMergeData();
// // //         loading = false;
// // //       });
// // //     } catch (e) {
// // //       setState(() => loading = false);
// // //       if (mounted) {
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           SnackBar(content: Text('خطأ في تحميل التقرير: $e')),
// // //         );
// // //       }
// // //     }
// // //   }

// // //   void _addOrderReference(Map<String, dynamic> target, Map<String, dynamic> extra) {
// // //     final serial = extra['Serial']?.toString();
// // //     final subId = extra['SubID'];
// // //     if (serial == null || serial.isEmpty || subId == null) return;
// // //     final refs = (target['_orderRefs'] as List<Map<String, dynamic>>?) ?? <Map<String, dynamic>>[];
// // //     final exists = refs.any((r) => r['SubID'].toString() == subId.toString());
// // //     if (!exists) {
// // //       refs.add({'Serial': serial, 'SubID': subId});
// // //       target['_orderRefs'] = refs;
// // //     }
// // //   }

// // //   // دالة دمج الأسطر المتشابهة وجمع القيم الرقمية مع مراعاة فلتر الحالة
// // //   void _processAndMergeData() {
// // //     Map<String, Map<String, dynamic>> grouped = {};

// // //     for (var row in rawReportData) {
// // //       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
      
// // //       // فلتر الحالات التشغيلية يعتمد على status، أما (انتهى إنتاج) فيعتمد على Boolean مستقل.
// // //       if (statusFilter == 'انتهى إنتاج') {
// // //         if (extra['production_finished'] != true) continue;
// // //       } else if (statusFilter != null && extra['status'] != statusFilter) {
// // //         continue;
// // //       }

// // //       // ننشئ "مفتاح فريد" للسطر بناءً على الأعمدة النصية المختارة (بدون الحالة)
// // //       String groupKey = "${row['crop_name']}_${row['class']}";
// // //       for (var col in selectedTextCols) {
// // //         if (col != 'status') {
// // //           groupKey += "_${extra[col] ?? ''}";
// // //         }
// // //       }

// // //       if (!grouped.containsKey(groupKey)) {
// // //         grouped[groupKey] = {
// // //           'crop_name': row['crop_name'],
// // //           'class': row['class'],
// // //           'net_weight': (row['net_weight'] ?? 0) as num,
// // //           'extra_columns': Map<String, dynamic>.from(extra),
// // //           '_orderRefs': <Map<String, dynamic>>[],
// // //         };
// // //       } else {
// // //         grouped[groupKey]!['net_weight'] += (row['net_weight'] ?? 0) as num;
        
// // //         Map<String, dynamic> existingExtra = grouped[groupKey]!['extra_columns'];
// // //         for (var numCol in {...selectedNumCols, ..._requiredSumColumns}) {
// // //           num val = num.tryParse(extra[numCol]?.toString() ?? '0') ?? 0;
// // //           num current = num.tryParse(existingExtra[numCol]?.toString() ?? '0') ?? 0;
// // //           existingExtra[numCol] = current + val;
// // //         }
// // //       }
// // //       _addOrderReference(grouped[groupKey]!, extra);
// // //     }

// // //     mergedData = grouped.values.toList();
// // //     _applyLocalFilters();
// // //   }

// // //   void _applyLocalFilters() {
// // //     setState(() {
// // //       filteredData = mergedData.where((row) {
// // //         bool match = true;
// // //         final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};

// // //         activeFilters.forEach((colKey, selectedValues) {
// // //           if (selectedValues.isNotEmpty) {
// // //             String rowValue = "";
// // //             if (colKey == 'crop_name') {
// // //               rowValue = row['crop_name']?.toString() ?? "";
// // //             } else if (colKey == 'class') {
// // //               rowValue = row['class']?.toString() ?? "";
// // //             } else {
// // //               rowValue = extra[colKey]?.toString() ?? "";
// // //             }
// // //             if (!selectedValues.contains(rowValue)) match = false;
// // //           }
// // //         });
        
// // //         return match;
// // //       }).toList();
// // //     });
// // //   }

// // //   num get currentTotalWeight => filteredData.fold(0, (s, e) => s + (e['net_weight'] ?? 0));

// // //   num sumNumericColumn(String columnName) {
// // //     if (filteredData.isEmpty) return 0;
// // //     return filteredData.fold(0, (s, e) {
// // //       final extra = e['extra_columns'] as Map<String, dynamic>? ?? {};
// // //       final val = extra[columnName];
// // //       return s + (val is num ? val : (double.tryParse(val?.toString() ?? '0') ?? 0));
// // //     });
// // //   }

// // //   void _showFilterDialog(String title, String colKey) {
// // //     Set<String> uniqueValues = {};
// // //     for (var row in mergedData) {
// // //       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
// // //       if (colKey == 'crop_name') uniqueValues.add(row['crop_name']?.toString() ?? "");
// // //       else if (colKey == 'class') uniqueValues.add(row['class']?.toString() ?? "");
// // //       else uniqueValues.add(extra[colKey]?.toString() ?? "");
// // //     }
    
// // //     List<String> sortedList = uniqueValues.where((v) => v.isNotEmpty).toList()..sort();
// // //     List<String> tempSelected = List.from(activeFilters[colKey] ?? []);
// // //     String dialogSearchQuery = "";

// // //     showDialog(
// // //       context: context,
// // //       builder: (context) => StatefulBuilder(
// // //         builder: (context, setDialogState) {
// // //           List<String> filteredList = sortedList
// // //               .where((item) => item.toLowerCase().contains(dialogSearchQuery.toLowerCase()))
// // //               .toList();

// // //           return AlertDialog(
// // //             title: Text('فلترة $title'),
// // //             content: SizedBox(
// // //               width: double.maxFinite,
// // //               child: Column(
// // //                 mainAxisSize: MainAxisSize.min,
// // //                 children: [
// // //                   TextField(
// // //                     decoration: const InputDecoration(
// // //                       hintText: 'بحث داخل القائمة...',
// // //                       prefixIcon: Icon(Icons.search),
// // //                       border: OutlineInputBorder(),
// // //                     ),
// // //                     onChanged: (v) => setDialogState(() => dialogSearchQuery = v),
// // //                   ),
// // //                   const SizedBox(height: 10),
// // //                   ConstrainedBox(
// // //                     constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
// // //                     child: ListView.builder(
// // //                       shrinkWrap: true,
// // //                       itemCount: filteredList.length,
// // //                       itemBuilder: (context, index) {
// // //                         final val = filteredList[index];
// // //                         return CheckboxListTile(
// // //                           title: Text(val),
// // //                           value: tempSelected.contains(val),
// // //                           onChanged: (checked) {
// // //                             setDialogState(() {
// // //                               if (checked!) tempSelected.add(val);
// // //                               else tempSelected.remove(val);
// // //                             });
// // //                           },
// // //                         );
// // //                       },
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //             ),
// // //             actions: [
// // //               TextButton(
// // //                 onPressed: () {
// // //                   setState(() {
// // //                     activeFilters[colKey] = [];
// // //                     _applyLocalFilters();
// // //                   });
// // //                   Navigator.pop(context);
// // //                 },
// // //                 child: const Text('إلغاء الكل', style: TextStyle(color: Colors.red)),
// // //               ),
// // //               ElevatedButton(
// // //                 onPressed: () {
// // //                   setState(() {
// // //                     activeFilters[colKey] = tempSelected;
// // //                     _applyLocalFilters();
// // //                   });
// // //                   Navigator.pop(context);
// // //                 },
// // //                 child: const Text('تطبيق'),
// // //               ),
// // //             ],
// // //           );
// // //         },
// // //       ),
// // //     );
// // //   }

// // //   Future<void> _runOrderAction(Map<String, dynamic> row, String action) async {
// // //     final refs = (row['_orderRefs'] as List<Map<String, dynamic>>?) ?? [];
// // //     final serials = refs.map((e) => e['Serial'].toString()).toSet().toList()..sort();
// // //     if (serials.isEmpty) {
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         const SnackBar(content: Text('لا يوجد رقم طلبية مرتبط بهذا الصف')),
// // //       );
// // //       return;
// // //     }

// // //     String? selectedSerial;
// // //     if (serials.length == 1) {
// // //       selectedSerial = serials.first;
// // //     } else {
// // //       selectedSerial = await showDialog<String>(
// // //         context: context,
// // //         builder: (dialogContext) => AlertDialog(
// // //           title: const Text('اختر رقم الطلبية'),
// // //           content: SizedBox(
// // //             width: 320,
// // //             child: ListView(shrinkWrap: true, children: serials.map((serial) => ListTile(
// // //               title: Text(serial),
// // //               onTap: () => Navigator.pop(dialogContext, serial),
// // //             )).toList()),
// // //           ),
// // //         ),
// // //       );
// // //     }
// // //     if (selectedSerial == null || !mounted) return;

// // //     if (action == 'edit') {
// // //       final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
// // //         builder: (_) => _OrderAcceptedQuantityScreen(
// // //           supabase: supabase,
// // //           serial: selectedSerial!,
// // //         ),
// // //       ));
// // //       if (saved == true && mounted) loadReport();
// // //     } else {
// // //       await _toggleProductionFinished(selectedSerial);
// // //     }
// // //   }

// // //   Future<void> _toggleProductionFinished(String serial) async {
// // //     try {
// // //       final orderLines = await supabase
// // //           .from('Stations_ActualSalesOrders')
// // //           .select('SubID')
// // //           .eq('Serial', serial);
// // //       final ids = orderLines.map((e) => e['SubID']).where((e) => e != null).toSet().toList();
// // //       if (ids.isEmpty) throw Exception('لا توجد أسطر مرتبطة بالطلبية');

// // //       final planningRows = await supabase
// // //           .from('Planning_Orders')
// // //           .select('order_id, production_finished')
// // //           .inFilter('order_id', ids);
// // //       final states = planningRows.map((e) => e['production_finished'] == true).toList();
// // //       final allFinished = states.length == ids.length && states.every((v) => v);
// // //       await _setProductionFinished(serial, !allFinished);
// // //     } catch (e) {
// // //       if (!mounted) return;
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text('تعذر قراءة حالة الإنتاج: $e')),
// // //       );
// // //     }
// // //   }

// // //   Future<void> _setProductionFinished(String serial, bool finished) async {
// // //     try {
// // //       final orderLines = await supabase
// // //           .from('Stations_ActualSalesOrders')
// // //           .select('SubID, PalletsCount')
// // //           .eq('Serial', serial);

// // //       if (orderLines.isEmpty) {
// // //         throw Exception('لم يتم العثور على أسطر الطلبية $serial');
// // //       }

// // //       for (final line in orderLines) {
// // //         final subId = line['SubID'];
// // //         if (subId == null) continue;
// // //         final updated = await supabase
// // //             .from('Planning_Orders')
// // //             .update({'production_finished': finished})
// // //             .eq('order_id', subId)
// // //             .select('order_id');

// // //         // احتياطاً إذا لم ينشئ التريجر السجل لأي سبب.
// // //         if (updated.isEmpty) {
// // //           await supabase.from('Planning_Orders').insert({
// // //             'order_id': subId,
// // //             'production_finished': finished,
// // //             'accepted_quantity': (line['PalletsCount'] as num?)?.toDouble() ?? 0,
// // //           });
// // //         }
// // //       }

// // //       if (!mounted) return;
// // //       ScaffoldMessenger.of(context).showSnackBar(SnackBar(
// // //         content: Text(finished ? 'تم تغيير حالة الطلبية إلى انتهى إنتاج' : 'تمت إعادة الطلبية إلى تحت التشغيل'),
// // //       ));
// // //       await loadReport();
// // //     } catch (e) {
// // //       if (!mounted) return;
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text('تعذر تحديث حالة الإنتاج: $e')),
// // //       );
// // //     }
// // //   }

// // //   Widget _orderActionsCell(Map<String, dynamic> row) {
// // //     return Row(
// // //       mainAxisSize: MainAxisSize.min,
// // //       children: [
// // //         IconButton(
// // //           tooltip: 'حالة الإنتاج',
// // //           visualDensity: VisualDensity.compact,
// // //           constraints: const BoxConstraints.tightFor(width: 36, height: 36),
// // //           padding: EdgeInsets.zero,
// // //           onPressed: () => _runOrderAction(row, 'toggle'),
// // //           icon: const Icon(
// // //             Icons.change_circle_outlined,
// // //             color: Colors.teal,
// // //             size: 21,
// // //           ),
// // //         ),
// // //         IconButton(
// // //           tooltip: 'تعديل الكمية المقبولة',
// // //           visualDensity: VisualDensity.compact,
// // //           constraints: const BoxConstraints.tightFor(width: 36, height: 36),
// // //           padding: EdgeInsets.zero,
// // //           onPressed: () => _runOrderAction(row, 'edit'),
// // //           icon: const Icon(
// // //             Icons.edit_note_rounded,
// // //             color: Colors.blue,
// // //             size: 22,
// // //           ),
// // //         ),
// // //       ],
// // //     );
// // //   }

// // //   Widget _buildFilterHeader(String title, String colKey) {
// // //     bool isFiltered = activeFilters[colKey]?.isNotEmpty ?? false;
// // //     return InkWell(
// // //       onTap: () => _showFilterDialog(title, colKey),
// // //       child: Row(
// // //         mainAxisSize: MainAxisSize.min,
// // //         children: [
// // //           Text(title),
// // //           Icon(Icons.filter_alt, size: 16, color: isFiltered ? Colors.blue : Colors.grey[400]),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Directionality(
// // //       textDirection: TextDirection.rtl,
// // //       child: Scaffold(
// // //         backgroundColor: Colors.grey[100],
// // //         appBar: AppBar(
// // //           title: const Text('تقرير التخطيط '),
// // //           centerTitle: true,
// // //           actions: [
// // //             IconButton(icon: const Icon(Icons.refresh), onPressed: loadReport)
// // //           ],
// // //         ),
// // //         body: Column(
// // //           children: [
// // //             _filtersSection(),
// // //             // _summaryCards(),
// // //             Expanded(
// // //               child: loading
// // //                   ? const Center(child: CircularProgressIndicator())
// // //                   : _tableSection(),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _filtersSection() {
// // //     return Card(
// // //       margin: const EdgeInsets.all(12),
// // //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
// // //       child: Padding(
// // //         padding: const EdgeInsets.all(12),
// // //         child: Column(
// // //           children: [
// // //             Row(
// // //               children: [
// // //                 const Text('الحالة: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
// // //                 Expanded(
// // //                   child: SingleChildScrollView(
// // //                     scrollDirection: Axis.horizontal,
// // //                     child: Row(
// // //                       children: ['انتظار', 'تحت التشغيل', 'انتهي', 'انتهى إنتاج'].map((s) {
// // //                         return Padding(
// // //                           padding: const EdgeInsets.symmetric(horizontal: 4),
// // //                           child: ChoiceChip(
// // //                             label: Text(s, style: const TextStyle(fontSize: 11)),
// // //                             selected: statusFilter == s,
// // //                             onSelected: (selected) {
// // //                               setState(() {
// // //                                 statusFilter = selected ? s : null;
// // //                                 // نقوم بإعادة معالجة البيانات الموجودة أصلاً
// // //                                 _processAndMergeData();
// // //                               });
// // //                             },
// // //                           ),
// // //                         );
// // //                       }).toList(),
// // //                     ),
// // //                   ),
// // //                 ),
// // //                 IconButton.filledTonal(
// // //                   onPressed: _showColumnsOptions,
// // //                   icon: const Icon(Icons.view_column_rounded),
// // //                 ),
// // //               ],
// // //             ),
// // //             const Divider(height: 20),
// // //             Row(
// // //               mainAxisAlignment: MainAxisAlignment.spaceAround,
// // //               children: [
// // //                 _dateItem('من', fromDate, () async {
// // //                   final picked = await showDatePicker(context: context, initialDate: fromDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
// // //                   if (picked != null) setState(() { fromDate = picked; loadReport(); });
// // //                 }),
// // //                 _dateItem('إلى', toDate, () async {
// // //                   final picked = await showDatePicker(context: context, initialDate: toDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
// // //                   if (picked != null) setState(() { toDate = picked; loadReport(); });
// // //                 }),
// // //                 TextButton.icon(
// // //                   onPressed: () {
// // //                     setState(() {
// // //                       activeFilters.clear();
// // //                       statusFilter = null;
// // //                       _processAndMergeData();
// // //                     });
// // //                   },
// // //                   icon: const Icon(Icons.filter_alt_off, size: 16,color: color_cancel,),
// // //                   label: const Text('مسح', style: TextStyle(fontSize: 12)),
// // //                 ),
// // //                  TextButton.icon(
// // //                   onPressed: () {
// // //                     setState(() {
// // //                 Navigator.of(context).push(
// // //                             MaterialPageRoute(
// // //                                 builder: (context) =>
// // //                                      const ReportsScreen()
                                 
// // //                           ));
// // //                     });
// // //                   },
// // //                   icon: const Icon(Icons.auto_mode, size: 16,color: color_finish,),
// // //                   label: const Text('التشغيل', style: TextStyle(fontSize: 12)),
// // //                 )

               
// // //               ],
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _summaryCards() {
// // //     return Padding(
// // //       padding: const EdgeInsets.symmetric(horizontal: 12),
// // //       child: Row(
// // //         children: [
// // //           _cardInfo('إجمالي الوزن المعروض', formatNum(currentTotalWeight), Colors.teal),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _cardInfo(String title, String value, Color color) {
// // //     return Expanded(
// // //       child: Card(
// // //         color: color.withOpacity(0.05),
// // //         elevation: 0,
// // //         shape: RoundedRectangleBorder(side: BorderSide(color: color.withOpacity(0.2)), borderRadius: BorderRadius.circular(10)),
// // //         child: Padding(
// // //           padding: const EdgeInsets.all(10),
// // //           child: Column(
// // //             children: [
// // //               Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
// // //               Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
// // //             ],
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Color _calculatedColumnColor(String column) {
// // //     switch (column) {
// // //       case 'balance':
// // //         return Colors.blue;
// // //       case 'required_shipping':
// // //         return Colors.deepOrange;
// // //       case 'production_shipping_balance':
// // //         return Colors.teal;
// // //       default:
// // //         return Colors.transparent;
// // //     }
// // //   }

// // //   DataCell _numericDataCell(String column, dynamic value, {bool bold = false}) {
// // //     final color = _calculatedColumnColor(column);
// // //     final isCalculated = color != Colors.transparent;
// // //     return DataCell(
// // //       Container(
// // //         alignment: Alignment.center,
// // //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
// // //         decoration: isCalculated
// // //             ? BoxDecoration(
// // //                 color: color.withOpacity(0.10),
// // //                 borderRadius: BorderRadius.circular(8),
// // //                 border: Border.all(color: color.withOpacity(0.28)),
// // //               )
// // //             : null,
// // //         child: Text(
// // //           formatNum(value),
// // //           style: TextStyle(
// // //             color: isCalculated ? color : null,
// // //             fontWeight: bold || isCalculated ? FontWeight.bold : FontWeight.normal,
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _tableSection() {
// // //     if (filteredData.isEmpty && !loading) return const Center(child: Padding(
// // //       padding: EdgeInsets.all(20.0),
// // //       child: Text('لا توجد بيانات تطابق الاختيارات'),
// // //     ));
    
// // //     return Card(
// // //       margin: const EdgeInsets.all(12),
// // //       clipBehavior: Clip.antiAlias,
// // //       child: Scrollbar(
// // //         controller: _verticalScrollController,
// // //         thumbVisibility: true,
// // //         child: SingleChildScrollView(
// // //           controller: _verticalScrollController,
// // //           primary: false,
// // //           scrollDirection: Axis.vertical,
// // //           child: SingleChildScrollView(
// // //             scrollDirection: Axis.horizontal,
// // //             child: DataTable(
// // //               headingRowColor: WidgetStateProperty.all(Colors.blueGrey[50]),
// // //               columnSpacing: 20,
// // //               horizontalMargin: 15,
// // //               columns: [
// // //                 DataColumn(label: _buildFilterHeader('الصنف', 'crop_name')),
// // //                 DataColumn(label: _buildFilterHeader('الدرجة', 'class')),
// // //                 const DataColumn(label: Text('الوزن الكلي')),
// // //                 const DataColumn(label: Text('إجراءات الطلبية')),
// // //                 ...selectedTextCols.where((c) => c != 'status').map((c) => DataColumn(label: _buildFilterHeader(textColumnsMap[c] ?? c, c))),
// // //                 ...selectedNumCols.map((c) => DataColumn(label: Text(numericColumnsMap[c] ?? c))),
// // //               ],
// // //               rows: [
// // //                 ...filteredData.map((row) {
// // //                   final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
// // //                   return DataRow(cells: [
// // //                     DataCell(Text(row['crop_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500))),
// // //                     DataCell(Text(row['class'] ?? '')),
// // //                     DataCell(Text(formatNum(row['net_weight']))),
// // //                     DataCell(_orderActionsCell(row)),
// // //                     ...selectedTextCols.where((c) => c != 'status').map((c) => DataCell(Text(extra[c]?.toString() ?? '-'))),
// // //                     ...selectedNumCols.map((c) => _numericDataCell(c, extra[c])),
// // //                   ]);
// // //                 }),
// // //                 // سطر الإجمالي النهائي
// // //                 DataRow(
// // //                   color: WidgetStateProperty.all(Colors.amber[50]),
// // //                   cells: [
// // //                     const DataCell(Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.bold))),
// // //                     const DataCell(Text('')),
// // //                     DataCell(Text(formatNum(currentTotalWeight), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
// // //                     const DataCell(Text('')),
// // //                     ...selectedTextCols.where((c) => c != 'status').map((_) => const DataCell(Text(''))),
// // //                     ...selectedNumCols.map((c) => _numericDataCell(c, sumNumericColumn(c), bold: true)),
// // //                   ],
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   void _showColumnsOptions() {
// // //     showDialog(
// // //       context: context,
// // //       builder: (context) => StatefulBuilder(
// // //         builder: (context, setLocal) => AlertDialog(
// // //           title: const Text('إعدادات الأعمدة'),
// // //           content: SingleChildScrollView(
// // //             child: Column(
// // //               mainAxisSize: MainAxisSize.min,
// // //               children: [
// // //                 ...textColumnsMap.entries.map((entry) => CheckboxListTile(
// // //                   title: Text(entry.value),
// // //                   value: selectedTextCols.contains(entry.key),
// // //                   onChanged: (v) => setLocal(() => v! ? selectedTextCols.add(entry.key) : selectedTextCols.remove(entry.key)),
// // //                 )),
// // //                 const Divider(),
// // //                 ...numericColumnsMap.entries.map((entry) => CheckboxListTile(
// // //                   title: Text(entry.value),
// // //                   value: selectedNumCols.contains(entry.key),
// // //                   onChanged: (v) => setLocal(() => v! ? selectedNumCols.add(entry.key) : selectedNumCols.remove(entry.key)),
// // //                 )),
// // //               ],
// // //             ),
// // //           ),
// // //           actions: [
// // //             ElevatedButton(onPressed: () { _saveColumns(); Navigator.pop(context); loadReport(); }, child: const Text('تطبيق')),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _dateItem(String label, DateTime value, VoidCallback onPick) {
// // //     return InkWell(
// // //       onTap: onPick,
// // //       child: Column(
// // //         children: [
// // //           Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
// // //           Text(intl.DateFormat('yyyy-MM-dd').format(value), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }

// // // class _OrderAcceptedQuantityScreen extends StatefulWidget {
// // //   final SupabaseClient supabase;
// // //   final String serial;

// // //   const _OrderAcceptedQuantityScreen({
// // //     required this.supabase,
// // //     required this.serial,
// // //   });

// // //   @override
// // //   State<_OrderAcceptedQuantityScreen> createState() => _OrderAcceptedQuantityScreenState();
// // // }

// // // class _OrderAcceptedQuantityScreenState extends State<_OrderAcceptedQuantityScreen> {
// // //   bool loading = true;
// // //   bool saving = false;
// // //   List<Map<String, dynamic>> rows = [];
// // //   final Map<String, TextEditingController> controllers = {};
// // //   final Map<String, double> originalValues = {};

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadOrderLines();
// // //   }

// // //   @override
// // //   void dispose() {
// // //     for (final controller in controllers.values) {
// // //       controller.dispose();
// // //     }
// // //     super.dispose();
// // //   }

// // //   Future<void> _loadOrderLines() async {
// // //     try {
// // //       final result = await widget.supabase
// // //           .from('Stations_ActualSalesOrders')
// // //           .select('Serial, SubID, Items, Class, Count, CTNWeight, CTNType, Brand, PalletsCount')
// // //           .eq('Serial', widget.serial)
// // //           .order('SubID');

// // //       final ids = result.map((r) => r['SubID']).where((id) => id != null).toList();
// // //       List<dynamic> planningRows = [];
// // //       if (ids.isNotEmpty) {
// // //         planningRows = await widget.supabase
// // //             .from('Planning_Orders')
// // //             .select('order_id, accepted_quantity')
// // //             .inFilter('order_id', ids);
// // //       }
// // //       final acceptedById = <String, double>{};
// // //       for (final item in planningRows) {
// // //         acceptedById[item['order_id'].toString()] = (item['accepted_quantity'] as num?)?.toDouble() ?? 0;
// // //       }

// // //       rows = result.map<Map<String, dynamic>>((source) {
// // //         final row = Map<String, dynamic>.from(source);
// // //         final id = row['SubID'].toString();
// // //         final accepted = acceptedById[id] ?? (row['PalletsCount'] as num?)?.toDouble() ?? 0;
// // //         row['accepted_quantity'] = accepted;
// // //         controllers[id] = TextEditingController(text: accepted.toString());
// // //         originalValues[id] = accepted;
// // //         return row;
// // //       }).toList();

// // //       if (mounted) setState(() => loading = false);
// // //     } catch (e) {
// // //       if (mounted) {
// // //         setState(() => loading = false);
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           SnackBar(content: Text('خطأ في تحميل تفاصيل الطلبية: $e')),
// // //         );
// // //       }
// // //     }
// // //   }

// // //   Future<void> _save() async {
// // //     if (saving) return;
// // //     final changes = <Map<String, dynamic>>[];
// // //     for (final row in rows) {
// // //       final id = row['SubID'].toString();
// // //       final value = double.tryParse(controllers[id]!.text.trim());
// // //       if (value == null || value < 0) {
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           const SnackBar(content: Text('يرجى إدخال كمية صحيحة أكبر من أو تساوي صفر')),
// // //         );
// // //         return;
// // //       }
// // //       if ((value - (originalValues[id] ?? 0)).abs() > 0.000001) {
// // //         changes.add({'id': row['SubID'], 'value': value, 'source': row});
// // //       }
// // //     }

// // //     setState(() => saving = true);
// // //     try {
// // //       for (final change in changes) {
// // //         final updated = await widget.supabase
// // //             .from('Planning_Orders')
// // //             .update({'accepted_quantity': change['value']})
// // //             .eq('order_id', change['id'])
// // //             .select('order_id');
// // //         if (updated.isEmpty) {
// // //           await widget.supabase.from('Planning_Orders').insert({
// // //             'order_id': change['id'],
// // //             'accepted_quantity': change['value'],
// // //           });
// // //         }
// // //       }
// // //       if (!mounted) return;
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text('تم حفظ ${changes.length} تعديل')),
// // //       );
// // //       Navigator.pop(context, true);
// // //     } catch (e) {
// // //       if (mounted) {
// // //         setState(() => saving = false);
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           SnackBar(content: Text('تعذر حفظ الكميات: $e')),
// // //         );
// // //       }
// // //     }
// // //   }

// // //   String _formatEditNumber(num value) => intl.NumberFormat('#,##0.##').format(value);

// // //   Widget _editSummary(String title, String value) {
// // //     return Column(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         Text(title, style: const TextStyle(fontSize: 11, color: Colors.black54)),
// // //         Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
// // //       ],
// // //     );
// // //   }

// // //   Widget _detailItem(String label, dynamic value) {
// // //     return Container(
// // //       constraints: const BoxConstraints(minWidth: 105),
// // //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// // //       decoration: BoxDecoration(
// // //         color: Colors.grey.withOpacity(0.07),
// // //         borderRadius: BorderRadius.circular(9),
// // //       ),
// // //       child: Column(
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         mainAxisSize: MainAxisSize.min,
// // //         children: [
// // //           Text(label, style: const TextStyle(fontSize: 10, color: Colors.black54)),
// // //           const SizedBox(height: 3),
// // //           Text(_value(value), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildOrderLineCard(Map<String, dynamic> row, int index) {
// // //     final id = row['SubID'].toString();
// // //     final orderQty = (row['PalletsCount'] as num?)?.toDouble() ?? 0;
// // //     return Card(
// // //       elevation: 1,
// // //       margin: EdgeInsets.zero,
// // //       shape: RoundedRectangleBorder(
// // //         borderRadius: BorderRadius.circular(14),
// // //         side: BorderSide(color: Colors.grey.withOpacity(0.18)),
// // //       ),
// // //       child: Padding(
// // //         padding: const EdgeInsets.all(13),
// // //         child: Column(
// // //           crossAxisAlignment: CrossAxisAlignment.start,
// // //           children: [
// // //             Row(
// // //               children: [
// // //                 CircleAvatar(
// // //                   radius: 15,
// // //                   backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.10),
// // //                   child: Text('${index + 1}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 12)),
// // //                 ),
// // //                 const SizedBox(width: 9),
// // //                 Expanded(
// // //                   child: Text(
// // //                     '${_value(row['Items'])} - ${_value(row['Class'])}',
// // //                     style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
// // //                   ),
// // //                 ),
// // //                 Text('SubID: $id', style: const TextStyle(fontSize: 10, color: Colors.black45)),
// // //               ],
// // //             ),
// // //             const SizedBox(height: 12),
// // //             Wrap(
// // //               spacing: 8,
// // //               runSpacing: 8,
// // //               children: [
// // //                 _detailItem('الحجم', row['Count']),
// // //                 _detailItem('وزن الكرتونة', row['CTNWeight']),
// // //                 _detailItem('نوع الكرتونة', row['CTNType']),
// // //                 _detailItem('البراند', row['Brand']),
// // //                 _detailItem('كمية الطلبية', _formatEditNumber(orderQty)),
// // //               ],
// // //             ),
// // //             const SizedBox(height: 12),
// // //             Container(
// // //               padding: const EdgeInsets.all(11),
// // //               decoration: BoxDecoration(
// // //                 color: Colors.teal.withOpacity(0.07),
// // //                 borderRadius: BorderRadius.circular(11),
// // //                 border: Border.all(color: Colors.teal.withOpacity(0.22)),
// // //               ),
// // //               child: Row(
// // //                 children: [
// // //                   const Expanded(
// // //                     child: Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         Text('الكمية المقبولة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
// // //                         SizedBox(height: 3),
// // //                         Text('يمكن تعديلها بشكل مستقل لهذا السطر', style: TextStyle(fontSize: 10, color: Colors.black54)),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                   SizedBox(
// // //                     width: 135,
// // //                     child: TextField(
// // //                       controller: controllers[id],
// // //                       textAlign: TextAlign.center,
// // //                       keyboardType: const TextInputType.numberWithOptions(decimal: true),
// // //                       decoration: InputDecoration(
// // //                         isDense: true,
// // //                         filled: true,
// // //                         fillColor: Theme.of(context).cardColor,
// // //                         suffixText: 'كمية',
// // //                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
// // //                         contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   String _value(dynamic value) => value?.toString() ?? '-';

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Directionality(
// // //       textDirection: TextDirection.rtl,
// // //       child: Scaffold(
// // //         appBar: AppBar(
// // //           title: Text('تعديل الكمية المقبولة - ${widget.serial}'),
// // //           actions: [
// // //             IconButton(
// // //               tooltip: 'حفظ التعديلات',
// // //               onPressed: loading || saving ? null : _save,
// // //               icon: saving
// // //                   ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
// // //                   : const Icon(Icons.save),
// // //             ),
// // //           ],
// // //         ),
// // //         body: loading
// // //             ? const Center(child: CircularProgressIndicator())
// // //             : rows.isEmpty
// // //                 ? const Center(child: Text('لا توجد أسطر لهذه الطلبية'))
// // //                 : Column(
// // //                     children: [
// // //                       Container(
// // //                         width: double.infinity,
// // //                         margin: const EdgeInsets.fromLTRB(12, 12, 12, 6),
// // //                         padding: const EdgeInsets.all(14),
// // //                         decoration: BoxDecoration(
// // //                           color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.45),
// // //                           borderRadius: BorderRadius.circular(14),
// // //                         ),
// // //                         child: Wrap(
// // //                           alignment: WrapAlignment.spaceBetween,
// // //                           crossAxisAlignment: WrapCrossAlignment.center,
// // //                           spacing: 12,
// // //                           runSpacing: 8,
// // //                           children: [
// // //                             Column(
// // //                               crossAxisAlignment: CrossAxisAlignment.start,
// // //                               children: [
// // //                                 const Text('رقم الطلبية', style: TextStyle(fontSize: 12, color: Colors.black54)),
// // //                                 Text(widget.serial, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// // //                               ],
// // //                             ),
// // //                             _editSummary('عدد الأسطر', rows.length.toString()),
// // //                             _editSummary('إجمالي كمية الطلبية', _formatEditNumber(rows.fold<double>(0, (sum, row) => sum + ((row['PalletsCount'] as num?)?.toDouble() ?? 0)))),
// // //                           ],
// // //                         ),
// // //                       ),
// // //                       Expanded(
// // //                         child: ListView.separated(
// // //                           padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
// // //                           itemCount: rows.length,
// // //                           separatorBuilder: (_, __) => const SizedBox(height: 10),
// // //                           itemBuilder: (context, index) => _buildOrderLineCard(rows[index], index),
// // //                         ),
// // //                       ),
// // //                       SafeArea(
// // //                         top: false,
// // //                         child: Container(
// // //                           width: double.infinity,
// // //                           padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
// // //                           decoration: BoxDecoration(
// // //                             color: Theme.of(context).cardColor,
// // //                             boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8, offset: const Offset(0, -2))],
// // //                           ),
// // //                           child: ElevatedButton.icon(
// // //                             onPressed: saving ? null : _save,
// // //                             icon: saving
// // //                                 ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
// // //                                 : const Icon(Icons.save_outlined),
// // //                             label: Text(saving ? 'جارٍ الحفظ...' : 'حفظ التعديلات'),
// // //                             style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
// // //                           ),
// // //                         ),
// // //                       ),
// // //                     ],
// // //                   ),
// // //       ),
// // //     );
// // //   }
// // // }

// // import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart' as intl;
// // import 'package:manageon/global.dart';
// // import 'package:manageon/station/Operation/OperationReportsScreen.dart';
// // import 'package:supabase_flutter/supabase_flutter.dart';
// // import 'package:shared_preferences/shared_preferences.dart';

// // class PlanninReportScreen extends StatefulWidget {
// //   const PlanninReportScreen({super.key});

// //   @override
// //   State<PlanninReportScreen> createState() => _FarzaReportScreenState();
// // }

// // class _FarzaReportScreenState extends State<PlanninReportScreen> {
// //   final supabase = Supabase.instance.client;
// //   final ScrollController _verticalScrollController = ScrollController();

// //   @override
// //   void dispose() {
// //     _verticalScrollController.dispose();
// //     super.dispose();
// //   }

// //   DateTime fromDate = DateTime(2026, 11, 1);
// //   DateTime toDate = DateTime.now();
  
// //   // فلتر الحالة
// //   String? statusFilter; 

// //   final Map<String, String> textColumnsMap = {
// //     'Date': 'التاريخ',
// //     'ShippingDate': 'تاريخ الشحن',
// //     'Country': 'الدولة',
// //     'Count': 'الحجم',
// //     'CTNType': 'نوع الكرتون',
// //     'CTNWeight': 'وزن الكرتون',
// //     'Brand': 'الماركه',
// //     'Serial': 'رقم الطلبية',
// //   };

// //   final Map<String, String> numericColumnsMap = {
// //     'PalletsCount': 'كمية الطلبية',
// //     'Production_Pallet': 'كمية الانتاج',
// //     'Shipping_Pallet': 'كمية المشحون',
// //     'accepted_quantity': 'كمية الطلبية المقبولة',
// //     'balance': 'مطلوب إنتاجه',
// //     'required_shipping': 'مطلوب شحنه',
// //     'production_shipping_balance': 'الرصيد',
// //   };

// //   // أعمدة تُجمع دائماً لحساب المؤشرات حتى لو كانت مخفية من إعدادات العرض.
// //   static const List<String> _requiredSumColumns = [
// //     'accepted_quantity',
// //     'Production_Pallet',
// //     'Shipping_Pallet',
// //     'balance',
// //     'required_shipping',
// //     'production_shipping_balance',
// //   ];

// //   List<String> selectedTextCols = [];
// //   List<String> selectedNumCols = [];

// //   List rawReportData = []; // البيانات الخام من السيرفر
// //   List mergedData = [];   // البيانات بعد الدمج
// //   List filteredData = []; // البيانات بعد الفلترة النهائية
// //   bool loading = false;

// //   Map<String, List<String>> activeFilters = {};

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadSavedColumns().then((_) {
// //       loadReport();
// //     });
// //   }

// //   Future<void> _loadSavedColumns() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     setState(() {
// //       selectedTextCols = prefs.getStringList('selectedTextCols') ?? [];
// //       selectedNumCols = prefs.getStringList('selectedNumCols') ?? [];
// //     });
// //   }

// //   Future<void> _saveColumns() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     await prefs.setStringList('selectedTextCols', selectedTextCols);
// //     await prefs.setStringList('selectedNumCols', selectedNumCols);
// //   }

// //   String formatNum(dynamic v, {bool isMoney = true}) {
// //     if (v == null) return isMoney ? '0.00' : '0';
// //     final formatter = intl.NumberFormat.decimalPattern();
// //     if (isMoney) {
// //       formatter.minimumFractionDigits = 2;
// //       formatter.maximumFractionDigits = 2;
// //     }
// //     return formatter.format(v is num ? v : double.tryParse(v.toString()) ?? 0);
// //   }

// //   Future<void> loadReport() async {
// //     setState(() => loading = true);
// //     try {
// //       // نرسل الـ status دائماً ضمن الـ group_columns للسيرفر لكي يعيد لنا البيانات موزعة حسب الحالة
// //       // ثم نقوم نحن بالدمج أو الفلترة برمجياً لتجنب خطأ الـ RPC
// //       // Serial يظل عمود رقم الطلبية الظاهر، أما SubID فيُستخدم داخلياً داخل قاعدة البيانات.
// //       // نطلب الحالتين دائماً حتى يعمل فلتر الحالة وانتهاء الإنتاج قبل الدمج.
// //       List<String> rpcGroupCols = List.from(selectedTextCols);
// //       if (!rpcGroupCols.contains('status')) rpcGroupCols.add('status');
// //       if (!rpcGroupCols.contains('production_finished')) {
// //         rpcGroupCols.add('production_finished');
// //       }
// //       // نطلب Serial وSubID داخلياً لتوفير إجراءات على مستوى الطلبية،
// //       // دون إجبار المستخدم على إظهارهما كأعمدة في التقرير.
// //       if (!rpcGroupCols.contains('Serial')) rpcGroupCols.add('Serial');
// //       if (!rpcGroupCols.contains('SubID')) rpcGroupCols.add('SubID');

// //       // نرسل أعمدة الحساب الأساسية حتى لو لم يختر المستخدم إظهارها.
// //       final rpcSumCols = <String>{
// //         ...selectedNumCols,
// //         ..._requiredSumColumns,
// //       }.toList();

// //       final res = await supabase.rpc(
// //         'get_planning_report',
// //         params: {
// //           'p_date_from': intl.DateFormat('yyyy-MM-dd').format(fromDate),
// //           'p_date_to': intl.DateFormat('yyyy-MM-dd').format(toDate),
// //           'p_crop_name': null, 
// //           'p_crop_class': null,
// //           'p_group_columns': rpcGroupCols,
// //           'p_sum_columns': rpcSumCols,
// //         },
// //       );
      
// //       setState(() {
// //         rawReportData = List.from(res);
// //         _processAndMergeData();
// //         loading = false;
// //       });
// //     } catch (e) {
// //       setState(() => loading = false);
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text('خطأ في تحميل التقرير: $e')),
// //         );
// //       }
// //     }
// //   }

// //   void _addOrderReference(Map<String, dynamic> target, Map<String, dynamic> extra) {
// //     final serial = extra['Serial']?.toString();
// //     final subId = extra['SubID'];
// //     if (serial == null || serial.isEmpty || subId == null) return;
// //     final refs = (target['_orderRefs'] as List<Map<String, dynamic>>?) ?? <Map<String, dynamic>>[];
// //     final exists = refs.any((r) => r['SubID'].toString() == subId.toString());
// //     if (!exists) {
// //       refs.add({'Serial': serial, 'SubID': subId});
// //       target['_orderRefs'] = refs;
// //     }
// //   }

// //   // دالة دمج الأسطر المتشابهة وجمع القيم الرقمية مع مراعاة فلتر الحالة
// //   void _processAndMergeData() {
// //     Map<String, Map<String, dynamic>> grouped = {};

// //     for (var row in rawReportData) {
// //       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
      
// //       // فلتر الحالات التشغيلية يعتمد على status، أما (انتهى إنتاج) فيعتمد على Boolean مستقل.
// //       if (statusFilter == 'انتهى إنتاج') {
// //         if (extra['production_finished'] != true) continue;
// //       } else if (statusFilter != null && extra['status'] != statusFilter) {
// //         continue;
// //       }

// //       // ننشئ "مفتاح فريد" للسطر بناءً على الأعمدة النصية المختارة (بدون الحالة)
// //       String groupKey = "${row['crop_name']}_${row['class']}";
// //       for (var col in selectedTextCols) {
// //         if (col != 'status') {
// //           groupKey += "_${extra[col] ?? ''}";
// //         }
// //       }

// //       if (!grouped.containsKey(groupKey)) {
// //         grouped[groupKey] = {
// //           'crop_name': row['crop_name'],
// //           'class': row['class'],
// //           'net_weight': (row['net_weight'] ?? 0) as num,
// //           'extra_columns': Map<String, dynamic>.from(extra),
// //           '_orderRefs': <Map<String, dynamic>>[],
// //         };
// //       } else {
// //         grouped[groupKey]!['net_weight'] += (row['net_weight'] ?? 0) as num;
        
// //         Map<String, dynamic> existingExtra = grouped[groupKey]!['extra_columns'];
// //         for (var numCol in {...selectedNumCols, ..._requiredSumColumns}) {
// //           num val = num.tryParse(extra[numCol]?.toString() ?? '0') ?? 0;
// //           num current = num.tryParse(existingExtra[numCol]?.toString() ?? '0') ?? 0;
// //           existingExtra[numCol] = current + val;
// //         }
// //       }
// //       _addOrderReference(grouped[groupKey]!, extra);
// //     }

// //     mergedData = grouped.values.toList();
// //     _applyLocalFilters();
// //   }

// //   void _applyLocalFilters() {
// //     setState(() {
// //       filteredData = mergedData.where((row) {
// //         bool match = true;
// //         final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};

// //         activeFilters.forEach((colKey, selectedValues) {
// //           if (selectedValues.isNotEmpty) {
// //             String rowValue = "";
// //             if (colKey == 'crop_name') {
// //               rowValue = row['crop_name']?.toString() ?? "";
// //             } else if (colKey == 'class') {
// //               rowValue = row['class']?.toString() ?? "";
// //             } else {
// //               rowValue = extra[colKey]?.toString() ?? "";
// //             }
// //             if (!selectedValues.contains(rowValue)) match = false;
// //           }
// //         });
        
// //         return match;
// //       }).toList();
// //     });
// //   }

// //   num get currentTotalWeight => filteredData.fold(0, (s, e) => s + (e['net_weight'] ?? 0));

// //   num sumNumericColumn(String columnName) {
// //     if (filteredData.isEmpty) return 0;
// //     return filteredData.fold(0, (s, e) {
// //       final extra = e['extra_columns'] as Map<String, dynamic>? ?? {};
// //       final val = extra[columnName];
// //       return s + (val is num ? val : (double.tryParse(val?.toString() ?? '0') ?? 0));
// //     });
// //   }

// //   void _showFilterDialog(String title, String colKey) {
// //     Set<String> uniqueValues = {};
// //     for (var row in mergedData) {
// //       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
// //       if (colKey == 'crop_name') uniqueValues.add(row['crop_name']?.toString() ?? "");
// //       else if (colKey == 'class') uniqueValues.add(row['class']?.toString() ?? "");
// //       else uniqueValues.add(extra[colKey]?.toString() ?? "");
// //     }
    
// //     List<String> sortedList = uniqueValues.where((v) => v.isNotEmpty).toList()..sort();
// //     List<String> tempSelected = List.from(activeFilters[colKey] ?? []);
// //     String dialogSearchQuery = "";

// //     showDialog(
// //       context: context,
// //       builder: (context) => StatefulBuilder(
// //         builder: (context, setDialogState) {
// //           List<String> filteredList = sortedList
// //               .where((item) => item.toLowerCase().contains(dialogSearchQuery.toLowerCase()))
// //               .toList();

// //           return AlertDialog(
// //             title: Text('فلترة $title'),
// //             content: SizedBox(
// //               width: double.maxFinite,
// //               child: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   TextField(
// //                     decoration: const InputDecoration(
// //                       hintText: 'بحث داخل القائمة...',
// //                       prefixIcon: Icon(Icons.search),
// //                       border: OutlineInputBorder(),
// //                     ),
// //                     onChanged: (v) => setDialogState(() => dialogSearchQuery = v),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   ConstrainedBox(
// //                     constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
// //                     child: ListView.builder(
// //                       shrinkWrap: true,
// //                       itemCount: filteredList.length,
// //                       itemBuilder: (context, index) {
// //                         final val = filteredList[index];
// //                         return CheckboxListTile(
// //                           title: Text(val),
// //                           value: tempSelected.contains(val),
// //                           onChanged: (checked) {
// //                             setDialogState(() {
// //                               if (checked!) tempSelected.add(val);
// //                               else tempSelected.remove(val);
// //                             });
// //                           },
// //                         );
// //                       },
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //             actions: [
// //               TextButton(
// //                 onPressed: () {
// //                   setState(() {
// //                     activeFilters[colKey] = [];
// //                     _applyLocalFilters();
// //                   });
// //                   Navigator.pop(context);
// //                 },
// //                 child: const Text('إلغاء الكل', style: TextStyle(color: Colors.red)),
// //               ),
// //               ElevatedButton(
// //                 onPressed: () {
// //                   setState(() {
// //                     activeFilters[colKey] = tempSelected;
// //                     _applyLocalFilters();
// //                   });
// //                   Navigator.pop(context);
// //                 },
// //                 child: const Text('تطبيق'),
// //               ),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }

// //   Future<void> _runOrderAction(Map<String, dynamic> row, String action) async {
// //     final refs = (row['_orderRefs'] as List<Map<String, dynamic>>?) ?? [];
// //     final serials = refs.map((e) => e['Serial'].toString()).toSet().toList()..sort();
// //     if (serials.isEmpty) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('لا يوجد رقم طلبية مرتبط بهذا الصف')),
// //       );
// //       return;
// //     }

// //     String? selectedSerial;
// //     if (serials.length == 1) {
// //       selectedSerial = serials.first;
// //     } else {
// //       selectedSerial = await showDialog<String>(
// //         context: context,
// //         builder: (dialogContext) => AlertDialog(
// //           title: const Text('اختر رقم الطلبية'),
// //           content: SizedBox(
// //             width: 320,
// //             child: ListView(shrinkWrap: true, children: serials.map((serial) => ListTile(
// //               title: Text(serial),
// //               onTap: () => Navigator.pop(dialogContext, serial),
// //             )).toList()),
// //           ),
// //         ),
// //       );
// //     }
// //     if (selectedSerial == null || !mounted) return;

// //     if (action == 'edit') {
// //       final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
// //         builder: (_) => _OrderAcceptedQuantityScreen(
// //           supabase: supabase,
// //           serial: selectedSerial!,
// //         ),
// //       ));
// //       if (saved == true && mounted) loadReport();
// //     } else {
// //       await _toggleProductionFinished(selectedSerial);
// //     }
// //   }

// //   Future<void> _toggleProductionFinished(String serial) async {
// //     try {
// //       final orderLines = await supabase
// //           .from('Stations_ActualSalesOrders')
// //           .select('SubID')
// //           .eq('Serial', serial);
// //       final ids = orderLines.map((e) => e['SubID']).where((e) => e != null).toSet().toList();
// //       if (ids.isEmpty) throw Exception('لا توجد أسطر مرتبطة بالطلبية');

// //       final planningRows = await supabase
// //           .from('Planning_Orders')
// //           .select('order_id, production_finished')
// //           .inFilter('order_id', ids);
// //       final states = planningRows.map((e) => e['production_finished'] == true).toList();
// //       final allFinished = states.length == ids.length && states.every((v) => v);
// //       await _setProductionFinished(serial, !allFinished);
// //     } catch (e) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('تعذر قراءة حالة الإنتاج: $e')),
// //       );
// //     }
// //   }

// //   Future<void> _setProductionFinished(String serial, bool finished) async {
// //     try {
// //       final orderLines = await supabase
// //           .from('Stations_ActualSalesOrders')
// //           .select('SubID, PalletsCount')
// //           .eq('Serial', serial);

// //       if (orderLines.isEmpty) {
// //         throw Exception('لم يتم العثور على أسطر الطلبية $serial');
// //       }

// //       for (final line in orderLines) {
// //         final subId = line['SubID'];
// //         if (subId == null) continue;
// //         final updated = await supabase
// //             .from('Planning_Orders')
// //             .update({'production_finished': finished})
// //             .eq('order_id', subId)
// //             .select('order_id');

// //         // احتياطاً إذا لم ينشئ التريجر السجل لأي سبب.
// //         if (updated.isEmpty) {
// //           await supabase.from('Planning_Orders').insert({
// //             'order_id': subId,
// //             'production_finished': finished,
// //             'accepted_quantity': (line['PalletsCount'] as num?)?.toDouble() ?? 0,
// //           });
// //         }
// //       }

// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(SnackBar(
// //         content: Text(finished ? 'تم تغيير حالة الطلبية إلى انتهى إنتاج' : 'تمت إعادة الطلبية إلى تحت التشغيل'),
// //       ));
// //       await loadReport();
// //     } catch (e) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('تعذر تحديث حالة الإنتاج: $e')),
// //       );
// //     }
// //   }

// //   Widget _orderActionsCell(Map<String, dynamic> row) {
// //     return Row(
// //       mainAxisSize: MainAxisSize.min,
// //       children: [
// //         IconButton(
// //           tooltip: 'حالة الإنتاج',
// //           visualDensity: VisualDensity.compact,
// //           constraints: const BoxConstraints.tightFor(width: 36, height: 36),
// //           padding: EdgeInsets.zero,
// //           onPressed: () => _runOrderAction(row, 'toggle'),
// //           icon: const Icon(
// //             Icons.change_circle_outlined,
// //             color: Colors.teal,
// //             size: 21,
// //           ),
// //         ),
// //         IconButton(
// //           tooltip: 'تعديل الكمية المقبولة',
// //           visualDensity: VisualDensity.compact,
// //           constraints: const BoxConstraints.tightFor(width: 36, height: 36),
// //           padding: EdgeInsets.zero,
// //           onPressed: () => _runOrderAction(row, 'edit'),
// //           icon: const Icon(
// //             Icons.edit_note_rounded,
// //             color: Colors.blue,
// //             size: 22,
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _buildFilterHeader(String title, String colKey) {
// //     bool isFiltered = activeFilters[colKey]?.isNotEmpty ?? false;
// //     return InkWell(
// //       onTap: () => _showFilterDialog(title, colKey),
// //       child: Row(
// //         mainAxisSize: MainAxisSize.min,
// //         children: [
// //           Text(title),
// //           Icon(Icons.filter_alt, size: 16, color: isFiltered ? Colors.blue : Colors.grey[400]),
// //         ],
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Directionality(
// //       textDirection: TextDirection.rtl,
// //       child: Scaffold(
// //         backgroundColor: Colors.grey[100],
// //         appBar: AppBar(
// //           title: const Text('تقرير التخطيط '),
// //           centerTitle: true,
// //           actions: [
// //             IconButton(icon: const Icon(Icons.refresh), onPressed: loadReport)
// //           ],
// //         ),
// //         body: Column(
// //           children: [
// //             _filtersSection(),
// //             // _summaryCards(),
// //             Expanded(
// //               child: loading
// //                   ? const Center(child: CircularProgressIndicator())
// //                   : _tableSection(),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _filtersSection() {
// //     return Card(
// //       margin: const EdgeInsets.all(12),
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
// //       child: Padding(
// //         padding: const EdgeInsets.all(12),
// //         child: Column(
// //           children: [
// //             Row(
// //               children: [
// //                 const Text('الحالة: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
// //                 Expanded(
// //                   child: SingleChildScrollView(
// //                     scrollDirection: Axis.horizontal,
// //                     child: Row(
// //                       children: ['انتظار', 'تحت التشغيل', 'انتهي', 'انتهى إنتاج'].map((s) {
// //                         return Padding(
// //                           padding: const EdgeInsets.symmetric(horizontal: 4),
// //                           child: ChoiceChip(
// //                             label: Text(s, style: const TextStyle(fontSize: 11)),
// //                             selected: statusFilter == s,
// //                             onSelected: (selected) {
// //                               setState(() {
// //                                 statusFilter = selected ? s : null;
// //                                 // نقوم بإعادة معالجة البيانات الموجودة أصلاً
// //                                 _processAndMergeData();
// //                               });
// //                             },
// //                           ),
// //                         );
// //                       }).toList(),
// //                     ),
// //                   ),
// //                 ),
// //                 IconButton.filledTonal(
// //                   onPressed: _showColumnsOptions,
// //                   icon: const Icon(Icons.view_column_rounded),
// //                 ),
// //               ],
// //             ),
// //             const Divider(height: 20),
// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceAround,
// //               children: [
// //                 _dateItem('من', fromDate, () async {
// //                   final picked = await showDatePicker(context: context, initialDate: fromDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
// //                   if (picked != null) setState(() { fromDate = picked; loadReport(); });
// //                 }),
// //                 _dateItem('إلى', toDate, () async {
// //                   final picked = await showDatePicker(context: context, initialDate: toDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
// //                   if (picked != null) setState(() { toDate = picked; loadReport(); });
// //                 }),
// //                 TextButton.icon(
// //                   onPressed: () {
// //                     setState(() {
// //                       activeFilters.clear();
// //                       statusFilter = null;
// //                       _processAndMergeData();
// //                     });
// //                   },
// //                   icon: const Icon(Icons.filter_alt_off, size: 16,color: color_cancel,),
// //                   label: const Text('مسح', style: TextStyle(fontSize: 12)),
// //                 ),
// //                  TextButton.icon(
// //                   onPressed: () {
// //                     setState(() {
// //                 Navigator.of(context).push(
// //                             MaterialPageRoute(
// //                                 builder: (context) =>
// //                                      const ReportsScreen()
                                 
// //                           ));
// //                     });
// //                   },
// //                   icon: const Icon(Icons.auto_mode, size: 16,color: color_finish,),
// //                   label: const Text('التشغيل', style: TextStyle(fontSize: 12)),
// //                 )

               
// //               ],
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _summaryCards() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(horizontal: 12),
// //       child: Row(
// //         children: [
// //           _cardInfo('إجمالي الوزن المعروض', formatNum(currentTotalWeight), Colors.teal),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _cardInfo(String title, String value, Color color) {
// //     return Expanded(
// //       child: Card(
// //         color: color.withOpacity(0.05),
// //         elevation: 0,
// //         shape: RoundedRectangleBorder(side: BorderSide(color: color.withOpacity(0.2)), borderRadius: BorderRadius.circular(10)),
// //         child: Padding(
// //           padding: const EdgeInsets.all(10),
// //           child: Column(
// //             children: [
// //               Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
// //               Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Color _calculatedColumnColor(String column) {
// //     switch (column) {
// //       case 'balance':
// //         return Colors.blue;
// //       case 'required_shipping':
// //         return Colors.deepOrange;
// //       case 'production_shipping_balance':
// //         return Colors.teal;
// //       default:
// //         return Colors.transparent;
// //     }
// //   }

// //   DataCell _numericDataCell(String column, dynamic value, {bool bold = false}) {
// //     final color = _calculatedColumnColor(column);
// //     final isCalculated = color != Colors.transparent;
// //     return DataCell(
// //       Container(
// //         alignment: Alignment.center,
// //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
// //         decoration: isCalculated
// //             ? BoxDecoration(
// //                 color: color.withOpacity(0.10),
// //                 borderRadius: BorderRadius.circular(8),
// //                 border: Border.all(color: color.withOpacity(0.28)),
// //               )
// //             : null,
// //         child: Text(
// //           formatNum(value),
// //           style: TextStyle(
// //             color: isCalculated ? color : null,
// //             fontWeight: bold || isCalculated ? FontWeight.bold : FontWeight.normal,
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _tableSection() {
// //     if (filteredData.isEmpty && !loading) return const Center(child: Padding(
// //       padding: EdgeInsets.all(20.0),
// //       child: Text('لا توجد بيانات تطابق الاختيارات'),
// //     ));
    
// //     return Card(
// //       margin: const EdgeInsets.all(12),
// //       clipBehavior: Clip.antiAlias,
// //       child: Scrollbar(
// //         controller: _verticalScrollController,
// //         thumbVisibility: true,
// //         child: SingleChildScrollView(
// //           controller: _verticalScrollController,
// //           primary: false,
// //           scrollDirection: Axis.vertical,
// //           child: SingleChildScrollView(
// //             scrollDirection: Axis.horizontal,
// //             child: DataTable(
// //               headingRowColor: WidgetStateProperty.all(Colors.blueGrey[50]),
// //               columnSpacing: 20,
// //               horizontalMargin: 15,
// //               columns: [
// //                 const DataColumn(label: Text('إجراءات الطلبية')),
// //                 DataColumn(label: _buildFilterHeader('الصنف', 'crop_name')),
// //                 DataColumn(label: _buildFilterHeader('الدرجة', 'class')),
// //                 const DataColumn(label: Text('الوزن الكلي')),
// //                 ...selectedTextCols.where((c) => c != 'status').map((c) => DataColumn(label: _buildFilterHeader(textColumnsMap[c] ?? c, c))),
// //                 ...selectedNumCols.map((c) => DataColumn(label: Text(numericColumnsMap[c] ?? c))),
// //               ],
// //               rows: [
// //                 ...filteredData.map((row) {
// //                   final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
// //                   return DataRow(cells: [
// //                     DataCell(_orderActionsCell(row)),
// //                     DataCell(Text(row['crop_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500))),
// //                     DataCell(Text(row['class'] ?? '')),
// //                     DataCell(Text(formatNum(row['net_weight']))),
// //                     ...selectedTextCols.where((c) => c != 'status').map((c) => DataCell(Text(extra[c]?.toString() ?? '-'))),
// //                     ...selectedNumCols.map((c) => _numericDataCell(c, extra[c])),
// //                   ]);
// //                 }),
// //                 // سطر الإجمالي النهائي
// //                 DataRow(
// //                   color: WidgetStateProperty.all(Colors.amber[50]),
// //                   cells: [
// //                     const DataCell(Text('')),
// //                     const DataCell(Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.bold))),
// //                     const DataCell(Text('')),
// //                     DataCell(Text(formatNum(currentTotalWeight), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
// //                     ...selectedTextCols.where((c) => c != 'status').map((_) => const DataCell(Text(''))),
// //                     ...selectedNumCols.map((c) => _numericDataCell(c, sumNumericColumn(c), bold: true)),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   void _showColumnsOptions() {
// //     showDialog(
// //       context: context,
// //       builder: (context) => StatefulBuilder(
// //         builder: (context, setLocal) => AlertDialog(
// //           title: const Text('إعدادات الأعمدة'),
// //           content: SingleChildScrollView(
// //             child: Column(
// //               mainAxisSize: MainAxisSize.min,
// //               children: [
// //                 ...textColumnsMap.entries.map((entry) => CheckboxListTile(
// //                   title: Text(entry.value),
// //                   value: selectedTextCols.contains(entry.key),
// //                   onChanged: (v) => setLocal(() => v! ? selectedTextCols.add(entry.key) : selectedTextCols.remove(entry.key)),
// //                 )),
// //                 const Divider(),
// //                 ...numericColumnsMap.entries.map((entry) => CheckboxListTile(
// //                   title: Text(entry.value),
// //                   value: selectedNumCols.contains(entry.key),
// //                   onChanged: (v) => setLocal(() => v! ? selectedNumCols.add(entry.key) : selectedNumCols.remove(entry.key)),
// //                 )),
// //               ],
// //             ),
// //           ),
// //           actions: [
// //             ElevatedButton(onPressed: () { _saveColumns(); Navigator.pop(context); loadReport(); }, child: const Text('تطبيق')),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _dateItem(String label, DateTime value, VoidCallback onPick) {
// //     return InkWell(
// //       onTap: onPick,
// //       child: Column(
// //         children: [
// //           Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
// //           Text(intl.DateFormat('yyyy-MM-dd').format(value), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _OrderAcceptedQuantityScreen extends StatefulWidget {
// //   final SupabaseClient supabase;
// //   final String serial;

// //   const _OrderAcceptedQuantityScreen({
// //     required this.supabase,
// //     required this.serial,
// //   });

// //   @override
// //   State<_OrderAcceptedQuantityScreen> createState() => _OrderAcceptedQuantityScreenState();
// // }

// // class _OrderAcceptedQuantityScreenState extends State<_OrderAcceptedQuantityScreen> {
// //   bool loading = true;
// //   bool saving = false;
// //   List<Map<String, dynamic>> rows = [];
// //   final Map<String, TextEditingController> controllers = {};
// //   final Map<String, double> originalValues = {};

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadOrderLines();
// //   }

// //   @override
// //   void dispose() {
// //     for (final controller in controllers.values) {
// //       controller.dispose();
// //     }
// //     super.dispose();
// //   }

// //   Future<void> _loadOrderLines() async {
// //     try {
// //       final result = await widget.supabase
// //           .from('Stations_ActualSalesOrders')
// //           .select('Serial, SubID, Items, Class, Count, CTNWeight, CTNType, Brand, PalletsCount')
// //           .eq('Serial', widget.serial)
// //           .order('SubID');

// //       final ids = result.map((r) => r['SubID']).where((id) => id != null).toList();
// //       List<dynamic> planningRows = [];
// //       if (ids.isNotEmpty) {
// //         planningRows = await widget.supabase
// //             .from('Planning_Orders')
// //             .select('order_id, accepted_quantity')
// //             .inFilter('order_id', ids);
// //       }
// //       final acceptedById = <String, double>{};
// //       for (final item in planningRows) {
// //         acceptedById[item['order_id'].toString()] = (item['accepted_quantity'] as num?)?.toDouble() ?? 0;
// //       }

// //       rows = result.map<Map<String, dynamic>>((source) {
// //         final row = Map<String, dynamic>.from(source);
// //         final id = row['SubID'].toString();
// //         final accepted = acceptedById[id] ?? (row['PalletsCount'] as num?)?.toDouble() ?? 0;
// //         row['accepted_quantity'] = accepted;
// //         controllers[id] = TextEditingController(text: accepted.toString());
// //         originalValues[id] = accepted;
// //         return row;
// //       }).toList();

// //       if (mounted) setState(() => loading = false);
// //     } catch (e) {
// //       if (mounted) {
// //         setState(() => loading = false);
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text('خطأ في تحميل تفاصيل الطلبية: $e')),
// //         );
// //       }
// //     }
// //   }

// //   Future<void> _save() async {
// //     if (saving) return;
// //     final changes = <Map<String, dynamic>>[];
// //     for (final row in rows) {
// //       final id = row['SubID'].toString();
// //       final value = double.tryParse(controllers[id]!.text.trim());
// //       if (value == null || value < 0) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(content: Text('يرجى إدخال كمية صحيحة أكبر من أو تساوي صفر')),
// //         );
// //         return;
// //       }
// //       if ((value - (originalValues[id] ?? 0)).abs() > 0.000001) {
// //         changes.add({'id': row['SubID'], 'value': value, 'source': row});
// //       }
// //     }

// //     setState(() => saving = true);
// //     try {
// //       for (final change in changes) {
// //         final updated = await widget.supabase
// //             .from('Planning_Orders')
// //             .update({'accepted_quantity': change['value']})
// //             .eq('order_id', change['id'])
// //             .select('order_id');
// //         if (updated.isEmpty) {
// //           await widget.supabase.from('Planning_Orders').insert({
// //             'order_id': change['id'],
// //             'accepted_quantity': change['value'],
// //           });
// //         }
// //       }
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('تم حفظ ${changes.length} تعديل')),
// //       );
// //       Navigator.pop(context, true);
// //     } catch (e) {
// //       if (mounted) {
// //         setState(() => saving = false);
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text('تعذر حفظ الكميات: $e')),
// //         );
// //       }
// //     }
// //   }

// //   String _formatEditNumber(num value) => intl.NumberFormat('#,##0.##').format(value);

// //   Widget _editSummary(String title, String value) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(title, style: const TextStyle(fontSize: 11, color: Colors.black54)),
// //         Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
// //       ],
// //     );
// //   }

// //   Widget _detailItem(String label, dynamic value) {
// //     return Container(
// //       constraints: const BoxConstraints(minWidth: 105),
// //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// //       decoration: BoxDecoration(
// //         color: Colors.grey.withOpacity(0.07),
// //         borderRadius: BorderRadius.circular(9),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         mainAxisSize: MainAxisSize.min,
// //         children: [
// //           Text(label, style: const TextStyle(fontSize: 10, color: Colors.black54)),
// //           const SizedBox(height: 3),
// //           Text(_value(value), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildOrderLineCard(Map<String, dynamic> row, int index) {
// //     final id = row['SubID'].toString();
// //     final orderQty = (row['PalletsCount'] as num?)?.toDouble() ?? 0;
// //     return Card(
// //       elevation: 1,
// //       margin: EdgeInsets.zero,
// //       shape: RoundedRectangleBorder(
// //         borderRadius: BorderRadius.circular(14),
// //         side: BorderSide(color: Colors.grey.withOpacity(0.18)),
// //       ),
// //       child: Padding(
// //         padding: const EdgeInsets.all(13),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             Row(
// //               children: [
// //                 CircleAvatar(
// //                   radius: 15,
// //                   backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.10),
// //                   child: Text('${index + 1}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 12)),
// //                 ),
// //                 const SizedBox(width: 9),
// //                 Expanded(
// //                   child: Text(
// //                     '${_value(row['Items'])} - ${_value(row['Class'])}',
// //                     style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
// //                   ),
// //                 ),
// //                 Text('SubID: $id', style: const TextStyle(fontSize: 10, color: Colors.black45)),
// //               ],
// //             ),
// //             const SizedBox(height: 12),
// //             Wrap(
// //               spacing: 8,
// //               runSpacing: 8,
// //               children: [
// //                 _detailItem('الحجم', row['Count']),
// //                 _detailItem('وزن الكرتونة', row['CTNWeight']),
// //                 _detailItem('نوع الكرتونة', row['CTNType']),
// //                 _detailItem('البراند', row['Brand']),
// //                 _detailItem('كمية الطلبية', _formatEditNumber(orderQty)),
// //               ],
// //             ),
// //             const SizedBox(height: 12),
// //             Container(
// //               padding: const EdgeInsets.all(11),
// //               decoration: BoxDecoration(
// //                 color: Colors.teal.withOpacity(0.07),
// //                 borderRadius: BorderRadius.circular(11),
// //                 border: Border.all(color: Colors.teal.withOpacity(0.22)),
// //               ),
// //               child: Row(
// //                 children: [
// //                   const Expanded(
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text('الكمية المقبولة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
// //                         SizedBox(height: 3),
// //                         Text('يمكن تعديلها بشكل مستقل لهذا السطر', style: TextStyle(fontSize: 10, color: Colors.black54)),
// //                       ],
// //                     ),
// //                   ),
// //                   SizedBox(
// //                     width: 135,
// //                     child: TextField(
// //                       controller: controllers[id],
// //                       textAlign: TextAlign.center,
// //                       keyboardType: const TextInputType.numberWithOptions(decimal: true),
// //                       decoration: InputDecoration(
// //                         isDense: true,
// //                         filled: true,
// //                         fillColor: Theme.of(context).cardColor,
// //                         suffixText: 'كمية',
// //                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
// //                         contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   String _value(dynamic value) => value?.toString() ?? '-';

// //   @override
// //   Widget build(BuildContext context) {
// //     return Directionality(
// //       textDirection: TextDirection.rtl,
// //       child: Scaffold(
// //         appBar: AppBar(
// //           title: Text('تعديل الكمية المقبولة - ${widget.serial}'),
// //           actions: [
// //             IconButton(
// //               tooltip: 'حفظ التعديلات',
// //               onPressed: loading || saving ? null : _save,
// //               icon: saving
// //                   ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
// //                   : const Icon(Icons.save),
// //             ),
// //           ],
// //         ),
// //         body: loading
// //             ? const Center(child: CircularProgressIndicator())
// //             : rows.isEmpty
// //                 ? const Center(child: Text('لا توجد أسطر لهذه الطلبية'))
// //                 : Column(
// //                     children: [
// //                       Container(
// //                         width: double.infinity,
// //                         margin: const EdgeInsets.fromLTRB(12, 12, 12, 6),
// //                         padding: const EdgeInsets.all(14),
// //                         decoration: BoxDecoration(
// //                           color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.45),
// //                           borderRadius: BorderRadius.circular(14),
// //                         ),
// //                         child: Wrap(
// //                           alignment: WrapAlignment.spaceBetween,
// //                           crossAxisAlignment: WrapCrossAlignment.center,
// //                           spacing: 12,
// //                           runSpacing: 8,
// //                           children: [
// //                             Column(
// //                               crossAxisAlignment: CrossAxisAlignment.start,
// //                               children: [
// //                                 const Text('رقم الطلبية', style: TextStyle(fontSize: 12, color: Colors.black54)),
// //                                 Text(widget.serial, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //                               ],
// //                             ),
// //                             _editSummary('عدد الأسطر', rows.length.toString()),
// //                             _editSummary('إجمالي كمية الطلبية', _formatEditNumber(rows.fold<double>(0, (sum, row) => sum + ((row['PalletsCount'] as num?)?.toDouble() ?? 0)))),
// //                           ],
// //                         ),
// //                       ),
// //                       Expanded(
// //                         child: ListView.separated(
// //                           padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
// //                           itemCount: rows.length,
// //                           separatorBuilder: (_, __) => const SizedBox(height: 10),
// //                           itemBuilder: (context, index) => _buildOrderLineCard(rows[index], index),
// //                         ),
// //                       ),
// //                       SafeArea(
// //                         top: false,
// //                         child: Container(
// //                           width: double.infinity,
// //                           padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
// //                           decoration: BoxDecoration(
// //                             color: Theme.of(context).cardColor,
// //                             boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8, offset: const Offset(0, -2))],
// //                           ),
// //                           child: ElevatedButton.icon(
// //                             onPressed: saving ? null : _save,
// //                             icon: saving
// //                                 ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
// //                                 : const Icon(Icons.save_outlined),
// //                             label: Text(saving ? 'جارٍ الحفظ...' : 'حفظ التعديلات'),
// //                             style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
// //                           ),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart' as intl;
// import 'package:manageon/global.dart';
// import 'package:manageon/station/Operation/OperationReportsScreen.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class PlanninReportScreen extends StatefulWidget {
//   const PlanninReportScreen({super.key});

//   @override
//   State<PlanninReportScreen> createState() => _FarzaReportScreenState();
// }

// class _FarzaReportScreenState extends State<PlanninReportScreen> {
//   final supabase = Supabase.instance.client;
//   final ScrollController _verticalScrollController = ScrollController();

//   @override
//   void dispose() {
//     _verticalScrollController.dispose();
//     super.dispose();
//   }

//   DateTime fromDate = DateTime(2026, 11, 1);
//   DateTime toDate = DateTime.now();
  
//   // فلتر الحالة
//   String? statusFilter; 

//   final Map<String, String> textColumnsMap = {
//     'Date': 'التاريخ',
//     'ShippingDate': 'تاريخ الشحن',
//     'Country': 'الدولة',
//     'Count': 'الحجم',
//     'CTNType': 'نوع الكرتون',
//     'CTNWeight': 'وزن الكرتون',
//     'Brand': 'الماركه',
//     'Serial': 'رقم الطلبية',
//   };

//   final Map<String, String> numericColumnsMap = {
//     'PalletsCount': 'كمية الطلبية',
//     'Production_Pallet': 'كمية الانتاج',
//     'Shipping_Pallet': 'كمية المشحون',
//     'accepted_quantity': 'كمية الطلبية المقبولة',
//     'balance': 'مطلوب إنتاجه',
//     'required_shipping': 'مطلوب شحنه',
//     'production_shipping_balance': 'الرصيد',
//   };

//   // أعمدة تُجمع دائماً لحساب المؤشرات حتى لو كانت مخفية من إعدادات العرض.
//   static const List<String> _requiredSumColumns = [
//     'accepted_quantity',
//     'Production_Pallet',
//     'Shipping_Pallet',
//     'balance',
//     'required_shipping',
//     'production_shipping_balance',
//   ];

//   List<String> selectedTextCols = [];
//   List<String> selectedNumCols = [];

//   List rawReportData = []; // البيانات الخام من السيرفر
//   List mergedData = [];   // البيانات بعد الدمج
//   List filteredData = []; // البيانات بعد الفلترة النهائية
//   bool loading = false;

//   Map<String, List<String>> activeFilters = {};

//   @override
//   void initState() {
//     super.initState();
//     _loadSavedColumns().then((_) {
//       loadReport();
//     });
//   }

//   Future<void> _loadSavedColumns() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       selectedTextCols = prefs.getStringList('selectedTextCols') ?? [];
//       selectedNumCols = prefs.getStringList('selectedNumCols') ?? [];
//     });
//   }

//   Future<void> _saveColumns() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setStringList('selectedTextCols', selectedTextCols);
//     await prefs.setStringList('selectedNumCols', selectedNumCols);
//   }

//   String formatNum(dynamic v, {bool isMoney = true}) {
//     if (v == null) return isMoney ? '0.00' : '0';
//     final formatter = intl.NumberFormat.decimalPattern();
//     if (isMoney) {
//       formatter.minimumFractionDigits = 2;
//       formatter.maximumFractionDigits = 2;
//     }
//     return formatter.format(v is num ? v : double.tryParse(v.toString()) ?? 0);
//   }

//   Future<void> loadReport() async {
//     setState(() => loading = true);
//     try {
//       // نرسل الـ status دائماً ضمن الـ group_columns للسيرفر لكي يعيد لنا البيانات موزعة حسب الحالة
//       // ثم نقوم نحن بالدمج أو الفلترة برمجياً لتجنب خطأ الـ RPC
//       // Serial يظل عمود رقم الطلبية الظاهر، أما SubID فيُستخدم داخلياً داخل قاعدة البيانات.
//       // نطلب الحالتين دائماً حتى يعمل فلتر الحالة وانتهاء الإنتاج قبل الدمج.
//       List<String> rpcGroupCols = List.from(selectedTextCols);
//       if (!rpcGroupCols.contains('status')) rpcGroupCols.add('status');
//       if (!rpcGroupCols.contains('production_finished')) {
//         rpcGroupCols.add('production_finished');
//       }
//       if (!rpcGroupCols.contains('workflow_status')) {
//         rpcGroupCols.add('workflow_status');
//       }
//       // نطلب Serial وSubID داخلياً لتوفير إجراءات على مستوى الطلبية،
//       // دون إجبار المستخدم على إظهارهما كأعمدة في التقرير.
//       if (!rpcGroupCols.contains('Serial')) rpcGroupCols.add('Serial');
//       if (!rpcGroupCols.contains('SubID')) rpcGroupCols.add('SubID');

//       // نرسل أعمدة الحساب الأساسية حتى لو لم يختر المستخدم إظهارها.
//       final rpcSumCols = <String>{
//         ...selectedNumCols,
//         ..._requiredSumColumns,
//       }.toList();

//       final res = await supabase.rpc(
//         'get_planning_report',
//         params: {
//           'p_date_from': intl.DateFormat('yyyy-MM-dd').format(fromDate),
//           'p_date_to': intl.DateFormat('yyyy-MM-dd').format(toDate),
//           'p_crop_name': null, 
//           'p_crop_class': null,
//           'p_group_columns': rpcGroupCols,
//           'p_sum_columns': rpcSumCols,
//         },
//       );
      
//       setState(() {
//         rawReportData = List.from(res);
//         _processAndMergeData();
//         loading = false;
//       });
//     } catch (e) {
//       setState(() => loading = false);
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('خطأ في تحميل التقرير: $e')),
//         );
//       }
//     }
//   }

//   void _addOrderReference(Map<String, dynamic> target, Map<String, dynamic> extra) {
//     final serial = extra['Serial']?.toString();
//     final subId = extra['SubID'];
//     if (serial == null || serial.isEmpty || subId == null) return;
//     final refs = (target['_orderRefs'] as List<Map<String, dynamic>>?) ?? <Map<String, dynamic>>[];
//     final exists = refs.any((r) => r['SubID'].toString() == subId.toString());
//     if (!exists) {
//       refs.add({'Serial': serial, 'SubID': subId});
//       target['_orderRefs'] = refs;
//     }
//   }

//   // دالة دمج الأسطر المتشابهة وجمع القيم الرقمية مع مراعاة فلتر الحالة
//   void _processAndMergeData() {
//     Map<String, Map<String, dynamic>> grouped = {};

//     for (var row in rawReportData) {
//       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
      
//       // دورة حياة الطلبية بالكامل تُدار من Planning_Orders.workflow_status.
//       final workflowStatus = (extra['workflow_status'] ?? 'انتظار').toString();
//       if (statusFilter != null && workflowStatus != statusFilter) continue;

//       // يجب فصل المجموعات حسب الحالة حتى لا تختلط طلبيات بحالات مختلفة.
//       String groupKey = "${row['crop_name']}_${row['class']}_$workflowStatus";
//       for (var col in selectedTextCols) {
//         if (col != 'status' && col != 'workflow_status') {
//           groupKey += "_${extra[col] ?? ''}";
//         }
//       }

//       if (!grouped.containsKey(groupKey)) {
//         grouped[groupKey] = {
//           'crop_name': row['crop_name'],
//           'class': row['class'],
//           'net_weight': (row['net_weight'] ?? 0) as num,
//           'extra_columns': Map<String, dynamic>.from(extra),
//           '_orderRefs': <Map<String, dynamic>>[],
//         };
//       } else {
//         grouped[groupKey]!['net_weight'] += (row['net_weight'] ?? 0) as num;
        
//         Map<String, dynamic> existingExtra = grouped[groupKey]!['extra_columns'];
//         for (var numCol in {...selectedNumCols, ..._requiredSumColumns}) {
//           num val = num.tryParse(extra[numCol]?.toString() ?? '0') ?? 0;
//           num current = num.tryParse(existingExtra[numCol]?.toString() ?? '0') ?? 0;
//           existingExtra[numCol] = current + val;
//         }
//       }
//       _addOrderReference(grouped[groupKey]!, extra);
//     }

//     mergedData = grouped.values.toList();
//     _applyLocalFilters();
//   }

//   void _applyLocalFilters() {
//     setState(() {
//       filteredData = mergedData.where((row) {
//         bool match = true;
//         final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};

//         activeFilters.forEach((colKey, selectedValues) {
//           if (selectedValues.isNotEmpty) {
//             String rowValue = "";
//             if (colKey == 'crop_name') {
//               rowValue = row['crop_name']?.toString() ?? "";
//             } else if (colKey == 'class') {
//               rowValue = row['class']?.toString() ?? "";
//             } else {
//               rowValue = extra[colKey]?.toString() ?? "";
//             }
//             if (!selectedValues.contains(rowValue)) match = false;
//           }
//         });
        
//         return match;
//       }).toList();
//     });
//   }

//   num get currentTotalWeight => filteredData.fold(0, (s, e) => s + (e['net_weight'] ?? 0));

//   num sumNumericColumn(String columnName) {
//     if (filteredData.isEmpty) return 0;
//     return filteredData.fold(0, (s, e) {
//       final extra = e['extra_columns'] as Map<String, dynamic>? ?? {};
//       final val = extra[columnName];
//       return s + (val is num ? val : (double.tryParse(val?.toString() ?? '0') ?? 0));
//     });
//   }

//   void _showFilterDialog(String title, String colKey) {
//     Set<String> uniqueValues = {};
//     for (var row in mergedData) {
//       final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
//       if (colKey == 'crop_name') uniqueValues.add(row['crop_name']?.toString() ?? "");
//       else if (colKey == 'class') uniqueValues.add(row['class']?.toString() ?? "");
//       else uniqueValues.add(extra[colKey]?.toString() ?? "");
//     }
    
//     List<String> sortedList = uniqueValues.where((v) => v.isNotEmpty).toList()..sort();
//     List<String> tempSelected = List.from(activeFilters[colKey] ?? []);
//     String dialogSearchQuery = "";

//     showDialog(
//       context: context,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setDialogState) {
//           List<String> filteredList = sortedList
//               .where((item) => item.toLowerCase().contains(dialogSearchQuery.toLowerCase()))
//               .toList();

//           return AlertDialog(
//             title: Text('فلترة $title'),
//             content: SizedBox(
//               width: double.maxFinite,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextField(
//                     decoration: const InputDecoration(
//                       hintText: 'بحث داخل القائمة...',
//                       prefixIcon: Icon(Icons.search),
//                       border: OutlineInputBorder(),
//                     ),
//                     onChanged: (v) => setDialogState(() => dialogSearchQuery = v),
//                   ),
//                   const SizedBox(height: 10),
//                   ConstrainedBox(
//                     constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
//                     child: ListView.builder(
//                       shrinkWrap: true,
//                       itemCount: filteredList.length,
//                       itemBuilder: (context, index) {
//                         final val = filteredList[index];
//                         return CheckboxListTile(
//                           title: Text(val),
//                           value: tempSelected.contains(val),
//                           onChanged: (checked) {
//                             setDialogState(() {
//                               if (checked!) tempSelected.add(val);
//                               else tempSelected.remove(val);
//                             });
//                           },
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () {
//                   setState(() {
//                     activeFilters[colKey] = [];
//                     _applyLocalFilters();
//                   });
//                   Navigator.pop(context);
//                 },
//                 child: const Text('إلغاء الكل', style: TextStyle(color: Colors.red)),
//               ),
//               ElevatedButton(
//                 onPressed: () {
//                   setState(() {
//                     activeFilters[colKey] = tempSelected;
//                     _applyLocalFilters();
//                   });
//                   Navigator.pop(context);
//                 },
//                 child: const Text('تطبيق'),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   Future<void> _runOrderAction(Map<String, dynamic> row, String action) async {
//     final refs = (row['_orderRefs'] as List<Map<String, dynamic>>?) ?? [];
//     final serials = refs.map((e) => e['Serial'].toString()).toSet().toList()..sort();
//     if (serials.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('لا يوجد رقم طلبية مرتبط بهذا الصف')),
//       );
//       return;
//     }

//     String? selectedSerial;
//     if (serials.length == 1) {
//       selectedSerial = serials.first;
//     } else {
//       selectedSerial = await showDialog<String>(
//         context: context,
//         builder: (dialogContext) => AlertDialog(
//           title: const Text('اختر رقم الطلبية'),
//           content: SizedBox(
//             width: 320,
//             child: ListView(
//               shrinkWrap: true,
//               children: serials.map((serial) => ListTile(
//                 title: Text(serial),
//                 onTap: () => Navigator.pop(dialogContext, serial),
//               )).toList(),
//             ),
//           ),
//         ),
//       );
//     }
//     if (selectedSerial == null || !mounted) return;

//     if (action == 'edit') {
//       final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
//         builder: (_) => _OrderAcceptedQuantityScreen(
//           supabase: supabase,
//           serial: selectedSerial!,
//         ),
//       ));
//       if (saved == true && mounted) loadReport();
//     } else {
//       await _setOrderWorkflowStatus(selectedSerial, action);
//     }
//   }

//   Future<void> _setOrderWorkflowStatus(String serial, String newStatus) async {
//     try {
//       final orderLines = await supabase
//           .from('Stations_ActualSalesOrders')
//           .select('SubID, PalletsCount')
//           .eq('Serial', serial);

//       if (orderLines.isEmpty) {
//         throw Exception('لم يتم العثور على أسطر الطلبية $serial');
//       }

//       final finished = newStatus == 'انتهاء انتاج' || newStatus == 'اكتمال';
//       for (final line in orderLines) {
//         final subId = line['SubID'];
//         if (subId == null) continue;

//         final updated = await supabase
//             .from('Planning_Orders')
//             .update({
//               'workflow_status': newStatus,
//               'production_finished': finished,
//             })
//             .eq('order_id', subId)
//             .select('order_id');

//         // احتياطياً: إنشاء سجل مفقود دون التأثير على سجلات Planning_Orders الموجودة.
//         if (updated.isEmpty) {
//           await supabase.from('Planning_Orders').insert({
//             'order_id': subId,
//             'workflow_status': newStatus,
//             'production_finished': finished,
//             'accepted_quantity': (line['PalletsCount'] as num?)?.toDouble() ?? 0,
//           });
//         }
//       }

//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('تم تحديث حالة الطلبية $serial إلى: $newStatus')),
//       );
//       await loadReport();
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('تعذر تحديث حالة الطلبية: $e')),
//       );
//     }
//   }

//   Widget _orderActionsCell(Map<String, dynamic> row) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         PopupMenuButton<String>(
//           tooltip: 'تغيير حالة الطلبية',
//           icon: const Icon(Icons.sync_alt_rounded, color: Colors.teal, size: 22),
//           onSelected: (status) => _runOrderAction(row, status),
//           itemBuilder: (context) => const [
//             PopupMenuItem(value: 'انتظار', child: ListTile(dense: true, leading: Icon(Icons.hourglass_empty), title: Text('إعادة إلى انتظار'))),
//             PopupMenuItem(value: 'تحت التشغيل', child: ListTile(dense: true, leading: Icon(Icons.play_circle_outline), title: Text('تحت التشغيل'))),
//             PopupMenuItem(value: 'انتهاء انتاج', child: ListTile(dense: true, leading: Icon(Icons.task_alt), title: Text('انتهاء إنتاج'))),
//             PopupMenuItem(value: 'اكتمال', child: ListTile(dense: true, leading: Icon(Icons.check_circle), title: Text('اكتمال'))),
//           ],
//         ),
//         IconButton(
//           tooltip: 'تعديل الكمية المقبولة',
//           visualDensity: VisualDensity.compact,
//           constraints: const BoxConstraints.tightFor(width: 36, height: 36),
//           padding: EdgeInsets.zero,
//           onPressed: () => _runOrderAction(row, 'edit'),
//           icon: const Icon(Icons.edit_note_rounded, color: Colors.blue, size: 22),
//         ),
//       ],
//     );
//   }

//   Widget _buildFilterHeader(String title, String colKey) {
//     bool isFiltered = activeFilters[colKey]?.isNotEmpty ?? false;
//     return InkWell(
//       onTap: () => _showFilterDialog(title, colKey),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(title),
//           Icon(Icons.filter_alt, size: 16, color: isFiltered ? Colors.blue : Colors.grey[400]),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(
//           title: const Text('تقرير التخطيط '),
//           centerTitle: true,
//           actions: [
//             IconButton(icon: const Icon(Icons.refresh), onPressed: loadReport)
//           ],
//         ),
//         body: Column(
//           children: [
//             _filtersSection(),
//             // _summaryCards(),
//             Expanded(
//               child: loading
//                   ? const Center(child: CircularProgressIndicator())
//                   : _tableSection(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _filtersSection() {
//     return Card(
//       margin: const EdgeInsets.all(12),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 const Text('الحالة: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
//                 Expanded(
//                   child: SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: Row(
//                       children: ['انتظار', 'تحت التشغيل', 'انتهاء انتاج', 'اكتمال'].map((s) {
//                         return Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 4),
//                           child: ChoiceChip(
//                             label: Text(s, style: const TextStyle(fontSize: 11)),
//                             selected: statusFilter == s,
//                             onSelected: (selected) {
//                               setState(() {
//                                 statusFilter = selected ? s : null;
//                                 // نقوم بإعادة معالجة البيانات الموجودة أصلاً
//                                 _processAndMergeData();
//                               });
//                             },
//                           ),
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                 ),
//                 IconButton.filledTonal(
//                   onPressed: _showColumnsOptions,
//                   icon: const Icon(Icons.view_column_rounded),
//                 ),
//               ],
//             ),
//             const Divider(height: 20),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _dateItem('من', fromDate, () async {
//                   final picked = await showDatePicker(context: context, initialDate: fromDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
//                   if (picked != null) setState(() { fromDate = picked; loadReport(); });
//                 }),
//                 _dateItem('إلى', toDate, () async {
//                   final picked = await showDatePicker(context: context, initialDate: toDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
//                   if (picked != null) setState(() { toDate = picked; loadReport(); });
//                 }),
//                 TextButton.icon(
//                   onPressed: () {
//                     setState(() {
//                       activeFilters.clear();
//                       statusFilter = null;
//                       _processAndMergeData();
//                     });
//                   },
//                   icon: const Icon(Icons.filter_alt_off, size: 16,color: color_cancel,),
//                   label: const Text('مسح', style: TextStyle(fontSize: 12)),
//                 ),
//                  TextButton.icon(
//                   onPressed: () {
//                     setState(() {
//                 Navigator.of(context).push(
//                             MaterialPageRoute(
//                                 builder: (context) =>
//                                      const ReportsScreen()
                                 
//                           ));
//                     });
//                   },
//                   icon: const Icon(Icons.auto_mode, size: 16,color: color_finish,),
//                   label: const Text('التشغيل', style: TextStyle(fontSize: 12)),
//                 )

               
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _summaryCards() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 12),
//       child: Row(
//         children: [
//           _cardInfo('إجمالي الوزن المعروض', formatNum(currentTotalWeight), Colors.teal),
//         ],
//       ),
//     );
//   }

//   Widget _cardInfo(String title, String value, Color color) {
//     return Expanded(
//       child: Card(
//         color: color.withOpacity(0.05),
//         elevation: 0,
//         shape: RoundedRectangleBorder(side: BorderSide(color: color.withOpacity(0.2)), borderRadius: BorderRadius.circular(10)),
//         child: Padding(
//           padding: const EdgeInsets.all(10),
//           child: Column(
//             children: [
//               Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
//               Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Color _calculatedColumnColor(String column) {
//     switch (column) {
//       case 'balance':
//         return Colors.blue;
//       case 'required_shipping':
//         return Colors.deepOrange;
//       case 'production_shipping_balance':
//         return Colors.teal;
//       default:
//         return Colors.transparent;
//     }
//   }

//   DataCell _numericDataCell(String column, dynamic value, {bool bold = false}) {
//     final color = _calculatedColumnColor(column);
//     final isCalculated = color != Colors.transparent;
//     return DataCell(
//       Container(
//         alignment: Alignment.center,
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
//         decoration: isCalculated
//             ? BoxDecoration(
//                 color: color.withOpacity(0.10),
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: color.withOpacity(0.28)),
//               )
//             : null,
//         child: Text(
//           formatNum(value),
//           style: TextStyle(
//             color: isCalculated ? color : null,
//             fontWeight: bold || isCalculated ? FontWeight.bold : FontWeight.normal,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _tableSection() {
//     if (filteredData.isEmpty && !loading) return const Center(child: Padding(
//       padding: EdgeInsets.all(20.0),
//       child: Text('لا توجد بيانات تطابق الاختيارات'),
//     ));
    
//     return Card(
//       margin: const EdgeInsets.all(12),
//       clipBehavior: Clip.antiAlias,
//       child: Scrollbar(
//         controller: _verticalScrollController,
//         thumbVisibility: true,
//         child: SingleChildScrollView(
//           controller: _verticalScrollController,
//           primary: false,
//           scrollDirection: Axis.vertical,
//           child: SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: DataTable(
//               headingRowColor: WidgetStateProperty.all(Colors.blueGrey[50]),
//               columnSpacing: 20,
//               horizontalMargin: 15,
//               columns: [
//                 const DataColumn(label: Text('إجراءات الطلبية')),
//                 DataColumn(label: _buildFilterHeader('الصنف', 'crop_name')),
//                 DataColumn(label: _buildFilterHeader('الدرجة', 'class')),
//                 const DataColumn(label: Text('الوزن الكلي')),
//                 ...selectedTextCols.where((c) => c != 'status').map((c) => DataColumn(label: _buildFilterHeader(textColumnsMap[c] ?? c, c))),
//                 ...selectedNumCols.map((c) => DataColumn(label: Text(numericColumnsMap[c] ?? c))),
//               ],
//               rows: [
//                 ...filteredData.map((row) {
//                   final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
//                   return DataRow(cells: [
//                     DataCell(_orderActionsCell(row)),
//                     DataCell(Text(row['crop_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500))),
//                     DataCell(Text(row['class'] ?? '')),
//                     DataCell(Text(formatNum(row['net_weight']))),
//                     ...selectedTextCols.where((c) => c != 'status').map((c) => DataCell(Text(extra[c]?.toString() ?? '-'))),
//                     ...selectedNumCols.map((c) => _numericDataCell(c, extra[c])),
//                   ]);
//                 }),
//                 // سطر الإجمالي النهائي
//                 DataRow(
//                   color: WidgetStateProperty.all(Colors.amber[50]),
//                   cells: [
//                     const DataCell(Text('')),
//                     const DataCell(Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.bold))),
//                     const DataCell(Text('')),
//                     DataCell(Text(formatNum(currentTotalWeight), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
//                     ...selectedTextCols.where((c) => c != 'status').map((_) => const DataCell(Text(''))),
//                     ...selectedNumCols.map((c) => _numericDataCell(c, sumNumericColumn(c), bold: true)),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   void _showColumnsOptions() {
//     showDialog(
//       context: context,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setLocal) => AlertDialog(
//           title: const Text('إعدادات الأعمدة'),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 ...textColumnsMap.entries.map((entry) => CheckboxListTile(
//                   title: Text(entry.value),
//                   value: selectedTextCols.contains(entry.key),
//                   onChanged: (v) => setLocal(() => v! ? selectedTextCols.add(entry.key) : selectedTextCols.remove(entry.key)),
//                 )),
//                 const Divider(),
//                 ...numericColumnsMap.entries.map((entry) => CheckboxListTile(
//                   title: Text(entry.value),
//                   value: selectedNumCols.contains(entry.key),
//                   onChanged: (v) => setLocal(() => v! ? selectedNumCols.add(entry.key) : selectedNumCols.remove(entry.key)),
//                 )),
//               ],
//             ),
//           ),
//           actions: [
//             ElevatedButton(onPressed: () { _saveColumns(); Navigator.pop(context); loadReport(); }, child: const Text('تطبيق')),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _dateItem(String label, DateTime value, VoidCallback onPick) {
//     return InkWell(
//       onTap: onPick,
//       child: Column(
//         children: [
//           Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
//           Text(intl.DateFormat('yyyy-MM-dd').format(value), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
//         ],
//       ),
//     );
//   }
// }

// class _OrderAcceptedQuantityScreen extends StatefulWidget {
//   final SupabaseClient supabase;
//   final String serial;

//   const _OrderAcceptedQuantityScreen({
//     required this.supabase,
//     required this.serial,
//   });

//   @override
//   State<_OrderAcceptedQuantityScreen> createState() => _OrderAcceptedQuantityScreenState();
// }

// class _OrderAcceptedQuantityScreenState extends State<_OrderAcceptedQuantityScreen> {
//   bool loading = true;
//   bool saving = false;
//   List<Map<String, dynamic>> rows = [];
//   final Map<String, TextEditingController> controllers = {};
//   final Map<String, double> originalValues = {};

//   @override
//   void initState() {
//     super.initState();
//     _loadOrderLines();
//   }

//   @override
//   void dispose() {
//     for (final controller in controllers.values) {
//       controller.dispose();
//     }
//     super.dispose();
//   }

//   Future<void> _loadOrderLines() async {
//     try {
//       final result = await widget.supabase
//           .from('Stations_ActualSalesOrders')
//           .select('Serial, SubID, Items, Class, Count, CTNWeight, CTNType, Brand, PalletsCount')
//           .eq('Serial', widget.serial)
//           .order('SubID');

//       final ids = result.map((r) => r['SubID']).where((id) => id != null).toList();
//       List<dynamic> planningRows = [];
//       if (ids.isNotEmpty) {
//         planningRows = await widget.supabase
//             .from('Planning_Orders')
//             .select('order_id, accepted_quantity')
//             .inFilter('order_id', ids);
//       }
//       final acceptedById = <String, double>{};
//       for (final item in planningRows) {
//         acceptedById[item['order_id'].toString()] = (item['accepted_quantity'] as num?)?.toDouble() ?? 0;
//       }

//       rows = result.map<Map<String, dynamic>>((source) {
//         final row = Map<String, dynamic>.from(source);
//         final id = row['SubID'].toString();
//         final accepted = acceptedById[id] ?? (row['PalletsCount'] as num?)?.toDouble() ?? 0;
//         row['accepted_quantity'] = accepted;
//         controllers[id] = TextEditingController(text: accepted.toString());
//         originalValues[id] = accepted;
//         return row;
//       }).toList();

//       if (mounted) setState(() => loading = false);
//     } catch (e) {
//       if (mounted) {
//         setState(() => loading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('خطأ في تحميل تفاصيل الطلبية: $e')),
//         );
//       }
//     }
//   }

//   Future<void> _save() async {
//     if (saving) return;
//     final changes = <Map<String, dynamic>>[];
//     for (final row in rows) {
//       final id = row['SubID'].toString();
//       final value = double.tryParse(controllers[id]!.text.trim());
//       if (value == null || value < 0) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('يرجى إدخال كمية صحيحة أكبر من أو تساوي صفر')),
//         );
//         return;
//       }
//       if ((value - (originalValues[id] ?? 0)).abs() > 0.000001) {
//         changes.add({'id': row['SubID'], 'value': value, 'source': row});
//       }
//     }

//     setState(() => saving = true);
//     try {
//       for (final change in changes) {
//         final updated = await widget.supabase
//             .from('Planning_Orders')
//             .update({'accepted_quantity': change['value']})
//             .eq('order_id', change['id'])
//             .select('order_id');
//         if (updated.isEmpty) {
//           await widget.supabase.from('Planning_Orders').insert({
//             'order_id': change['id'],
//             'accepted_quantity': change['value'],
//           });
//         }
//       }
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('تم حفظ ${changes.length} تعديل')),
//       );
//       Navigator.pop(context, true);
//     } catch (e) {
//       if (mounted) {
//         setState(() => saving = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('تعذر حفظ الكميات: $e')),
//         );
//       }
//     }
//   }

//   String _formatEditNumber(num value) => intl.NumberFormat('#,##0.##').format(value);

//   Widget _editSummary(String title, String value) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(title, style: const TextStyle(fontSize: 11, color: Colors.black54)),
//         Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
//       ],
//     );
//   }

//   Widget _detailItem(String label, dynamic value) {
//     return Container(
//       constraints: const BoxConstraints(minWidth: 105),
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.grey.withOpacity(0.07),
//         borderRadius: BorderRadius.circular(9),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(label, style: const TextStyle(fontSize: 10, color: Colors.black54)),
//           const SizedBox(height: 3),
//           Text(_value(value), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
//         ],
//       ),
//     );
//   }

//   Widget _buildOrderLineCard(Map<String, dynamic> row, int index) {
//     final id = row['SubID'].toString();
//     final orderQty = (row['PalletsCount'] as num?)?.toDouble() ?? 0;
//     return Card(
//       elevation: 1,
//       margin: EdgeInsets.zero,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(14),
//         side: BorderSide(color: Colors.grey.withOpacity(0.18)),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(13),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 CircleAvatar(
//                   radius: 15,
//                   backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.10),
//                   child: Text('${index + 1}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 12)),
//                 ),
//                 const SizedBox(width: 9),
//                 Expanded(
//                   child: Text(
//                     '${_value(row['Items'])} - ${_value(row['Class'])}',
//                     style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 Text('SubID: $id', style: const TextStyle(fontSize: 10, color: Colors.black45)),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Wrap(
//               spacing: 8,
//               runSpacing: 8,
//               children: [
//                 _detailItem('الحجم', row['Count']),
//                 _detailItem('وزن الكرتونة', row['CTNWeight']),
//                 _detailItem('نوع الكرتونة', row['CTNType']),
//                 _detailItem('البراند', row['Brand']),
//                 _detailItem('كمية الطلبية', _formatEditNumber(orderQty)),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Container(
//               padding: const EdgeInsets.all(11),
//               decoration: BoxDecoration(
//                 color: Colors.teal.withOpacity(0.07),
//                 borderRadius: BorderRadius.circular(11),
//                 border: Border.all(color: Colors.teal.withOpacity(0.22)),
//               ),
//               child: Row(
//                 children: [
//                   const Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text('الكمية المقبولة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
//                         SizedBox(height: 3),
//                         Text('يمكن تعديلها بشكل مستقل لهذا السطر', style: TextStyle(fontSize: 10, color: Colors.black54)),
//                       ],
//                     ),
//                   ),
//                   SizedBox(
//                     width: 135,
//                     child: TextField(
//                       controller: controllers[id],
//                       textAlign: TextAlign.center,
//                       keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                       decoration: InputDecoration(
//                         isDense: true,
//                         filled: true,
//                         fillColor: Theme.of(context).cardColor,
//                         suffixText: 'كمية',
//                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
//                         contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   String _value(dynamic value) => value?.toString() ?? '-';

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         appBar: AppBar(
//           title: Text('تعديل الكمية المقبولة - ${widget.serial}'),
//           actions: [
//             IconButton(
//               tooltip: 'حفظ التعديلات',
//               onPressed: loading || saving ? null : _save,
//               icon: saving
//                   ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
//                   : const Icon(Icons.save),
//             ),
//           ],
//         ),
//         body: loading
//             ? const Center(child: CircularProgressIndicator())
//             : rows.isEmpty
//                 ? const Center(child: Text('لا توجد أسطر لهذه الطلبية'))
//                 : Column(
//                     children: [
//                       Container(
//                         width: double.infinity,
//                         margin: const EdgeInsets.fromLTRB(12, 12, 12, 6),
//                         padding: const EdgeInsets.all(14),
//                         decoration: BoxDecoration(
//                           color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.45),
//                           borderRadius: BorderRadius.circular(14),
//                         ),
//                         child: Wrap(
//                           alignment: WrapAlignment.spaceBetween,
//                           crossAxisAlignment: WrapCrossAlignment.center,
//                           spacing: 12,
//                           runSpacing: 8,
//                           children: [
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 const Text('رقم الطلبية', style: TextStyle(fontSize: 12, color: Colors.black54)),
//                                 Text(widget.serial, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                               ],
//                             ),
//                             _editSummary('عدد الأسطر', rows.length.toString()),
//                             _editSummary('إجمالي كمية الطلبية', _formatEditNumber(rows.fold<double>(0, (sum, row) => sum + ((row['PalletsCount'] as num?)?.toDouble() ?? 0)))),
//                           ],
//                         ),
//                       ),
//                       Expanded(
//                         child: ListView.separated(
//                           padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
//                           itemCount: rows.length,
//                           separatorBuilder: (_, __) => const SizedBox(height: 10),
//                           itemBuilder: (context, index) => _buildOrderLineCard(rows[index], index),
//                         ),
//                       ),
//                       SafeArea(
//                         top: false,
//                         child: Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
//                           decoration: BoxDecoration(
//                             color: Theme.of(context).cardColor,
//                             boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8, offset: const Offset(0, -2))],
//                           ),
//                           child: ElevatedButton.icon(
//                             onPressed: saving ? null : _save,
//                             icon: saving
//                                 ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
//                                 : const Icon(Icons.save_outlined),
//                             label: Text(saving ? 'جارٍ الحفظ...' : 'حفظ التعديلات'),
//                             style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:manageon/global.dart';
import 'package:manageon/station/Operation/OperationReportsScreen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlanninReportScreen extends StatefulWidget {
  const PlanninReportScreen({super.key});

  @override
  State<PlanninReportScreen> createState() => _FarzaReportScreenState();
}

class _FarzaReportScreenState extends State<PlanninReportScreen> {
  final supabase = Supabase.instance.client;
  final ScrollController _verticalScrollController = ScrollController();

  @override
  void dispose() {
    _verticalScrollController.dispose();
    super.dispose();
  }

  DateTime fromDate = DateTime(2026, 11, 1);
  DateTime toDate = DateTime.now();
  
  // فلتر الحالة
  String? statusFilter; 

  final Map<String, String> textColumnsMap = {
    'Date': 'التاريخ',
    'ShippingDate': 'تاريخ الشحن',
    'Country': 'الدولة',
    'Count': 'الحجم',
    'CTNType': 'نوع الكرتون',
    'CTNWeight': 'وزن الكرتون',
    'Brand': 'الماركه',
    'Serial': 'رقم الطلبية',
    'SkipWeightValidation':'الزامي الكميه',
  };

  final Map<String, String> numericColumnsMap = {
    'PalletsCount': 'كمية الطلبية',
    'Production_Pallet': 'كمية الانتاج',
    'Shipping_Pallet': 'كمية المشحون',
    'accepted_quantity': 'كمية الطلبية المقبولة',
    'balance': 'مطلوب إنتاجه',
    'required_shipping': 'مطلوب شحنه',
    'production_shipping_balance': 'الرصيد',
  };

  // أعمدة تُجمع دائماً لحساب المؤشرات حتى لو كانت مخفية من إعدادات العرض.
  static const List<String> _requiredSumColumns = [
    'accepted_quantity',
    'Production_Pallet',
    'Shipping_Pallet',
    'balance',
    'required_shipping',
    'production_shipping_balance',
  ];

  List<String> selectedTextCols = [];
  List<String> selectedNumCols = [];

  List rawReportData = []; // البيانات الخام من السيرفر
  List mergedData = [];   // البيانات بعد الدمج
  List filteredData = []; // البيانات بعد الفلترة النهائية
  bool loading = false;

  Map<String, List<String>> activeFilters = {};

  @override
  void initState() {
    super.initState();
    _loadSavedColumns().then((_) {
      loadReport();
    });
  }

  Future<void> _loadSavedColumns() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedTextCols = prefs.getStringList('selectedTextCols') ?? [];
      selectedNumCols = prefs.getStringList('selectedNumCols') ?? [];
    });
  }

  Future<void> _saveColumns() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('selectedTextCols', selectedTextCols);
    await prefs.setStringList('selectedNumCols', selectedNumCols);
  }

  String formatNum(dynamic v, {bool isMoney = true}) {
    if (v == null) return isMoney ? '0.00' : '0';
    final formatter = intl.NumberFormat.decimalPattern();
    if (isMoney) {
      formatter.minimumFractionDigits = 2;
      formatter.maximumFractionDigits = 2;
    }
    return formatter.format(v is num ? v : double.tryParse(v.toString()) ?? 0);
  }

  Future<void> loadReport() async {
    setState(() => loading = true);
    try {
      // نرسل الـ status دائماً ضمن الـ group_columns للسيرفر لكي يعيد لنا البيانات موزعة حسب الحالة
      // ثم نقوم نحن بالدمج أو الفلترة برمجياً لتجنب خطأ الـ RPC
      // Serial يظل عمود رقم الطلبية الظاهر، أما SubID فيُستخدم داخلياً داخل قاعدة البيانات.
      // نطلب الحالتين دائماً حتى يعمل فلتر الحالة وانتهاء الإنتاج قبل الدمج.
      List<String> rpcGroupCols = List.from(selectedTextCols);
      if (!rpcGroupCols.contains('status')) rpcGroupCols.add('status');
      if (!rpcGroupCols.contains('production_finished')) {
        rpcGroupCols.add('production_finished');
      }
      if (!rpcGroupCols.contains('workflow_status')) {
        rpcGroupCols.add('workflow_status');
      }
      // نطلب Serial وSubID داخلياً لتوفير إجراءات على مستوى الطلبية،
      // دون إجبار المستخدم على إظهارهما كأعمدة في التقرير.
      if (!rpcGroupCols.contains('Serial')) rpcGroupCols.add('Serial');
      if (!rpcGroupCols.contains('SubID')) rpcGroupCols.add('SubID');

      // نرسل أعمدة الحساب الأساسية حتى لو لم يختر المستخدم إظهارها.
      final rpcSumCols = <String>{
        ...selectedNumCols,
        ..._requiredSumColumns,
      }.toList();

      final res = await supabase.rpc(
        'get_planning_report',
        params: {
          'p_date_from': intl.DateFormat('yyyy-MM-dd').format(fromDate),
          'p_date_to': intl.DateFormat('yyyy-MM-dd').format(toDate),
          'p_crop_name': null, 
          'p_crop_class': null,
          'p_group_columns': rpcGroupCols,
          'p_sum_columns': rpcSumCols,
        },
      );
      
      setState(() {
        rawReportData = List.from(res);
        _processAndMergeData();
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل التقرير: $e')),
        );
      }
    }
  }

  void _addOrderReference(Map<String, dynamic> target, Map<String, dynamic> extra) {
    final serial = extra['Serial']?.toString();
    final subId = extra['SubID'];
    if (serial == null || serial.isEmpty || subId == null) return;
    final refs = (target['_orderRefs'] as List<Map<String, dynamic>>?) ?? <Map<String, dynamic>>[];
    final exists = refs.any((r) => r['SubID'].toString() == subId.toString());
    if (!exists) {
      refs.add({'Serial': serial, 'SubID': subId});
      target['_orderRefs'] = refs;
    }
  }

  // دالة دمج الأسطر المتشابهة وجمع القيم الرقمية مع مراعاة فلتر الحالة
  void _processAndMergeData() {
    Map<String, Map<String, dynamic>> grouped = {};

    for (var row in rawReportData) {
      final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
      
      // دورة حياة الطلبية بالكامل تُدار من Planning_Orders.workflow_status.
      final workflowStatus = (extra['workflow_status'] ?? 'انتظار').toString();
      if (statusFilter != null && workflowStatus != statusFilter) continue;

      // يجب فصل المجموعات حسب الحالة حتى لا تختلط طلبيات بحالات مختلفة.
      String groupKey = "${row['crop_name']}_${row['class']}_$workflowStatus";
      for (var col in selectedTextCols) {
        if (col != 'status' && col != 'workflow_status') {
          groupKey += "_${extra[col] ?? ''}";
        }
      }

      if (!grouped.containsKey(groupKey)) {
        grouped[groupKey] = {
          'crop_name': row['crop_name'],
          'class': row['class'],
          'net_weight': (row['net_weight'] ?? 0) as num,
          'extra_columns': Map<String, dynamic>.from(extra),
          '_orderRefs': <Map<String, dynamic>>[],
        };
      } else {
        grouped[groupKey]!['net_weight'] += (row['net_weight'] ?? 0) as num;
        
        Map<String, dynamic> existingExtra = grouped[groupKey]!['extra_columns'];
        for (var numCol in {...selectedNumCols, ..._requiredSumColumns}) {
          num val = num.tryParse(extra[numCol]?.toString() ?? '0') ?? 0;
          num current = num.tryParse(existingExtra[numCol]?.toString() ?? '0') ?? 0;
          existingExtra[numCol] = current + val;
        }
      }
      _addOrderReference(grouped[groupKey]!, extra);
    }

    mergedData = grouped.values.toList();
    _applyLocalFilters();
  }

  void _applyLocalFilters() {
    setState(() {
      filteredData = mergedData.where((row) {
        bool match = true;
        final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};

        activeFilters.forEach((colKey, selectedValues) {
          if (selectedValues.isNotEmpty) {
            String rowValue = "";
            if (colKey == 'crop_name') {
              rowValue = row['crop_name']?.toString() ?? "";
            } else if (colKey == 'class') {
              rowValue = row['class']?.toString() ?? "";
            } else {
              rowValue = extra[colKey]?.toString() ?? "";
            }
            if (!selectedValues.contains(rowValue)) match = false;
          }
        });
        
        return match;
      }).toList();
    });
  }

  num get currentTotalWeight => filteredData.fold(0, (s, e) => s + (e['net_weight'] ?? 0));

  num sumNumericColumn(String columnName) {
    if (filteredData.isEmpty) return 0;
    return filteredData.fold(0, (s, e) {
      final extra = e['extra_columns'] as Map<String, dynamic>? ?? {};
      final val = extra[columnName];
      return s + (val is num ? val : (double.tryParse(val?.toString() ?? '0') ?? 0));
    });
  }

  void _showFilterDialog(String title, String colKey) {
    Set<String> uniqueValues = {};
    for (var row in mergedData) {
      final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
      if (colKey == 'crop_name') uniqueValues.add(row['crop_name']?.toString() ?? "");
      else if (colKey == 'class') uniqueValues.add(row['class']?.toString() ?? "");
      else uniqueValues.add(extra[colKey]?.toString() ?? "");
    }
    
    List<String> sortedList = uniqueValues.where((v) => v.isNotEmpty).toList()..sort();
    List<String> tempSelected = List.from(activeFilters[colKey] ?? []);
    String dialogSearchQuery = "";

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          List<String> filteredList = sortedList
              .where((item) => item.toLowerCase().contains(dialogSearchQuery.toLowerCase()))
              .toList();

          return AlertDialog(
            title: Text('فلترة $title'),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'بحث داخل القائمة...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => setDialogState(() => dialogSearchQuery = v),
                  ),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final val = filteredList[index];
                        return CheckboxListTile(
                          title: Text(val),
                          value: tempSelected.contains(val),
                          onChanged: (checked) {
                            setDialogState(() {
                              if (checked!) tempSelected.add(val);
                              else tempSelected.remove(val);
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  setState(() {
                    activeFilters[colKey] = [];
                    _applyLocalFilters();
                  });
                  Navigator.pop(context);
                },
                child: const Text('إلغاء الكل', style: TextStyle(color: Colors.red)),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    activeFilters[colKey] = tempSelected;
                    _applyLocalFilters();
                  });
                  Navigator.pop(context);
                },
                child: const Text('تطبيق'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _runOrderAction(Map<String, dynamic> row, String action) async {
    final refs = (row['_orderRefs'] as List<Map<String, dynamic>>?) ?? [];
    final serials = refs.map((e) => e['Serial'].toString()).toSet().toList()..sort();
    if (serials.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يوجد رقم طلبية مرتبط بهذا الصف')),
      );
      return;
    }

    String? selectedSerial;
    if (serials.length == 1) {
      selectedSerial = serials.first;
    } else {
      selectedSerial = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('اختر رقم الطلبية'),
          content: SizedBox(
            width: 320,
            child: ListView(
              shrinkWrap: true,
              children: serials.map((serial) => ListTile(
                title: Text(serial),
                onTap: () => Navigator.pop(dialogContext, serial),
              )).toList(),
            ),
          ),
        ),
      );
    }
    if (selectedSerial == null || !mounted) return;

    if (action == 'edit') {
      final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => _OrderAcceptedQuantityScreen(
          supabase: supabase,
          serial: selectedSerial!,
        ),
      ));
      if (saved == true && mounted) loadReport();
    } else {
      await _setOrderWorkflowStatus(selectedSerial, action);
    }
  }

  Future<void> _setOrderWorkflowStatus(String serial, String newStatus) async {
    try {
      final orderLines = await supabase
          .from('Stations_ActualSalesOrders')
          .select('SubID, PalletsCount')
          .eq('Serial', serial);

      if (orderLines.isEmpty) {
        throw Exception('لم يتم العثور على أسطر الطلبية $serial');
      }

      final finished = newStatus == 'انتهاء انتاج' || newStatus == 'اكتمال';
      for (final line in orderLines) {
        final subId = line['SubID'];
        if (subId == null) continue;

        final updated = await supabase
            .from('Planning_Orders')
            .update({
              'workflow_status': newStatus,
              'production_finished': finished,
            })
            .eq('order_id', subId)
            .select('order_id');

        // احتياطياً: إنشاء سجل مفقود دون التأثير على سجلات Planning_Orders الموجودة.
        if (updated.isEmpty) {
          await supabase.from('Planning_Orders').insert({
            'order_id': subId,
            'workflow_status': newStatus,
            'production_finished': finished,
            'accepted_quantity': (line['PalletsCount'] as num?)?.toDouble() ?? 0,
          });
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تحديث حالة الطلبية $serial إلى: $newStatus')),
      );
      await loadReport();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تحديث حالة الطلبية: $e')),
      );
    }
  }

  Widget _orderActionsCell(Map<String, dynamic> row) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PopupMenuButton<String>(
          tooltip: 'تغيير حالة الطلبية',
          icon: const Icon(Icons.sync_alt_rounded, color: Colors.teal, size: 22),
          onSelected: (status) => _runOrderAction(row, status),
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'انتظار', child: ListTile(dense: true, leading: Icon(Icons.hourglass_empty), title: Text('إعادة إلى انتظار'))),
            PopupMenuItem(value: 'تحت التشغيل', child: ListTile(dense: true, leading: Icon(Icons.play_circle_outline), title: Text('تحت التشغيل'))),
            PopupMenuItem(value: 'انتهاء انتاج', child: ListTile(dense: true, leading: Icon(Icons.task_alt), title: Text('انتهاء إنتاج'))),
            PopupMenuItem(value: 'اكتمال', child: ListTile(dense: true, leading: Icon(Icons.check_circle), title: Text('اكتمال'))),
          ],
        ),
        IconButton(
          tooltip: 'تعديل الكمية المقبولة',
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints.tightFor(width: 36, height: 36),
          padding: EdgeInsets.zero,
          onPressed: () => _runOrderAction(row, 'edit'),
          icon: const Icon(Icons.edit_note_rounded, color: Colors.blue, size: 22),
        ),
      ],
    );
  }

  Widget _buildFilterHeader(String title, String colKey) {
    bool isFiltered = activeFilters[colKey]?.isNotEmpty ?? false;
    return InkWell(
      onTap: () => _showFilterDialog(title, colKey),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title),
          Icon(Icons.filter_alt, size: 16, color: isFiltered ? Colors.blue : Colors.grey[400]),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text('تقرير التخطيط '),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'نسخ الجدول إلى Excel',
              icon: const Icon(Icons.table_view_rounded),
              onPressed: loading || filteredData.isEmpty ? null : _copyTableToExcel,
            ),
            IconButton(icon: const Icon(Icons.refresh), onPressed: loadReport),
          ],
        ),
        body: Column(
          children: [
            _filtersSection(),
            // _summaryCards(),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : _tableSection(),
            ),
          ],
        ),
      ),
    );
  }

  String _excelCell(dynamic value) {
    if (value == null) return '';
    // Keep numeric values unformatted so Excel can recognize them as numbers.
    if (value is num || value is bool) return value.toString();
    return value.toString().replaceAll('\t', ' ').replaceAll('\r', ' ').replaceAll('\n', ' ');
  }

  Future<void> _copyTableToExcel() async {
    if (filteredData.isEmpty) return;

    final visibleTextColumns = selectedTextCols.where((c) => c != 'status').toList();
    final visibleNumericColumns = selectedNumCols.toList();
    final headers = <String>[
      'الصنف',
      'الدرجة',
      'الوزن الكلي',
      ...visibleTextColumns.map((c) => textColumnsMap[c] ?? c),
      ...visibleNumericColumns.map((c) => numericColumnsMap[c] ?? c),
    ];

    final lines = <String>[
      headers.map(_excelCell).join('\t'),
    ];

    for (final row in filteredData) {
      final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
      final values = <dynamic>[
        row['crop_name'],
        row['class'],
        row['net_weight'],
        ...visibleTextColumns.map((c) => extra[c]),
        ...visibleNumericColumns.map((c) => extra[c]),
      ];
      lines.add(values.map(_excelCell).join('\t'));
    }

    final totals = <dynamic>[
      'الإجمالي',
      '',
      currentTotalWeight,
      ...visibleTextColumns.map((_) => ''),
      ...visibleNumericColumns.map((c) => sumNumericColumn(c)),
    ];
    lines.add(totals.map(_excelCell).join('\t'));

    try {
      await Clipboard.setData(ClipboardData(text: lines.join('\n')));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم نسخ ${filteredData.length} صف إلى الحافظة. افتح Excel والصق باستخدام Ctrl + V'),
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر نسخ الجدول: $e')),
      );
    }
  }

  Widget _filtersSection() {
    return Card(
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                const Text('الحالة: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['انتظار', 'تحت التشغيل', 'انتهاء انتاج', 'اكتمال'].map((s) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Text(s, style: const TextStyle(fontSize: 11)),
                            selected: statusFilter == s,
                            onSelected: (selected) {
                              setState(() {
                                statusFilter = selected ? s : null;
                                // نقوم بإعادة معالجة البيانات الموجودة أصلاً
                                _processAndMergeData();
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: _showColumnsOptions,
                  icon: const Icon(Icons.view_column_rounded),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _dateItem('من', fromDate, () async {
                  final picked = await showDatePicker(context: context, initialDate: fromDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
                  if (picked != null) setState(() { fromDate = picked; loadReport(); });
                }),
                _dateItem('إلى', toDate, () async {
                  final picked = await showDatePicker(context: context, initialDate: toDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
                  if (picked != null) setState(() { toDate = picked; loadReport(); });
                }),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      activeFilters.clear();
                      statusFilter = null;
                      _processAndMergeData();
                    });
                  },
                  icon: const Icon(Icons.filter_alt_off, size: 16,color: color_cancel,),
                  label: const Text('مسح', style: TextStyle(fontSize: 12)),
                ),
                 TextButton.icon(
                  onPressed: () {
                    setState(() {
                Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (context) =>
                                     const ReportsScreen()
                                 
                          ));
                    });
                  },
                  icon: const Icon(Icons.auto_mode, size: 16,color: color_finish,),
                  label: const Text('التشغيل', style: TextStyle(fontSize: 12)),
                )

               
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          _cardInfo('إجمالي الوزن المعروض', formatNum(currentTotalWeight), Colors.teal),
        ],
      ),
    );
  }

  Widget _cardInfo(String title, String value, Color color) {
    return Expanded(
      child: Card(
        color: color.withOpacity(0.05),
        elevation: 0,
        shape: RoundedRectangleBorder(side: BorderSide(color: color.withOpacity(0.2)), borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Color _calculatedColumnColor(String column) {
    switch (column) {
      case 'balance':
        return Colors.blue;
      case 'required_shipping':
        return Colors.deepOrange;
      case 'production_shipping_balance':
        return Colors.teal;
      default:
        return Colors.transparent;
    }
  }

  DataCell _numericDataCell(String column, dynamic value, {bool bold = false}) {
    final color = _calculatedColumnColor(column);
    final isCalculated = color != Colors.transparent;
    return DataCell(
      Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: isCalculated
            ? BoxDecoration(
                color: color.withOpacity(0.10),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withOpacity(0.28)),
              )
            : null,
        child: Text(
          formatNum(value),
          style: TextStyle(
            color: isCalculated ? color : null,
            fontWeight: bold || isCalculated ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _tableSection() {
    if (filteredData.isEmpty && !loading) return const Center(child: Padding(
      padding: EdgeInsets.all(20.0),
      child: Text('لا توجد بيانات تطابق الاختيارات'),
    ));
    
    return Card(
      margin: const EdgeInsets.all(12),
      clipBehavior: Clip.antiAlias,
      child: Scrollbar(
        controller: _verticalScrollController,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _verticalScrollController,
          primary: false,
          scrollDirection: Axis.vertical,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(Colors.blueGrey[50]),
              columnSpacing: 20,
              horizontalMargin: 15,
              columns: [
                const DataColumn(label: Text('إجراءات الطلبية')),
                DataColumn(label: _buildFilterHeader('الصنف', 'crop_name')),
                DataColumn(label: _buildFilterHeader('الدرجة', 'class')),
                const DataColumn(label: Text('الوزن الكلي')),
                ...selectedTextCols.where((c) => c != 'status').map((c) => DataColumn(label: _buildFilterHeader(textColumnsMap[c] ?? c, c))),
                ...selectedNumCols.map((c) => DataColumn(label: Text(numericColumnsMap[c] ?? c))),
              ],
              rows: [
                ...filteredData.map((row) {
                  final extra = row['extra_columns'] as Map<String, dynamic>? ?? {};
                  return DataRow(cells: [
                    DataCell(_orderActionsCell(row)),
                    DataCell(Text(row['crop_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500))),
                    DataCell(Text(row['class'] ?? '')),
                    DataCell(Text(formatNum(row['net_weight']))),
                    ...selectedTextCols.where((c) => c != 'status').map((c) => DataCell(Text(extra[c]?.toString() ?? '-'))),
                    ...selectedNumCols.map((c) => _numericDataCell(c, extra[c])),
                  ]);
                }),
                // سطر الإجمالي النهائي
                DataRow(
                  color: WidgetStateProperty.all(Colors.amber[50]),
                  cells: [
                    const DataCell(Text('')),
                    const DataCell(Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.bold))),
                    const DataCell(Text('')),
                    DataCell(Text(formatNum(currentTotalWeight), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))),
                    ...selectedTextCols.where((c) => c != 'status').map((_) => const DataCell(Text(''))),
                    ...selectedNumCols.map((c) => _numericDataCell(c, sumNumericColumn(c), bold: true)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showColumnsOptions() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('إعدادات الأعمدة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...textColumnsMap.entries.map((entry) => CheckboxListTile(
                  title: Text(entry.value),
                  value: selectedTextCols.contains(entry.key),
                  onChanged: (v) => setLocal(() => v! ? selectedTextCols.add(entry.key) : selectedTextCols.remove(entry.key)),
                )),
                const Divider(),
                ...numericColumnsMap.entries.map((entry) => CheckboxListTile(
                  title: Text(entry.value),
                  value: selectedNumCols.contains(entry.key),
                  onChanged: (v) => setLocal(() => v! ? selectedNumCols.add(entry.key) : selectedNumCols.remove(entry.key)),
                )),
              ],
            ),
          ),
          actions: [
            ElevatedButton(onPressed: () { _saveColumns(); Navigator.pop(context); loadReport(); }, child: const Text('تطبيق')),
          ],
        ),
      ),
    );
  }

  Widget _dateItem(String label, DateTime value, VoidCallback onPick) {
    return InkWell(
      onTap: onPick,
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          Text(intl.DateFormat('yyyy-MM-dd').format(value), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
        ],
      ),
    );
  }
}

class _OrderAcceptedQuantityScreen extends StatefulWidget {
  final SupabaseClient supabase;
  final String serial;

  const _OrderAcceptedQuantityScreen({
    required this.supabase,
    required this.serial,
  });

  @override
  State<_OrderAcceptedQuantityScreen> createState() => _OrderAcceptedQuantityScreenState();
}

class _OrderAcceptedQuantityScreenState extends State<_OrderAcceptedQuantityScreen> {
  bool loading = true;
  bool saving = false;
  List<Map<String, dynamic>> rows = [];
  final Map<String, TextEditingController> controllers = {};
  final Map<String, double> originalValues = {};

  @override
  void initState() {
    super.initState();
    _loadOrderLines();
  }

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadOrderLines() async {
    try {
      final result = await widget.supabase
          .from('Stations_ActualSalesOrders')
          .select('Serial, SubID, Items, Class, Count, CTNWeight, CTNType, Brand, PalletsCount')
          .eq('Serial', widget.serial)
          .order('SubID');

      final ids = result.map((r) => r['SubID']).where((id) => id != null).toList();
      List<dynamic> planningRows = [];
      if (ids.isNotEmpty) {
        planningRows = await widget.supabase
            .from('Planning_Orders')
            .select('order_id, accepted_quantity')
            .inFilter('order_id', ids);
      }
      final acceptedById = <String, double>{};
      for (final item in planningRows) {
        acceptedById[item['order_id'].toString()] = (item['accepted_quantity'] as num?)?.toDouble() ?? 0;
      }

      rows = result.map<Map<String, dynamic>>((source) {
        final row = Map<String, dynamic>.from(source);
        final id = row['SubID'].toString();
        final accepted = acceptedById[id] ?? (row['PalletsCount'] as num?)?.toDouble() ?? 0;
        row['accepted_quantity'] = accepted;
        controllers[id] = TextEditingController(text: accepted.toString());
        originalValues[id] = accepted;
        return row;
      }).toList();

      if (mounted) setState(() => loading = false);
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل تفاصيل الطلبية: $e')),
        );
      }
    }
  }

  Future<void> _save() async {
    if (saving) return;
    final changes = <Map<String, dynamic>>[];
    for (final row in rows) {
      final id = row['SubID'].toString();
      final value = double.tryParse(controllers[id]!.text.trim());
      if (value == null || value < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('يرجى إدخال كمية صحيحة أكبر من أو تساوي صفر')),
        );
        return;
      }
      if ((value - (originalValues[id] ?? 0)).abs() > 0.000001) {
        changes.add({'id': row['SubID'], 'value': value, 'source': row});
      }
    }

    setState(() => saving = true);
    try {
      for (final change in changes) {
        final updated = await widget.supabase
            .from('Planning_Orders')
            .update({'accepted_quantity': change['value']})
            .eq('order_id', change['id'])
            .select('order_id');
        if (updated.isEmpty) {
          await widget.supabase.from('Planning_Orders').insert({
            'order_id': change['id'],
            'accepted_quantity': change['value'],
          });
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم حفظ ${changes.length} تعديل')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر حفظ الكميات: $e')),
        );
      }
    }
  }

  String _formatEditNumber(num value) => intl.NumberFormat('#,##0.##').format(value);

  Widget _editSummary(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 11, color: Colors.black54)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _detailItem(String label, dynamic value) {
    return Container(
      constraints: const BoxConstraints(minWidth: 105),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.07),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.black54)),
          const SizedBox(height: 3),
          Text(_value(value), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildOrderLineCard(Map<String, dynamic> row, int index) {
    final id = row['SubID'].toString();
    final orderQty = (row['PalletsCount'] as num?)?.toDouble() ?? 0;
    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.withOpacity(0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.10),
                  child: Text('${index + 1}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    '${_value(row['Items'])} - ${_value(row['Class'])}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                Text('SubID: $id', style: const TextStyle(fontSize: 10, color: Colors.black45)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _detailItem('الحجم', row['Count']),
                _detailItem('وزن الكرتونة', row['CTNWeight']),
                _detailItem('نوع الكرتونة', row['CTNType']),
                _detailItem('البراند', row['Brand']),
                _detailItem('كمية الطلبية', _formatEditNumber(orderQty)),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: Colors.teal.withOpacity(0.07),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: Colors.teal.withOpacity(0.22)),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('الكمية المقبولة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        SizedBox(height: 3),
                        Text('يمكن تعديلها بشكل مستقل لهذا السطر', style: TextStyle(fontSize: 10, color: Colors.black54)),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 135,
                    child: TextField(
                      controller: controllers[id],
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: Theme.of(context).cardColor,
                        suffixText: 'كمية',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _value(dynamic value) => value?.toString() ?? '-';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('تعديل الكمية المقبولة - ${widget.serial}'),
          actions: [
            IconButton(
              tooltip: 'حفظ التعديلات',
              onPressed: loading || saving ? null : _save,
              icon: saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
            ),
          ],
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : rows.isEmpty
                ? const Center(child: Text('لا توجد أسطر لهذه الطلبية'))
                : Column(
                    children: [
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.45),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('رقم الطلبية', style: TextStyle(fontSize: 12, color: Colors.black54)),
                                Text(widget.serial, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            _editSummary('عدد الأسطر', rows.length.toString()),
                            _editSummary('إجمالي كمية الطلبية', _formatEditNumber(rows.fold<double>(0, (sum, row) => sum + ((row['PalletsCount'] as num?)?.toDouble() ?? 0)))),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
                          itemCount: rows.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) => _buildOrderLineCard(rows[index], index),
                        ),
                      ),
                      SafeArea(
                        top: false,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8, offset: const Offset(0, -2))],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: saving ? null : _save,
                            icon: saving
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(Icons.save_outlined),
                            label: Text(saving ? 'جارٍ الحفظ...' : 'حفظ التعديلات'),
                            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
