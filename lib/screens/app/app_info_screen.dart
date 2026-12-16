import 'package:flutter/material.dart';
class AppInfoScreen extends StatefulWidget {
  const AppInfoScreen({super.key});

  @override
  State<AppInfoScreen> createState() => _AppInfoScreenState();
}

class _AppInfoScreenState extends State<AppInfoScreen> with SingleTickerProviderStateMixin {
  @override
  late TabController _tabController;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tabController =TabController(length: 2, vsync: this);
  }
  void dispose (){
    _tabController.dispose();
    super.dispose();
  }
   int _tabIndix =0;
  Widget build(BuildContext context) {

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20),
        children: [
          SizedBox(
            height: 70,
            child: Row(
              children: [
                Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(10),
                        side: BorderSide(
                          width: 1,
                          color: Colors.black,
                        )
                    )
                ),onPressed: (){}, child: Text('FACEBOOK',style: TextStyle(color: Colors.black),))),
                SizedBox(width: 10,),
                Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(10),
                        side: BorderSide(
                          width: 1,
                          color: Colors.black,
                        )
                    )
                ),onPressed: (){}, child: Text('FACEBOOK',style: TextStyle(color: Colors.black),))),
              ],
            ),
          ),
          Divider(
            height: 20,
            color: Colors.black12,
          ),
          TabBar(
              controller: _tabController,
              onTap: (value) {
               setState(() {
                 _tabIndix = value;
               });
              },

              tabs: [
                Tab(text: 'SIGN IN',icon: Icon(Icons.install_desktop)),
                Tab(text: 'SIGN UP',icon: Icon(Icons.ten_k_sharp)),

              ]),
          //تسخدم بدل tapBarVie
          //ومن خوصهة تقلص وتمدد حسب حجم العناصر
          IndexedStack(
            index: _tabIndix,
            children: [

              Visibility(
                visible:_tabIndix==0,
                child: Container(
                  child: Text('SIGN UP'),
                ),
              ),
              //colom توضيح حل مشكلت طول المختلف العناصر
              //بستخدام  Visibility
              Visibility(
                visible:_tabIndix==1,
                child: Column(
                  children: [
                    Container(
                      height: 100,
                      color: Colors.pink,
                    ),
                    Container(
                      height: 100,
                      color: Colors.black,
                    ),
                    Container(
                      height: 100,
                      color: Colors.pink,
                    ),
                    Container(
                      height: 100,
                      color: Colors.black,
                    ),
                    Container(
                      height: 100,
                      color: Colors.pink,
                    ),
                    Container(
                      height: 100,
                      color: Colors.black,
                    ),
                    Container(
                      height: 100,
                      color: Colors.pink,
                    ),
                    Container(
                      height: 100,
                      color: Colors.black,
                    ),
                    Container(
                      height: 100,
                      color: Colors.pink,
                    ),
                    Container(
                      height: 100,
                      color: Colors.black,
                    ),
                  ],
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}

