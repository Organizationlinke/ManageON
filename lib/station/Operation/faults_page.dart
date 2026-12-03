
// // import 'package:flutter/material.dart';
// // import 'package:supabase_flutter/supabase_flutter.dart';
// // import 'dart:async';
// // import 'package:intl/intl.dart' as intl;

// // class MainNavigationScreen extends StatefulWidget {
// //   @override
// //   _MainNavigationScreenState createState() => _MainNavigationScreenState();
// // }

// // class _MainNavigationScreenState extends State<MainNavigationScreen> {
// //   int _selectedIndex = 0;

// //   final List<Widget> _pages = [
// //     FaultDashboard(),
// //     FaultReportPage(),
// //   ];

// //   @override
// //   Widget build(BuildContext context) {
// //     return Directionality(
// //       textDirection: TextDirection.rtl,
// //       child: Scaffold(
// //         body: _pages[_selectedIndex],
// //         bottomNavigationBar: BottomNavigationBar(
// //           currentIndex: _selectedIndex,
// //           onTap: (index) => setState(() => _selectedIndex = index),
// //           items: const [
// //             BottomNavigationBarItem(icon: Icon(Icons.edit_note), label: 'تسجيل الأعطال'),
// //             BottomNavigationBarItem(icon: Icon(Icons.assessment), label: 'التقارير'),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// // // --- شاشة لوحة التحكم وتسجيل الأعطال ---
// // class FaultDashboard extends StatefulWidget {
// //   @override
// //   _FaultDashboardState createState() => _FaultDashboardState();
// // }

// // class _FaultDashboardState extends State<FaultDashboard> with SingleTickerProviderStateMixin {
// //   late TabController _tabController;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _tabController = TabController(length: 2, vsync: this);
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text('إدارة أعطال الخطوط'),
// //         bottom: TabBar(
// //           labelColor: const Color.fromARGB(255, 255, 255, 255),
// //           controller: _tabController,
// //           tabs: const [
// //             Tab(text: 'الخط الأول'),
// //             Tab(text: 'الخط الثاني'),
// //           ],
// //         ),
// //       ),
// //       body: TabBarView(
// //         controller: _tabController,
// //         children: [
// //           FaultLineView(lineName: 'الخط الأول'),
// //           FaultLineView(lineName: 'الخط الثاني'),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class FaultLineView extends StatefulWidget {
// //   final String lineName;
// //   FaultLineView({required this.lineName});

// //   @override
// //   _FaultLineViewState createState() => _FaultLineViewState();
// // }

// // class _FaultLineViewState extends State<FaultLineView> {
// //   final SupabaseClient supabase = Supabase.instance.client;
// //   List<dynamic> activeFaults = [];
// //   bool isLoading = true;
// //   bool isStopLine = true;
// //   String selectedFaultType = 'عطل'; 

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchActiveFaults();
// //   }

// //   Future<void> _fetchActiveFaults() async {
// //     try {
// //       final response = await supabase
// //           .from('Fault_Logging')
// //           .select()
// //           .eq('line', widget.lineName)
// //           .isFilter('fix_time', null)
// //           .order('fault_time', ascending: false);

// //       setState(() {
// //         activeFaults = response;
// //         isLoading = false;
// //       });
// //     } catch (e) {
// //       setState(() => isLoading = false);
// //     }
// //   }

// //   Future<void> _quickRegisterFault() async {
// //     bool? confirm = await showDialog<bool>(
// //       context: context,
// //       builder: (context) => AlertDialog(
// //         title: const Text('تأكيد التسجيل'),
// //         content: Text('سيتم تسجيل ($selectedFaultType) للـ ${widget.lineName}.'),
// //         actions: [
// //           TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
// //           TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('تأكيد')),
// //         ],
// //       ),
// //     );

