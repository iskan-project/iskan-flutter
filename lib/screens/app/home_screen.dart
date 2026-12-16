import 'package:flutter/material.dart';
import 'package:iskan_project/screens/app/categories_screen.dart';

import '../../widgets/store_app_bar.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal:20 ),
      children: [
        Text('createState',
            style:TextStyle(fontSize:20,fontWeight: FontWeight.bold,color: Colors.blue )),
        SizedBox(
          height: 10,
        ),
        ListView(
          physics: NeverScrollableScrollPhysics(),//هد يعمل على تعطيل السكرول لكي يسهل سكرل من السكرل الرايسي
          shrinkWrap: true,//جعال العنصر يتمد على طوال اطوال العناصر فقط
          children:[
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
        ),
        Text('createState',
            style:TextStyle(fontSize:20,fontWeight: FontWeight.bold,color: Colors.blue )),
        SizedBox(
          height: 10,
        ),
        ListView(
          physics: NeverScrollableScrollPhysics(),//هد يعمل على تعطيل السكرول لكي يسهل سكرل من السكرل الرايسي
          shrinkWrap: true,//جعال العنصر يتمد على طوال اطوال العناصر فقط
          children:[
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
        ),
        Text('createState',
            style:TextStyle(fontSize:20,fontWeight: FontWeight.bold,color: Colors.blue )),
        SizedBox(
          height: 10,
        ),
        ListView(
          physics: NeverScrollableScrollPhysics(),//هد يعمل على تعطيل السكرول لكي يسهل سكرل من السكرل الرايسي
          shrinkWrap: true,//جعال العنصر يتمد على طوال اطوال العناصر فقط
          children:[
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
        ),
        Text('createState',
            style:TextStyle(fontSize:20,fontWeight: FontWeight.bold,color: Colors.blue )),
        SizedBox(
          height: 10,
        ),
        ListView(
          physics: NeverScrollableScrollPhysics(),//هد يعمل على تعطيل السكرول لكي يسهل سكرل من السكرل الرايسي
          shrinkWrap: true,//جعال العنصر يتمد على طوال اطوال العناصر فقط
          children:[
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
        ),
        Text('createState',
            style:TextStyle(fontSize:20,fontWeight: FontWeight.bold,color: Colors.blue )),
        SizedBox(
          height: 10,
        ),
        ListView(
          physics: NeverScrollableScrollPhysics(),//هد يعمل على تعطيل السكرول لكي يسهل سكرل من السكرل الرايسي
          shrinkWrap: true,//جعال العنصر يتمد على طوال اطوال العناصر فقط
          children:[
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
        ),

      ],
    );


  }
}
