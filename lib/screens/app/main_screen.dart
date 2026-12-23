import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/models/bn_screen.dart';
import 'package:iskan_project/screens/app/admin_review_screen.dart';
import 'package:iskan_project/screens/app/favorites_screen.dart';
import 'package:iskan_project/screens/app/home_screen.dart';
import 'package:iskan_project/screens/app/inquiries_screen.dart';
import 'package:iskan_project/screens/app/owner_listings_screen.dart';
import 'package:iskan_project/screens/app/profile_screen.dart';
import 'package:iskan_project/widgets/logout_dialog.dart';
import 'package:iskan_project/widgets/state_views.dart';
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

  List<BottomNavigationBarItem> _buildNavItems({
    required bool isOwner,
    required bool isAdmin,
  }) {
    if (isAdmin) {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'العقارات',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.admin_panel_settings_outlined),
          activeIcon: Icon(Icons.admin_panel_settings),
          label: 'المراجعة',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite_border),
          activeIcon: Icon(Icons.favorite),
          label: 'المفضلة',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'حسابي',
        ),
      ];
    }
    if (isOwner) {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'العقارات',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.real_estate_agent_outlined),
          activeIcon: Icon(Icons.real_estate_agent),
          label: 'إعلاناتي',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.question_answer_outlined),
          activeIcon: Icon(Icons.question_answer),
          label: 'الاستفسارات',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'حسابي',
        ),
      ];
    }
    return const [
      BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        activeIcon: Icon(Icons.home),
        label: 'العقارات',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.favorite_border),
        activeIcon: Icon(Icons.favorite),
        label: 'المفضلة',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.question_answer_outlined),
        activeIcon: Icon(Icons.question_answer),
        label: 'الاستفسارات',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        activeIcon: Icon(Icons.person),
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
    final navItems = _buildNavItems(isOwner: isOwner, isAdmin: isAdmin);
    final safeIndex = _selectedIndex >= tabs.length ? 0 : _selectedIndex;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: StoreAppBar(title: tabs[safeIndex].title),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppBrand.green,
                      Color(0xFF4CAF50),
                    ],
                  ),
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    (user?.fullName.isNotEmpty == true)
                        ? user!.fullName.characters.first
                        : 'إ',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppBrand.green,
                    ),
                  ),
                ),
                accountName: Text(user?.fullName ?? 'مستخدم إسكان'),
                accountEmail: Text(user?.email ?? ''),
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
        ),
        body: tabs[safeIndex].widget,
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppBrand.green,
          unselectedItemColor: Colors.grey.shade600,
          onTap: (int value) => setState(() => _selectedIndex = value),
          currentIndex: safeIndex,
          items: navItems,
        ),
      ),
    );
  }
}
