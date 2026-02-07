import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const _meetingsBox = 'meetings_cache';
  static const _actionItemsBox = 'action_items_cache';
  static const _notificationsBox = 'notifications_cache';
  static const _searchHistoryBox = 'search_history';

  Future<void> init() async {
    await Hive.initFlutter();
  }

  Future<Box<dynamic>> get meetingsBox => Hive.openBox(_meetingsBox);
  Future<Box<dynamic>> get actionItemsBox => Hive.openBox(_actionItemsBox);
  Future<Box<dynamic>> get notificationsBox => Hive.openBox(_notificationsBox);
  Future<Box<dynamic>> get searchHistoryBox => Hive.openBox(_searchHistoryBox);

  Future<void> cacheMeetings(List<Map<String, dynamic>> meetings) async {
    final box = await meetingsBox;
    await box.clear();
    for (final meeting in meetings) {
      await box.put(meeting['id'], meeting);
    }
  }

  Future<List<Map<String, dynamic>>> getCachedMeetings() async {
    final box = await meetingsBox;
    return box.values.cast<Map<String, dynamic>>().toList();
  }

  Future<void> cacheActionItems(List<Map<String, dynamic>> items) async {
    final box = await actionItemsBox;
    await box.clear();
    for (final item in items) {
      await box.put(item['id'], item);
    }
  }

  Future<List<Map<String, dynamic>>> getCachedActionItems() async {
    final box = await actionItemsBox;
    return box.values.cast<Map<String, dynamic>>().toList();
  }

  Future<void> addSearchHistory(String query) async {
    final box = await searchHistoryBox;
    final history = box.values.cast<String>().toList();
    history.remove(query);
    history.insert(0, query);
    if (history.length > 20) history.removeLast();
    await box.clear();
    for (var i = 0; i < history.length; i++) {
      await box.put(i, history[i]);
    }
  }

  Future<List<String>> getSearchHistory() async {
    final box = await searchHistoryBox;
    return box.values.cast<String>().toList();
  }

  Future<void> clearAll() async {
    await Hive.deleteFromDisk();
  }
}
