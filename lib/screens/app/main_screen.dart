import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/models/bn_screen.dart';
import 'package:iskan_project/screens/app/admin_review_screen.dart';
import 'package:iskan_project/screens/app/favorites_screen.dart';
import 'package:iskan_project/screens/app/home_screen.dart';
import 'package:iskan_project/screens/app/inquiries_screen.dart';
import 'package:iskan_project/screens/app/owner_listings_screen.dart';
import 'package:iskan_project/screens/app/profile_screen.dart';
import 'package:iskan_project/widgets/logo_widget.dart';
import 'package:iskan_project/widgets/logout_dialog.dart';
import 'package:iskan_project/widgets/responsive_layout.dart';
import 'package:iskan_project/widgets/store_app_bar.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  List<BnScreen> _buildTabs({required bool isOwner, required bool isAdmin}) {
    if (isAdmin) {
      return const [
        BnScreen(widget: HomeScreen(), title: 'العقارات'),
        BnScreen(widget: AdminReviewScreen(), title: 'مراجعة الإعلانات'),
        BnScreen(widget: FavoritesScreen(), title: 'المفضلة'),
        BnScreen(widget: ProfileScreen(), title: 'حسابي'),
      ];
    }
    if (isOwner) {
      return const [
        BnScreen(widget: HomeScreen(), title: 'العقارات'),
        BnScreen(widget: OwnerListingsScreen(), title: 'إعلاناتي'),
        BnScreen(widget: InquiriesScreen(), title: 'الاستفسارات'),
        BnScreen(widget: ProfileScreen(), title: 'حسابي'),
      ];
    }
    return const [
      BnScreen(widget: HomeScreen(), title: 'العقارات'),
      BnScreen(widget: FavoritesScreen(), title: 'المفضلة'),
      BnScreen(widget: InquiriesScreen(), title: 'الاستفسارات'),
      BnScreen(widget: ProfileScreen(), title: 'حسابي'),
    ];
  }

  List<AdaptiveNavDestination> _buildDestinations({
    required bool isOwner,
    required bool isAdmin,
  }) {
    if (isAdmin) {
      return const [
        AdaptiveNavDestination(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          label: 'العقارات',
        ),
        AdaptiveNavDestination(
          icon: Icons.admin_panel_settings_outlined,
          selectedIcon: Icons.admin_panel_settings,
          label: 'المراجعة',
        ),
        AdaptiveNavDestination(
          icon: Icons.favorite_border,
          selectedIcon: Icons.favorite,
          label: 'المفضلة',
        ),
        AdaptiveNavDestination(
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          label: 'حسابي',
        ),
      ];
    }
    if (isOwner) {
      return const [
        AdaptiveNavDestination(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          label: 'العقارات',
        ),
        AdaptiveNavDestination(
          icon: Icons.real_estate_agent_outlined,
          selectedIcon: Icons.real_estate_agent,
          label: 'إعلاناتي',
        ),
        AdaptiveNavDestination(
          icon: Icons.question_answer_outlined,
          selectedIcon: Icons.question_answer,
          label: 'الاستفسارات',
        ),
        AdaptiveNavDestination(
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          label: 'حسابي',
        ),
      ];
    }
    return const [
      AdaptiveNavDestination(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        label: 'العقارات',
      ),
      AdaptiveNavDestination(
        icon: Icons.favorite_border,
        selectedIcon: Icons.favorite,
        label: 'المفضلة',
      ),
      AdaptiveNavDestination(
        icon: Icons.question_answer_outlined,
        selectedIcon: Icons.question_answer,
        label: 'الاستفسارات',
      ),
      AdaptiveNavDestination(
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        label: 'حسابي',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isOwner = user?.isOwner == true;
    final isAdmin = user?.isAdmin == true;

    final tabs = _buildTabs(isOwner: isOwner, isAdmin: isAdmin);
    final destinations = _buildDestinations(isOwner: isOwner, isAdmin: isAdmin);
    final safeIndex = _selectedIndex >= tabs.length ? 0 : _selectedIndex;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AdaptiveScaffold(
        appBar: StoreAppBar(title: tabs[safeIndex].title),
        drawer: _buildDrawer(context, user?.fullName, user?.email, isOwner),
        destinations: destinations,
        selectedIndex: safeIndex,
        onDestinationSelected: (int value) =>
            setState(() => _selectedIndex = value),
        railLeading: const Padding(
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: AppLogo(fontSize: 20, iconSize: 28, showArabic: true),
        ),
        body: tabs[safeIndex].widget,
      ),
    );
  }

  Drawer _buildDrawer(
    BuildContext context,
    String? fullName,
    String? email,
    bool isOwner,
  ) {
    final initial = (fullName?.isNotEmpty == true)
        ? fullName!.characters.first
        : 'إ';

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  Color(0xFF22C55E),
                ],
              ),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
            accountName: Text(fullName ?? 'مستخدم إسكان'),
            accountEmail: Text(email ?? ''),
          ),
          if (isOwner)
            ListTile(
              leading: const Icon(Icons.favorite_border),
              title: const Text('المفضلة'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Directionality(
                      textDirection: TextDirection.rtl,
                      child: Scaffold(
                        appBar: AppBar(
                          title: const Text('المفضلة'),
                          centerTitle: true,
                        ),
                        body: const FavoritesScreen(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('الأسئلة الشائعة'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/faqs_screen');
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('عن التطبيق'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/app_info_screen');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              Navigator.pop(context);
              showLogoutConfirmDialog(context);
            },
          ),
        ],
      ),
    );
  }
}
