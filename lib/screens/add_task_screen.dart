import 'package:flutter/material.dart';

import '../models/task_item.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens (mirrors home_screen.dart)
// ─────────────────────────────────────────────────────────────────────────────
const _kPrimary = Color(0xFF6C63FF);
const _kAccent = Color(0xFFFF6584);
const _kBg = Color(0xFF0F0E17);
const _kCard = Color(0xFF201F30);

/// Screen for creating a new task.
///
/// Returns a [TaskItem] when the user saves, or pops with null when cancelled.
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  TaskPriority _priority = TaskPriority.medium;
  TaskCategory _category = TaskCategory.general;
  DateTime? _dueDate;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: _kPrimary,
            surface: _kCard,
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) return;
    final task = TaskItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      isDone: false,
      priority: _priority,
      category: _category,
      dueDate: _dueDate,
    );
    Navigator.pop(context, task);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'New Task',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _saveTask,
              style: TextButton.styleFrom(
                backgroundColor: _kPrimary,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.check, size: 18),
              label: const Text('Save',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Title ─────────────────────────────────────────────────────────
            _SectionLabel(label: 'Task Title', icon: Icons.title),
            const SizedBox(height: 8),
            _DarkField(
              controller: _titleController,
              hintText: 'What needs to be done?',
              maxLines: 1,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
            ),
            const SizedBox(height: 20),

            // ── Description ───────────────────────────────────────────────────
            _SectionLabel(label: 'Description (optional)', icon: Icons.notes),
            const SizedBox(height: 8),
            _DarkField(
              controller: _descController,
              hintText: 'Add more details…',
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // ── Priority ──────────────────────────────────────────────────────
            _SectionLabel(label: 'Priority', icon: Icons.flag_outlined),
            const SizedBox(height: 12),
            _PrioritySelector(
              value: _priority,
              onChanged: (p) => setState(() => _priority = p),
            ),
            const SizedBox(height: 24),

            // ── Category ──────────────────────────────────────────────────────
            _SectionLabel(label: 'Category', icon: Icons.category_outlined),
            const SizedBox(height: 12),
            _CategorySelector(
              value: _category,
              onChanged: (c) => setState(() => _category = c),
            ),
            const SizedBox(height: 24),

            // ── Due Date ──────────────────────────────────────────────────────
            _SectionLabel(label: 'Due Date', icon: Icons.calendar_month_outlined),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: _kCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF333350)),
                ),
                child: Row(
                  children: [
                    Icon(
                      _dueDate == null
                          ? Icons.calendar_today_outlined
                          : Icons.event_available_outlined,
                      color: _dueDate == null ? const Color(0xFF8888AA) : _kPrimary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _dueDate == null
                          ? 'Select due date (optional)'
                          : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                      style: TextStyle(
                        color: _dueDate == null
                            ? const Color(0xFF8888AA)
                            : Colors.white,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    if (_dueDate != null)
                      GestureDetector(
                        onTap: () => setState(() => _dueDate = null),
                        child: const Icon(Icons.close,
                            color: Color(0xFF8888AA), size: 18),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),

            // ── Save button ───────────────────────────────────────────────────
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _saveTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kPrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 6,
                ),
                icon: const Icon(Icons.add_task),
                label: const Text(
                  'Create Task',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: _kPrimary),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(
                color: Color(0xFFCCCCEE),
                fontWeight: FontWeight.w600,
                fontSize: 13)),
      ],
    );
  }
}

class _DarkField extends StatelessWidget {
  const _DarkField({
    required this.controller,
    required this.hintText,
    this.maxLines = 1,
    this.validator,
  });

  final TextEditingController controller;
  final String hintText;
  final int maxLines;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      cursorColor: _kPrimary,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Color(0xFF666680)),
        filled: true,
        fillColor: _kCard,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF333350)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF333350)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _kPrimary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _kAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _kAccent, width: 2),
        ),
      ),
    );
  }
}

class _PrioritySelector extends StatelessWidget {
  const _PrioritySelector({required this.value, required this.onChanged});
  final TaskPriority value;
  final ValueChanged<TaskPriority> onChanged;

  static const _options = [
    (TaskPriority.low, 'Low', Color(0xFF4CAF50), Icons.arrow_downward),
    (TaskPriority.medium, 'Medium', Color(0xFFFFBD2E), Icons.remove),
    (TaskPriority.high, 'High', Color(0xFFFF6584), Icons.arrow_upward),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _options.map((opt) {
        final (priority, label, color, icon) = opt;
        final selected = value == priority;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(priority),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: selected
                    ? color.withValues(alpha: 0.2)
                    : _kCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? color : const Color(0xFF333350),
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(icon, color: selected ? color : const Color(0xFF8888AA), size: 20),
                  const SizedBox(height: 4),
                  Text(label,
                      style: TextStyle(
                          color: selected ? color : const Color(0xFF8888AA),
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 12)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _CategorySelector extends StatelessWidget {
  const _CategorySelector({required this.value, required this.onChanged});
  final TaskCategory value;
  final ValueChanged<TaskCategory> onChanged;

  static const _options = [
    (TaskCategory.general, 'General', Color(0xFF8888AA), Icons.label_outline),
    (TaskCategory.work, 'Work', Color(0xFF29B6F6), Icons.work_outline),
    (TaskCategory.personal, 'Personal', Color(0xFFAB47BC), Icons.person_outline),
    (TaskCategory.shopping, 'Shopping', Color(0xFF66BB6A), Icons.shopping_cart_outlined),
    (TaskCategory.health, 'Health', Color(0xFFEF5350), Icons.favorite_outline),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _options.map((opt) {
        final (category, label, color, icon) = opt;
        final selected = value == category;
        return GestureDetector(
          onTap: () => onChanged(category),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.2) : _kCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? color : const Color(0xFF333350),
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: selected ? color : const Color(0xFF8888AA)),
                const SizedBox(width: 6),
                Text(label,
                    style: TextStyle(
                        color: selected ? color : const Color(0xFF8888AA),
                        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 13)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
