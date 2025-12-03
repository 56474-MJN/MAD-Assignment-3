import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import '../models/activity.dart';
import '../services/storage.dart';
import '../services/api.dart';

class ActivityProvider extends ChangeNotifier {
  List<Activity> list = [];

  // This function now sends a multipart request in all cases for web compatibility.
  Future<bool> upload(double lat, double lng, XFile? image) async {
    try {
      final uri = Uri.parse("${Api.base}/activities");
      var req = http.MultipartRequest("POST", uri);

      // Always send fields as part of the multipart request.
      req.fields["latitude"] = lat.toString();
      req.fields["longitude"] = lng.toString();
      req.fields["timestamp"] = DateTime.now().toIso8601String();

      // Conditionally attach the image if it exists.
      if (image != null) {
        if (kIsWeb) {
          req.files.add(http.MultipartFile.fromBytes("image", await image.readAsBytes(), filename: image.name));
        } else {
          req.files.add(await http.MultipartFile.fromPath("image", image.path));
        }
      }

      var streamedResponse = await req.send();
      var res = await http.Response.fromStream(streamedResponse);

      if (res.statusCode == 201) {
        var j = jsonDecode(res.body);
        var a = Activity.fromJson(j);

        list.add(a);
        await StorageService.saveRecent(a);
        notifyListeners();
        return true;
      } else {
        print("--- SERVER-SIDE UPLOAD FAILED ---");
        print("Status: ${res.statusCode}");
        print("Body: ${res.body}");
        print("--- END SERVER-SIDE UPLOAD FAILED ---");
        return false;
      }
    } catch (e, s) {
      print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
      print("!! AN UNEXPECTED CLIENT-SIDE ERROR OCCURRED !!");
      print("!! Error: $e");
      print("!! Stack Trace: $s");
      print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
      return false;
    }
  }

  // This function is now safe to use again.
  Future<bool> uploadLocation(double lat, double lng) async {
    return await upload(lat, lng, null);
  }

  Future<void> fetchAll() async {
    try {
      var url = Uri.parse("${Api.base}/activities");
      var res = await http.get(url);

      if (res.statusCode == 200) {
        List data = jsonDecode(res.body);
        list = data.map((e) => Activity.fromJson(e)).toList();
        notifyListeners();
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      var url = Uri.parse("${Api.base}/activities/$id");
      var res = await http.delete(url);

      if (res.statusCode == 200) {
        list.removeWhere((a) => a.id == id);
        notifyListeners();
      }
    } catch (e) {
      print(e);
    }
  }
}
