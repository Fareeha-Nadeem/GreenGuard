import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/task_provider.dart';
import '../../models/task.dart';
import '../../services/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddTaskDialog extends StatefulWidget {
  final Function(Task) onTaskAdded;
  final BuildContext parentContext;

  const AddTaskDialog({
    super.key,
    required this.onTaskAdded,
    required this.parentContext,
  });

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _plantNameController = TextEditingController();

  String _selectedType = '💧 Watering';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedReminder = '30 min before';
  bool _isImportant = false;
  bool _isSubmitting = false;

  final List<String> _taskTypes = [
    '💧 Watering',
    '🌱 Fertilizing',
    '✂️ Pruning',
    '🏺 Repotting',
    '🐛 Pest Control'
  ];
  final List<String> _reminderOptions = [
    'On time',
    '5 min before',
    '10 min before',
    '30 min before',
    '1 hour before',
    '1 day before'
  ];

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'add_new_task': return 'Add New Task';
        case 'task_title': return 'Task Title';
        case 'task_title_hint': return 'e.g., Water the roses';
        case 'please_enter_title': return 'Please enter a title';
        case 'task_type': return 'Task Type';
        case 'date': return 'Date';
        case 'time': return 'Time';
        case 'reminder': return 'Reminder';
        case 'description': return 'Description (optional)';
        case 'description_hint': return 'Add notes...';
        case 'plant_name': return 'Plant Name (optional)';
        case 'mark_important': return 'Mark as Important';
        case 'mark_important_subtitle': return 'Show a star badge on this task';
        case 'cancel': return 'Cancel';
        case 'add_task': return 'Add Task';
        default: return key;
      }
    } else {
      switch (key) {
        case 'add_new_task': return 'نیا کام شامل کریں';
        case 'task_title': return 'کام کا عنوان';
        case 'task_title_hint': return 'مثال: گلاب کو پانی دیں';
        case 'please_enter_title': return 'براہ کرم عنوان درج کریں';
        case 'task_type': return 'کام کی قسم';
        case 'date': return 'تاریخ';
        case 'time': return 'وقت';
        case 'reminder': return 'یاد دہانی';
        case 'description': return 'تفصیل (اختیاری)';
        case 'description_hint': return 'نوٹس شامل کریں...';
        case 'plant_name': return 'پودے کا نام (اختیاری)';
        case 'mark_important': return 'اہم کے طور پر نشان زد کریں';
        case 'mark_important_subtitle': return 'اس کام پر ستارہ بیج دکھائیں';
        case 'cancel': return 'منسوخ کریں';
        case 'add_task': return 'کام شامل کریں';
        default: return key;
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF2E7D32),
            onPrimary: Colors.white,
          ),
          scaffoldBackgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          dialogBackgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _selectTime(BuildContext context) async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;

    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF2E7D32)),
          scaffoldBackgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          dialogBackgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      type: _selectedType,
      date: _selectedDate,
      time: _selectedTime.format(context),
      reminder: _selectedReminder,
      isImportant: _isImportant,
      isCompleted: false,
      plantName: _plantNameController.text.trim().isEmpty
          ? null
          : _plantNameController.text.trim(),
    );

    try {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(widget.parentContext).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
              SizedBox(width: 12),
              Text('Adding task...'),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );

      final taskProvider = Provider.of<TaskProvider>(widget.parentContext, listen: false);
      await taskProvider.addTask(newTask);

      widget.onTaskAdded(newTask);

      if (mounted) {
        ScaffoldMessenger.of(widget.parentContext).clearSnackBars();
        ScaffoldMessenger.of(widget.parentContext).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 16, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('✓ "${newTask.title}" added!', maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            elevation: 10,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
        );
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(widget.parentContext).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }


  String _getEmojiForTaskType(String type) {
    switch (type) {
      case '💧 Watering': return '💧';
      case '🌱 Fertilizing': return '🌱';
      case '✂️ Pruning': return '✂️';
      case '🏺 Repotting': return '🏺';
      case '🐛 Pest Control': return '🐛';
      default: return '📋';
    }
  }

  String _getReminderType(String type) {
    switch (type) {
      case '💧 Watering': return 'watering';
      case '🌱 Fertilizing': return 'fertilizing';
      case '✂️ Pruning': return 'pruning';
      case '🏺 Repotting': return 'repotting';
      case '🐛 Pest Control': return 'pest_control';
      default: return 'task';
    }
  }

  String _getWaterNeeded(String type) {
    switch (type) {
      case '💧 Watering': return 'Check soil moisture before watering';
      case '🌱 Fertilizing': return 'Use balanced fertilizer';
      default: return '';
    }
  }

  String _formatTime12Hour(TimeOfDay time) {
    int hour = time.hour;
    int minute = time.minute;
    String period = hour >= 12 ? 'PM' : 'AM';
    int hour12 = hour % 12;
    hour12 = hour12 == 0 ? 12 : hour12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      elevation: 6,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
          maxWidth: 500,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF1E1E1E), const Color(0xFF2A2A2A)]
                : [const Color(0xFFF9F7F3), const Color(0xFFFFFFFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2E7D32).withOpacity(0.15),
              blurRadius: 16,
              spreadRadius: 4,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Fixed header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2E7D32).withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add_task, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _translate('add_new_task', isUrdu),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF2E7D32),
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _titleController,
                        style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black),
                        decoration: InputDecoration(
                          labelText: _translate('task_title', isUrdu),
                          labelStyle: TextStyle(
                            color: isDark ? Colors.grey[400] : const Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          hintText: _translate('task_title_hint', isUrdu),
                          hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey.shade400, fontSize: 13),
                          prefixIcon: const Icon(Icons.title, color: Color(0xFF2E7D32), size: 20),
                          filled: true,
                          fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                        validator: (v) => v == null || v.isEmpty ? _translate('please_enter_title', isUrdu) : null,
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        value: _selectedType,
                        style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black),
                        decoration: InputDecoration(
                          labelText: _translate('task_type', isUrdu),
                          labelStyle: TextStyle(
                            color: isDark ? Colors.grey[400] : const Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          prefixIcon: const Icon(Icons.category, color: Color(0xFF2E7D32), size: 20),
                          filled: true,
                          fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        items: _taskTypes.map((type) {
                          Color iconColor;
                          switch (type) {
                            case '💧 Watering': iconColor = Colors.blue; break;
                            case '🌱 Fertilizing': iconColor = Colors.green; break;
                            case '✂️ Pruning': iconColor = Colors.orange; break;
                            case '🏺 Repotting': iconColor = Colors.purple; break;
                            case '🐛 Pest Control': iconColor = Colors.red; break;
                            default: iconColor = Colors.teal;
                          }
                          return DropdownMenuItem(
                            value: type,
                            child: Text(
                              type,
                              style: TextStyle(color: iconColor, fontWeight: FontWeight.w500, fontSize: 14),
                            ),
                          );
                        }).toList(),
                        onChanged: (v) => setState(() => _selectedType = v!),
                        dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      ),
                      const SizedBox(height: 16),

                      InkWell(
                        onTap: () => _selectDate(context),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: _translate('date', isUrdu),
                            labelStyle: TextStyle(
                              color: isDark ? Colors.grey[400] : const Color(0xFF2E7D32),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            prefixIcon: const Icon(Icons.calendar_today, color: Color(0xFFFF8F00), size: 20),
                            filled: true,
                            fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey.shade200),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                          child: Text(
                            DateFormat('EEEE, MMM d, yyyy').format(_selectedDate),
                            style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w500, fontSize: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      InkWell(
                        onTap: () => _selectTime(context),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: _translate('time', isUrdu),
                            labelStyle: TextStyle(
                              color: isDark ? Colors.grey[400] : const Color(0xFF2E7D32),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            prefixIcon: const Icon(Icons.access_time, color: Color(0xFFFF8F00), size: 20),
                            filled: true,
                            fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey.shade200),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                          child: Text(
                            _formatTime12Hour(_selectedTime),
                            style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w500, fontSize: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        value: _selectedReminder,
                        style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black),
                        decoration: InputDecoration(
                          labelText: _translate('reminder', isUrdu),
                          labelStyle: TextStyle(
                            color: isDark ? Colors.grey[400] : const Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          prefixIcon: const Icon(Icons.notifications_active, color: Color(0xFFE91E63), size: 20),
                          filled: true,
                          fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        items: _reminderOptions.map((rem) => DropdownMenuItem(value: rem, child: Text(rem, style: TextStyle(color: isDark ? Colors.white : Colors.black)))).toList(),
                        onChanged: (v) => setState(() => _selectedReminder = v!),
                        dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _descriptionController,
                        style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black),
                        maxLines: 1,
                        decoration: InputDecoration(
                          labelText: _translate('description', isUrdu),
                          labelStyle: TextStyle(
                            color: isDark ? Colors.grey[400] : const Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          hintText: _translate('description_hint', isUrdu),
                          hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey.shade400, fontSize: 13),
                          prefixIcon: const Icon(Icons.description, color: Color(0xFF9C27B0), size: 20),
                          filled: true,
                          fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _plantNameController,
                        style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black),
                        decoration: InputDecoration(
                          labelText: _translate('plant_name', isUrdu),
                          labelStyle: TextStyle(
                            color: isDark ? Colors.grey[400] : const Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          prefixIcon: const Icon(Icons.local_florist, color: Color(0xFF4CAF50), size: 20),
                          filled: true,
                          fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? [Colors.amber.shade900.withOpacity(0.2), Colors.orange.shade900.withOpacity(0.2)]
                                : [Colors.amber.shade50, Colors.orange.shade50],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: SwitchListTile(
                          title: Text(
                            _translate('mark_important', isUrdu),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            _translate('mark_important_subtitle', isUrdu),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                          value: _isImportant,
                          onChanged: (value) => setState(() => _isImportant = value),
                          activeColor: Colors.red,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),

                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: isDark ? Colors.grey[600]! : Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                      ),
                      child: Text(
                        _translate('cancel', isUrdu),
                        style: TextStyle(color: isDark ? Colors.white70 : Colors.grey, fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 3,
                        shadowColor: const Color(0xFF2E7D32).withOpacity(0.4),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : Text(
                        _translate('add_task', isUrdu),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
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

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _plantNameController.dispose();
    super.dispose();
  }
}