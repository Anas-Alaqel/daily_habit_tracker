import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:daily_habit_tracker/src/features/auth/application/auth_provider.dart';
import 'package:daily_habit_tracker/src/features/habits/application/habit_provider.dart';
import 'package:daily_habit_tracker/src/core/theme/theme_provider.dart';
import 'package:daily_habit_tracker/src/shared/widgets/custom_dialog.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User Info
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.primaryColor,
                child: Text(
                  authState.user?.name[0] ?? 'U',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                authState.user?.name ?? 'المستخدم',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(authState.user?.email ?? ''),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => context.push('/profile'),
            ),
          ),
          const SizedBox(height: 16),

          // Theme
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    themeState.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                  ),
                  title: const Text('الوضع'),
                  subtitle: Text(
                    themeState.theme == AppTheme.system
                        ? 'تلقائي'
                        : themeState.theme == AppTheme.dark
                            ? 'داكن'
                            : 'فاتح',
                  ),
                  trailing: DropdownButton<AppTheme>(
                    value: themeState.theme,
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(themeProvider.notifier).setTheme(value);
                      }
                    },
                    items: const [
                      DropdownMenuItem(
                        value: AppTheme.light,
                        child: Text('فاتح'),
                      ),
                      DropdownMenuItem(
                        value: AppTheme.dark,
                        child: Text('داكن'),
                      ),
                      DropdownMenuItem(
                        value: AppTheme.system,
                        child: Text('تلقائي'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('الوضع الداكن'),
                  value: themeState.isDarkMode,
                  onChanged: (value) {
                    ref.read(themeProvider.notifier).toggleTheme();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Notifications
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.notifications),
                  title: Text('الإشعارات'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('تفعيل الإشعارات'),
                  value: authState.user?.notificationsEnabled ?? true,
                  onChanged: (value) {
                    ref.read(authProvider.notifier).updatePreferences({
                      'notifications': value,
                    });
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('التذكيرات اليومية'),
                  value: authState.user?.remindersEnabled ?? true,
                  onChanged: (value) {
                    ref.read(authProvider.notifier).updatePreferences({
                      'reminders': value,
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // App Settings
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: [
                ListTile(
                  leading: Icon(Icons.language),
                  title: Text('اللغة'),
                  subtitle: Text('العربية'),
                  trailing: Icon(Icons.arrow_forward_ios),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Data Management
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.backup),
                  title: Text('إدارة البيانات'),
                ),
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text('مسح الكل'),
                  titleTextStyle: const TextStyle(color: Colors.red),
                  onTap: () {
                    _showClearDataDialog(context, ref);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // About
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: const Icon(Icons.info),
              title: const Text('عن التطبيق'),
              subtitle: const Text('الإصدار 2.0.0'),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'متعقب العادات اليومية',
                  applicationVersion: '2.0.0',
                  applicationLegalese: '© 2025 جميع الحقوق محفوظة',
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      'تطبيق لتعقب العادات اليومية يساعدك على بناء حياة أفضل من خلال عادات صحية.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 30),

          // Logout Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                _showLogoutDialog(context, ref);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'تسجيل الخروج',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    CustomDialog.confirmation(
      context: context,
      title: 'تسجيل الخروج',
      content: 'هل أنت متأكد من تسجيل الخروج؟',
      onConfirm: () async {
        try {
          await ref.read(authProvider.notifier).logout();
          if (context.mounted) context.go('/login');
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('خطأ: ${e.toString()}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      },
    );
  }

  void _showClearDataDialog(BuildContext context, WidgetRef ref) {
    CustomDialog.confirmation(
      context: context,
      title: 'مسح جميع البيانات',
      content:
          'هل أنت متأكد من مسح جميع البيانات؟ لا يمكن التراجع عن هذا الإجراء.',
      confirmText: 'مسح',
      confirmColor: Colors.red,
      onConfirm: () async {
        try {
          final authState = ref.read(authProvider);
          if (authState.user == null) return;

          await CustomDialog.loading(
            context: context,
            message: 'جاري مسح البيانات...',
          );

          await ref
              .read(habitProvider.notifier)
              .clearAllHabits(authState.user!.id);

          if (context.mounted) Navigator.pop(context);

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم مسح جميع البيانات بنجاح'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } catch (e) {
          if (context.mounted) Navigator.pop(context);

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('حدث خطأ: ${e.toString()}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      },
    );
  }
}
