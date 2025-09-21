// lib/services/api_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiService {
  final String _baseUrl = "http://3.111.171.229";
  final String _searchPath = "/shopping-assistant";
  Future<SearchResult> searchProducts(String query) async {
    final Uri searchUri = Uri.parse('$_baseUrl$_searchPath');
    final body = json.encode({'userQuery': query});

    print("Calling API: ${searchUri.toString()} with body: $body");

    try {
      final response = await http.post(
        searchUri,
        headers: {
          'Content-Type': 'application/json',
        },
        body: body,
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == HttpStatus.ok) {
        final Map<String, dynamic> decodedJson = jsonDecode(utf8.decode(response.bodyBytes));

        if (decodedJson['success'] == true && decodedJson['data'] != null) {
          final Map<String, dynamic> data = decodedJson['data'] as Map<String, dynamic>;

          AiAnalysis? parsedAiAnalysis;
          if (data['aiAnalysis'] != null) {
            parsedAiAnalysis = AiAnalysis.fromJson(data['aiAnalysis'] as Map<String, dynamic>);
          }

          List<Product> parsedProducts = [];
          if (data['products'] != null && data['products'] is List) {
            parsedProducts = (data['products'] as List)
                .map((productEntry) {
              final productJson = (productEntry as Map<String, dynamic>)['product'] as Map<String, dynamic>;
              return Product.fromJson(productJson);
            })
                .toList();
          }

          if (parsedProducts.isEmpty && (parsedAiAnalysis?.styleSuggestion?.items.isEmpty ?? true)) {
            print("API returned success but no products or AI style suggestion items for query: $query");
          }

          return SearchResult(
            aiAnalysis: parsedAiAnalysis,
            products: parsedProducts,
          );
        } else {
          print("API Error: Request successful but API reported failure or missing data. Response: ${response.body}");
          throw Exception('API reported an issue: ${decodedJson['message'] ?? 'Unknown error'}');
        }
      } else {
        print("API Error ${response.statusCode}: ${response.body} from ${searchUri.toString()}");
        throw Exception('Failed to load results. Status Code: ${response.statusCode}');
      }
    } on SocketException {
      print("Network Error: Could not reach the server at ${searchUri.toString()}");
      throw Exception('Network error. Please check your internet connection.');
    } on http.ClientException catch (e) {
      print("HTTP Client Error: $e for ${searchUri.toString()}");
      throw Exception('Error communicating with the server.');
    } on FormatException catch (e) {
      print("Format Error: Could not parse the server response from ${searchUri.toString()}. Error: $e. Body: ${utf8.decode( (await http.post(searchUri, headers: {'Content-Type': 'application/json'}, body: body)).bodyBytes)}");
      throw Exception('Invalid data format received from the server.');
    } catch (e) {
      print("An unexpected error occurred: $e while calling ${searchUri.toString()}");
      throw Exception('An unexpected error occurred: $e');
    }
  }


  SearchResult getDummyProductsFallback(String originalQuery) {
    print("API call failed or no results for '$originalQuery', returning dummy products.");
    final dummyAiAnalysis = AiAnalysis(
        message: "Showing dummy results due to an error.",
        requestType: "fallback",
        styleSuggestion: StyleSuggestion(
            title: "Dummy Suggestions",
            description: "These are placeholder items.",
            items: [
              SuggestedItem(type: "Fallback Item", color: "Any", shoppingQueries: [originalQuery.isNotEmpty ? originalQuery.split(" ").first : "popular", "fallback_suggestion"])
            ]
        ),
        followUpSuggestions: ["Try again", "Search for 'sarees'"]
    );

    return SearchResult(
      aiAnalysis: dummyAiAnalysis,
      products: [
        const Product(id: 1, name: 'Dummy Elegant Kurti Set', description: 'High quality kurti', fullDetails: 'Fabric: Cotton, Sizes: M, L, XL', imageUrl: 'https://via.placeholder.com/200x280/FFC0CB/000000?Text=Meesho+Kurti', price: 499.00, discountText: "10% off", originalPrice: 554.0),
        const Product(id: 2, name: 'Dummy Trendy Shirt', description: 'Modern fit shirt', fullDetails: 'Fabric: Denim, Sizes: S, M, L', imageUrl: 'https://via.placeholder.com/200x250/ADD8E6/000000?Text=Meesho+Shirt', price: 349.00, discountText: "₹50 off"),
      ],
    );
  }
}
