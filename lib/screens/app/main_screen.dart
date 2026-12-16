import 'package:flutter/material.dart';
import 'package:iskan_project/models/bn_screen.dart';
import 'package:iskan_project/screens/app/categories_screen.dart';
import 'package:iskan_project/screens/app/home_screen.dart';
import 'package:iskan_project/screens/app/profile_screen.dart';
import 'package:iskan_project/screens/app/settings_screen.dart';

import '../../widgets/store_app_bar.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

 final List<BnScreen> _bnScreen = <BnScreen>[
   //ملاحضة مهمة ترتيب مهم بين الازرار و اليقون
   const BnScreen(widget: HomeScreen(), title: 'home'),
   const BnScreen(widget: CategoriesScreen(), title: 'CategoriesScreen'),
   const BnScreen(widget: ProfileScreen(), title: 'ProfileScreen'),
   const BnScreen(widget: SettingsScreen(), title: 'Setting'),

  //  const لأنشاء الواجه مر واحد
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: StoreAppBar(title: _bnScreen[_selectedIndex].title),
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                  gradient: LinearGradient(colors:[
                    Colors.blue.shade700,
                    Colors.blue.shade100,
                  ]

                  )
              ),
              currentAccountPicture: CircleAvatar(backgroundColor: Colors.white,),
              accountName: Text("Flutter"),
              accountEmail: Text("dvdf23e3ioe3dw"),
              otherAccountsPictures: [
                CircleAvatar(backgroundColor: Colors.white,),
                CircleAvatar(backgroundColor: Colors.white,),
                CircleAvatar(backgroundColor: Colors.white,),
              ],




            ),
            ListTile(
              leading: Icon(Icons.info),                    // أيقونة على اليسار
              title: Text('FAQs'),                          // النص الرئيسي
              trailing: Icon(Icons.arrow_forward_ios, size: 18),  // أيقونة على اليمين
              onTap: () {
                Navigator.pop(context);                     // عند الضغط: رجوع
                Navigator.pushNamed(context, '/faqs_screen');
              },
            ),
            ListTile(
              leading: Icon(Icons.info),                    // أيقونة على اليسار
              title: Text('INFO'),                          // النص الرئيسي
              trailing: Icon(Icons.arrow_forward_ios, size: 18),  // أيقونة على اليمين
              onTap: () {
                Navigator.pop(context);                     // عند الضغط: رجوع
                Navigator.pushNamed(context, '/app_info_screen');
              },
            ),

            ListTile(
              leading: Icon(Icons.logout),                    // أيقونة على اليسار
              title: Text('Log out'),                          // النص الرئيسي
              trailing: Icon(Icons.outbond_outlined, size: 18),  // أيقونة على اليمين
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context,'/login_scree');                     // عند الضغط: رجوع
              },
            ),
          ],
        ),
      ),
      body: _bnScreen[_selectedIndex].widget,
      bottomNavigationBar: BottomNavigationBar(
        fixedColor: Colors.blue,
        unselectedItemColor: Colors.black,

        onTap: (int value) {
          setState(() {
            _selectedIndex = value;
          });
        },
        currentIndex: _selectedIndex,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'category',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pages),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'settings',
          ),

        ],
      ),
    );
  }
}
