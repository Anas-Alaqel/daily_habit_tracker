import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:daily_habit_tracker/src/features/auth/application/auth_provider.dart';
import 'package:daily_habit_tracker/src/features/habits/application/habit_provider.dart';
import 'package:daily_habit_tracker/src/shared/widgets/habit_card.dart';
import 'package:daily_habit_tracker/src/shared/widgets/progress_chart.dart';
import 'package:daily_habit_tracker/src/shared/widgets/streak_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _hasFetchedHabits = false; // لمنع الاستدعاء المتكرر

  @override
  void initState() {
    super.initState();

    // استدعاء fetchHabits بعد انتهاء البناء
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = ref.read(authProvider);
      if (authState.isAuthenticated &&
          authState.user != null &&
          !_hasFetchedHabits) {
        _hasFetchedHabits = true;
        ref.read(habitProvider.notifier).fetchHabits(authState.user!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final habitState = ref.watch(habitProvider);
    final habitNotifier = ref.read(habitProvider.notifier);
    final theme = Theme.of(context);

    if (authState.user == null) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: theme.primaryColor),
        ),
      );
    }

    final todayHabits = habitNotifier.getTodayHabits();
    final completedHabits = habitNotifier.getCompletedHabits();
    final overallProgress = habitNotifier.getOverallProgress();
    final totalStreak = habitNotifier.getTotalStreakDays();
    return Scaffold(
      appBar: AppBar(
        title: const Text('متعقب العادات اليومية'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () => context.push('/statistics'),
            tooltip: 'الإحصائيات',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
            tooltip: 'الإعدادات',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (authState.user != null) {
            await ref
                .read(habitProvider.notifier)
                .fetchHabits(authState.user!.id);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مرحباً بك، ${authState.user!.name}!',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'استمر في بناء عاداتك الجيدة!',
                        style: TextStyle(color: theme.hintColor),
                      ),
                      const SizedBox(height: 16),
                      StreakWidget(
                        currentStreak: totalStreak,
                        totalHabits: habitNotifier.getActiveHabits().length,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Progress Section
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'التقدم العام',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${(overallProgress * 100).toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: theme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ProgressChart(progress: overallProgress),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Today's Habits
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "عادات اليوم",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/habits'),
                    child: const Text('عرض الكل'),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (habitState.isLoading)
                Center(
                  child: CircularProgressIndicator(
                    color: theme.primaryColor,
                  ),
                )
              else if (todayHabits.isEmpty && completedHabits.isEmpty)
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.celebration,
                          size: 50,
                          color: Colors.green,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'لا توجد عادات لليوم!',
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'أضف بعض العادات للبدء',
                          style: TextStyle(color: theme.hintColor),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => context.push('/add_habit'),
                          child: const Text('إضافة عادة جديدة'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    if (completedHabits.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'المكتملة اليوم',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...completedHabits.take(3).map(
                                (habit) => Column(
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
                                    const SizedBox(height: 10),
                                  ],
                                ),
                              ),
                        ],
                      ),
                    if (todayHabits.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (completedHabits.isNotEmpty)
                            const SizedBox(height: 20),
                          Text(
                            'لإكمالها',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: theme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...todayHabits.take(3).map(
                                (habit) => Column(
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
                                    const SizedBox(height: 10),
                                  ],
                                ),
                              ),
                        ],
                      ),
                    if (todayHabits.length > 3 || completedHabits.length > 3)
                      Center(
                        child: TextButton(
                          onPressed: () => context.push('/habits'),
                          child: const Text('عرض جميع العادات'),
                        ),
                      ),
                  ],
                ),

              if (habitState.error != null)
                Container(
                  margin: const EdgeInsets.only(top: 20),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          habitState.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () =>
                            ref.read(habitProvider.notifier).clearError(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add_habit'),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'العادات',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'الملف الشخصي',
          ),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/home');
              break;
            case 1:
              context.go('/habits');
              break;
            case 2:
              context.go('/profile');
              break;
          }
        },
      ),
    );
  }
}
