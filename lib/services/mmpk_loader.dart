import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:edinburgh_greenspaces_router/services/download_data.dart';

class MMPKLoader {
  static const String _mmpkFilename = 'EdiGreenSpaces.mmpk';
  static const List<String> _downloadIds = ['1dff0347c7e64eb78a65aba363ea081b'];

  static Future<bool> isAlreadyDownloaded() async {
    return await isDataAlreadyDownloaded([_mmpkFilename]);
  }

  static Future<MobileMapPackage> downloadAndLoad() async {
    await downloadData(_downloadIds);
    final appDir = await getApplicationDocumentsDirectory();
    final mmpkFile = File('${appDir.absolute.path}/$_mmpkFilename');
    final mmpk = MobileMapPackage.withFileUri(mmpkFile.uri);
    await mmpk.load();
    return mmpk;
  }

  static Future<MobileMapPackage> loadOnly() async {
    final appDir = await getApplicationDocumentsDirectory();
    final mmpkFile = File('${appDir.absolute.path}/$_mmpkFilename');
    final mmpk = MobileMapPackage.withFileUri(mmpkFile.uri);
    await mmpk.load();
    return mmpk;
  }
}
