import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:status_saver/custom_things/styling_constants.dart';
import 'package:status_saver/full_view/video_full_view.dart';

class VideosGridView extends StatefulWidget {
  List videosThumbList;
  List videosList;
  bool canSave;
  VoidCallback refresh;
  VideosGridView(
      {required this.videosThumbList,
      required this.videosList,
      required this.canSave,
      required this.refresh});

  @override
  State<VideosGridView> createState() => _VideosGridViewState();
}

class _VideosGridViewState extends State<VideosGridView> {
  bool isVideo = false;
  void saveVideo(int idx) async {
    String videoPath = widget.videosList[idx].path;
    String videoName = videoPath.split("/").last.replaceAll(".mp4", "");
    final String fullPath =
        "/storage/emulated/0/Ahmad Statuses/${videoName ?? "Video$idx"}.mp4";
    if (!(await File(fullPath).exists())) {
      ScaffoldMessenger.of(context)
          .showSnackBar(MySnackBar("Video Saved to Gallery", Colors.green));
      final result = await SaverGallery.saveFile(
          filePath: videoPath,
          fileName: videoName ?? "Video$idx",
          androidRelativePath: "Ahmad Statuses",
          skipIfExists: true);
      if (result.isSuccess) {
        print("Saved");
      }
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(MySnackBar("Video Already Exists", Colors.red));
    }
  }

  void deleteVideo(int idx) async {
    String videoPath = widget.videosList[idx].path;
    String videoName = videoPath.split("/").last.replaceAll(".mp4", "");
    final String fullPath =
        "/storage/emulated/0/Ahmad Statuses/${videoName ?? "Video$idx"}.mp4";
    final deleteFile = await File(fullPath);
    deleteFile.delete();
    widget.refresh();
    ScaffoldMessenger.of(context)
        .showSnackBar(MySnackBar("Video Deleted", Colors.green));
  }

  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 8),
      child: widget.videosList.isNotEmpty
          ? widget.videosThumbList.isEmpty
              ? Center(
                  child: CircularProgressIndicator(
                    color: MyColor.buttonColor,
                  ),
                )
              : GridView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10),
                  itemCount: widget.videosThumbList.length,
                  itemBuilder: (context, idx) {
                    return GridTile(
                        child: Stack(fit: StackFit.expand, children: [
                      Hero(
                        tag: "Video$idx",
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image(
                            image: FileImage(File(widget.videosThumbList[idx])),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned.fill(
                          child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            splashColor: Colors.green.withValues(alpha: 0.3),
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => VideoFullView(
                                            videoList: widget.videosList,
                                            idx: idx,
                                            refresh: widget.refresh,
                                            canSave: widget.canSave,
                                          )));
                            }),
                      )),
                      Center(
                        child: Icon(
                          Icons.play_circle_outline_rounded,
                          color: Colors.white,
                          size: 35,
                        ),
                      ),
                      Positioned(
                          bottom: 0,
                          right: 0,
                          child: widget.canSave
                              ? MyCornorButton(
                                  color: MyColor.buttonColor,
                                  icon: Icons.save,
                                  onTap: () {
                                    saveVideo(idx);
                                  })
                              : MyCornorButton(
                                  color: Colors.red,
                                  icon: Icons.delete,
                                  onTap: () {
                                    deleteVideo(idx);
                                  }))
                    ]));
                  })
          : Center(
              child: MyText("There is no video",
                  fontWeight: FontWeight.w700,
                  color: MyColor.textColor,
                  fontSize: 17)),
    );
  }
}
