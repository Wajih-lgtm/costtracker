import 'package:drift/web.dart';
import 'package:myapp/src/data/datasources/local/app_database.dart';

AppDatabase constructDb() {
  return AppDatabase(WebDatabase('db'));
}
