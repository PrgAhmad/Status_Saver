import 'dart:ffi';

import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:status_saver/custom_things/styling_constants.dart';
import 'package:status_saver/full_view/image_full_view.dart';

class ImagesGridView extends StatefulWidget {
  List imagesList;
  bool canSave;
  VoidCallback refresh;
  ImagesGridView({required this.imagesList, required this.canSave, required this.refresh});

  @override
  State<ImagesGridView> createState() => _ImagesGridViewState();
}

class _ImagesGridViewState extends State<ImagesGridView> {
  bool isImage = false;

  void saveImage(int idx) async {
    String imagePath = widget.imagesList[idx].path;
    String imageName = imagePath.split("/").last.replaceAll(".jpg", "");
    final String fullPath =
        "/storage/emulated/0/Ahmad Statuses/${imageName ?? "Image$idx"}.jpg";
    if (!(await File(fullPath).exists())) {
      ScaffoldMessenger.of(context)
          .showSnackBar(MySnackBar("Image Saved to Gallery", Colors.green));
      final result = await SaverGallery.saveFile(
          filePath: imagePath,
          fileName: imageName ?? "Image$idx",
          androidRelativePath: "Ahmad Statuses",
          skipIfExists: true);
      if (result.isSuccess) {
        print("Saved");
      }
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(MySnackBar("Image Already Exists", Colors.red));
    }
  }

  void deleteImage(int idx) async{
    String imagePath = widget.imagesList[idx].path;
    String imageName = imagePath.split("/").last.replaceAll(".jpg", "");
    final String fullPath = "/storage/emulated/0/Ahmad Statuses/${imageName ?? "Image$idx"}.jpg";
    final deleteFile = await File(fullPath);
    deleteFile.delete();
    widget.refresh();
    ScaffoldMessenger.of(context)
        .showSnackBar(MySnackBar("Image Deleted",Colors.green));
  }


  Widget build(BuildContext context) {
    bool btnColor = true;
    return Padding(
        padding: EdgeInsets.only(top: 8),
        child: widget.imagesList.isNotEmpty
            ? GridView.builder(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10),
                itemCount: widget.imagesList.length,
                itemBuilder: (context, idx) {
                  return GridTile(
                      child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: "Image$idx",
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image(
                            image: FileImage(File(widget.imagesList[idx].path)),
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
                                      builder: (context) => ImageFullView(
                                            imageList: widget.imagesList,
                                            canSave: widget.canSave,
                                            idx: idx,
                                            refresh: widget.refresh,
                                          )));
                            },
                          ),
                        ),
                      ),
                      Positioned(
                          bottom: 0,
                          right: 0,
                          child: widget.canSave
                              ? MyCornorButton(
                            color: MyColor.buttonColor,
                            icon: Icons.save,
                            onTap: (){
                              saveImage(idx);
                            }
                          )
                              : MyCornorButton(
                              color: Colors.red,
                              icon: Icons.delete,
                              onTap: (){
                                deleteImage(idx);
                              }
                          ))
                    ],
                  ));
                },
              )
            : Center(
                child: MyText("There is no image",
                    fontWeight: FontWeight.w700,
                    color: MyColor.textColor,
                    fontSize: 17),
              ));
  }
}
