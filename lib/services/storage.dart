import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/activity.dart';

class StorageService {
  static const recentKey = "recent_activities";

  static Future<void> saveRecent(Activity a) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> saved = prefs.getStringList(recentKey) ?? [];

    saved.insert(
        0,
        jsonEncode({
          "id": a.id,
          "latitude": a.latitude,
          "longitude": a.longitude,
          "timestamp": a.time,
          "image": a.image,
        }));

    if (saved.length > 5) saved = saved.sublist(0, 5);

    prefs.setStringList(recentKey, saved);
  }

  static Future<List<Activity>> loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> saved = prefs.getStringList(recentKey) ?? [];

    return saved.map((e) {
      var j = jsonDecode(e);
      return Activity(
        id: j["id"],
        latitude: j["latitude"],
        longitude: j["longitude"],
        time: j["timestamp"],
        image: j["image"],
      );
    }).toList();
  }
}
