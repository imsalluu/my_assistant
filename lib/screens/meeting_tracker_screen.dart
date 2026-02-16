import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../models/client_meeting.dart';
import 'package:intl/intl.dart';
import '../theme_helper.dart';
import 'add_meeting_screen.dart'; // Ensure this file now exports AddMeetingForm
import '../widgets/glass_card.dart';

class MeetingTrackerScreen extends StatelessWidget {
  final AppController controller = Get.find<AppController>();
  final RxBool _isAdding = false.obs;

  MeetingTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Obx(() => Text(_isAdding.value ? 'NEW MEETING' : 'MEETINGS')),
        actions: [
          Obx(() => !_isAdding.value 
            ? IconButton(
                onPressed: () => _isAdding.value = true,
                icon: const Icon(Icons.add_circle_rounded, size: 28, color: AppTheme.primary),
              )
            : const SizedBox()
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (_isAdding.value) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: AddMeetingForm(
              onCancel: () => _isAdding.value = false,
              onSubmit: () => _isAdding.value = false,
            ),
          ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1);
        }

        if (controller.meetings.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.diversity_3_rounded, size: 100, color: (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black).withValues(alpha: 0.05)),
                const SizedBox(height: 24),
                Text('NO MEETINGS SCHEDULED', style: TextStyle(color: (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black).withValues(alpha: 0.3), letterSpacing: 2, fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () => _isAdding.value = true,
                  icon: const Icon(Icons.plus_one_rounded),
                  label: const Text('ADD MEETING'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                    foregroundColor: AppTheme.primary,
                    side: const BorderSide(color: AppTheme.primary),
                  ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(24),
          itemCount: controller.meetings.length,
          itemBuilder: (context, index) {
            final meeting = controller.meetings[index];
            return _buildMeetingCard(context, meeting, index).animate().fadeIn(duration: 400.ms, delay: (index * 50).ms).slideX(begin: -0.1);
          },
        );
      }),
    );
  }

  Widget _buildMeetingCard(BuildContext context, ClientMeeting meeting, int index) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        opacity: 0.05,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: meeting.clientType == 'New' ? AppTheme.primary.withValues(alpha: 0.1) : AppTheme.secondary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              meeting.clientType == 'New' ? Icons.person_add_rounded : Icons.person_rounded, 
              color: meeting.clientType == 'New' ? AppTheme.primary : AppTheme.secondary
            ),
          ),
          title: Text(meeting.clientName.toUpperCase(), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.5, color: isDark ? Colors.white : Colors.black)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.access_time_rounded, size: 14, color: isDark ? Colors.white24 : Colors.black54),
                  const SizedBox(width: 8),
                  Text(DateFormat('MMM d • HH:mm').format(meeting.date), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isDark ? Colors.white24 : Colors.black54)),
                ],
              ),
              if (meeting.remark.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(meeting.remark, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 13)),
              ],
            ],
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: (meeting.clientType == 'New' ? AppTheme.primary : AppTheme.accent).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: (meeting.clientType == 'New' ? AppTheme.primary : AppTheme.accent).withValues(alpha: 0.2)),
            ),
            child: Text(
              meeting.clientType.toUpperCase(), 
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: meeting.clientType == 'New' ? AppTheme.primary : AppTheme.accent)
            ),
          ),
        ),
      ),
    );
  }
}
