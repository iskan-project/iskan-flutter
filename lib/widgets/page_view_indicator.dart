import 'package:flutter/material.dart';
class PageViewIndicator extends StatelessWidget {
  final double margnEnd;
  final bool selected ;

  PageViewIndicator({
    this.margnEnd = 0,
    required this.selected ,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsetsDirectional.only(end:margnEnd),

      width: 10,
      height: 10,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ?  Colors.blue : Colors.black26
      ),
    );
  }
}
