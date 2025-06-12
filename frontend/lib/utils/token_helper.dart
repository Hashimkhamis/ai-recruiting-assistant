import 'package:shared_preferences/shared_preferences.dart';

Future<String?> getToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('7t0PfA1Aq3rD+S8oS1H7f+g/9kXCE8PLs2UNQa0u3f4m+R5W6jHClX2GrgTq3B9sNVUG8MDbtqYhP1Zlm5xFvQ==');
}