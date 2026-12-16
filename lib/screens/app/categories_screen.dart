import 'package:flutter/material.dart';

import '../../widgets/store_app_bar.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          leading: Icon(Icons.category),
          title: Text('Categyry name'),
          subtitle: Text('Category Sub Title'),
        ),
        ListTile(
          leading: Icon(Icons.category),
          title: Text('Categyry name'),
          subtitle: Text('Category Sub Title'),
        ),
        ListTile(
          leading: Icon(Icons.category),
          title: Text('Categyry name'),
          subtitle: Text('Category Sub Title'),
        ),
      ],
    );
  }
}

