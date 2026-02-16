import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../models/client_meeting.dart';
import '../theme_helper.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

class AddMeetingScreen extends StatelessWidget {
  const AddMeetingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('NEW MEETING')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: AddMeetingForm(
          onCancel: () => Get.back(),
          onSubmit: () => Get.back(),
        ),
      ),
    );
  }
}

class AddMeetingForm extends StatelessWidget {
  final VoidCallback? onCancel;
  final VoidCallback? onSubmit;

  AddMeetingForm({super.key, this.onCancel, this.onSubmit});

  final AppController controller = Get.find<AppController>();
  final TextEditingController _clientNameController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();
  final RxString _clientType = 'New'.obs;
  final Rx<DateTime> _selectedDate = DateTime.now().obs;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'CLIENT INFORMATION', Icons.security_rounded).animate().fadeIn(),
        const SizedBox(height: 24),
        _buildTextField(context, _clientNameController, 'CLIENT NAME', Icons.person_rounded).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
        const SizedBox(height: 24),
        _buildTypeSelector(context).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 40),
        _buildSectionTitle(context, 'DATE & TIME', Icons.history_edu_rounded).animate().fadeIn(delay: 300.ms),
        const SizedBox(height: 24),
        _buildDateTimePicker(context).animate().fadeIn(delay: 400.ms),
        const SizedBox(height: 40),
        _buildSectionTitle(context, 'NOTES', Icons.edit_note_rounded).animate().fadeIn(delay: 500.ms),
        const SizedBox(height: 24),
        _buildRemarkField(context).animate().fadeIn(delay: 600.ms),
        const SizedBox(height: 60),
        _buildSubmitButton(context).animate().fadeIn(delay: 700.ms).scale(begin: const Offset(0.9, 0.9)),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary, size: 18),
        const SizedBox(width: 12),
        Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2, color: isDark ? Colors.white54 : Colors.black26)),
      ],
    );
  }

  Widget _buildTextField(BuildContext context, TextEditingController ctrl, String hint, IconData icon) {
    return Container(
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.05),
      child: TextField(
        controller: ctrl,
        style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
          hintText: hint,
          hintStyle: TextStyle(color: (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black).withValues(alpha: 0.2), letterSpacing: 1),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.all(24),
        ),
      ),
    );
  }

  Widget _buildTypeSelector(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Obx(() => Row(
      children: ['New', 'Existing'].map((type) {
        bool isSelected = _clientType.value == type;
        return Expanded(
          child: GestureDetector(
            onTap: () => _clientType.value = type,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: EdgeInsets.only(right: type == 'New' ? 12 : 0),
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary.withValues(alpha: 0.1) : (isDark ? Colors.white : Colors.black).withValues(alpha: 0.02),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isSelected ? AppTheme.primary : (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05)),
              ),
              child: Center(
                child: Text(
                  type.toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    color: isSelected ? AppTheme.primary : (isDark ? Colors.white24 : Colors.black26),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    ));
  }

  Widget _buildDateTimePicker(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _selectedDate.value,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (date != null) {
          final time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(_selectedDate.value),
          );
          if (time != null) {
            _selectedDate.value = DateTime(date.year, date.month, date.day, time.hour, time.minute);
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: AppTheme.glassDecoration(context: context, opacity: 0.05),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded, color: AppTheme.primary, size: 20),
            const SizedBox(width: 20),
            Obx(() => Text(
              DateFormat('dd MMM yyyy • HH:mm').format(_selectedDate.value),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isDark ? Colors.white : Colors.black),
            )),
            const Spacer(),
            Icon(Icons.edit_calendar_rounded, color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1), size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildRemarkField(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.05),
      child: TextField(
        controller: _remarkController,
        maxLines: 4,
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
        decoration: InputDecoration(
          hintText: 'OBJECTIVE / NOTES...',
          hintStyle: TextStyle(color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.2), letterSpacing: 1),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.all(24),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          if (_clientNameController.text.isNotEmpty) {
            final meeting = ClientMeeting(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              clientName: _clientNameController.text,
              clientType: _clientType.value,
              date: _selectedDate.value,
              remark: _remarkController.text,
            );
            controller.addMeeting(meeting);
            if (onSubmit != null) {
              onSubmit!();
            }
            Get.snackbar('MEETING SAVED', 'The meeting has been successfully added to your schedule.',
              snackPosition: SnackPosition.BOTTOM, backgroundColor: AppTheme.primary.withValues(alpha: 0.1), colorText: AppTheme.primary);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 20,
          shadowColor: AppTheme.primary.withValues(alpha: 0.4),
        ),
        child: const Text('SAVE MEETING', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      ),
    );
  }
}
