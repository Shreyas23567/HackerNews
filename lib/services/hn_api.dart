import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/hn_item.dart';

class HnApi {
  static const String _base = 'https://hacker-news.firebaseio.com/v0';
  final http.Client _client;

  HnApi({http.Client? client}) : _client = client ?? http.Client();

  Future<List<int>> fetchTopStoryIds() async {
    final response = await _client.get(Uri.parse('$_base/topstories.json'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load top stories');
    }
    final data = jsonDecode(response.body) as List<dynamic>;
    return data.map((e) => e as int).toList();
  }

  Future<HnItem?> fetchItem(int id) async {
    final response = await _client.get(Uri.parse('$_base/item/$id.json'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load item $id');
    }
    final decoded = jsonDecode(response.body);
    if (decoded == null) return null;
    return HnItem.fromJson(decoded as Map<String, dynamic>);
  }

  Future<List<HnItem?>> fetchItems(List<int> ids) async {
    final futures = ids.map(fetchItem).toList();
    return Future.wait(futures);
  }

  void dispose() {
    _client.close();
  }
}
