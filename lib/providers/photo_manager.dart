import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

class MediaManager extends ChangeNotifier {
  List<AssetEntity> allMedia = [];
  void loadMedia() async {
    //to get permission from user to access media files
    try {
      final PermissionState permissionState =
          await PhotoManager.requestPermissionExtend();
      if (!permissionState.isAuth) {
        throw Exception("No permission provided");
      }
//acess the media files using photo_manager package
      final List<AssetPathEntity> paths = await PhotoManager.getAssetPathList();
      print(
          "---------------------------------------------------------------------------");
      final AssetPathEntity recents = paths.first;
      final List<AssetEntity> recentMedia = await recents.getAssetListPaged(
          page: 0, size: await recents.assetCountAsync);
      print(recentMedia);
      allMedia = recentMedia;
      print(
          "---------------------------------------------------------------------------");

      //sort the media files by date and time
      //group the media as the basic of photos videos and all media
      //store the group items in three separate lists variables.
    } catch (e) {
      print('.......>>>>>>>>>>>>>>>>>>>>>><<<<<<<<<<');
      print(e);
    }

    notifyListeners();
  }
}
