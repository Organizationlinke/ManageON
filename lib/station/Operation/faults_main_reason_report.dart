// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:supabase_flutter/supabase_flutter.dart';
// // import 'package:intl/intl.dart' as intl;

// // /// تقرير مستقل لتجميع الأعطال حسب السبب الرئيسي والخط.
// // class FaultsMainReasonReportPage extends StatefulWidget {
// //   const FaultsMainReasonReportPage({Key? key}) : super(key: key);

// //   @override
// //   State<FaultsMainReasonReportPage> createState() =>
// //       _FaultsMainReasonReportPageState();
// // }

// // class _FaultsMainReasonReportPageState
// //     extends State<FaultsMainReasonReportPage> {
// //   final SupabaseClient _supabase = Supabase.instance.client;

// //   static const List<String> _reasons = [
// //     'اعطال صيانة',
// //     'ازدحام تعبئه',
// //     'السيزر',
// //     'فاصل منتج',
// //     'فرزه خارجيه',
// //     'توقفات اخري',
// //   ];

// //   final DateTime _startDate = DateTime(2026, 11, 29);
// //   List<dynamic> _records = [];
// //   bool _loading = true;
// //   String? _error;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadReport();
// //   }

// //   Future<void> _loadReport() async {
// //     setState(() {
// //       _loading = true;
// //       _error = null;
// //     });

// //     try {
// //       // يتم تحويل بداية اليوم المحلي إلى UTC لأن أوقات التسجيل محفوظة بصيغة UTC.
// //       final startUtc = DateTime(
// //         _startDate.year,
// //         _startDate.month,
// //         _startDate.day,
// //       ).toUtc();
// //       final nowUtc = DateTime.now().toUtc();

// //       final result = await _supabase
// //           .from('Fault_Logging')
// //           .select('line, main_fault_reason, fault_time')
// //           .gte('fault_time', startUtc.toIso8601String())
// //           .lte('fault_time', nowUtc.toIso8601String())
// //           .order('fault_time', ascending: true);

// //       if (!mounted) return;
// //       setState(() {
// //         _records = result;
// //         _loading = false;
// //       });
// //     } catch (e) {
// //       if (!mounted) return;
// //       setState(() {
// //         _loading = false;
// //         _error = e.toString();
// //       });
// //     }
// //   }

// //   Map<String, int> _countsFor(String reason) {
// //     final line1 = _records.where((row) =>
// //         row['main_fault_reason'] == reason && row['line'] == 'الخط الأول').length;
// //     final line2 = _records.where((row) =>
// //         row['main_fault_reason'] == reason && row['line'] == 'الخط الثاني').length;
// //     return {
// //       'line1': line1,
// //       'line2': line2,
// //       'total': line1 + line2,
// //     };
// //   }

// //   int get _grandTotal => _records.where((row) =>
// //       row['line'] == 'الخط الأول' || row['line'] == 'الخط الثاني').length;

// //   Future<void> _copyToExcel() async {
// //     final lines = <String>[
// //       ['سبب رئيسي للاعطال', 'الخط الاول', 'الخط الثاني', 'الاجمالي'].join('\t'),
// //     ];

// //     for (final reason in _reasons) {
// //       final counts = _countsFor(reason);
// //       lines.add([
// //         reason,
// //         counts['line1'],
// //         counts['line2'],
// //         counts['total'],
// //       ].join('\t'));
// //     }

// //     lines.add(['الإجمالي', '', '', _grandTotal].join('\t'));
// //     await Clipboard.setData(ClipboardData(text: lines.join('\n')));

// //     if (!mounted) return;
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       const SnackBar(content: Text('تم نسخ التقرير. افتح Excel والصقه مباشرةً')),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final dateLabel =
// //         '${intl.DateFormat('dd-MM-yyyy').format(_startDate)} حتى ${intl.DateFormat('dd-MM-yyyy').format(DateTime.now())}';

// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text('تقرير الأعطال حسب السبب الرئيسي'),
// //         actions: [
// //           IconButton(
// //             tooltip: 'تحديث التقرير',
// //             onPressed: _loadReport,
// //             icon: const Icon(Icons.refresh),
// //           ),
// //           IconButton(
// //             tooltip: 'نسخ إلى Excel',
// //             onPressed: _loading || _error != null ? null : _copyToExcel,
// //             icon: const Icon(Icons.table_view),
// //           ),
// //         ],
// //       ),
// //       body: Padding(
// //         padding: const EdgeInsets.all(16),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.stretch,
// //           children: [
// //             Card(
// //               child: Padding(
// //                 padding: const EdgeInsets.all(16),
// //                 child: Column(
// //                   children: [
// //                     const Text(
// //                       'الفترة',
// //                       style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
// //                     ),
// //                     const SizedBox(height: 6),
// //                     Text(
// //                       dateLabel,
// //                       style: const TextStyle(fontSize: 18, color: Colors.indigo),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(height: 16),
// //             if (_loading)
// //               const Expanded(child: Center(child: CircularProgressIndicator()))
// //             else if (_error != null)
// //               Expanded(
// //                 child: Center(
// //                   child: Column(
// //                     mainAxisSize: MainAxisSize.min,
// //                     children: [
// //                       const Text('تعذر تحميل التقرير من قاعدة البيانات'),
// //                       const SizedBox(height: 8),
// //                       Text(_error!, textAlign: TextAlign.center),
// //                       ElevatedButton(
// //                         onPressed: _loadReport,
// //                         child: const Text('إعادة المحاولة'),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               )
// //             else
// //               Expanded(
// //                 child: SingleChildScrollView(
// //                   child: SingleChildScrollView(
// //                     scrollDirection: Axis.horizontal,
// //                     child: DataTable(
// //                       headingRowColor:
// //                           MaterialStateProperty.all(Colors.indigo.shade50),
// //                       columns: const [
// //                         DataColumn(label: Text('سبب رئيسي للاعطال')),
// //                         DataColumn(label: Text('الخط الاول'), numeric: true),
// //                         DataColumn(label: Text('الخط الثاني'), numeric: true),
// //                         DataColumn(label: Text('الاجمالي'), numeric: true),
// //                       ],
// //                       rows: [
// //                         ..._reasons.map((reason) {
// //                           final counts = _countsFor(reason);
// //                           return DataRow(cells: [
// //                             DataCell(Text(reason)),
// //                             DataCell(Text('${counts['line1']}')),
// //                             DataCell(Text('${counts['line2']}')),
// //                             DataCell(Text('${counts['total']}')),
// //                           ]);
// //                         }),
// //                         DataRow(
// //                           color: MaterialStateProperty.all(Colors.grey.shade200),
// //                           cells: [
// //                             const DataCell(Text('الإجمالي',
// //                                 style: TextStyle(fontWeight: FontWeight.bold))),
// //                             DataCell(Text('${_records.where((r) => r['line'] == 'الخط الأول').length}',
// //                                 style: const TextStyle(fontWeight: FontWeight.bold))),
// //                             DataCell(Text('${_records.where((r) => r['line'] == 'الخط الثاني').length}',
// //                                 style: const TextStyle(fontWeight: FontWeight.bold))),
// //                             DataCell(Text('$_grandTotal',
// //                                 style: const TextStyle(fontWeight: FontWeight.bold))),
// //                           ],
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:intl/intl.dart' as intl;

// /// تقرير مستقل لتجميع الأعطال حسب السبب الرئيسي والخط.
// class FaultsMainReasonReportPage extends StatefulWidget {
//   const FaultsMainReasonReportPage({Key? key}) : super(key: key);

//   @override
//   State<FaultsMainReasonReportPage> createState() =>
//       _FaultsMainReasonReportPageState();
// }

// class _FaultsMainReasonReportPageState
//     extends State<FaultsMainReasonReportPage> {
//   final SupabaseClient _supabase = Supabase.instance.client;

//   static const List<String> _reasons = [
//     'اعطال صيانة',
//     'ازدحام تعبئه',
//     'السيزر',
//     'فاصل منتج',
//     'فرزه خارجيه',
//     'توقفات اخري',
//   ];

//   final DateTime _startDate = DateTime(2026, 11, 29);
//   List<dynamic> _records = [];
//   bool _loading = true;
//   String? _error;

//   @override
//   void initState() {
//     super.initState();
//     _loadReport();
//   }

//   Future<void> _loadReport() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });

//     try {
//       // يتم تحويل بداية اليوم المحلي إلى UTC لأن أوقات التسجيل محفوظة بصيغة UTC.
//       final startUtc = DateTime(
//         _startDate.year,
//         _startDate.month,
//         _startDate.day,
//       ).toUtc();
//       final nowUtc = DateTime.now().toUtc();

//       final result = await _supabase
//           .from('Fault_Logging')
//           .select('line, main_fault_reason, fault_time, fix_time')
//           .gte('fault_time', startUtc.toIso8601String())
//           .lte('fault_time', nowUtc.toIso8601String())
//           .order('fault_time', ascending: true);

//       if (!mounted) return;
//       setState(() {
//         _records = result;
//         _loading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _loading = false;
//         _error = e.toString();
//       });
//     }
//   }