// //     if (confirm == true) {
// //       try {
// //         await supabase.from('Fault_Logging').insert({
// //           'line': widget.lineName,
// //           'is_stop': isStopLine,
// //           'fault_type': selectedFaultType,
// //           'fault_time': DateTime.now().toUtc().toIso8601String(),
// //         });
// //         _fetchActiveFaults();
// //       } catch (e) {
// //         print('error :$e');
// //         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في الاتصال')));
// //       }
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       children: [
// //         Container(
// //           padding: const EdgeInsets.all(16),
// //           decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
// //           child: Column(
// //             children: [
// //               Row(
// //                 children: [
// //                   Expanded(
// //                     child: DropdownButtonFormField<String>(
// //                       value: selectedFaultType,
// //                       decoration: const InputDecoration(labelText: 'نوع البلاغ', border: OutlineInputBorder()),
// //                       items: ['عطل', 'توقف', 'راحة'].map((String val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
// //                       onChanged: (val) => setState(() => selectedFaultType = val!),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 10),
// //                   Column(
// //                     children: [
// //                       const Text('توقف؟', style: TextStyle(fontSize: 10)),
// //                       Switch(value: isStopLine, activeColor: Colors.red, onChanged: (val) => setState(() => isStopLine = val)),
// //                     ],
// //                   )
// //                 ],
// //               ),
// //               const SizedBox(height: 10),
// //               ElevatedButton(
// //                 style: ElevatedButton.styleFrom(backgroundColor: isStopLine ? Colors.red : Colors.orange, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 45)),
// //                 onPressed: _quickRegisterFault,
// //                 child: Text('تسجيل $selectedFaultType الآن'),
// //               ),
// //             ],
// //           ),
// //         ),
// //         Expanded(
// //           child: isLoading 
// //             ? const Center(child: CircularProgressIndicator()) 
// //             : ListView.builder(
// //                 itemCount: activeFaults.length,
// //                 itemBuilder: (context, index) => FaultCard(
// //                   fault: activeFaults[index],
// //                   onRepair: _fetchActiveFaults,
// //                   onUpdate: _fetchActiveFaults,
// //                 ),
// //               ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// // // --- شاشة التقارير المحدثة مع إمكانية التعديل الشامل لأي سجل ---
// // class FaultReportPage extends StatefulWidget {
// //   @override
// //   _FaultReportPageState createState() => _FaultReportPageState();
// // }

// // class _FaultReportPageState extends State<FaultReportPage> {
// //   final SupabaseClient supabase = Supabase.instance.client;
// //   DateTime selectedDate = DateTime.now();
// //   List<dynamic> allReportData = [];
// //   bool loading = false;
  
// //   String typeFilter = 'الكل';

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchReport();
// //   }

// //   Future<void> _fetchReport() async {
// //     setState(() => loading = true);
// //     final startOfDay = DateTime(selectedDate.year, selectedDate.month, selectedDate.day).toUtc();
// //     final endOfDay = startOfDay.add(const Duration(days: 1));

// //     try {
// //       final response = await supabase
// //           .from('Fault_Logging')
// //           .select()
// //           .gte('fault_time', startOfDay.toIso8601String())
// //           .lt('fault_time', endOfDay.toIso8601String())
// //           .order('fault_time', ascending: false);

// //       setState(() {
// //         allReportData = response;
// //         loading = false;
// //       });
// //     } catch (e) {
// //       setState(() => loading = false);
// //     }
// //   }

// //   List<dynamic> get filteredData {
// //     if (typeFilter == 'الكل') return allReportData;
// //     return allReportData.where((f) => f['fault_type'] == typeFilter).toList();
// //   }

// //   Duration _getLineStopTime(String lineName) {
// //     int totalMinutes = 0;
// //     for (var f in filteredData) {
// //       if (f['line'] == lineName && f['is_stop'] == true && f['fix_time'] != null) {
// //         final start = DateTime.parse(f['fault_time']);
// //         final end = DateTime.parse(f['fix_time']);
// //         totalMinutes += end.difference(start).inMinutes;
// //       }
// //     }
// //     return Duration(minutes: totalMinutes);
// //   }

// //   // دالة تفتح نافذة حوارية لتعديل أي سجل مسبق
// //   Future<void> _showEditDialog(dynamic fault) async {
// //     final TextEditingController reasonController = TextEditingController(text: fault['reason'] ?? '');
// //     String currentType = fault['fault_type'] ?? 'عطل';
// //     String? currentDept = fault['department'];
// //     bool currentIsStop = fault['is_stop'] ?? false;
// //     String currentLine = fault['line'] ?? 'الخط الأول';
    
// //     DateTime faultTime = DateTime.parse(fault['fault_time']).toLocal();
// //     DateTime? fixTime = fault['fix_time'] != null ? DateTime.parse(fault['fix_time']).toLocal() : null;

// //     await showDialog(
// //       context: context,
// //       builder: (context) {
// //         return StatefulBuilder(
// //           builder: (context, setDialogState) {
// //             return AlertDialog(
// //               title: Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   const Text('تعديل بيانات السجل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //                   IconButton(
// //                     icon: const Icon(Icons.delete_forever, color: Colors.red),
// //                     onPressed: () async {
// //                       bool confirmDelete = await showDialog(
// //                         context: context,
// //                         builder: (ctx) => AlertDialog(
// //                           title: const Text('حذف السجل'),
// //                           content: const Text('هل أنت تأكد من رغبتك في حذف هذا السجل نهائياً؟'),
// //                           actions: [
// //                             TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
// //                             TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف', style: TextStyle(color: Colors.red))),
// //                           ],
// //                         ),
// //                       ) ?? false;

// //                       if (confirmDelete) {
// //                         await supabase.from('Fault_Logging').delete().eq('id', fault['id']);
// //                         Navigator.pop(context);
// //                         _fetchReport();
// //                       }
// //                     },
// //                   )
// //                 ],
// //               ),
// //               content: SingleChildScrollView(
// //                 child: Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     DropdownButtonFormField<String>(
// //                       value: currentLine,
// //                       decoration: const InputDecoration(labelText: 'الخط'),
// //                       items: ['الخط الأول', 'الخط الثاني'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
// //                       onChanged: (val) => setDialogState(() => currentLine = val!),
// //                     ),
// //                     const SizedBox(height: 10),
// //                     DropdownButtonFormField<String>(
// //                       value: currentType,
// //                       decoration: const InputDecoration(labelText: 'نوع البلاغ'),
// //                       items: ['عطل', 'توقف', 'راحة'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
// //                       onChanged: (val) => setDialogState(() => currentType = val!),
// //                     ),
// //                     const SizedBox(height: 10),
// //                     SwitchListTile(
// //                       title: const Text('تسبب في توقف الخط؟'),
// //                       value: currentIsStop,
// //                       activeColor: Colors.red,
// //                       onChanged: (val) => setDialogState(() => currentIsStop = val),
// //                     ),
// //                     const SizedBox(height: 10),
// //                     DropdownButtonFormField<String>(
// //                       value: currentDept,
// //                       decoration: const InputDecoration(labelText: 'الإدارة المسؤولية'),
// //                       items: ['الإنتاج', 'الصيانة', 'المخازن', 'الجودة'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
// //                       onChanged: (val) => setDialogState(() => currentDept = val),
// //                     ),
// //                     const SizedBox(height: 10),
// //                     TextField(
// //                       controller: reasonController,
// //                       decoration: const InputDecoration(labelText: 'السبب'),
// //                     ),
// //                     const SizedBox(height: 15),
// //                     ListTile(
// //                       dense: true,
// //                       title: const Text('وقت البداية'),
// //                       subtitle: Text(intl.DateFormat('yyyy-MM-dd HH:mm').format(faultTime)),
// //                       trailing: const Icon(Icons.access_time),
// //                       onTap: () async {
// //                         TimeOfDay? pickedTime = await showTimePicker(
// //                           context: context,
// //                           initialTime: TimeOfDay.fromDateTime(faultTime),
// //                         );
// //                         if (pickedTime != null) {
// //                           setDialogState(() {
// //                             faultTime = DateTime(
// //                               faultTime.year,
// //                               faultTime.month,
// //                               faultTime.day,
// //                               pickedTime.hour,
// //                               pickedTime.minute,
// //                             );
// //                           });
// //                         }
// //                       },
// //                     ),
// //                     ListTile(
// //                       dense: true,
// //                       title: const Text('وقت الإصلاح/الإغلاق'),
// //                       subtitle: Text(fixTime != null ? intl.DateFormat('yyyy-MM-dd HH:mm').format(fixTime!) : 'نشط (غير مغلق)'),
// //                       trailing: const Icon(Icons.check_circle_outline),
// //                       onTap: () async {
// //                         TimeOfDay? pickedTime = await showTimePicker(
// //                           context: context,
// //                           initialTime: fixTime != null ? TimeOfDay.fromDateTime(fixTime!) : TimeOfDay.now(),
// //                         );
// //                         if (pickedTime != null) {
// //                           setDialogState(() {
// //                             fixTime = DateTime(
// //                               selectedDate.year,
// //                               selectedDate.month,
// //                               selectedDate.day,
// //                               pickedTime.hour,
// //                               pickedTime.minute,
// //                             );
// //                           });
// //                         }
// //                       },
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               actions: [
// //                 TextButton(
// //                   onPressed: () => Navigator.pop(context),
// //                   child: const Text('إلغاء'),
// //                 ),
// //                 ElevatedButton(
// //                   style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
// //                   onPressed: () async {
// //                     Map<String, dynamic> updateData = {
// //                       'line': currentLine,
// //                       'fault_type': currentType,
// //                       'is_stop': currentIsStop,
// //                       'department': currentDept,
// //                       'reason': reasonController.text,
// //                       'fault_time': faultTime.toUtc().toIso8601String(),
// //                       'fix_time': fixTime?.toUtc().toIso8601String(),
// //                     };

// //                     await supabase.from('Fault_Logging').update(updateData).eq('id', fault['id']);
// //                     Navigator.pop(context);
// //                     _fetchReport();
// //                   },
// //                   child: const Text('حفظ التعديلات'),
// //                 ),
// //               ],
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final stopLine1 = _getLineStopTime('الخط الأول');
// //     final stopLine2 = _getLineStopTime('الخط الثاني');

// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text('تقارير الأعطال اليومية'),
// //         actions: [
// //           IconButton(
// //             icon: const Icon(Icons.event),
// //             onPressed: () async {
// //               final picked = await showDatePicker(
// //                 context: context,
// //                 initialDate: selectedDate,
// //                 firstDate: DateTime(2022),
// //                 lastDate: DateTime.now(),
// //               );
// //               if (picked != null) {
// //                 setState(() => selectedDate = picked);
// //                 _fetchReport();
// //               }
// //             },
// //           )
// //         ],
// //       ),
// //       body: Column(
// //         children: [
// //           // 1. فلتر النوع العلوي
// //           Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
// //             color: Colors.indigo.shade50,
// //             child: Row(
// //               children: [
// //                 const Text('فلتر النوع:', style: TextStyle(fontWeight: FontWeight.bold)),
// //                 const SizedBox(width: 10),
// //                 Expanded(
// //                   child: SegmentedButton<String>(
// //                     segments: const [
// //                       ButtonSegment(value: 'الكل', label: Text('الكل', style: TextStyle(fontSize: 12))),
// //                       ButtonSegment(value: 'عطل', label: Text('عطل', style: TextStyle(fontSize: 12))),
// //                       ButtonSegment(value: 'توقف', label: Text('توقف', style: TextStyle(fontSize: 12))),
// //                       ButtonSegment(value: 'راحة', label: Text('راحة', style: TextStyle(fontSize: 12))),
// //                     ],
// //                     selected: {typeFilter},
// //                     onSelectionChanged: (Set<String> newSelection) {
// //                       setState(() => typeFilter = newSelection.first);
// //                     },
// //                     style: SegmentedButton.styleFrom(
// //                       visualDensity: VisualDensity.compact,
// //                       selectedBackgroundColor: Colors.indigo,
// //                       selectedForegroundColor: Colors.white,
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
          
// //           // 2. إجمالي الوقت لكل خط (يتأثر بالفلتر)
// //           Container(
// //             padding: const EdgeInsets.all(12),
// //             decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
// //             child: Row(
// //               children: [
// //                 Expanded(child: _SummaryBox(title: 'الخط الأول (توقف)', duration: stopLine1, color: Colors.red.shade700)),
// //                 Container(width: 1, height: 40, color: Colors.grey.shade300),
// //                 Expanded(child: _SummaryBox(title: 'الخط الثاني (توقف)', duration: stopLine2, color: Colors.red.shade700)),
// //               ],
// //             ),
// //           ),

// //           // 3. جدول البيانات المطور مع خيار التعديل لكل صف
// //           Expanded(
// //             child: loading
// //                 ? const Center(child: CircularProgressIndicator())
// //                 : filteredData.isEmpty
// //                     ? const Center(child: Text('لا توجد بيانات تطابق الفلتر'))
// //                     : Theme(
// //                         data: Theme.of(context).copyWith(dividerColor: Colors.grey.shade200),
// //                         child: SingleChildScrollView(
// //                           scrollDirection: Axis.vertical,
// //                           child: SingleChildScrollView(
// //                             scrollDirection: Axis.horizontal,
// //                             child: DataTable(
// //                               columnSpacing: 20,
// //                               headingRowColor: MaterialStateProperty.all(Colors.grey.shade100),
// //                               columns: const [
// //                                 DataColumn(label: Text('تعديل')),
// //                                 DataColumn(label: Text('الخط')),
// //                                 DataColumn(label: Text('النوع')),
// //                                 DataColumn(label: Text('الحالة')),
// //                                 DataColumn(label: Text('البداية')),
// //                                 DataColumn(label: Text('الإصلاح')),
// //                                 DataColumn(label: Text('المدة')),
// //                                 DataColumn(label: Text('الإدارة')),
// //                                 DataColumn(label: Text('السبب')),
// //                               ],
// //                               rows: filteredData.map((f) => DataRow(cells: [
// //                                 DataCell(
// //                                   IconButton(
// //                                     icon: const Icon(Icons.edit, color: Colors.indigo, size: 20),
// //                                     onPressed: () => _showEditDialog(f),
// //                                   ),
// //                                 ),
// //                                 DataCell(Text(f['line'] ?? '-')),
// //                                 DataCell(Text(f['fault_type'] ?? '-')),
// //                                 DataCell(Text(f['is_stop'] == true ? 'موقف' : 'لا يوقف')),
// //                                 DataCell(Text(intl.DateFormat('HH:mm').format(DateTime.parse(f['fault_time']).toLocal()))),
// //                                 DataCell(Text(f['fix_time'] != null ? intl.DateFormat('HH:mm').format(DateTime.parse(f['fix_time']).toLocal()) : 'نشط')),
// //                                 DataCell(Text(_calculateDuration(f))),
// //                                 DataCell(Text(f['department'] ?? '-')),
// //                                 DataCell(Text(f['reason'] ?? '-')),
// //                               ])).toList(),
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   String _calculateDuration(dynamic fault) {
// //     if (fault['fix_time'] == null) return "مستمر";
// //     final start = DateTime.parse(fault['fault_time']);
// //     final end = DateTime.parse(fault['fix_time']);
// //     final diff = end.difference(start);
// //     return "${diff.inHours}س ${diff.inMinutes.remainder(60)}د";
// //   }
// // }

// // class _SummaryBox extends StatelessWidget {
// //   final String title;
// //   final Duration duration;
// //   final Color color;
// //   const _SummaryBox({required this.title, required this.duration, required this.color});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       children: [
// //         Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
// //         Text('${duration.inHours}س ${duration.inMinutes.remainder(60)}د',
// //             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
// //       ],
// //     );
// //   }
// // }

// // // --- كارت العطل النشط ---
// // class FaultCard extends StatefulWidget {
// //   final dynamic fault;
// //   final VoidCallback onRepair;
// //   final VoidCallback onUpdate;
// //   FaultCard({required this.fault, required this.onRepair, required this.onUpdate});

// //   @override
// //   _FaultCardState createState() => _FaultCardState();
// // }

// // class _FaultCardState extends State<FaultCard> {
// //   late Timer _timer;
// //   String _durationString = "00:00:00";
// //   bool isEditing = false;
// //   String? tempDept;
// //   final TextEditingController tempReasonController = TextEditingController();

// //   @override
// //   void initState() {
// //     super.initState();
// //     tempDept = widget.fault['department'];
// //     tempReasonController.text = widget.fault['reason'] ?? "";
// //     isEditing = (tempDept == null || tempReasonController.text.isEmpty);
// //     _startTimer();
// //   }

// //   void _startTimer() {
// //     _timer = Timer.periodic(const Duration(seconds: 1), (t) => _updateTime());
// //   }

// //   void _updateTime() {
// //     if (!mounted) return;
// //     final start = DateTime.parse(widget.fault['fault_time']).toUtc();
// //     final diff = DateTime.now().toUtc().difference(start);
// //     setState(() {
// //       String two(int n) => n.toString().padLeft(2, '0');
// //       _durationString = "${two(diff.inHours)}:${two(diff.inMinutes.remainder(60))}:${two(diff.inSeconds.remainder(60))}";
// //     });
// //   }

// //   @override
// //   void dispose() { _timer.cancel(); super.dispose(); }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Card(
// //       margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
// //       child: Padding(
// //         padding: const EdgeInsets.all(12),
// //         child: Column(
// //           children: [
// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //               children: [
// //                 Text("${widget.fault['fault_type']} - ${widget.fault['line']}", style: const TextStyle(fontWeight: FontWeight.bold)),
// //                 Text(_durationString, style: const TextStyle(fontSize: 18, color: Colors.indigo, fontWeight: FontWeight.bold)),
// //               ],
// //             ),
// //             if (isEditing) ...[
// //               DropdownButtonFormField<String>(
// //                 value: tempDept,
// //                 items: ['الإنتاج', 'الصيانة','المخازن', 'الجودة'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
// //                 onChanged: (v) => tempDept = v,
// //                 decoration: const InputDecoration(labelText: 'الإدارة'),
// //               ),
// //               TextField(controller: tempReasonController, decoration: const InputDecoration(labelText: 'السبب')),
// //               TextButton(onPressed: () async {
// //                 await Supabase.instance.client.from('Fault_Logging').update({
// //                   'department': tempDept,
// //                   'reason': tempReasonController.text,
// //                 }).eq('id', widget.fault['id']);
// //                 setState(() => isEditing = false);
// //                 widget.onUpdate();
// //               }, child: const Text('حفظ مؤقت'))
// //             ] else 
// //               ListTile(
// //                 title: Text("الإدارة: ${widget.fault['department']}"),
// //                 subtitle: Text("السبب: ${widget.fault['reason']}"),
// //                 trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () => setState(() => isEditing = true)),
// //               ),
// //             ElevatedButton(
// //               style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 35)),
// //               onPressed: () async {
// //                 if (tempDept == null || tempReasonController.text.isEmpty) return;
// //                 await Supabase.instance.client.from('Fault_Logging').update({
// //                   'fix_time': DateTime.now().toUtc().toIso8601String(),
// //                   'department': tempDept,
// //                   'reason': tempReasonController.text,
// //                 }).eq('id', widget.fault['id']);
// //                 widget.onRepair();
// //               },
// //               child: const Text('إصلاح وإغلاق'),
// //             )
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'dart:async';
// import 'package:intl/intl.dart' as intl;
// import 'package:flutter/services.dart';
// import 'faults_main_reason_report.dart';

// const List<String> mainFaultReasons = [
//   'اعطال صيانة', 'ازدحام تعبئه', 'السيزر',
//   'فاصل منتج', 'فرزه خارجيه', 'توقفات اخري',
// ];

// class MainNavigationScreen extends StatefulWidget {
//   @override
//   _MainNavigationScreenState createState() => _MainNavigationScreenState();
// }

// class _MainNavigationScreenState extends State<MainNavigationScreen> {
//   int _selectedIndex = 0;

//   final List<Widget> _pages = [
//     FaultDashboard(),
//     FaultReportPage(),
//     FaultsMainReasonReportPage(),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         body: _pages[_selectedIndex],
//         bottomNavigationBar: BottomNavigationBar(
//           currentIndex: _selectedIndex,
//           onTap: (index) => setState(() => _selectedIndex = index),
//           items: const [
//             BottomNavigationBarItem(icon: Icon(Icons.edit_note), label: 'تسجيل الأعطال'),
//             BottomNavigationBarItem(icon: Icon(Icons.assessment), label: 'التقارير اليومية'),
//             BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'تقرير الأسباب'),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // --- شاشة لوحة التحكم وتسجيل الأعطال ---
// class FaultDashboard extends StatefulWidget {
//   @override
//   _FaultDashboardState createState() => _FaultDashboardState();
// }

// class _FaultDashboardState extends State<FaultDashboard> with SingleTickerProviderStateMixin {
//   late TabController _tabController;

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('إدارة أعطال الخطوط'),
//         bottom: TabBar(
//           labelColor: const Color.fromARGB(255, 255, 255, 255),
//           controller: _tabController,
//           tabs: const [
//             Tab(text: 'الخط الأول'),
//             Tab(text: 'الخط الثاني'),
//           ],
//         ),
//       ),
//       body: TabBarView(
//         controller: _tabController,
//         children: [
//           FaultLineView(lineName: 'الخط الأول'),
//           FaultLineView(lineName: 'الخط الثاني'),
//         ],
//       ),
//     );
//   }
// }

// class FaultLineView extends StatefulWidget {
//   final String lineName;
//   FaultLineView({required this.lineName});

//   @override
//   _FaultLineViewState createState() => _FaultLineViewState();
// }

// class _FaultLineViewState extends State<FaultLineView> {
//   final SupabaseClient supabase = Supabase.instance.client;
//   List<dynamic> activeFaults = [];
//   bool isLoading = true;
//   bool isStopLine = true;
//   String selectedFaultType = 'عطل';
//   String selectedMainFaultReason = mainFaultReasons.first; 

//   @override
//   void initState() {
//     super.initState();
//     _fetchActiveFaults();
//   }

//   Future<void> _fetchActiveFaults() async {
//     try {
//       final response = await supabase
//           .from('Fault_Logging')
//           .select()
//           .eq('line', widget.lineName)
//           .isFilter('fix_time', null)
//           .order('fault_time', ascending: false);

//       setState(() {
//         activeFaults = response;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() => isLoading = false);
//     }
//   }

//   Future<void> _quickRegisterFault() async {
//     bool? confirm = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('تأكيد التسجيل'),
//         content: Text('سيتم تسجيل ($selectedFaultType) بسبب ($selectedMainFaultReason) للـ ${widget.lineName}.'),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
//           TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('تأكيد')),
//         ],
//       ),
//     );

//     if (confirm == true) {
//       try {
//         await supabase.from('Fault_Logging').insert({
//           'line': widget.lineName,
//           'is_stop': isStopLine,
//           'fault_type': selectedFaultType,
//           'main_fault_reason': selectedMainFaultReason,
//           'fault_time': DateTime.now().toUtc().toIso8601String(),
//         });
//         _fetchActiveFaults();
//       } catch (e) {
//         print('error :$e');
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في الاتصال')));
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
//           child: Column(
//             children: [
//               Row(
//                 children: [
//                   Expanded(
//                     child: DropdownButtonFormField<String>(
//                       value: selectedFaultType,
//                       decoration: const InputDecoration(labelText: 'نوع البلاغ', border: OutlineInputBorder()),
//                       items: ['عطل', 'توقف', 'راحة'].map((String val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
//                       onChanged: (val) => setState(() => selectedFaultType = val!),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Column(
//                     children: [
//                       const Text('توقف؟', style: TextStyle(fontSize: 10)),
//                       Switch(value: isStopLine, activeColor: Colors.red, onChanged: (val) => setState(() => isStopLine = val)),
//                     ],
//                   )
//                 ],
//               ),
//               const SizedBox(height: 10),
//               DropdownButtonFormField<String>(
//                 value: selectedMainFaultReason,
//                 isExpanded: true,
//                 decoration: const InputDecoration(labelText: 'السبب الرئيسي للعطل', border: OutlineInputBorder()),
//                 items: mainFaultReasons.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
//                 onChanged: (v) { if (v != null) setState(() => selectedMainFaultReason = v); },
//               ),
//               const SizedBox(height: 10),
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(backgroundColor: isStopLine ? Colors.red : Colors.orange, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 45)),
//                 onPressed: _quickRegisterFault,
//                 child: Text('تسجيل $selectedFaultType الآن'),
//               ),
//             ],
//           ),
//         ),
//         Expanded(
//           child: isLoading 
//             ? const Center(child: CircularProgressIndicator()) 
//             : ListView.builder(
//                 itemCount: activeFaults.length,
//                 itemBuilder: (context, index) => FaultCard(
//                   fault: activeFaults[index],
//                   onRepair: _fetchActiveFaults,
//                   onUpdate: _fetchActiveFaults,
//                 ),
//               ),
//         ),
//       ],
//     );
//   }
// }

// // --- شاشة التقارير المحدثة مع إمكانية التعديل الشامل لأي سجل ---
// class FaultReportPage extends StatefulWidget {
//   @override
//   _FaultReportPageState createState() => _FaultReportPageState();
// }

// class _FaultReportPageState extends State<FaultReportPage> {
//   final SupabaseClient supabase = Supabase.instance.client;
//   DateTime selectedDate = DateTime.now();
//   List<dynamic> allReportData = [];
//   bool loading = false;
  
//   String typeFilter = 'الكل';

//   @override
//   void initState() {
//     super.initState();
//     _fetchReport();
//   }

//   Future<void> _fetchReport() async {
//     setState(() => loading = true);
//     final startOfDay = DateTime(selectedDate.year, selectedDate.month, selectedDate.day).toUtc();
//     final endOfDay = startOfDay.add(const Duration(days: 1));

//     try {
//       final response = await supabase
//           .from('Fault_Logging')
//           .select()
//           .gte('fault_time', startOfDay.toIso8601String())
//           .lt('fault_time', endOfDay.toIso8601String())
//           .order('fault_time', ascending: false);

//       setState(() {
//         allReportData = response;
//         loading = false;
//       });
//     } catch (e) {
//       setState(() => loading = false);
//     }
//   }

//   List<dynamic> get filteredData {
//     if (typeFilter == 'الكل') return allReportData;
//     return allReportData.where((f) => f['fault_type'] == typeFilter).toList();
//   }

//   Duration _getLineStopTime(String lineName) {
//     int totalMinutes = 0;
//     for (var f in filteredData) {
//       if (f['line'] == lineName && f['is_stop'] == true && f['fix_time'] != null) {
//         final start = DateTime.parse(f['fault_time']);
//         final end = DateTime.parse(f['fix_time']);
//         totalMinutes += end.difference(start).inMinutes;
//       }
//     }
//     return Duration(minutes: totalMinutes);
//   }

//   // دالة تفتح نافذة حوارية لتعديل أي سجل مسبق
//   Future<void> _showEditDialog(dynamic fault) async {
//     final TextEditingController reasonController = TextEditingController(text: fault['reason'] ?? '');
//     String currentType = fault['fault_type'] ?? 'عطل';
//     String currentMainReason = mainFaultReasons.contains(fault['main_fault_reason'])
//         ? fault['main_fault_reason'] : mainFaultReasons.first;
//     String? currentDept = fault['department'];
//     bool currentIsStop = fault['is_stop'] ?? false;
//     String currentLine = fault['line'] ?? 'الخط الأول';
    
//     DateTime faultTime = DateTime.parse(fault['fault_time']).toLocal();
//     DateTime? fixTime = fault['fix_time'] != null ? DateTime.parse(fault['fix_time']).toLocal() : null;

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text('تعديل بيانات السجل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                   IconButton(
//                     icon: const Icon(Icons.delete_forever, color: Colors.red),
//                     onPressed: () async {
//                       bool confirmDelete = await showDialog(
//                         context: context,
//                         builder: (ctx) => AlertDialog(
//                           title: const Text('حذف السجل'),
//                           content: const Text('هل أنت تأكد من رغبتك في حذف هذا السجل نهائياً؟'),
//                           actions: [
//                             TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
//                             TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف', style: TextStyle(color: Colors.red))),
//                           ],
//                         ),
//                       ) ?? false;

//                       if (confirmDelete) {
//                         await supabase.from('Fault_Logging').delete().eq('id', fault['id']);
//                         Navigator.pop(context);
//                         _fetchReport();
//                       }
//                     },
//                   )
//                 ],
//               ),
//               content: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     DropdownButtonFormField<String>(
//                       value: currentLine,
//                       decoration: const InputDecoration(labelText: 'الخط'),
//                       items: ['الخط الأول', 'الخط الثاني'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
//                       onChanged: (val) => setDialogState(() => currentLine = val!),
//                     ),
//                     const SizedBox(height: 10),
//                     DropdownButtonFormField<String>(
//                       value: currentType,
//                       decoration: const InputDecoration(labelText: 'نوع البلاغ'),
//                       items: ['عطل', 'توقف', 'راحة'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
//                       onChanged: (val) => setDialogState(() => currentType = val!),
//                     ),
//                     const SizedBox(height: 10),
//                     DropdownButtonFormField<String>(
//                       value: currentMainReason,
//                       isExpanded: true,
//                       decoration: const InputDecoration(labelText: 'السبب الرئيسي للعطل'),
//                       items: mainFaultReasons.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
//                       onChanged: (v) { if (v != null) setDialogState(() => currentMainReason = v); },
//                     ),
//                     const SizedBox(height: 10),
//                     SwitchListTile(
//                       title: const Text('تسبب في توقف الخط؟'),
//                       value: currentIsStop,
//                       activeColor: Colors.red,
//                       onChanged: (val) => setDialogState(() => currentIsStop = val),
//                     ),
//                     const SizedBox(height: 10),
//                     DropdownButtonFormField<String>(
//                       value: currentDept,
//                       decoration: const InputDecoration(labelText: 'الإدارة المسؤولية'),
//                       items: ['الإنتاج', 'الصيانة', 'المخازن', 'الجودة'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
//                       onChanged: (val) => setDialogState(() => currentDept = val),
//                     ),
//                     const SizedBox(height: 10),
//                     TextField(
//                       controller: reasonController,
//                       decoration: const InputDecoration(labelText: 'السبب'),
//                     ),
//                     const SizedBox(height: 15),
//                     ListTile(
//                       dense: true,
//                       title: const Text('وقت البداية'),
//                       subtitle: Text(intl.DateFormat('yyyy-MM-dd HH:mm').format(faultTime)),
//                       trailing: const Icon(Icons.access_time),
//                       onTap: () async {
//                         TimeOfDay? pickedTime = await showTimePicker(
//                           context: context,
//                           initialTime: TimeOfDay.fromDateTime(faultTime),
//                         );
//                         if (pickedTime != null) {
//                           setDialogState(() {
//                             faultTime = DateTime(
//                               faultTime.year,
//                               faultTime.month,
//                               faultTime.day,
//                               pickedTime.hour,
//                               pickedTime.minute,
//                             );
//                           });
//                         }
//                       },
//                     ),
//                     ListTile(
//                       dense: true,
//                       title: const Text('وقت الإصلاح/الإغلاق'),
//                       subtitle: Text(fixTime != null ? intl.DateFormat('yyyy-MM-dd HH:mm').format(fixTime!) : 'نشط (غير مغلق)'),
//                       trailing: const Icon(Icons.check_circle_outline),
//                       onTap: () async {
//                         TimeOfDay? pickedTime = await showTimePicker(
//                           context: context,
//                           initialTime: fixTime != null ? TimeOfDay.fromDateTime(fixTime!) : TimeOfDay.now(),
//                         );
//                         if (pickedTime != null) {
//                           setDialogState(() {
//                             fixTime = DateTime(
//                               selectedDate.year,
//                               selectedDate.month,
//                               selectedDate.day,
//                               pickedTime.hour,
//                               pickedTime.minute,
//                             );
//                           });
//                         }
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text('إلغاء'),
//                 ),
//                 ElevatedButton(
//                   style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
//                   onPressed: () async {
//                     Map<String, dynamic> updateData = {
//                       'line': currentLine,
//                       'fault_type': currentType,
//                       'main_fault_reason': currentMainReason,
//                       'is_stop': currentIsStop,
//                       'department': currentDept,
//                       'reason': reasonController.text,
//                       'fault_time': faultTime.toUtc().toIso8601String(),
//                       'fix_time': fixTime?.toUtc().toIso8601String(),
//                     };

//                     await supabase.from('Fault_Logging').update(updateData).eq('id', fault['id']);
//                     Navigator.pop(context);
//                     _fetchReport();
//                   },
//                   child: const Text('حفظ التعديلات'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final stopLine1 = _getLineStopTime('الخط الأول');
//     final stopLine2 = _getLineStopTime('الخط الثاني');

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('تقارير الأعطال اليومية'),
//         actions: [
//           IconButton(
//             tooltip: 'نسخ التقرير إلى Excel',
//             icon: const Icon(Icons.table_view),
//             onPressed: _copyReportToExcel,
//           ),
//           IconButton(
//             icon: const Icon(Icons.event),
//             onPressed: () async {
//               final picked = await showDatePicker(
//                 context: context,
//                 initialDate: selectedDate,
//                 firstDate: DateTime(2022),
//                 lastDate: DateTime.now(),
//               );
//               if (picked != null) {
//                 setState(() => selectedDate = picked);
//                 _fetchReport();
//               }
//             },
//           )
//         ],
//       ),
//       body: Column(
//         children: [
//           // 1. فلتر النوع العلوي
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//             color: Colors.indigo.shade50,
//             child: Row(
//               children: [
//                 const Text('فلتر النوع:', style: TextStyle(fontWeight: FontWeight.bold)),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: SegmentedButton<String>(
//                     segments: const [
//                       ButtonSegment(value: 'الكل', label: Text('الكل', style: TextStyle(fontSize: 12))),
//                       ButtonSegment(value: 'عطل', label: Text('عطل', style: TextStyle(fontSize: 12))),
//                       ButtonSegment(value: 'توقف', label: Text('توقف', style: TextStyle(fontSize: 12))),
//                       ButtonSegment(value: 'راحة', label: Text('راحة', style: TextStyle(fontSize: 12))),
//                     ],
//                     selected: {typeFilter},
//                     onSelectionChanged: (Set<String> newSelection) {
//                       setState(() => typeFilter = newSelection.first);
//                     },
//                     style: SegmentedButton.styleFrom(
//                       visualDensity: VisualDensity.compact,
//                       selectedBackgroundColor: Colors.indigo,
//                       selectedForegroundColor: Colors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
          
//           // 2. إجمالي الوقت لكل خط (يتأثر بالفلتر)
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
//             child: Row(
//               children: [
//                 Expanded(child: _SummaryBox(title: 'الخط الأول (توقف)', duration: stopLine1, color: Colors.red.shade700)),
//                 Container(width: 1, height: 40, color: Colors.grey.shade300),
//                 Expanded(child: _SummaryBox(title: 'الخط الثاني (توقف)', duration: stopLine2, color: Colors.red.shade700)),
//               ],
//             ),
//           ),

//           // 3. جدول البيانات المطور مع خيار التعديل لكل صف
//           Expanded(
//             child: loading
//                 ? const Center(child: CircularProgressIndicator())
//                 : filteredData.isEmpty
//                     ? const Center(child: Text('لا توجد بيانات تطابق الفلتر'))
//                     : Theme(
//                         data: Theme.of(context).copyWith(dividerColor: Colors.grey.shade200),
//                         child: SingleChildScrollView(
//                           scrollDirection: Axis.vertical,
//                           child: SingleChildScrollView(
//                             scrollDirection: Axis.horizontal,
//                             child: DataTable(
//                               columnSpacing: 20,
//                               headingRowColor: MaterialStateProperty.all(Colors.grey.shade100),
//                               columns: const [
//                                 DataColumn(label: Text('تعديل')),
//                                 DataColumn(label: Text('الخط')),
//                                 DataColumn(label: Text('النوع')),
//                                 DataColumn(label: Text('السبب الرئيسي')),
//                                 DataColumn(label: Text('الحالة')),
//                                 DataColumn(label: Text('البداية')),
//                                 DataColumn(label: Text('الإصلاح')),
//                                 DataColumn(label: Text('المدة')),
//                                 DataColumn(label: Text('الإدارة')),
//                                 DataColumn(label: Text('السبب')),
//                               ],
//                               rows: filteredData.map((f) => DataRow(cells: [
//                                 DataCell(
//                                   IconButton(
//                                     icon: const Icon(Icons.edit, color: Colors.indigo, size: 20),
//                                     onPressed: () => _showEditDialog(f),
//                                   ),
//                                 ),
//                                 DataCell(Text(f['line'] ?? '-')),
//                                 DataCell(Text(f['fault_type'] ?? '-')),
//                                 DataCell(Text(f['main_fault_reason'] ?? '-')),
//                                 DataCell(Text(f['is_stop'] == true ? 'موقف' : 'لا يوقف')),
//                                 DataCell(Text(intl.DateFormat('HH:mm').format(DateTime.parse(f['fault_time']).toLocal()))),
//                                 DataCell(Text(f['fix_time'] != null ? intl.DateFormat('HH:mm').format(DateTime.parse(f['fix_time']).toLocal()) : 'نشط')),
//                                 DataCell(Text(_calculateDuration(f))),
//                                 DataCell(Text(f['department'] ?? '-')),
//                                 DataCell(Text(f['reason'] ?? '-')),
//                               ])).toList(),
//                             ),
//                           ),
//                         ),
//                       ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _copyReportToExcel() async {
//     final rows = <String>[
//       ['الخط', 'النوع', 'السبب الرئيسي', 'الحالة', 'البداية', 'الإصلاح', 'المدة', 'الإدارة', 'السبب'].join('\t'),
//       ...filteredData.map((f) => [
//         f['line'] ?? '-',
//         f['fault_type'] ?? '-',
//         f['main_fault_reason'] ?? '-',
//         f['is_stop'] == true ? 'موقف' : 'لا يوقف',
//         intl.DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(f['fault_time']).toLocal()),
//         f['fix_time'] != null ? intl.DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(f['fix_time']).toLocal()) : 'نشط',
//         _calculateDuration(f),
//         f['department'] ?? '-',
//         f['reason'] ?? '-',
//       ].map((v) => v.toString().replaceAll('\t', ' ').replaceAll('\n', ' ')).join('\t')),
//     ];
//     await Clipboard.setData(ClipboardData(text: rows.join('\n')));
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('تم نسخ التقرير. افتح Excel والصقه مباشرةً')),
//       );
//     }
//   }

//   String _calculateDuration(dynamic fault) {
//     if (fault['fix_time'] == null) return "مستمر";
//     final start = DateTime.parse(fault['fault_time']);
//     final end = DateTime.parse(fault['fix_time']);
//     final diff = end.difference(start);
//     return "${diff.inHours}س ${diff.inMinutes.remainder(60)}د";
//   }
// }

// class _SummaryBox extends StatelessWidget {
//   final String title;
//   final Duration duration;
//   final Color color;
//   const _SummaryBox({required this.title, required this.duration, required this.color});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
//         Text('${duration.inHours}س ${duration.inMinutes.remainder(60)}د',
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
//       ],
//     );
//   }
// }

// // --- كارت العطل النشط ---
// class FaultCard extends StatefulWidget {
//   final dynamic fault;
//   final VoidCallback onRepair;
//   final VoidCallback onUpdate;
//   FaultCard({required this.fault, required this.onRepair, required this.onUpdate});

//   @override
//   _FaultCardState createState() => _FaultCardState();
// }

// class _FaultCardState extends State<FaultCard> {
//   late Timer _timer;
//   String _durationString = "00:00:00";
//   bool isEditing = false;
//   String? tempDept;
//   String? tempMainReason;
//   final TextEditingController tempReasonController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     tempDept = widget.fault['department'];
//     tempMainReason = mainFaultReasons.contains(widget.fault['main_fault_reason'])
//         ? widget.fault['main_fault_reason'] : mainFaultReasons.first;
//     tempReasonController.text = widget.fault['reason'] ?? "";
//     isEditing = (tempDept == null || tempReasonController.text.isEmpty);
//     _startTimer();
//   }

//   void _startTimer() {
//     _timer = Timer.periodic(const Duration(seconds: 1), (t) => _updateTime());
//   }

//   void _updateTime() {
//     if (!mounted) return;
//     final start = DateTime.parse(widget.fault['fault_time']).toUtc();
//     final diff = DateTime.now().toUtc().difference(start);
//     setState(() {
//       String two(int n) => n.toString().padLeft(2, '0');
//       _durationString = "${two(diff.inHours)}:${two(diff.inMinutes.remainder(60))}:${two(diff.inSeconds.remainder(60))}";
//     });
//   }

//   @override
//   void dispose() { _timer.cancel(); super.dispose(); }

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text("${widget.fault['fault_type']} - ${widget.fault['line']}", style: const TextStyle(fontWeight: FontWeight.bold)),
//                 Text(_durationString, style: const TextStyle(fontSize: 18, color: Colors.indigo, fontWeight: FontWeight.bold)),
//               ],
//             ),
//             if (isEditing) ...[
//               DropdownButtonFormField<String>(
//                 value: tempDept,
//                 items: ['الإنتاج', 'الصيانة','المخازن', 'الجودة'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
//                 onChanged: (v) => tempDept = v,
//                 decoration: const InputDecoration(labelText: 'الإدارة'),
//               ),
//               DropdownButtonFormField<String>(
//                 value: tempMainReason,
//                 isExpanded: true,
//                 decoration: const InputDecoration(labelText: 'السبب الرئيسي للعطل'),
//                 items: mainFaultReasons.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
//                 onChanged: (v) => setState(() => tempMainReason = v),
//               ),
//               TextField(controller: tempReasonController, decoration: const InputDecoration(labelText: 'السبب')),
//               TextButton(onPressed: () async {
//                 await Supabase.instance.client.from('Fault_Logging').update({
//                   'department': tempDept,
//                   'main_fault_reason': tempMainReason,
//                   'reason': tempReasonController.text,
//                 }).eq('id', widget.fault['id']);
//                 setState(() => isEditing = false);
//                 widget.onUpdate();
//               }, child: const Text('حفظ مؤقت'))
//             ] else 
//               ListTile(
//                 title: Text("الإدارة: ${widget.fault['department']}"),
//                 subtitle: Text("السبب الرئيسي: ${widget.fault['main_fault_reason'] ?? '-'}\nالسبب: ${widget.fault['reason']}"),
//                 trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () => setState(() => isEditing = true)),
//               ),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 35)),
//               onPressed: () async {
//                 if (tempDept == null || tempReasonController.text.isEmpty) return;
//                 await Supabase.instance.client.from('Fault_Logging').update({
//                   'fix_time': DateTime.now().toUtc().toIso8601String(),
//                   'department': tempDept,
//                   'main_fault_reason': tempMainReason,
//                   'reason': tempReasonController.text,
//                 }).eq('id', widget.fault['id']);
//                 widget.onRepair();
//               },
//               child: const Text('إصلاح وإغلاق'),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import 'package:intl/intl.dart' as intl;
import 'package:flutter/services.dart';
// import 'faults_main_reason_report.dart';

const List<String> mainFaultReasons = [
  'اعطال صيانة', 'ازدحام تعبئه', 'السيزر',
  'فاصل منتج', 'فرزه خارجيه', 'توقفات اخري',
];

class MainNavigationScreen extends StatefulWidget {
  @override
  _MainNavigationScreenState createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    FaultDashboard(),
    FaultReportPage(),
    // FaultsMainReasonReportPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: _pages[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.edit_note), label: 'تسجيل الأعطال'),
            BottomNavigationBarItem(icon: Icon(Icons.assessment), label: 'التقارير اليومية'),
            // BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'تقرير الأسباب'),
          ],
        ),
      ),
    );
  }
}

