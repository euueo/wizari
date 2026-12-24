import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const _repo = String.fromEnvironment('REPO'); // يملؤه GitHub Actions
const _branch = String.fromEnvironment('BRANCH', defaultValue: 'main');
const rawBase = _repo == '' ? '' : 'https://raw.githubusercontent.com/$_repo/$_branch/';

/// الأحدث من المستودع، ثم آخر نسخة محفوظة، ثم المدمجة في التطبيق.
Future<String> load(String file) async {
  final path = 'lib/contact/$file';
  final prefs = await SharedPreferences.getInstance();
  if (rawBase.isNotEmpty) {
    try {
      final r = await http.get(Uri.parse('$rawBase$path')).timeout(const Duration(seconds: 8));
      if (r.statusCode == 200) {
        final text = utf8.decode(r.bodyBytes);
        await prefs.setString(path, text);
        return text;
      }
    } catch (_) {}
  }
  return prefs.getString(path) ?? await rootBundle.loadString(path);
}

class Doc {
  final String title, path, description, grade, section, subject, cover, format;
  Doc(Map m)
      : title = _s(m, 'title'),
        path = _s(m, 'path'),
        description = _s(m, 'description'),
        grade = _s(m, 'grade'),
        section = _s(m, 'section'),
        subject = _s(m, 'ss_t'),
        cover = _s(m, 'cover_path').replaceFirst(RegExp('^/'), ''),
        format = _s(m, 'format');
  static String _s(Map m, String k) => (m[k] ?? '').toString().trim();
}

Future<List<Doc>> loadIndex() async => (jsonDecode(await load('weo.json')) as List)
    .map((e) => Doc(e as Map))
    .where((d) => d.title.isNotEmpty && d.path.isNotEmpty)
    .toList();

/// تحويل تنسيق تيليجرام (v1 / v2) إلى Markdown عادي.
String telegram(String s) => s
    .replaceAllMapped(RegExp(r'(?<![\\*])\*([^*\n]+)\*(?!\*)'), (m) => '**${m[1]}**')
    .replaceAllMapped(RegExp(r'(?<![\\~])~([^~\n]+)~(?!~)'), (m) => '~~${m[1]}~~')
    .replaceAllMapped(RegExp(r'\|\|(.+?)\|\|'), (m) => '`${m[1]}`')
    .replaceAllMapped(RegExp(r'__([^_\n]+)__'), (m) => '_${m[1]}_');
