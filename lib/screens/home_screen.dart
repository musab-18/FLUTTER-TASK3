import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../services/storage_service.dart';
import 'add_task_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens shared across the home screen.
// ─────────────────────────────────────────────────────────────────────────────
const _kPrimary = Color(0xFF6C63FF);
const _kAccent = Color(0xFFFF6584);
const _kBg = Color(0xFF0F0E17);
const _kSurface = Color(0xFF1A1929);
const _kCard = Color(0xFF201F30);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final StorageService _storageService = StorageService();

  List<TaskItem> _tasks = [];
  String? _username;
  bool _loading = true;

  // Filter state: 'all' | 'active' | 'done'
  String _filter = 'all';

  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          _filter = ['all', 'active', 'done'][_tabController.index];
        });
      }
    });
    _loadTasks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ─── Data helpers ──────────────────────────────────────────────────────────

  Future<void> _loadTasks() async {
    setState(() => _loading = true);
    final user = await _storageService.loadCurrentUser();
    _username = user;
    if (user == null) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }
    _tasks = await _storageService.loadTasks(user);
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _saveTasks() async {
    if (_username == null) return;
    await _storageService.saveTasks(_username!, _tasks);
  }

  List<TaskItem> get _filteredTasks {
    switch (_filter) {
      case 'active':
        return _tasks.where((t) => !t.isDone).toList();
      case 'done':
        return _tasks.where((t) => t.isDone).toList();
      default:
        return List.from(_tasks);
    }
  }

  // ─── Actions ───────────────────────────────────────────────────────────────

  Future<void> _openAddTask() async {
    final result = await Navigator.push<TaskItem>(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
    if (result == null) return;
    setState(() => _tasks.insert(0, result));
    await _saveTasks();
  }

  Future<void> _toggleTask(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    setState(() {
      _tasks[index] = _tasks[index].copyWith(isDone: !_tasks[index].isDone);
    });
    await _saveTasks();
  }

  Future<void> _deleteTask(String id) async {
    setState(() => _tasks.removeWhere((t) => t.id == id));
    await _saveTasks();
  }

  Future<void> _confirmDelete(String id, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _kCard,
        title: const Text('Delete Task',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          'Delete "$title"?',
          style: const TextStyle(color: Color(0xFFAAAAAA)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: _kPrimary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _kAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child:
                const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true) _deleteTask(id);
  }

  Future<void> _logout() async {
    await _storageService.clearCurrentUser();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final completed = _tasks.where((t) => t.isDone).length;
    final total = _tasks.length;
    final progress = total == 0 ? 0.0 : completed / total;

    return Scaffold(
      backgroundColor: _kBg,
      // ── App Bar ────────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: _kBg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_kPrimary, _kAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.task_alt, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Tasks',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                if (_username != null)
                  Text(
                    'Hi, $_username 👋',
                    style: const TextStyle(
                        color: Color(0xFF8888AA), fontSize: 11),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          // Add task button in app bar
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_kPrimary, _kAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 18),
            ),
            onPressed: _openAddTask,
            tooltip: 'Add Task',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            color: _kCard,
            onSelected: (value) {
              if (value == 'logout') _logout();
              if (value == 'clear_done') {
                setState(() => _tasks.removeWhere((t) => t.isDone));
                _saveTasks();
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 'clear_done',
                child: Row(children: [
                  Icon(Icons.cleaning_services, color: Color(0xFFAAAAAA),size: 18),
                  SizedBox(width: 8),
                  Text('Clear Completed',
                      style: TextStyle(color: Colors.white)),
                ]),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(children: [
                  Icon(Icons.logout, color: _kAccent, size: 18),
                  SizedBox(width: 8),
                  Text('Logout', style: TextStyle(color: _kAccent)),
                ]),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: _kPrimary),
            )
          : Column(
              children: [
                // ── Progress summary ─────────────────────────────────────────
                _buildSummaryCard(completed, total, progress),
                // ── Filter tabs ──────────────────────────────────────────────
                _buildTabBar(),
                // ── Task list ────────────────────────────────────────────────
                Expanded(child: _buildTaskList()),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTask,
        backgroundColor: _kPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_task),
        label: const Text('New Task', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 6,
      ),
    );
  }

  // ── Summary card ──────────────────────────────────────────────────────────

  Widget _buildSummaryCard(int completed, int total, double progress) {
    final overdue = _tasks.where((t) => t.isOverdue).length;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2D2B4E), Color(0xFF1A1929)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _kPrimary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statChip(Icons.checklist, '$total', 'Total'),
              _statChip(Icons.check_circle_outline, '$completed', 'Done'),
              _statChip(
                Icons.pending_actions,
                '${total - completed}',
                'Active',
              ),
              _statChip(
                Icons.warning_amber_rounded,
                '$overdue',
                'Overdue',
                color: overdue > 0 ? _kAccent : const Color(0xFF8888AA),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Progress',
                  style: TextStyle(color: Color(0xFF8888AA), fontSize: 12)),
              const Spacer(),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFF2D2B4E),
              valueColor: const AlwaysStoppedAnimation<Color>(_kPrimary),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String count, String label,
      {Color color = const Color(0xFF8888AA)}) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(count,
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Color(0xFF666680), fontSize: 10)),
      ],
    );
  }

  // ── Filter tab bar ────────────────────────────────────────────────────────

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: const LinearGradient(
            colors: [_kPrimary, Color(0xFF9B59B6)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: const Color(0xFF8888AA),
        labelStyle:
            const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        tabs: const [
          Tab(text: 'All'),
          Tab(text: 'Active'),
          Tab(text: 'Done'),
        ],
      ),
    );
  }

  // ── Task list ─────────────────────────────────────────────────────────────

  Widget _buildTaskList() {
    final filtered = _filteredTasks;
    if (filtered.isEmpty) {
      return _buildEmptyState();
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final task = filtered[index];
        return _TaskCard(
          task: task,
          onToggle: () => _toggleTask(task.id),
          onDelete: () => _confirmDelete(task.id, task.title),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final messages = {
      'all': ('No tasks yet', 'Tap + to add your first task!', Icons.add_task),
      'active': (
        'All caught up! 🎉',
        'No active tasks remaining.',
        Icons.celebration
      ),
      'done': (
        'Nothing completed',
        'Finish some tasks to see them here.',
        Icons.check_circle_outline
      ),
    };
    final (title, subtitle, icon) = messages[_filter]!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _kPrimary.withValues(alpha: 0.15),
                  _kAccent.withValues(alpha: 0.10),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: _kPrimary),
          ),
          const SizedBox(height: 20),
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle,
              style: const TextStyle(color: Color(0xFF8888AA), fontSize: 14)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Task Card widget
// ─────────────────────────────────────────────────────────────────────────────

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  final TaskItem task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  Color get _priorityColor {
    switch (task.priority) {
      case TaskPriority.high:
        return _kAccent;
      case TaskPriority.medium:
        return const Color(0xFFFFBD2E);
      case TaskPriority.low:
        return const Color(0xFF4CAF50);
    }
  }

  Color get _categoryColor {
    switch (task.category) {
      case TaskCategory.work:
        return const Color(0xFF29B6F6);
      case TaskCategory.personal:
        return const Color(0xFFAB47BC);
      case TaskCategory.shopping:
        return const Color(0xFF66BB6A);
      case TaskCategory.health:
        return const Color(0xFFEF5350);
      case TaskCategory.general:
        return const Color(0xFF8888AA);
    }
  }

  IconData get _categoryIcon {
    switch (task.category) {
      case TaskCategory.work:
        return Icons.work_outline;
      case TaskCategory.personal:
        return Icons.person_outline;
      case TaskCategory.shopping:
        return Icons.shopping_cart_outlined;
      case TaskCategory.health:
        return Icons.favorite_outline;
      case TaskCategory.general:
        return Icons.label_outline;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = date.difference(DateTime(now.year, now.month, now.day)).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    if (diff < 0) return '${-diff}d overdue';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: _kAccent.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_forever, color: Colors.white, size: 28),
            SizedBox(height: 4),
            Text('Delete',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(18),
          border: Border(
            left: BorderSide(
              color: _priorityColor,
              width: 4,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 8, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Checkbox ───────────────────────────────────────────────
                  GestureDetector(
                    onTap: onToggle,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: task.isDone
                            ? const LinearGradient(
                                colors: [_kPrimary, Color(0xFF9B59B6)],
                              )
                            : null,
                        border: task.isDone
                            ? null
                            : Border.all(
                                color: const Color(0xFF444466), width: 2),
                      ),
                      child: task.isDone
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 16)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // ── Content ───────────────────────────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            color: task.isDone
                                ? const Color(0xFF666680)
                                : Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            decoration: task.isDone
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: const Color(0xFF666680),
                          ),
                        ),
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            task.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Color(0xFF8888AA), fontSize: 12),
                          ),
                        ],
                        const SizedBox(height: 8),
                        // ── Tags row ─────────────────────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            _Tag(
                              icon: _categoryIcon,
                              label: task.category.label,
                              color: _categoryColor,
                            ),
                            _Tag(
                              icon: Icons.flag_outlined,
                              label: task.priority.label,
                              color: _priorityColor,
                            ),
                            if (task.dueDate != null)
                              _Tag(
                                icon: task.isOverdue
                                    ? Icons.warning_amber_rounded
                                    : Icons.calendar_today_outlined,
                                label: _formatDate(task.dueDate!),
                                color: task.isOverdue
                                    ? _kAccent
                                    : const Color(0xFF8888AA),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // ── Delete button ─────────────────────────────────────────
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        size: 20, color: Color(0xFF555570)),
                    onPressed: onDelete,
                    splashRadius: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