//   // يحسب مدة كل سجل بالساعات. إذا كان العطل ما زال مفتوحاً تُحسب المدة حتى الآن.
//   double _durationHours(dynamic row) {
//     final start = DateTime.parse(row['fault_time'].toString()).toUtc();
//     final end = row['fix_time'] != null
//         ? DateTime.parse(row['fix_time'].toString()).toUtc()
//         : DateTime.now().toUtc();

//     final minutes = end.difference(start).inSeconds / 60.0;
//     return minutes > 0 ? minutes / 60.0 : 0.0;
//   }

//   Map<String, double> _hoursFor(String reason) {
//     double line1 = 0;
//     double line2 = 0;

//     for (final row in _records) {
//       if (row['main_fault_reason'] != reason) continue;

//       if (row['line'] == 'الخط الأول') {
//         line1 += _durationHours(row);
//       } else if (row['line'] == 'الخط الثاني') {
//         line2 += _durationHours(row);
//       }
//     }

//     return {
//       'line1': line1,
//       'line2': line2,
//       'total': line1 + line2,
//     };
//   }

//   double get _grandTotalHours {
//     double total = 0;
//     for (final row in _records) {
//       if (row['line'] == 'الخط الأول' || row['line'] == 'الخط الثاني') {
//         total += _durationHours(row);
//       }
//     }
//     return total;
//   }

//   double _hoursForAllLine(String lineName) {
//     double total = 0;
//     for (final row in _records) {
//       if (row['line'] == lineName) total += _durationHours(row);
//     }
//     return total;
//   }

//   String _formatHours(double value) => value.toStringAsFixed(2);

//   Future<void> _copyToExcel() async {
//     final lines = <String>[
//       ['سبب رئيسي للاعطال', 'الخط الاول (ساعة)', 'الخط الثاني (ساعة)', 'الاجمالي (ساعة)'].join('\t'),
//     ];

//     for (final reason in _reasons) {
//       final hours = _hoursFor(reason);
//       lines.add([
//         reason,
//         _formatHours(hours['line1']!),
//         _formatHours(hours['line2']!),
//         _formatHours(hours['total']!),
//       ].join('\t'));
//     }

//     lines.add(['الإجمالي', _formatHours(_hoursForAllLine('الخط الأول')), _formatHours(_hoursForAllLine('الخط الثاني')), _formatHours(_grandTotalHours)].join('\t'));
//     await Clipboard.setData(ClipboardData(text: lines.join('\n')));

//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('تم نسخ التقرير. افتح Excel والصقه مباشرةً')),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final dateLabel =
//         '${intl.DateFormat('dd-MM-yyyy').format(_startDate)} حتى ${intl.DateFormat('dd-MM-yyyy').format(DateTime.now())}';

//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('تقرير الأعطال حسب السبب الرئيسي'),
//           actions: [
//             IconButton(
//               tooltip: 'تحديث التقرير',
//               onPressed: _loadReport,
//               icon: const Icon(Icons.refresh),
//             ),
//             IconButton(
//               tooltip: 'نسخ إلى Excel',
//               onPressed: _loading || _error != null ? null : _copyToExcel,
//               icon: const Icon(Icons.table_view),
//             ),
//           ],
//         ),
//         body: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     children: [
//                       const Text(
//                         'الفترة',
//                         style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         dateLabel,
//                         style: const TextStyle(fontSize: 18, color: Colors.indigo),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               if (_loading)
//                 const Expanded(child: Center(child: CircularProgressIndicator()))
//               else if (_error != null)
//                 Expanded(
//                   child: Center(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         const Text('تعذر تحميل التقرير من قاعدة البيانات'),
//                         const SizedBox(height: 8),
//                         Text(_error!, textAlign: TextAlign.center),
//                         ElevatedButton(
//                           onPressed: _loadReport,
//                           child: const Text('إعادة المحاولة'),
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//               else
//                 Expanded(
//                   child: SingleChildScrollView(
//                     child: SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: DataTable(
//                         headingRowColor:
//                             MaterialStateProperty.all(Colors.indigo.shade50),
//                         columns: const [
//                           DataColumn(label: Text('سبب رئيسي للاعطال')),
//                           DataColumn(label: Text('الخط الاول (ساعة)'), numeric: true),
//                           DataColumn(label: Text('الخط الثاني (ساعة)'), numeric: true),
//                           DataColumn(label: Text('الاجمالي (ساعة)'), numeric: true),
//                         ],
//                         rows: [
//                           ..._reasons.map((reason) {
//                             final hours = _hoursFor(reason);
//                             return DataRow(cells: [
//                               DataCell(Text(reason)),
//                               DataCell(Text(_formatHours(hours['line1']!))),
//                               DataCell(Text(_formatHours(hours['line2']!))),
//                               DataCell(Text(_formatHours(hours['total']!))),
//                             ]);
//                           }),
//                           DataRow(
//                             color: MaterialStateProperty.all(Colors.grey.shade200),
//                             cells: [
//                               const DataCell(Text('الإجمالي',
//                                   style: TextStyle(fontWeight: FontWeight.bold))),
//                               DataCell(Text(_formatHours(_hoursForAllLine('الخط الأول')),
//                                   style: const TextStyle(fontWeight: FontWeight.bold))),
//                               DataCell(Text(_formatHours(_hoursForAllLine('الخط الثاني')),
//                                   style: const TextStyle(fontWeight: FontWeight.bold))),
//                               DataCell(Text(_formatHours(_grandTotalHours),
//                                   style: const TextStyle(fontWeight: FontWeight.bold))),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart' as intl;

