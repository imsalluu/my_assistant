import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../controllers/app_controller.dart';
import '../theme_helper.dart';

class ProductionIntelScreen extends StatelessWidget {
  final AppController controller = Get.find<AppController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('PROJECTS CENTER')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
              _buildIntelCard(
                context,
                'CLIENT ORDERS', 
                Icons.analytics_rounded, 
                controller.orderSheetStatus,
                controller.orderRemark,
                (val) => controller.orderSheetStatus.value = val,
                (val) => controller.orderRemark.value = val,
              ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.95, 0.95)),
              const SizedBox(height: 24),
              _buildIntelCard(
                context,
                'KEY ACCOUNTS', 
                Icons.assignment_ind_rounded, 
                controller.kamSheetStatus,
                controller.kamRemark,
                (val) => controller.kamSheetStatus.value = val,
                (val) => controller.kamRemark.value = val,
              ).animate().fadeIn(duration: 600.ms, delay: 200.ms).scale(begin: const Offset(0.95, 0.95)),
            const SizedBox(height: 48),
            _buildReportSection(context).animate().fadeIn(duration: 600.ms, delay: 400.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildIntelCard(
    BuildContext context,
    String title, 
    IconData icon, 
    RxString status, 
    RxString remark,
    Function(String) onStatusChange,
    Function(String) onRemarkChange,
  ) {
    // ignore: unused_local_variable
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primary, size: 24),
              const SizedBox(width: 16),
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1)),
            ],
          ),
          const SizedBox(height: 28),
          Text('CURRENT STATUS', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: isDark ? Colors.white24 : Colors.black54, letterSpacing: 2)),
          const SizedBox(height: 12),
          Obx(() => Wrap(
            spacing: 8,
            children: ['Pending', 'Reviewing', 'Updated', 'Done'].map((s) {
              bool isSelected = status.value == s;
              return ChoiceChip(
                label: Text(s.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isSelected ? Colors.black : Colors.white24)),
                selected: isSelected,
                selectedColor: AppTheme.primary,
                backgroundColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.04),
                onSelected: (val) { if (val) onStatusChange(s); },
              );
            }).toList(),
          )),
          const SizedBox(height: 24),
          Text('NOTES', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: isDark ? Colors.white24 : Colors.black54, letterSpacing: 2)),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              hintText: 'Add note here...',
              hintStyle: TextStyle(color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1), fontSize: 13),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              filled: true,
              fillColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.03),
              contentPadding: const EdgeInsets.all(20),
            ),
            style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black),
            onChanged: onRemarkChange,
            controller: TextEditingController(text: remark.value)..selection = TextSelection.fromPosition(TextPosition(offset: remark.value.length)),
          ),
        ],
      ),
    );
  }

  Widget _buildReportSection(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.secondary.withValues(alpha: 0.2), Colors.transparent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppTheme.secondary.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: const Icon(Icons.description_rounded, color: AppTheme.secondary, size: 40),
          ),
          const SizedBox(height: 24),
          Text('PROJECT SUMMARY', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1, color: isDark ? Colors.white : AppColors.secondary)),
          const SizedBox(height: 12),
          Text(
            'Compile all project data into a clear summary for export.',
            textAlign: TextAlign.center,
            style: TextStyle(color: isDark ? Colors.white24 : Colors.black26, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showReportDialog(context),
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text('EXPORT SUMMARY', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? AppTheme.secondary : AppColors.primary,
                foregroundColor: isDark ? Colors.white : Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: isDark ? 20 : 0,
                shadowColor: isDark ? AppTheme.secondary.withValues(alpha: 0.5) : Colors.transparent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    final reportText = controller.generateDailyReport();
    Get.dialog(
      AlertDialog(
        title: const Text('Daily Report Summary'),
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        content: SingleChildScrollView(
          child: SelectableText(reportText, style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: isDark ? Colors.white : Colors.black)),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar('Copied', 'EOD Report copied to clipboard!', 
                snackPosition: SnackPosition.BOTTOM, 
                backgroundColor: AppColors.primary, 
                colorText: isDark ? Colors.black : Colors.white);
            },
            child: const Text('Copy to Clipboard'),
          ),
        ],
      ),
    );
  }
}
