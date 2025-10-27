import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reimburs_model.dart';

class ReimbursService {
  static const String _keyReimburs = 'reimburs_data';

  static Future<List<ReimbursModel>> getAllReimburs() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyReimburs);

    if (jsonString == null) return [];

    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => ReimbursModel.fromMap(json)).toList();
  }

  static Future<bool> saveReimburs(ReimbursModel reimburs) async {
    final prefs = await SharedPreferences.getInstance();
    final reimbursList = await getAllReimburs();

    // Check if updating existing reimburs
    final existingIndex = reimbursList.indexWhere((r) => r.id == reimburs.id);
    if (existingIndex != -1) {
      reimbursList[existingIndex] = reimburs;
    } else {
      reimbursList.add(reimburs);
    }

    final jsonString = json.encode(reimbursList.map((r) => r.toMap()).toList());
    return await prefs.setString(_keyReimburs, jsonString);
  }

  static Future<ReimbursModel?> getReimbursById(String id) async {
    final reimbursList = await getAllReimburs();
    try {
      return reimbursList.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  static Future<bool> deleteReimburs(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final reimbursList = await getAllReimburs();

    reimbursList.removeWhere((r) => r.id == id);

    final jsonString = json.encode(reimbursList.map((r) => r.toMap()).toList());
    return await prefs.setString(_keyReimburs, jsonString);
  }

  static Future<bool> clearAllReimburs() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.remove(_keyReimburs);
  }
}