// --- شاشة لوحة التحكم وتسجيل الأعطال ---
class FaultDashboard extends StatefulWidget {
  @override
  _FaultDashboardState createState() => _FaultDashboardState();
}

class _FaultDashboardState extends State<FaultDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة أعطال الخطوط'),
        bottom: TabBar(
          labelColor: const Color.fromARGB(255, 255, 255, 255),
          controller: _tabController,
          tabs: const [
            Tab(text: 'الخط الأول'),
            Tab(text: 'الخط الثاني'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          FaultLineView(lineName: 'الخط الأول'),
          FaultLineView(lineName: 'الخط الثاني'),
        ],
      ),
    );
  }
}

class FaultLineView extends StatefulWidget {
  final String lineName;
  FaultLineView({required this.lineName});

  @override
  _FaultLineViewState createState() => _FaultLineViewState();
}

class _FaultLineViewState extends State<FaultLineView> {
  final SupabaseClient supabase = Supabase.instance.client;
  List<dynamic> activeFaults = [];
  bool isLoading = true;
  bool isStopLine = true;
  String selectedFaultType = 'عطل';
  String? selectedMainFaultReason = mainFaultReasons.first; 

  @override
  void initState() {
    super.initState();
    _fetchActiveFaults();
  }

  Future<void> _fetchActiveFaults() async {
    try {
      final response = await supabase
          .from('Fault_Logging')
          .select()
          .eq('line', widget.lineName)
          .isFilter('fix_time', null)
          .order('fault_time', ascending: false);

      setState(() {
        activeFaults = response;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _quickRegisterFault() async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد التسجيل'),
        content: Text(selectedFaultType == 'راحة'
            ? 'سيتم تسجيل (راحة) للـ ${widget.lineName}.'
            : 'سيتم تسجيل ($selectedFaultType) بسبب ($selectedMainFaultReason) للـ ${widget.lineName}.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('تأكيد')),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await supabase.from('Fault_Logging').insert({
          'line': widget.lineName,
          'is_stop': isStopLine,
          'fault_type': selectedFaultType,
          'main_fault_reason': selectedFaultType == 'راحة' ? null : selectedMainFaultReason,
          'fault_time': DateTime.now().toUtc().toIso8601String(),
        });
        _fetchActiveFaults();
      } catch (e) {
        print('error :$e');
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ في الاتصال')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedFaultType,
                      decoration: const InputDecoration(labelText: 'نوع البلاغ', border: OutlineInputBorder()),
                      items: ['عطل', 'توقف', 'راحة'].map((String val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
                      onChanged: (val) => setState(() {
                        selectedFaultType = val!;
                        if (selectedFaultType == 'راحة') {
                          selectedMainFaultReason = null;
                        } else {
                          selectedMainFaultReason ??= mainFaultReasons.first;
                        }
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    children: [
                      const Text('توقف؟', style: TextStyle(fontSize: 10)),
                      Switch(value: isStopLine, activeColor: Colors.red, onChanged: (val) => setState(() => isStopLine = val)),
                    ],
                  )
                ],
              ),
              if (selectedFaultType != 'راحة') ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedMainFaultReason,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'السبب الرئيسي للعطل', border: OutlineInputBorder()),
                  items: mainFaultReasons.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) { if (v != null) setState(() => selectedMainFaultReason = v); },
                ),
              ],
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: isStopLine ? Colors.red : Colors.orange, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 45)),
                onPressed: _quickRegisterFault,
                child: Text('تسجيل $selectedFaultType الآن'),
              ),
            ],
          ),
        ),
        Expanded(
          child: isLoading 
            ? const Center(child: CircularProgressIndicator()) 
            : ListView.builder(
                itemCount: activeFaults.length,
                itemBuilder: (context, index) => FaultCard(
                  fault: activeFaults[index],
                  onRepair: _fetchActiveFaults,
                  onUpdate: _fetchActiveFaults,
                ),
              ),
        ),
      ],
    );
  }
}

