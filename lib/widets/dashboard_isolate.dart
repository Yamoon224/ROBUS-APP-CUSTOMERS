import 'package:robus/widets/history_mappers.dart';

List<dynamic> parseDashboard(Map<String, dynamic> data) {
  final List<dynamic> items = [];

  historyMappers.forEach((key, parser) {
    final list = data[key];
    if (list is List) {
      for (final e in list) {
        items.add(parser(e));
      }
    }
  });

  items.sort(
    (a, b) => b.dateCreated.compareTo(a.dateCreated),
  );

  return items;
}
