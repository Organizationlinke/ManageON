// import 'package:flutter/material.dart';
// import 'package:manageon/station/Planning/PlanningReport.dart';
// import 'package:manageon/station/Planning/citrus_planning_page.dart';


// class PlaningDashboardScreen extends StatelessWidget {
//   const PlaningDashboardScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('لوحة التخطيط'),
//           centerTitle: true,
//         ),
//         body: Center(
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               // زر تسجيل الأعطال
//               _DashboardButton(
//                 icon: Icons.build_circle,
//                 label: 'تقرير التخطيط',
//                 color: Colors.redAccent,
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) =>  PlanninReportScreen(),
//                     ),
//                   );
//                 },
//               ),
      
//               // زر تشغيل خط الإنتاج
//               _DashboardButton(
//                 icon: Icons.play_circle_fill,
//                 label: 'تخطيط التشغيل',
//                 color: Colors.green,
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => const CitrusPlanningPage(),
//                     ),
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// /// =======================
// /// ويدجت زر أيقوني
// /// =======================
// class _DashboardButton extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final Color color;
//   final VoidCallback onPressed;

//   const _DashboardButton({
//     required this.icon,
//     required this.label,
//     required this.color,
//     required this.onPressed,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         IconButton(
//           iconSize: 80,
//           onPressed: onPressed,
//           icon: Icon(icon, color: color),
//         ),
//         const SizedBox(height: 10),
//         Text(
//           label,
//           textAlign: TextAlign.center,
//           style: const TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:manageon/station/Planning/PlanningReport.dart';
import 'package:manageon/station/Planning/citrus_planning_page.dart';

/// شاشة لوحة التخطيط الرئيسية بتصميم احترافي وعصري
class PlaningDashboardScreen extends StatelessWidget {
  const PlaningDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // الحصول على ألوان الثيم الحالي لدعم الوضع الليلي والنهاري بسلاسة
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? colorScheme.surface : const Color(0xFFF4F6F9),
        appBar: AppBar(
          title: const Text(
            'لوحة التخطيط',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              letterSpacing: 0.5,
            ),
          ),
          centerTitle: true,
          elevation: 0,
          backgroundColor: isDark ? colorScheme.surface : Colors.white,
          foregroundColor: isDark ? Colors.white : const Color(0xFF1E293B),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // قسم الترحيب والتوضيح العلوي
                Text(
                  'إدارة عمليات التخطيط',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'اختر القسم المطلوب لمتابعة التقارير أو جدولة خطوط التشغيل',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 32),

                // شبكة البطاقات التفاعلية (تتكيف مع حجم الشاشة)
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // تحديد عدد الأعمدة بناءً على عرض الشاشة (موبايل أو تابلت)
                      final crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;

                      return GridView.count(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.88,
                        children: [
                          // 1. بطاقة تقرير التخطيط
                          _DashboardActionCard(
                            title: 'تقرير التخطيط',
                            subtitle: 'استعراض وتحليل تقارير وبيانات التخطيط',
                            // أيقونة معبرة عن التقارير والإحصائيات
                            icon: Icons.analytics_rounded,
                            primaryColor: const Color(0xFF2563EB), // أزرق احترافي
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PlanninReportScreen(),
                                ),
                              );
                            },
                          ),

                          // 2. بطاقة تخطيط التشغيل
                          _DashboardActionCard(
                            title: 'تخطيط التشغيل',
                            subtitle: 'إدارة وجدولة خطط التشغيل والإنتاج',
                            // أيقونة معبرة عن الجدولة والتشغيل
                            icon: Icons.event_available_rounded,
                            primaryColor: const Color(0xFF059669), // أخضر زمردي
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CitrusPlanningPage(),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// =======================
/// ويدجت البطاقة الاحترافية للوحة التحكم
/// =======================
class _DashboardActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color primaryColor;
  final VoidCallback onTap;

  const _DashboardActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBackgroundColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.04),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(isDark ? 0.15 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          splashColor: primaryColor.withOpacity(0.1),
          highlightColor: primaryColor.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // الصف العلوي: حاوية الأيقونة + سهم التوجيه
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // حاوية الأيقونة بخلفية ناعمة
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        icon,
                        size: 32,
                        color: primaryColor,
                      ),
                    ),
                    // أيقونة سهم صغيرة للدلالة على إمكانية الضغط
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: isDark ? Colors.grey[400] : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),

                // القسم السفلي: العنوان والوصف المختصر
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: isDark ? Colors.grey[400] : const Color(0xFF64748B),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}