// --- شاشة التقارير المحدثة مع إمكانية التعديل الشامل لأي سجل ---
class FaultReportPage extends StatefulWidget {
  @override
  _FaultReportPageState createState() => _FaultReportPageState();
}

class _FaultReportPageState extends State<FaultReportPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  DateTime selectedDate = DateTime.now();
  List<dynamic> allReportData = [];
  bool loading = false;
  
  String typeFilter = 'الكل';

  @override
  void initState() {
    super.initState();
    _fetchReport();
  }

  Future<void> _fetchReport() async {
    setState(() => loading = true);
    final startOfDay = DateTime(selectedDate.year, selectedDate.month, selectedDate.day).toUtc();
    final endOfDay = startOfDay.add(const Duration(days: 1));

    try {
      final response = await supabase
          .from('Fault_Logging')
          .select()
          .gte('fault_time', startOfDay.toIso8601String())
          .lt('fault_time', endOfDay.toIso8601String())
          .order('fault_time', ascending: false);

      setState(() {
        allReportData = response;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  List<dynamic> get filteredData {
    if (typeFilter == 'الكل') return allReportData;
    return allReportData.where((f) => f['fault_type'] == typeFilter).toList();
  }

  Duration _getLineStopTime(String lineName) {
    int totalMinutes = 0;
    for (var f in filteredData) {
      if (f['line'] == lineName && f['is_stop'] == true && f['fix_time'] != null) {
        final start = DateTime.parse(f['fault_time']);
        final end = DateTime.parse(f['fix_time']);
        totalMinutes += end.difference(start).inMinutes;
      }
    }
    return Duration(minutes: totalMinutes);
  }

  // دالة تفتح نافذة حوارية لتعديل أي سجل مسبق
  Future<void> _showEditDialog(dynamic fault) async {
    final TextEditingController reasonController = TextEditingController(text: fault['reason'] ?? '');
    String currentType = fault['fault_type'] ?? 'عطل';
    String? currentMainReason = currentType == 'راحة'
        ? null
        : (mainFaultReasons.contains(fault['main_fault_reason'])
            ? fault['main_fault_reason'] as String
            : mainFaultReasons.first);
    String? currentDept = fault['department'];
    bool currentIsStop = fault['is_stop'] ?? false;
    String currentLine = fault['line'] ?? 'الخط الأول';
    
    DateTime faultTime = DateTime.parse(fault['fault_time']).toLocal();
    DateTime? fixTime = fault['fix_time'] != null ? DateTime.parse(fault['fix_time']).toLocal() : null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('تعديل بيانات السجل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    onPressed: () async {
                      bool confirmDelete = await showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('حذف السجل'),
                          content: const Text('هل أنت تأكد من رغبتك في حذف هذا السجل نهائياً؟'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
                            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف', style: TextStyle(color: Colors.red))),
                          ],
                        ),
                      ) ?? false;

                      if (confirmDelete) {
                        await supabase.from('Fault_Logging').delete().eq('id', fault['id']);
                        Navigator.pop(context);
                        _fetchReport();
                      }
                    },
                  )
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: currentLine,
                      decoration: const InputDecoration(labelText: 'الخط'),
                      items: ['الخط الأول', 'الخط الثاني'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (val) => setDialogState(() => currentLine = val!),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: currentType,
                      decoration: const InputDecoration(labelText: 'نوع البلاغ'),
                      items: ['عطل', 'توقف', 'راحة'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (val) => setDialogState(() {
                        currentType = val!;
                        if (currentType == 'راحة') {
                          currentMainReason = null;
                        } else {
                          currentMainReason ??= mainFaultReasons.first;
                        }
                      }),
                    ),
                    if (currentType != 'راحة') ...[
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: currentMainReason,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'السبب الرئيسي للعطل'),
                        items: mainFaultReasons.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) { if (v != null) setDialogState(() => currentMainReason = v); },
                      ),
                    ],
                    const SizedBox(height: 10),
                    SwitchListTile(
                      title: const Text('تسبب في توقف الخط؟'),
                      value: currentIsStop,
                      activeColor: Colors.red,
                      onChanged: (val) => setDialogState(() => currentIsStop = val),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: currentDept,
                      decoration: const InputDecoration(labelText: 'الإدارة المسؤولية'),
                      items: ['الإنتاج', 'الصيانة', 'المخازن', 'الجودة'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (val) => setDialogState(() => currentDept = val),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: reasonController,
                      decoration: const InputDecoration(labelText: 'السبب'),
                    ),
                    const SizedBox(height: 15),
                    ListTile(
                      dense: true,
                      title: const Text('وقت البداية'),
                      subtitle: Text(intl.DateFormat('yyyy-MM-dd HH:mm').format(faultTime)),
                      trailing: const Icon(Icons.access_time),
                      onTap: () async {
                        TimeOfDay? pickedTime = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(faultTime),
                        );
                        if (pickedTime != null) {
                          setDialogState(() {
                            faultTime = DateTime(
                              faultTime.year,
                              faultTime.month,
                              faultTime.day,
                              pickedTime.hour,
                              pickedTime.minute,
                            );
                          });
                        }
                      },
                    ),
                    ListTile(
                      dense: true,
                      title: const Text('وقت الإصلاح/الإغلاق'),
                      subtitle: Text(fixTime != null ? intl.DateFormat('yyyy-MM-dd HH:mm').format(fixTime!) : 'نشط (غير مغلق)'),
                      trailing: const Icon(Icons.check_circle_outline),
                      onTap: () async {
                        TimeOfDay? pickedTime = await showTimePicker(
                          context: context,
                          initialTime: fixTime != null ? TimeOfDay.fromDateTime(fixTime!) : TimeOfDay.now(),
                        );
                        if (pickedTime != null) {
                          setDialogState(() {
                            fixTime = DateTime(
                              selectedDate.year,
                              selectedDate.month,
                              selectedDate.day,
                              pickedTime.hour,
                              pickedTime.minute,
                            );
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                  onPressed: () async {
                    Map<String, dynamic> updateData = {
                      'line': currentLine,
                      'fault_type': currentType,
                      'main_fault_reason': currentType == 'راحة' ? null : currentMainReason,
                      'is_stop': currentIsStop,
                      'department': currentDept,
                      'reason': reasonController.text,
                      'fault_time': faultTime.toUtc().toIso8601String(),
                      'fix_time': fixTime?.toUtc().toIso8601String(),
                    };

                    await supabase.from('Fault_Logging').update(updateData).eq('id', fault['id']);
                    Navigator.pop(context);
                    _fetchReport();
                  },
                  child: const Text('حفظ التعديلات'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final stopLine1 = _getLineStopTime('الخط الأول');
    final stopLine2 = _getLineStopTime('الخط الثاني');

    return Scaffold(
      appBar: AppBar(
        title: const Text('تقارير الأعطال اليومية'),
        actions: [
          IconButton(
            tooltip: 'نسخ التقرير إلى Excel',
            icon: const Icon(Icons.table_view),
            onPressed: _copyReportToExcel,
          ),
          IconButton(
            icon: const Icon(Icons.event),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime(2022),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => selectedDate = picked);
                _fetchReport();
              }
            },
          )
        ],
      ),
      body: Column(
        children: [
          // 1. فلتر النوع العلوي
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.indigo.shade50,
            child: Row(
              children: [
                const Text('فلتر النوع:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                Expanded(
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'الكل', label: Text('الكل', style: TextStyle(fontSize: 12))),
                      ButtonSegment(value: 'عطل', label: Text('عطل', style: TextStyle(fontSize: 12))),
                      ButtonSegment(value: 'توقف', label: Text('توقف', style: TextStyle(fontSize: 12))),
                      ButtonSegment(value: 'راحة', label: Text('راحة', style: TextStyle(fontSize: 12))),
                    ],
                    selected: {typeFilter},
                    onSelectionChanged: (Set<String> newSelection) {
                      setState(() => typeFilter = newSelection.first);
                    },
                    style: SegmentedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      selectedBackgroundColor: Colors.indigo,
                      selectedForegroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // 2. إجمالي الوقت لكل خط (يتأثر بالفلتر)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
            child: Row(
              children: [
                Expanded(child: _SummaryBox(title: 'الخط الأول (توقف)', duration: stopLine1, color: Colors.red.shade700)),
                Container(width: 1, height: 40, color: Colors.grey.shade300),
                Expanded(child: _SummaryBox(title: 'الخط الثاني (توقف)', duration: stopLine2, color: Colors.red.shade700)),
              ],
            ),
          ),

          // 3. جدول البيانات المطور مع خيار التعديل لكل صف
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : filteredData.isEmpty
                    ? const Center(child: Text('لا توجد بيانات تطابق الفلتر'))
                    : Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.grey.shade200),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columnSpacing: 20,
                              headingRowColor: MaterialStateProperty.all(Colors.grey.shade100),
                              columns: const [
                                DataColumn(label: Text('تعديل')),
                                DataColumn(label: Text('الخط')),
                                DataColumn(label: Text('النوع')),
                                DataColumn(label: Text('السبب الرئيسي')),
                                DataColumn(label: Text('الحالة')),
                                DataColumn(label: Text('البداية')),
                                DataColumn(label: Text('الإصلاح')),
                                DataColumn(label: Text('المدة')),
                                DataColumn(label: Text('الإدارة')),
                                DataColumn(label: Text('السبب')),
                              ],
                              rows: filteredData.map((f) => DataRow(cells: [
                                DataCell(
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.indigo, size: 20),
                                    onPressed: () => _showEditDialog(f),
                                  ),
                                ),
                                DataCell(Text(f['line'] ?? '-')),
                                DataCell(Text(f['fault_type'] ?? '-')),
                                DataCell(Text(f['main_fault_reason'] ?? '-')),
                                DataCell(Text(f['is_stop'] == true ? 'موقف' : 'لا يوقف')),
                                DataCell(Text(intl.DateFormat('HH:mm').format(DateTime.parse(f['fault_time']).toLocal()))),
                                DataCell(Text(f['fix_time'] != null ? intl.DateFormat('HH:mm').format(DateTime.parse(f['fix_time']).toLocal()) : 'نشط')),
                                DataCell(Text(_calculateDuration(f))),
                                DataCell(Text(f['department'] ?? '-')),
                                DataCell(Text(f['reason'] ?? '-')),
                              ])).toList(),
                            ),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _copyReportToExcel() async {
    final rows = <String>[
      ['الخط', 'النوع', 'السبب الرئيسي', 'الحالة', 'البداية', 'الإصلاح', 'المدة', 'الإدارة', 'السبب'].join('\t'),
      ...filteredData.map((f) => [
        f['line'] ?? '-',
        f['fault_type'] ?? '-',
        f['main_fault_reason'] ?? '-',
        f['is_stop'] == true ? 'موقف' : 'لا يوقف',
        intl.DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(f['fault_time']).toLocal()),
        f['fix_time'] != null ? intl.DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(f['fix_time']).toLocal()) : 'نشط',
        _calculateDuration(f),
        f['department'] ?? '-',
        f['reason'] ?? '-',
      ].map((v) => v.toString().replaceAll('\t', ' ').replaceAll('\n', ' ')).join('\t')),
    ];
    await Clipboard.setData(ClipboardData(text: rows.join('\n')));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم نسخ التقرير. افتح Excel والصقه مباشرةً')),
      );
    }
  }

  String _calculateDuration(dynamic fault) {
    if (fault['fix_time'] == null) return "مستمر";
    final start = DateTime.parse(fault['fault_time']);
    final end = DateTime.parse(fault['fix_time']);
    final diff = end.difference(start);
    return "${diff.inHours}س ${diff.inMinutes.remainder(60)}د";
  }
}

