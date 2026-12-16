import 'package:flutter/material.dart';
import 'package:iskan_project/models/address.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

bool _notificationsStatus = false;
String _selectGender = 'F';

class _SettingsScreenState extends State<SettingsScreen> {
  List<Address> _address = <Address>[
    Address(name: 'Gaza', status: false),
    Address(name: 'Rafah', status: false),
    Address(name: 'Nosyrat', status: false),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _notificationsStatus,
          onChanged: (bool value) {
            setState(() {
              _notificationsStatus = value;
            });
          },
          title: Text('Notifications'),
          subtitle: Text('Receive Notifications'),
        ),
        SizedBox(height: 10),
        Text(
          "Gender",
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 26),
        ),
        RadioListTile<String>(
          value: 'F',
          title: Text('Female'),
          groupValue: _selectGender,

          onChanged: (String? value) {
            if (value != null)
              setState(() {
                _selectGender = value;
              });
          },
        ),

        RadioListTile<String>(
          value: 'M',
          title: Text('Mael'),
          groupValue: _selectGender,
          onChanged: (String? value) {
            if (value != null)
              setState(() {
                _selectGender = value;
              });
          },
        ),
        SizedBox(height: 10),
        Text(
          "Gender",
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 26),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: _address.length,
          itemBuilder: (context, index) {
            return CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_address[index].name),
              value: _address[index].status,
              onChanged: (bool? value) {
                if (bool != null) {
                  setState(() {
                    _address[index].status = value!;
                  });
                }
              },
            );
          },
        ),
        Wrap(
          runSpacing: 8,
          spacing: 10,
          children: [
            Chip(
              elevation: 3,                    // ظل خفيف
              avatar: Icon(                    // أيقونة على اليسار
                Icons.colorize,
                color: Colors.blue,
                size: 20,
              ),
              backgroundColor: Colors.white,   // خلفية بيضاء
              label: Text('Red'),              // النص الرئيسي
              deleteIcon: Icon(Icons.close, size: 20),  // أيقونة الحذف (X)
              deleteIconColor: Colors.red,     // لون أيقونة الحذف
              onDeleted: () {},                // عند الضغط على X
              deleteButtonTooltipMessage: 'Delete Color',  // تلميح
              side: BorderSide(width: 0.5, color: Colors.blue),  // حدود
              shape: RoundedRectangleBorder(   // شكل الحواف
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            Chip(
              elevation: 3,                    // ظل خفيف
              avatar: Icon(                    // أيقونة على اليسار
                Icons.colorize,
                color: Colors.blue,
                size: 20,
              ),
              backgroundColor: Colors.white,   // خلفية بيضاء
              label: Text('Red'),              // النص الرئيسي
              deleteIcon: Icon(Icons.close, size: 20),  // أيقونة الحذف (X)
              deleteIconColor: Colors.red,     // لون أيقونة الحذف
              onDeleted: () {},                // عند الضغط على X
              deleteButtonTooltipMessage: 'Delete Color',  // تلميح
              side: BorderSide(width: 0.5, color: Colors.blue),  // حدود
              shape: RoundedRectangleBorder(   // شكل الحواف
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            Chip(
              elevation: 3,                    // ظل خفيف
              avatar: Icon(                    // أيقونة على اليسار
                Icons.colorize,
                color: Colors.blue,
                size: 20,
              ),
              backgroundColor: Colors.white,   // خلفية بيضاء
              label: Text('Red'),              // النص الرئيسي
              deleteIcon: Icon(Icons.close, size: 20),  // أيقونة الحذف (X)
              deleteIconColor: Colors.red,     // لون أيقونة الحذف
              onDeleted: () {},                // عند الضغط على X
              deleteButtonTooltipMessage: 'Delete Color',  // تلميح
              side: BorderSide(width: 0.5, color: Colors.blue),  // حدود
              shape: RoundedRectangleBorder(   // شكل الحواف
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            Chip(
              elevation: 3,                    // ظل خفيف
              avatar: Icon(                    // أيقونة على اليسار
                Icons.colorize,
                color: Colors.blue,
                size: 20,
              ),
              backgroundColor: Colors.white,   // خلفية بيضاء
              label: Text('Red'),              // النص الرئيسي
              deleteIcon: Icon(Icons.close, size: 20),  // أيقونة الحذف (X)
              deleteIconColor: Colors.red,     // لون أيقونة الحذف
              onDeleted: () {},                // عند الضغط على X
              deleteButtonTooltipMessage: 'Delete Color',  // تلميح
              side: BorderSide(width: 0.5, color: Colors.blue),  // حدود
              shape: RoundedRectangleBorder(   // شكل الحواف
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            Chip(
              elevation: 3,                    // ظل خفيف
              avatar: Icon(                    // أيقونة على اليسار
                Icons.colorize,
                color: Colors.blue,
                size: 20,
              ),
              backgroundColor: Colors.white,   // خلفية بيضاء
              label: Text('Red'),              // النص الرئيسي
              deleteIcon: Icon(Icons.close, size: 20),  // أيقونة الحذف (X)
              deleteIconColor: Colors.red,     // لون أيقونة الحذف
              onDeleted: () {},                // عند الضغط على X
              deleteButtonTooltipMessage: 'Delete Color',  // تلميح
              side: BorderSide(width: 0.5, color: Colors.blue),  // حدود
              shape: RoundedRectangleBorder(   // شكل الحواف
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            Chip(
              elevation: 3,                    // ظل خفيف
              avatar: Icon(                    // أيقونة على اليسار
                Icons.colorize,
                color: Colors.blue,
                size: 20,
              ),
              backgroundColor: Colors.white,   // خلفية بيضاء
              label: Text('Red'),              // النص الرئيسي
              deleteIcon: Icon(Icons.close, size: 20),  // أيقونة الحذف (X)
              deleteIconColor: Colors.red,     // لون أيقونة الحذف
              onDeleted: () {},                // عند الضغط على X
              deleteButtonTooltipMessage: 'Delete Color',  // تلميح
              side: BorderSide(width: 0.5, color: Colors.blue),  // حدود
              shape: RoundedRectangleBorder(   // شكل الحواف
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
