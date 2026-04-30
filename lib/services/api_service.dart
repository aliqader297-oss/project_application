import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/move_model.dart'; 

class ApiService {
  // If the API requires a key, it is usually passed in the headers. 
  // static const String _apiKey = 'YOUR_API_KEY_HERE';

  // فەنکشنێک بۆ گەڕان بەدوای فیلمەکاندا
  Future<List<Movie>> fetchMovies(String query) async {
    final url = Uri.parse('https://api.imdbapi.dev/search/titles?query=$query');
    
    try {
      final response = await http.get(url, headers: {
        'accept': 'application/json',
        // 'Authorization': 'Bearer $_apiKey', // Uncomment and use if the API requires an authentication token
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Checking for the "titles" array from your response logic
       if (data['titles'] != null) {
          final List<dynamic> moviesJson = data['titles'];
          
           print('--- JSON DATA: ${moviesJson[0]} ---'); 
          
          return moviesJson
              .map((json) => Movie.fromJson(json as Map<String, dynamic>))
              .toList();
        } else {
          throw Exception('هیچ فیلمێک نەدۆزرایەوە (No titles found in response)');
        }
      } else {
        throw Exception('کێشە لە پەیوەندیکردن بە سێرڤەر هەیە: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('هەڵەیەک ڕوویدا: $e');
    }
  }
}