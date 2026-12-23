import 'package:flutter/material.dart';

import '../widgets/out_boarding_contend.dart';
import '../widgets/page_view_indicator.dart';
class OutBordingScreen extends StatefulWidget {


  @override
  State<OutBordingScreen> createState() => _OutBordingScreenState();
}

class _OutBordingScreenState extends State<OutBordingScreen> {
  @override
  int _count=0;
  late PageController _pageController;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _pageController =PageController(initialPage: 0);
  }
  @override
  void dispose() {
    // ✅ تحرير PageController
    _pageController.dispose();
    super.dispose();
  }



  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
            Visibility(
              visible: _count!=2,
              replacement: Container(
                  margin: EdgeInsetsDirectional.only(top: 32,start: 300),
                  child: TextButton.icon(onPressed: (){
                    Navigator.pushReplacementNamed(context, '/login_scree');
                  },label: Text("Start Now"),),
              ),
              //للحفاض على نفس مكان العنصر عند اخفائه لكي يبق تسيق كما هو
              // maintainAnimation: true,//لعمل انميشن عند ضهور
              // maintainSize: true,//ترك المساحة
              // maintainState: true,
              child: Container(
                margin: EdgeInsetsDirectional.only(top: 32,start: 320),
                child: TextButton.icon(onPressed: (){
                  _pageController.animateToPage(2, duration: Duration(seconds: 1), curve: Curves.decelerate);
                },label: Text("skaip"),),

              ),
            ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged:(int value){
                //onPageChanged تسخدام هد الدالة المعرف رقم الواجهة واذا كان حدت تغير
              setState(() {
                _count =value;
              });

              },
              scrollDirection: Axis.horizontal, // يقوم بتحكم بي الفيو عرض تمرير الى اسفل متل تك توك او جانب
              children: [
                OutBoardingContent(
                  titel: 'Page 1',
                  body:
                  'Lorem Ipsum is simply dummy text of  has been the industry\'s standard dummy text ever since 1966, when designers at Letraset and James Mosley, the librarian at St Bride Printing Library in London,It has survived not only many decades, but also the leap into electronic typesetting, remaining essentially unchanged. It was popularised thanks to these sheets and more recently with desktop publishing software like Aldus PageMaker and Microsoft Word including versions of Lorem Ipsum.',
                ),
                OutBoardingContent(
                  titel: 'Page 2',
                  body:
                  'Lorem Ipsum is simply dummy text of  has been the industry\'s standard dummy text ever since 1966, when designers at Letraset and James Mosley, the librarian at St Bride Printing Library in London,It has survived not only many decades, but also the leap into electronic typesetting, remaining essentially unchanged. It was popularised thanks to these sheets and more recently with desktop publishing software like Aldus PageMaker and Microsoft Word including versions of Lorem Ipsum.',
                ),
                OutBoardingContent(
                  titel: 'Page 3',
                  body:
                  'Lorem Ipsum is simply dummy text of  has been the industry\'s standard dummy text ever since 1966, when designers at Letraset and James Mosley, the librarian at St Bride Printing Library in London,It has survived not only many decades, but also the leap into electronic typesetting, remaining essentially unchanged. It was popularised thanks to these sheets and more recently with desktop publishing software like Aldus PageMaker and Microsoft Word including versions of Lorem Ipsum.',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                PageViewIndicator(margnEnd: 10,selected:_count==0,),
                PageViewIndicator(margnEnd: 10,selected:_count==1),
                PageViewIndicator(margnEnd: 10,selected:_count==2),
              ],

            ),
          ),
          Container(
            margin: EdgeInsetsDirectional.only(bottom:30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(onPressed: (){
                  _pageController.previousPage(duration: Duration(milliseconds:500), curve: Curves.decelerate);

                },label: Text(''), icon: Icon(Icons.arrow_back,color: _count==0?Colors.black26:Colors.blue,)),
                TextButton.icon(onPressed: (){
                  _pageController.nextPage(duration:Duration(milliseconds:500 ), curve: Curves.decelerate);
                },label: Text(''), icon: Icon(Icons.arrow_forward,color: _count==2?Colors.black26:Colors.blueAccent,)),

              ],
            ),
          ),

          Visibility(
            visible: _count==2,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Container(
             margin: EdgeInsets.symmetric(horizontal: 30,vertical: 30),
              child: TextButton.icon(onPressed: (){
                Navigator.pushReplacementNamed(context, '/login_screen');
              },label: Text("Start Now"),style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                  backgroundColor: Colors.blue,


              ),),
            ),
          )
        ],
      ),
    );


  }
}