/// تقرير مستقل لتجميع الأعطال حسب السبب الرئيسي والخط.
class FaultsMainReasonReportPage extends StatefulWidget {
  const FaultsMainReasonReportPage({Key? key}) : super(key: key);

  @override
  State<FaultsMainReasonReportPage> createState() =>
      _FaultsMainReasonReportPageState();
}

class _FaultsMainReasonReportPageState
    extends State<FaultsMainReasonReportPage> {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const List<String> _reasons = [
    'اعطال صيانة',
    'ازدحام تعبئه',
    'السيزر',
    'فاصل منتج',
    'فرزه خارجيه',
    'توقفات اخري',
  ];

  DateTime _startDate = DateTime(2026, 11, 29);
  DateTime _endDate = DateTime.now();
  List<dynamic> _records = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // نستخدم بداية اليوم ونهاية اليوم التالي بتوقيت الجهاز، ثم نحوّلهما إلى UTC.
      final startUtc = DateTime(
        _startDate.year,
        _startDate.month,
        _startDate.day,
      ).toUtc();
      final endExclusiveUtc = DateTime(
        _endDate.year,
        _endDate.month,
        _endDate.day,
      ).add(const Duration(days: 1)).toUtc();

      final result = await _supabase
          .from('Fault_Logging')
          .select('line, main_fault_reason, fault_time, fix_time')
          .gte('fault_time', startUtc.toIso8601String())
          .lt('fault_time', endExclusiveUtc.toIso8601String())
          .order('fault_time', ascending: true);

      if (!mounted) return;
      setState(() {
        _records = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  // يحسب مدة السجل داخل الفترة المختارة فقط، بالساعات.
  // العطل المفتوح أو الذي أُغلق بعد نهاية الفترة يتم احتساب مدته حتى نهاية الفترة.
  double _durationHours(dynamic row) {
    final start = DateTime.parse(row['fault_time'].toString()).toUtc();
    final nowUtc = DateTime.now().toUtc();
    final selectedEndExclusiveUtc = DateTime(
      _endDate.year,
      _endDate.month,
      _endDate.day,
    ).add(const Duration(days: 1)).toUtc();
    final reportEndUtc = selectedEndExclusiveUtc.isBefore(nowUtc)
        ? selectedEndExclusiveUtc
        : nowUtc;

    final recordedEnd = row['fix_time'] != null
        ? DateTime.parse(row['fix_time'].toString()).toUtc()
        : nowUtc;
    final end = recordedEnd.isBefore(reportEndUtc) ? recordedEnd : reportEndUtc;

    final seconds = end.difference(start).inSeconds;
    return seconds > 0 ? seconds / 3600.0 : 0.0;
  }

  Map<String, double> _hoursFor(String reason) {
    double line1 = 0;
    double line2 = 0;

    for (final row in _records) {
      if (row['main_fault_reason'] != reason) continue;

      if (row['line'] == 'الخط الأول') {
        line1 += _durationHours(row);
      } else if (row['line'] == 'الخط الثاني') {
        line2 += _durationHours(row);
      }
    }

    return {
      'line1': line1,
      'line2': line2,
      'total': line1 + line2,
    };
  }

  // سطر الإجمالي يجمع صفوف الأسباب الرئيسية الظاهرة في الجدول فقط.
  double get _grandTotalHours => _reasons.fold<double>(
        0.0,
        (sum, reason) => sum + _hoursFor(reason)['total']!,
      );

  double _hoursForAllLine(String lineName) => _reasons.fold<double>(
        0.0,
        (sum, reason) => sum + _hoursFor(reason)[
            lineName == 'الخط الأول' ? 'line1' : 'line2']!,
      );

  String _formatHours(double value) => value.toStringAsFixed(2);

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2022),
      lastDate: _endDate,
      helpText: 'اختر تاريخ بداية التقرير',
    );
    if (picked == null) return;
    setState(() => _startDate = _dateOnly(picked));
    await _loadReport();
  }

  Future<void> _selectEndDate() async {
    final today = _dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate.isAfter(today) ? today : _endDate,
      firstDate: _startDate,
      lastDate: today,
      helpText: 'اختر تاريخ نهاية التقرير',
    );
    if (picked == null) return;
    setState(() => _endDate = _dateOnly(picked));
    await _loadReport();
  }

  Future<void> _copyToExcel() async {
    final lines = <String>[
      ['سبب رئيسي للاعطال', 'الخط الاول (ساعة)', 'الخط الثاني (ساعة)', 'الاجمالي (ساعة)'].join('\t'),
    ];

    for (final reason in _reasons) {
      final hours = _hoursFor(reason);
      lines.add([
        reason,
        _formatHours(hours['line1']!),
        _formatHours(hours['line2']!),
        _formatHours(hours['total']!),
      ].join('\t'));
    }

    lines.add(['الإجمالي', _formatHours(_hoursForAllLine('الخط الأول')), _formatHours(_hoursForAllLine('الخط الثاني')), _formatHours(_grandTotalHours)].join('\t'));
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ التقرير. افتح Excel والصقه مباشرةً')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = intl.DateFormat('dd-MM-yyyy');
    final dateLabel =
        'من ${dateFormat.format(_startDate)} إلى ${dateFormat.format(_endDate)}';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تقرير الأعطال حسب السبب الرئيسي'),
          actions: [
            IconButton(
              tooltip: 'تحديث التقرير',
              onPressed: _loadReport,
              icon: const Icon(Icons.refresh),
            ),
            IconButton(
              tooltip: 'نسخ إلى Excel',
              onPressed: _loading || _error != null ? null : _copyToExcel,
              icon: const Icon(Icons.table_view),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                     
                      // const SizedBox(height: 10),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                           const Text(
                        'الفترة',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                          OutlinedButton.icon(
                            onPressed: _selectStartDate,
                            icon: const Icon(Icons.calendar_today),
                            label: Text('من: ${dateFormat.format(_startDate)}'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _selectEndDate,
                            icon: const Icon(Icons.event),
                            label: Text('إلى: ${dateFormat.format(_endDate)}'),
                          ),
                        ],
                      ),
                      // const SizedBox(height: 6),
                      // Text(
                      //   dateLabel,
                      //   style: const TextStyle(fontSize: 14, color: Colors.indigo),
                      // ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_loading)
                const Expanded(child: Center(child: CircularProgressIndicator()))
              else if (_error != null)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('تعذر تحميل التقرير من قاعدة البيانات'),
                        const SizedBox(height: 8),
                        Text(_error!, textAlign: TextAlign.center),
                        ElevatedButton(
                          onPressed: _loadReport,
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor:
                            MaterialStateProperty.all(Colors.indigo.shade50),
                        columns: const [
                          DataColumn(label: Text('سبب رئيسي للاعطال')),
                          DataColumn(label: Text('الخط الاول (ساعة)'), numeric: true),
                          DataColumn(label: Text('الخط الثاني (ساعة)'), numeric: true),
                          DataColumn(label: Text('الاجمالي (ساعة)'), numeric: true),
                        ],
                        rows: [
                          ..._reasons.map((reason) {
                            final hours = _hoursFor(reason);
                            return DataRow(cells: [
                              DataCell(Text(reason)),
                              DataCell(Text(_formatHours(hours['line1']!))),
                              DataCell(Text(_formatHours(hours['line2']!))),
                              DataCell(Text(_formatHours(hours['total']!))),
                            ]);
                          }),
                          DataRow(
                            color: MaterialStateProperty.all(Colors.grey.shade200),
                            cells: [
                              const DataCell(Text('الإجمالي',
                                  style: TextStyle(fontWeight: FontWeight.bold))),
                              DataCell(Text(_formatHours(_hoursForAllLine('الخط الأول')),
                                  style: const TextStyle(fontWeight: FontWeight.bold))),
                              DataCell(Text(_formatHours(_hoursForAllLine('الخط الثاني')),
                                  style: const TextStyle(fontWeight: FontWeight.bold))),
                              DataCell(Text(_formatHours(_grandTotalHours),
                                  style: const TextStyle(fontWeight: FontWeight.bold))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
