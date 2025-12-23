import 'package:robus/widets/history_mappers.dart';

class HistoryIsolateInput {
  final Map<String, dynamic> data;
  final Set<String> existingKeys;

  HistoryIsolateInput(this.data, this.existingKeys);
}

List<dynamic> parseHistories(HistoryIsolateInput input) {
  final List<dynamic> items = [];

  historyMappers.forEach((key, parser) {
    final list = input.data[key];
    if (list is List) {
      for (final e in list) {
        final item = parser(e);
        final uniqueKey = '${item.id}_${item.dateCreated}';

        if (!input.existingKeys.contains(uniqueKey)) {
          items.add(item);
        }
      }
    }
  });

  items.sort(
    (a, b) => b.dateCreated.compareTo(a.dateCreated),
  );

  return items;
}
