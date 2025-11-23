import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:status_saver/custom_things/styling_constants.dart';
import 'package:status_saver/grid_view/image_grid_view.dart';
import 'package:status_saver/grid_view/video_grid_view.dart';

class SavedGridView extends StatefulWidget {
  VoidCallback refresh;
  SavedGridView({required this.refresh});
  @override
  State<SavedGridView> createState() => _SavedGridViewState();
}

class _SavedGridViewState extends State<SavedGridView> {
  final String savedPath = "/storage/emulated/0/Ahmad Statuses";
  List savedVideosList = [];
  List savedImagesList = [];
  List savedVideoThumbList = [];
  bool prefInitialized = false;
  SharedPreferences? prefs;

  Future<void> getSavedImagesAndVideos() async {
    prefs = await SharedPreferences.getInstance();
    setState(() {
      prefInitialized = true;
    });
    Directory savedDirectory = Directory(savedPath);
    if (await savedDirectory.exists()) {
      savedImagesList = savedDirectory
          .listSync()
          .where((file) =>
              file.path.endsWith(".png") ||
              file.path.endsWith(".jpg") ||
              file.path.endsWith("jpeg"))
          .toList();
      savedVideosList = savedDirectory
          .listSync()
          .where((file) => file.path.endsWith(".mp4"))
          .toList();

      List tempThumbList = [];
      for (int i = 0; i < savedVideosList.length; i++) {
        String? thumbPath = await setThumbPath(savedVideosList[i].path);
        if (thumbPath != null) {
          tempThumbList.add(thumbPath);
        }
      }
      setState(() {
        savedVideoThumbList = tempThumbList;
      });
    }
  }

  Future<String?> setThumbPath(String videoUrl) async {
    try {
      Directory tempDir = await getTemporaryDirectory();
      final thumbnailFile = await VideoThumbnail.thumbnailFile(
        video: videoUrl,
        thumbnailPath: tempDir.path,
        imageFormat: ImageFormat.JPEG,
        quality: 75,
      );
      String? thumbnailPath = thumbnailFile.path;
      return thumbnailPath;
    } catch (e, stackTrace) {
      debugPrint("Error" + e.toString());
      debugPrint(stackTrace.toString());
    }
  }

  @override
  void initState() {
    getSavedImagesAndVideos();
    super.initState();
  }

  bool tabState = true;

  Widget build(BuildContext context) {
    try{
      return Scaffold(
          backgroundColor: MyColor.bgColor,
          appBar: PreferredSize(
              preferredSize: Size(double.infinity, 50),
              child: Padding(
                padding: EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: Row(
                  spacing: 10,
                  children: [
                    Select(
                        text: "Photos",
                        icon: Icons.photo,
                        onTap: () {
                          setState(() {
                            tabState = true;
                            prefs!.setBool("tabState", true);
                          });
                        },
                        tabState: prefs!.getBool("tabState")!),
                    Select(
                        text: "Videos",
                        icon: Icons.video_collection,
                        onTap: () {
                          setState(() {
                            tabState = false;
                            prefs!.setBool("tabState", false);
                          });
                        },
                        tabState: !prefs!.getBool("tabState")!),
                  ],
                ),
              )),
          body: prefInitialized ? (prefs!.getBool("tabState")!
              ? ImagesGridView(
            imagesList: savedImagesList,
            canSave: false,
            refresh: widget.refresh,
          )
              : VideosGridView(
            videosThumbList: savedVideoThumbList,
            videosList: savedVideosList,
            canSave: false,
            refresh: widget.refresh,
          )) : Center(
            child: CircularProgressIndicator(
              color: MyColor.buttonColor,
            ),
          ) );
    }catch(e){
      return Scaffold(
        backgroundColor: MyColor.bgColor,
        body: Center(
          child: CircularProgressIndicator(color: MyColor.buttonColor,),
        ),
      );
    }
  }
}
