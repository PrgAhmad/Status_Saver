import 'dart:io';

import 'package:flutter/material.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:status_saver/custom_things/styling_constants.dart';

class ImageFullView extends StatefulWidget {
  List imageList;
  int idx;
  bool canSave;
  VoidCallback refresh;
  ImageFullView({required this.imageList, required this.idx, required this.canSave, required this.refresh});
  State<ImageFullView> createState() => _ImageFullViewState();
}

class _ImageFullViewState extends State<ImageFullView> {
  late PageController pageController;
  bool isImage = false;
  int? idx;

  @override
  void initState() {
    idx = widget.idx;
    pageController = PageController(initialPage: idx!);
    super.initState();
  }

  void deleteImage() async{
    String imagePath = widget.imageList[idx!].path;
    String imageName = imagePath.split("/").last.replaceAll(".jpg", "");
    final String fullPath = "/storage/emulated/0/Ahmad Statuses/${imageName ?? "Image$idx"}.jpg";
    final deleteFile = await File(fullPath);
    deleteFile.delete();
    widget.refresh();
    ScaffoldMessenger.of(context)
        .showSnackBar(MySnackBar("Image Deleted",Colors.green));
  }

  void saveImage() async {
    String imagePath = widget.imageList[idx!].path;
    String imageName = imagePath.split("/").last.replaceAll(".jpg", "");
    final String fullPath = "/storage/emulated/0/Ahmad Statuses/${imageName ?? "Image$idx"}.jpg";
    if (!(await File(fullPath).exists())) {
      ScaffoldMessenger.of(context)
          .showSnackBar(MySnackBar("Image Saved to Gallery",Colors.green));
      final result = await SaverGallery.saveFile(
          filePath: imagePath,
          fileName: imageName ?? "Images",
          androidRelativePath: "Ahmad Statuses",
          skipIfExists: true);
      if (result.isSuccess) {
        print("Saved");
      }
    }else{
      ScaffoldMessenger.of(context)
          .showSnackBar(MySnackBar("Image Already Exists",Colors.red));
    }
  }
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        itemCount: widget.imageList.length,
        controller: pageController,
        onPageChanged: (newIdx) {
          setState(() {
            idx = newIdx;
          });
        },
        itemBuilder: (context, _) {
          return Container(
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
                Hero(
                  tag: "Image${idx!}",
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height - 250,
                    child: Image(
                      image: FileImage(File(widget.imageList[idx!].path)),
                      width: MediaQuery.of(context).size.width,
                      fit: BoxFit.fitWidth,
                    ),
                  ),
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
                          widget.canSave ? saveImage() : deleteImage();
                        }),
                    MyButton(
                        text: "Share",
                        icon: Icons.share,
                        onTap: () async {
                          await Share.shareXFiles(
                              [XFile(widget.imageList[idx!].path)]);
                        })
                  ],
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
