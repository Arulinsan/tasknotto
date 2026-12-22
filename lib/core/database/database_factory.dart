import 'package:sqflite_common/sqlite_api.dart';

import 'database_factory_io.dart'
    if (dart.library.html) 'database_factory_web.dart'
    as database_factory;

Future<Database> openFlowTaskDatabase(String path) =>
    database_factory.openFlowTaskDatabase(path);