class _SummaryBox extends StatelessWidget {
  final String title;
  final Duration duration;
  final Color color;
  const _SummaryBox({required this.title, required this.duration, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text('${duration.inHours}س ${duration.inMinutes.remainder(60)}د',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}

// --- كارت العطل النشط ---
class FaultCard extends StatefulWidget {
  final dynamic fault;
  final VoidCallback onRepair;
  final VoidCallback onUpdate;
  FaultCard({required this.fault, required this.onRepair, required this.onUpdate});

  @override
  _FaultCardState createState() => _FaultCardState();
}

class _FaultCardState extends State<FaultCard> {
  late Timer _timer;
  String _durationString = "00:00:00";
  bool isEditing = false;
  String? tempDept;
  String? tempMainReason;
  final TextEditingController tempReasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    tempDept = widget.fault['department'];
    tempMainReason = widget.fault['fault_type'] == 'راحة'
        ? null
        : (mainFaultReasons.contains(widget.fault['main_fault_reason'])
            ? widget.fault['main_fault_reason'] as String
            : mainFaultReasons.first);
    tempReasonController.text = widget.fault['reason'] ?? "";
    isEditing = (tempDept == null || tempReasonController.text.isEmpty);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) => _updateTime());
  }

  void _updateTime() {
    if (!mounted) return;
    final start = DateTime.parse(widget.fault['fault_time']).toUtc();
    final diff = DateTime.now().toUtc().difference(start);
    setState(() {
      String two(int n) => n.toString().padLeft(2, '0');
      _durationString = "${two(diff.inHours)}:${two(diff.inMinutes.remainder(60))}:${two(diff.inSeconds.remainder(60))}";
    });
  }

