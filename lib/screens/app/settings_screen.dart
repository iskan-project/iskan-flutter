import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/widgets/logout_dialog.dart';
import 'package:iskan_project/widgets/responsive_layout.dart';
import 'package:iskan_project/widgets/state_views.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsStatus = true;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ResponsiveContainer.reading(
        child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (user != null) ...[
            Card(
              elevation: 0.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppBrand.greenLight,
                  child: Icon(Icons.person_outline, color: AppBrand.green),
                ),
                title: Text(
                  user.fullName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(user.email),
              ),
            ),
            const SizedBox(height: 12),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: AppBrand.green,
            value: _notificationsStatus,
            onChanged: (bool value) {
              setState(() => _notificationsStatus = value);
            },
            title: const Text('الإشعارات'),
            subtitle: const Text('تفعيل إشعارات التطبيق'),
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.help_outline, color: AppBrand.green),
            title: const Text('الأسئلة الشائعة'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.pushNamed(context, '/faqs_screen'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline, color: AppBrand.green),
            title: const Text('حول تطبيق إسكان'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.pushNamed(context, '/app_info_screen'),
          ),
          const Divider(height: 32),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            onTap: () => showLogoutConfirmDialog(context),
          ),
        ],
      ),
      ),
    );
  }
}
