import 'package:shared_preferences/shared_preferences.dart';

class Prefs {
  static Future<int?> getSecteurId() async =>
      (await SharedPreferences.getInstance()).getInt(
        'secteurId',
      ); // ou int.parse si vous le stockez en String
}
