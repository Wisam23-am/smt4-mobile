import 'dart:convert';
import 'package:http/http.dart' as http;

class PlacesService {
  static const String apiKey = "AIzaSyCmJsQzeECqIYSUJTzz68hloBcaFaLhcP0";

  static Future<List<dynamic>> getNearbyPlaces(double lat, double lng, String type) async {
    // Agar lebih luas (mencakup kantin, warung, toko kelontong dll) kita gunakan parameter 'keyword' 
    // daripada parameter 'type' yang kaku.
    String queryKeyword = type;
    if (type == 'restaurant') {
      queryKeyword = "makanan warung kantin restoran cafe";
    } else if (type == 'school') {
      queryKeyword = "sekolah kampus universitas";
    }

    final encodedKeyword = Uri.encodeComponent(queryKeyword);
    final String url =
        "https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=$lat,$lng&radius=1500&keyword=$encodedKeyword&key=$apiKey";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['results'] as List<dynamic>;
      } else {
        throw Exception("Failed to load nearby places");
      }
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>?> getPlaceDetails(String placeId) async {
    // Tambahkan 'geometry' pada fields agar bisa menarik titik kordinat lat/lng!
    final String url =
        "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&fields=name,rating,reviews,formatted_phone_number,photos,formatted_address,geometry&key=$apiKey";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['result'];
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  static String getPhotoUrl(String photoReference, {int maxWidth = 400}) {
    return "https://maps.googleapis.com/maps/api/place/photo?maxwidth=$maxWidth&photo_reference=$photoReference&key=$apiKey";
  }

  // Method baru untuk mendapatkan AutoComplete
  static Future<List<dynamic>> getAutocompleteSuggestions(String query) async {
    final encodedQuery = Uri.encodeComponent(query);
    // Kita batasi hanya di regional ID (Indonesia) dengan &components=country:id
    final String url =
        "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$encodedQuery&key=$apiKey&components=country:id";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          return data['predictions'] as List<dynamic>;
        }
      }
    } catch (e) {
      print("Error fetching autocomplete: $e");
    }
    return [];
  }

  // Method baru untuk mengenali sembarang ketukan peta menjadi Place ID
  static Future<String?> getPlaceIdFromCoordinate(double lat, double lng) async {
    // Menggunakan Nearby Search dengan radius 30 meter ketimbang Reverse Geocoding,
    // Gunanya agar Google lebih memprioritaskan "Business/POI" di radius tempat jari mengetuk.
    final String url =
        "https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=$lat,$lng&radius=30&key=$apiKey";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && (data['results'] as List).isNotEmpty) {
          
          // Cari result yang bertipe 'establishment' (bangunan/bisnis) atau 'point_of_interest'
          for (var result in data['results']) {
            List types = result['types'] ?? [];
            if (types.contains('establishment') || types.contains('point_of_interest')) {
              return result['place_id']?.toString();
            }
          }
          
          // Jika tidak ada bangunan terdeteksi, baru fallback ke tebakan [0]
          return data['results'][0]['place_id']?.toString();
        }
      }
    } catch (e) {
      print("Error Reverse Geocoding: $e");
    }
    return null;
  }
}
