import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/providers/admin_listings_provider.dart';
import 'package:iskan_project/providers/favorites_provider.dart';
import 'package:iskan_project/providers/inquiries_provider.dart';
import 'package:iskan_project/providers/owner_listings_provider.dart';

Future<void> showLogoutConfirmDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من رغبتك في تسجيل الخروج من حسابك؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    ),
  );

  if (confirmed != true || !context.mounted) return;

  final auth = context.read<AuthProvider>();
  final favorites = context.read<FavoritesProvider>();
  final owner = context.read<OwnerListingsProvider>();
  final inquiries = context.read<InquiriesProvider>();
  final admin = context.read<AdminListingsProvider>();

  await auth.logout();
  favorites.reset();
  owner.reset();
  inquiries.reset();
  admin.reset();

  if (!context.mounted) return;
  Navigator.pushNamedAndRemoveUntil(
    context,
    '/login_screen',
    (route) => false,
  );
}
