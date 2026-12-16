import 'package:flutter/material.dart';


class StoreAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;


  StoreAppBar({
    required this.title
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: TextStyle(color: Colors.black)),
      centerTitle: true,
      elevation: 0,
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}