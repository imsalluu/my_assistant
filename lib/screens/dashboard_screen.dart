import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_assistant/controllers/auth_controller.dart';
import '../constants.dart';
import '../controllers/app_controller.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme_helper.dart';

class DashboardScreen extends StatelessWidget {
  final AppController controller = Get.find<AppController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context).animate().fadeIn(duration: 600.ms).slideY(
                  begin: -0.2),
              const SizedBox(height: 32),
              _buildNeuralInsights(context).animate().fadeIn(delay: 200.ms).slideX(begin: 0.2),
              const SizedBox(height: 32),
              _buildQuickIntel(context).animate().fadeIn(delay: 400.ms).scale(
                  begin: const Offset(0.9, 0.9)),
              const SizedBox(height: 32),
              _buildActivityFlow(context).animate().fadeIn(delay: 600.ms),
              const SizedBox(height: 40),
              _buildSectionTitle(context, 'Active Tasks', Icons.bolt_rounded),
              const SizedBox(height: 20),
              _buildImportantTasks(context).animate().fadeIn(delay: 800.ms),
              const SizedBox(height: 40),
              _buildOperationalHealth(context).animate().fadeIn(delay: 1000.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    // ignore: unused_local_variable
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Obx(() => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DASHBOARD // ${DateFormat('MMM dd').format(controller.selectedDate.value).toUpperCase()}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: isDark ? AppColors.primary.withValues(alpha: 0.6) : AppColors.primary,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Lead. Execute. Win.',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    Get.dialog(
                      AlertDialog(
                        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                        title: Text('LOGOUT', style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
                        content: Text('Terminate current session?', style: TextStyle(color: isDark ? Colors.white70 : Colors.black87)),
                        actions: [
                          TextButton(onPressed: () => Get.back(), child: const Text('CANCEL')),
                          TextButton(
                              onPressed: () {
                                Get.back();
                                Get.find<AuthController>().logout();
                              },
                              child: const Text('CONFIRM', style: TextStyle(color: Colors.redAccent))),
                        ],
                      ),
                    );
                  },
                  icon: Icon(Icons.logout_rounded, color: isDark ? Colors.white30 : Colors.black26),
                  tooltip: 'End Session',
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: Get.context!,
                      initialDate: controller.selectedDate.value,
                      firstDate: DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (date != null) controller.selectedDate.value = date;
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: (isDark ? Colors.white : AppColors.secondary).withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                    ),
                    child: const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 24),
                  ),
                ),
              ],
            ),
          ],
        ));
  }

  Widget _buildQuickIntel(BuildContext context) {
    return Obx(() {
      int total = controller.todos.length;
      int done = controller.todos.where((t) => t.isCompleted).length;
      int meetings = controller.meetings.where((m) => 
        m.date.year == controller.selectedDate.value.year && 
        m.date.month == controller.selectedDate.value.month && 
        m.date.day == controller.selectedDate.value.day
      ).length;

      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                    context,
                    'TASK COMPLETION',
                    '${total > 0 ? (done / total * 100).toInt() : 0}%',
                    Icons.rocket_launch_rounded,
                    AppTheme.primaryGradient
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                    context,
                    'MEETINGS TODAY',
                    '$meetings MEETINGS',
                    Icons.sync_rounded,
                    const LinearGradient(colors: [AppColors.accent, Color(0xFF00C2FF)])
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildActivityOverview(context, total, done),
        ],
      );
    });
  }

  Widget _buildActivityOverview(BuildContext context, int total, int done) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.03),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ACTIVITY SUMMARY', style: TextStyle(fontSize: 10,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white24 : Colors.black54,
              letterSpacing: 1)),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildActivitySegment('OS', 0.4, AppColors.primary),
              _buildActivitySegment('KAM', 0.3, AppColors.accent),
              _buildActivitySegment('EXEC', 0.2, Colors.purpleAccent),
              _buildActivitySegment('IDLE', 0.1, isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySegment(String label, double flex, Color color) {
    bool isDark = Get.isDarkMode;
    return Expanded(
      flex: (flex * 100).toInt(),
      child: Column(
        children: [
          Container(
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(10)),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(
              fontSize: 8, fontWeight: FontWeight.bold, color: color.withValues(alpha: 0.8))),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value,
      IconData icon, Gradient gradient) {
    bool isDark = Theme
        .of(context)
        .brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: TextStyle(fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white24 : Colors.black54,
                  letterSpacing: 1)),
              Icon(icon, color: AppColors.primary, size: 16),
            ],
          ),
          const SizedBox(height: 16),
          Text(value, style: TextStyle(fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.secondary)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary, size: 20),
        const SizedBox(width: 12),
        Text(title, style: TextStyle(
            fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5, color: isDark ? Colors.white : Colors.black)),
      ],
    );
  }

  Widget _buildImportantTasks(BuildContext context) {
    return Obx(() {
      final highPriority = controller.todos.take(3).toList();
      return Column(
        children: highPriority
            .map((todo) => _buildTaskItem(context, todo))
            .toList(),
      );
    });
  }

  Widget _buildTaskItem(BuildContext context, dynamic todo) {
    bool isDark = Theme
        .of(context)
        .brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.03),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 30,
            decoration: BoxDecoration(
              color: todo.isCompleted ? AppTheme.primary : AppTheme.secondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(todo.title, style: TextStyle(fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: isDark ? Colors.white : Colors.black)),
                Text(todo.category, style: TextStyle(
                    fontSize: 11, color: isDark ? Colors.white24 : Colors.black54)),
              ],
            ),
          ),
          Icon(todo.isCompleted ? Icons.check_circle_rounded : Icons
              .radio_button_unchecked_rounded,
              color: todo.isCompleted ? AppTheme.primary : (isDark ? Colors
                  .white12 : Colors.black.withValues(alpha: 0.1))),
        ],
      ),
    );
  }

  Widget _buildOperationalHealth(BuildContext context) {
    bool isDark = Theme
        .of(context)
        .brightness == Brightness.dark;
    return Obx(() =>
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: (isDark ? AppTheme.secondary : AppColors.secondary)
                .withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
                color: (isDark ? AppTheme.secondary : AppColors.secondary)
                    .withValues(alpha: 0.1)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.health_and_safety_rounded,
                      color: AppTheme.secondary),
                  const SizedBox(width: 12),
                  Text('PRODUCTIVITY SCALE', style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black)),
                  const Spacer(),
                  Text(controller.vitalityStatus, style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.secondary,
                      fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: controller.vitalityLevel,
                  minHeight: 8,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.05),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      AppTheme.secondary),
                ),
              ),
            ],
          ),
        ));
  }

  Widget _buildNeuralInsights(BuildContext context) {
    bool isDark = Theme
        .of(context)
        .brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: isDark ? 0.05 : 0.02),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
                Icons.psychology_rounded, color: AppTheme.primary, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'QUICK TIP',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.primary,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Focus on high-impact KAM transmissions today. Priority sync detected in sector-7.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: isDark ? Colors.white70 : Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityFlow(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Recent Activity', Icons.sensors_rounded),
        const SizedBox(height: 20),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildPulseCard(context, 'Sync Active', 'Client: TechFlow',
                  Icons.wifi_tethering_rounded, AppTheme.primary),
              _buildPulseCard(context, 'Core Task', 'EOD Prep Initiated',
                  Icons.settings_input_component_rounded, AppTheme.accent),
              _buildPulseCard(context, 'Transmission', 'Report Generated',
                  Icons.outgoing_mail, Colors.purpleAccent),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPulseCard(BuildContext context, String title, String sub,
      IconData icon, Color color) {
    bool isDark = Theme
        .of(context)
        .brightness == Brightness.dark;
    return Container(
      width: 220,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.03),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: TextStyle(fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black)),
                Text(sub, style: TextStyle(
                    fontSize: 10, color: isDark ? Colors.white24 : Colors.black54),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
