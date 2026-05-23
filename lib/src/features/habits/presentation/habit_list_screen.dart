import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:daily_habit_tracker/src/features/auth/application/auth_provider.dart';
import 'package:daily_habit_tracker/src/features/habits/application/habit_provider.dart';
import 'package:daily_habit_tracker/src/shared/widgets/habit_card.dart';

class HabitListScreen extends ConsumerStatefulWidget {
  const HabitListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HabitListScreen> createState() => _HabitListScreenState();
}

class _HabitListScreenState extends ConsumerState<HabitListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showArchived = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_initialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final authState = ref.read(authProvider);
        if (authState.user != null) {
          ref.read(habitProvider.notifier).fetchHabits(authState.user!.id);
        }
      });

      _initialized = true;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final habitState = ref.watch(habitProvider);
    final theme = Theme.of(context);

    if (authState.user == null) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: theme.primaryColor),
        ),
      );
    }

    final activeHabits = habitState.activeHabits;
    final archivedHabits = habitState.archivedHabits;

    final sourceHabits = _showArchived ? archivedHabits : activeHabits;

    final displayedHabits = _searchQuery.isEmpty
        ? sourceHabits
        : sourceHabits.where((habit) {
            final q = _searchQuery.toLowerCase();
            return habit.title.toLowerCase().contains(q) ||
                habit.description.toLowerCase().contains(q) ||
                habit.tags.any((tag) => tag.toLowerCase().contains(q));
          }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('جميع العادات'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
          tooltip: 'عودة',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/add_habit'),
            tooltip: 'إضافة عادة',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'بحث عن عادة...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: FilterChip(
                    label: const Text('النشطة'),
                    selected: !_showArchived,
                    onSelected: (_) {
                      setState(() => _showArchived = false);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilterChip(
                    label: const Text('المحفوظة'),
                    selected: _showArchived,
                    onSelected: (_) {
                      setState(() => _showArchived = true);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: habitState.isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: theme.primaryColor,
                    ),
                  )
                : displayedHabits.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _searchQuery.isNotEmpty
                                  ? Icons.search_off
                                  : Icons.track_changes,
                              size: 80,
                              color: theme.hintColor,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'لا توجد نتائج بحث'
                                  : 'لا توجد عادات',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (_searchQuery.isEmpty)
                              ElevatedButton(
                                onPressed: () => context.push('/add_habit'),
                                child: const Text('إضافة عادة'),
                              ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: displayedHabits.length,
                        itemBuilder: (context, index) {
                          final habit = displayedHabits[index];
                          return Column(
                            children: [
                              HabitCard(
                                habit: habit,
                                onTap: () {
                                  context.push(
                                    '/habit_detail',
                                    extra: habit,
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add_habit'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
