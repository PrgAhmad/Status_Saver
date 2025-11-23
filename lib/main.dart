import 'dart:developer';
import 'dart:io';
import 'dart:math';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:status_saver/home.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  return runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String statusPath =
      "/storage/emulated/0/Android/media/com.whatsapp/WhatsApp/Media/.Statuses/";
  List imagesList = [];
  List videosList = [];
  List videosThumbList = [];

  Future getWhatsAppStatusPath() async {
    if (Platform.isAndroid) {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      int sdkInt = androidInfo.version.sdkInt;

      if (sdkInt < 30) {
        setState(() {
          statusPath = "/storage/emulated/0/WhatsApp/Media/.Statuses";
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    initApp();
  }

  void initApp() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("tabState", true);
    await getWhatsAppStatusPath();
    await getStatuses();
  }

  Future<void> getStatuses() async {
    var permissionStatus = await Permission.manageExternalStorage.request();
    if (!permissionStatus.isGranted) {
      print("Storage permission not granted.");
      return;
    }
    Directory statusDir = Directory(statusPath);
    if (await statusDir.exists()) {
      setState(() {
        imagesList = Directory(statusPath)
            .listSync()
            .where((file) =>
                file.path.endsWith(".png") ||
                file.path.endsWith(".jpg") ||
                file.path.endsWith("jpeg"))
            .toList();
        videosList = Directory(statusPath)
            .listSync()
            .where((file) => file.path.toLowerCase().endsWith(".mp4"))
            .toList();
      });
      List thumbsPath = [];
      for (var video in videosList) {
        var thumbPath = await setThumbPath(video.path);
        if (thumbPath != null) {
          thumbsPath.add(thumbPath);
        }
      }
      setState(() {
        videosThumbList = thumbsPath;
      });
    } else {
      print("Status folder does not exist.");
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
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MyHome(
        imagesList: this.imagesList,
        videosList: this.videosList,
        videosThumbList: this.videosThumbList,
      ),
    );
  }
}
