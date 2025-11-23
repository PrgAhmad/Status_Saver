import 'package:flutter/material.dart';

class MyColor {
  static Color textColor = Color(0xffE9EDEF);
  static Color bgColor = Color(0xff111B21);
  static Color appBarBgColor = Color(0xff111B21);
  static Color buttonColor = Color(0xff25D366);
}

Widget MyText(String text,
    {Color? color, double? fontSize, FontWeight? fontWeight}) {
  return Text(
    text,
    style: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        ),
  );
}

Widget MyContainer(
    {Widget? child,
    Color? color,
    double? height,
    double? width,
    double? borderRadius}) {
  return Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
        color: color, borderRadius: BorderRadius.circular(borderRadius!)),
    child: child,
  );
}

Widget MyButton({String? text, IconData? icon, Function()? onTap, Color? color}) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Ink(
        height: 40,
        width: 110,
        decoration: BoxDecoration(
            color: color ?? MyColor.buttonColor, borderRadius: BorderRadius.circular(25)),
        child: Align(
          alignment: Alignment.center,
          child: Row(
            spacing: 10,
            mainAxisSize: MainAxisSize.min,
            children: [
              MyText(text!,
                  color: MyColor.bgColor, fontSize: 15, fontWeight: FontWeight.w700),
              Icon(
                icon,
                color: MyColor.bgColor,
                size: 20,
                weight: 30,
              )
            ],
          ),
        ),
      ),
    ),
  );
}

Widget MyCornorButton({Color? color, IconData? icon, Function()? onTap}){
  return Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(20),
          topLeft: Radius.circular(20)),
      onTap: onTap,
      child: Ink(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(20),
                topLeft: Radius.circular(20))),
        child: Icon(
          icon,
          color: MyColor.bgColor,
          size: 20,
        ),
      ),
    ),
  );
}

Widget Select({String? text, IconData? icon, Function()? onTap, bool? tabState}){
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(30),
    child: Ink(
      height: 30,
      padding: EdgeInsets.symmetric(horizontal: 10),
      // alignment: Alignment.center,
      decoration: BoxDecoration(
        color:
        tabState! ? MyColor.buttonColor : MyColor.bgColor,
        border: Border.all(
            color: tabState!
                ? MyColor.bgColor
                : MyColor.buttonColor,
            width: 1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        spacing: 6,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20,
            color:
            tabState! ? MyColor.bgColor : MyColor.buttonColor,
          ),
          MyText("$text", fontWeight: FontWeight.w700, color:
          tabState! ? MyColor.bgColor : MyColor.buttonColor,)
        ],
      ),
    ),
  );
}

SnackBar MySnackBar(String text, Color color){
  return SnackBar(
    content: Center(child: MyText(text, color: color),),
    duration: Duration(milliseconds: 300),
    backgroundColor: MyColor.bgColor.withAlpha(220),
    behavior: SnackBarBehavior.floating,
    padding: EdgeInsets.all(5),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30)
    ),
    margin: EdgeInsets.symmetric(vertical: 10,horizontal: 75),
  );
}