import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Database> openFlowTaskDatabase(String path) async {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    return databaseFactoryFfi.openDatabase(path);
  }
  return openDatabase(path);
}
