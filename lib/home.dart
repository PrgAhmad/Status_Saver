import "package:flutter/material.dart";
import 'package:status_saver/grid_view/image_grid_view.dart';
import 'package:status_saver/custom_things/styling_constants.dart';
import 'package:status_saver/grid_view/saved_grid_view.dart';
import 'package:status_saver/grid_view/video_grid_view.dart';

class MyHome extends StatefulWidget {
  List videosThumbList;
  List videosList;
  List imagesList;
  MyHome(
      {required this.imagesList,
      required this.videosList,
      required this.videosThumbList});
  _MyHomeState createState() => _MyHomeState();
}

class _MyHomeState extends State<MyHome> {
  int tabIdx = 0;
  Key key = UniqueKey();
  void refresh(){
    setState(() {
      key = UniqueKey();
    });
  }
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: MyColor.bgColor,
        key: key,
        appBar: AppBar(
          surfaceTintColor: Colors.transparent,
          title: Text(
            "Status Saver",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(onPressed: (){
              setState(() {
                key = UniqueKey();
              });
            }, icon: Icon(Icons.refresh, color: Colors.white,))
          ],
        ),
        body: tabIdx == 0
            ? ImagesGridView(
                imagesList: widget.imagesList,
                canSave: true,
                refresh: refresh,
              )
            : tabIdx == 1
                ? VideosGridView(
                    videosThumbList: widget.videosThumbList,
                    videosList: widget.videosList,
                    canSave: true,
                    refresh: refresh,
                  )
                : SavedGridView(refresh: refresh,),
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStatePropertyAll(TextStyle(
                color: MyColor.textColor,
                fontSize: 13,
                fontWeight: FontWeight.bold)),
          ),
          child: NavigationBar(
            destinations: [
              NavigationDestination(
                  icon: Icon(Icons.photo,
                      color: tabIdx == 0 ? MyColor.bgColor : MyColor.textColor),
                  label: "Photos"),
              NavigationDestination(
                  icon: Icon(Icons.video_collection,
                      color: tabIdx == 1 ? MyColor.bgColor : MyColor.textColor),
                  label: "Videos"),
              NavigationDestination(
                  icon: Icon(Icons.save,
                      color: tabIdx == 2 ? MyColor.bgColor : MyColor.textColor),
                  label: "Saved")
            ],
            selectedIndex: tabIdx,
            onDestinationSelected: (idx) {
              setState(() {
                tabIdx = idx;
              });
            },
            backgroundColor: MyColor.appBarBgColor,
            indicatorColor: MyColor.buttonColor,
          ),
        ));
  }
}