  @override
  void dispose() { _timer.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("${widget.fault['fault_type']} - ${widget.fault['line']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(_durationString, style: const TextStyle(fontSize: 18, color: Colors.indigo, fontWeight: FontWeight.bold)),
              ],
            ),
            if (isEditing) ...[
              DropdownButtonFormField<String>(
                value: tempDept,
                items: ['الإنتاج', 'الصيانة','المخازن', 'الجودة'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => tempDept = v,
                decoration: const InputDecoration(labelText: 'الإدارة'),
              ),
              if (widget.fault['fault_type'] != 'راحة')
                DropdownButtonFormField<String>(
                  value: tempMainReason,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'السبب الرئيسي للعطل'),
                  items: mainFaultReasons.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setState(() => tempMainReason = v),
                ),
              TextField(controller: tempReasonController, decoration: const InputDecoration(labelText: 'السبب')),
              TextButton(onPressed: () async {
                await Supabase.instance.client.from('Fault_Logging').update({
                  'department': tempDept,
                  'main_fault_reason': widget.fault['fault_type'] == 'راحة' ? null : tempMainReason,
                  'reason': tempReasonController.text,
                }).eq('id', widget.fault['id']);
                setState(() => isEditing = false);
                widget.onUpdate();
              }, child: const Text('حفظ مؤقت'))
            ] else 
              ListTile(
                title: Text("الإدارة: ${widget.fault['department']}"),
                subtitle: Text("السبب الرئيسي: ${widget.fault['main_fault_reason'] ?? '-'}\nالسبب: ${widget.fault['reason']}"),
                trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () => setState(() => isEditing = true)),
              ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 35)),
              onPressed: () async {
                if (tempDept == null || tempReasonController.text.isEmpty) return;
                await Supabase.instance.client.from('Fault_Logging').update({
                  'fix_time': DateTime.now().toUtc().toIso8601String(),
                  'department': tempDept,
                  'main_fault_reason': widget.fault['fault_type'] == 'راحة' ? null : tempMainReason,
                  'reason': tempReasonController.text,
                }).eq('id', widget.fault['id']);
                widget.onRepair();
              },
              child: const Text('إصلاح وإغلاق'),
            )
          ],
        ),
      ),
    );
  }
}