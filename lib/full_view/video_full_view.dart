import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:status_saver/custom_things/styling_constants.dart';
import 'package:video_player/video_player.dart';

class VideoFullView extends StatefulWidget {
  final List videoList;
  int idx;
  bool canSave;
  VoidCallback refresh;
  VideoFullView({Key? key, required this.videoList, required this.idx, required this.canSave, required this.refresh});

  @override
  State<VideoFullView> createState() => _VideoFullViewState();
}

class _VideoFullViewState extends State<VideoFullView> {
  late VideoPlayerController controller;
  late PageController pageController;
  bool showIcon = false;
  int? idx;
  bool isLoading = true;
  bool isPlaying = false;
  double position = 0;
  double duration = 0;
  @override
  void initState() {
    super.initState();
    idx = widget.idx;
    pageController = PageController(
      initialPage: idx!,
    );
    initializeVideo();
  }

  void initializeVideo() {
    controller = VideoPlayerController.file(File(widget.videoList[idx!].path))
      ..initialize().then((_) {
        setState(() {
          isLoading = false;
          isPlaying = true;
        });
        controller.play();
        controller.addListener(() {
          setState(() {
            position = controller.value.position.inSeconds.toDouble();
            duration = controller.value.duration.inSeconds.toDouble();
            if (controller.value.isCompleted) {
              isPlaying = false;
              position = 0;
            }
            if (controller.value.isPlaying) {
              setState(() {
                isPlaying = true;
              });
            }
          });
        });
      });
  }

  void deleteVideo() async{
    String videoPath = widget.videoList[idx!].path;
    String videoName = videoPath.split("/").last.replaceAll(".mp4", "");
    final String fullPath = "/storage/emulated/0/Ahmad Statuses/${videoName ?? "Video$idx"}.mp4";
    final deleteFile = await File(fullPath);
    deleteFile.delete();
    widget.refresh();
    ScaffoldMessenger.of(context).showSnackBar(MySnackBar("Video Deleted", Colors.green));
  }

  bool isVideo = false;
  void saveVideo() async {
    String videoPath = widget.videoList[idx!].path;
    String videoName = videoPath.split("/").last.replaceAll(".mp4", "");
    final String fullPath = "/storage/emulated/0/Ahmad Statuses/${videoName ?? "Video$idx"}.mp4";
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
  Timer? hideTimer;
  Future<void> toggleShowIcon() async{
    hideTimer?.cancel();
    setState(() {
      showIcon = true;
    });
    hideTimer =  Timer(Duration(milliseconds: 1500),(){
      setState(() {
        showIcon = false;
      });
    });
  }

  String formatTimeStamp(Duration dur) {
    String sec = dur.inSeconds.remainder(60).toString().padLeft(2, "0");
    String min = dur.inMinutes.remainder(60).toString().padLeft(2, "0");
    return "$min:$sec";
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      child: PageView.builder(
        itemCount: widget.videoList.length,
        controller: pageController,
        onPageChanged: (newIdx) {
          setState(() {
            idx = newIdx;
            initializeVideo();
          });
        },
        itemBuilder: (contex, _) {
          return Scaffold(
            backgroundColor: MyColor.bgColor,
            body: isLoading
                ? Center(
                    child: CircularProgressIndicator(
                    color: MyColor.buttonColor,
                  ))
                : Container(
                    height: MediaQuery.of(context).size.height,
                    width: MediaQuery.of(context).size.width,
                    color: MyColor.bgColor,
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          height: 20,
                        ),
                        GestureDetector(
                          onTap: (){
                            toggleShowIcon();
                          },
                          child: Container(
                            alignment: Alignment.center,
                            width: MediaQuery.of(context).size.width,
                            child: Hero(
                              tag: "Video${idx}",
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  AspectRatio(
                                    aspectRatio: controller.value.aspectRatio,
                                    child: VideoPlayer(controller),
                                  ),
                                  Center(
                                    child: showIcon ? GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            isPlaying = !isPlaying;
                                            showIcon = !showIcon;
                                            toggleShowIcon();
                                          });
                                          if (isPlaying) {
                                            controller.play();
                                          } else {
                                            controller.pause();
                                          }
                                        },
                                        child: isPlaying
                                            ? Icon(
                                          Icons.pause_circle_outline,
                                          color: Colors.white70,
                                          size: 70,
                                        )
                                            : Icon(
                                          Icons
                                              .play_circle_outline_rounded,
                                          color: Colors.white70,
                                          size: 70,
                                        )) : Container()
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 15,
                          children: [
                            Row(
                              spacing: 5,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MyText(
                                    formatTimeStamp(
                                        Duration(seconds: position.toInt())),
                                    color: Colors.white),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width - 110,
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      thumbColor: MyColor.buttonColor,
                                      activeTrackColor: MyColor.buttonColor,
                                      overlayShape: RoundSliderOverlayShape(
                                          overlayRadius: 0),
                                      trackShape: RoundedRectSliderTrackShape(),
                                    ),
                                    child: Slider(
                                      value: position,
                                      min: 0,
                                      max: duration,
                                      onChanged: (val) {
                                        controller.seekTo(
                                            Duration(seconds: val.toInt()));
                                        controller.play();
                                      },
                                    ),
                                  ),
                                ),
                                MyText(
                                    formatTimeStamp(
                                        Duration(seconds: duration.toInt())),
                                    color: Colors.white)
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 15,
                              children: [
                                MyButton(
                                    text: widget.canSave ? "Save" : "Delete",
                                    icon: widget.canSave ? Icons.save : Icons.delete,
                                    color: widget.canSave ? MyColor.buttonColor : Colors.red,
                                    onTap: () {
                                      widget.canSave ? saveVideo() : deleteVideo();
                                    }),
                                MyButton(
                                    text: "Share",
                                    icon: Icons.share,
                                    onTap: () async {
                                      await Share.shareXFiles(
                                          [XFile(widget.videoList[idx!].path)]);
                                    })
                              ],
                            )
                          ],
                        )
                      ],
                    )),
          );
        },
      ),
      onPopInvokedWithResult: (isPop, _) {
        if (isPop) {
          controller.pause();
        }
      },
    );
  }
}
