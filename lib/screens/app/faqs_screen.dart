import 'package:flutter/material.dart';
import 'package:iskan_project/screens/app/tab_screens/info_screen.dart';
import 'package:iskan_project/screens/app/tab_screens/questions_screen.dart';
class FaqsScreen extends StatefulWidget {
  const FaqsScreen({super.key});

  @override
  State<FaqsScreen> createState() => _FaqsScreenState();
}

class _FaqsScreenState extends State<FaqsScreen> with SingleTickerProviderStateMixin {
  @override
  late TabController _tabController;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tabController =TabController(length: 2, vsync: this);
  }
  void dispose(){
    _tabController.dispose();
    super.dispose();
  }
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("FAQS"),
        centerTitle: true,
        bottom: TabBar(
      //  isScrollable: true,
        controller: _tabController,
        indicatorColor: Colors.pink ,
        indicatorSize: TabBarIndicatorSize.tab,


        labelColor: Colors.pink.shade900,
        unselectedLabelColor: Colors.black12,
        // indicator: BoxDecoration(
        //   borderRadius: BorderRadiusGeometry.circular(10),
        //   color: Colors.pink,
        //   border: Border.all(
        //     width: 1,
        //     color: Colors.black
        //   )
        // ),
        tabs: [
          Tab(icon: Icon(Icons.safety_check),),
          Tab(icon: Icon(Icons.sailing_outlined),),
        ]),
      ),
      body:TabBarView(
        children: [
          InfoScreen(),
          QuestionsScreen(),
        ],
        controller: _tabController,

      ),
    );
  }
}
