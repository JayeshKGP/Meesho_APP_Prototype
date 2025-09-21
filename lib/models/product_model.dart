// lib/models/product_model.dart
import 'package:flutter/foundation.dart'; // For @required if using older Flutter, or just for reference

// Represents an individual item suggested by the AI (e.g., Kurta, Jeans)
class SuggestedItem {
  final String type;
  final String color;
  final List<String> shoppingQueries;

  const SuggestedItem({
    required this.type,
    required this.color,
    required this.shoppingQueries,
  });

  factory SuggestedItem.fromJson(Map<String, dynamic> json) {
    return SuggestedItem(
      type: json['type'] as String? ?? 'Unknown Item',
      color: json['color'] as String? ?? '',
      shoppingQueries: (json['shopping_queries'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'color': color,
    'shopping_queries': shoppingQueries,
  };
}

// Represents the AI's style suggestion
class StyleSuggestion {
  final String title;
  final String description;
  final List<SuggestedItem> items;

  const StyleSuggestion({
    required this.title,
    required this.description,
    required this.items,
  });

  factory StyleSuggestion.fromJson(Map<String, dynamic> json) {
    var itemsList = json['items'] as List<dynamic>?;
    List<SuggestedItem> parsedItems = itemsList
        ?.map((itemJson) =>
        SuggestedItem.fromJson(itemJson as Map<String, dynamic>))
        .toList() ??
        [];

    return StyleSuggestion(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      items: parsedItems,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'items': items.map((item) => item.toJson()).toList(),
  };
}

// Represents the AI analysis part of the response
class AiAnalysis {
  final String? message;
  final String? requestType;
  final StyleSuggestion? styleSuggestion;
  final List<String> followUpSuggestions;
  final Map<String, dynamic>? filters; // e.g. "filters": {"price": {"min": null, "max": null}}


  const AiAnalysis({
    this.message,
    this.requestType,
    this.styleSuggestion,
    required this.followUpSuggestions,
    this.filters,
  });

  factory AiAnalysis.fromJson(Map<String, dynamic> json) {
    return AiAnalysis(
      message: json['message'] as String?,
      requestType: json['request_type'] as String?,
      styleSuggestion: json['style_suggestion'] != null
          ? StyleSuggestion.fromJson(
          json['style_suggestion'] as Map<String, dynamic>)
          : null,
      followUpSuggestions: (json['follow_up_suggestions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
          [],
      filters: json['filters'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
    'message': message,
    'request_type': requestType,
    'style_suggestion': styleSuggestion?.toJson(),
    'follow_up_suggestions': followUpSuggestions,
    'filters': filters,
  };
}

// Represents an individual product from the API
class Product {
  final int id;
  final String name;
  final String description;
  final String fullDetails;
  final double price;
  final String imageUrl;
  final List<String>? allImages;
  final String? discountText;
  final double? originalPrice;
  final Map<String, dynamic>? reviewsSummary;
  final String? shareText;
  final String? subSubCategoryName;
  final bool? isAddedToWishlist; // From API
  final Map<String, dynamic>? shippingDetails;
  final Map<String, dynamic>? dealDetails;
  final List<Map<String, dynamic>>? productImagesData;
  final Map<String, dynamic>? specialOffers;
  final List<String>? productAttributes;
  final Map<String, dynamic>? rawJson; // Store the raw map for direct access

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.fullDetails,
    required this.price,
    required this.imageUrl,
    this.allImages,
    this.discountText,
    this.originalPrice,
    this.reviewsSummary,
    this.shareText,
    this.subSubCategoryName,
    this.isAddedToWishlist,
    this.shippingDetails,
    this.dealDetails,
    this.productImagesData,
    this.specialOffers,
    this.productAttributes,
    this.rawJson,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    List<String>? _extractStringList(dynamic listData) {
      if (listData is List) {
        return listData.map((e) => e.toString()).toList();
      }
      return null;
    }
    List<Map<String,dynamic>>? _extractMapList(dynamic listData) {
      if (listData is List) {
        return listData.whereType<Map<String,dynamic>>().toList();
      }
      return null;
    }

    return Product(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'Unknown Product',
      description: json['description'] as String? ?? '',
      fullDetails: json['full_details'] as String? ?? '',
      price: (json['min_product_price'] as num? ?? json['min_catalog_price'] as num? ?? 0).toDouble(),
      imageUrl: json['image'] as String? ?? 'https://via.placeholder.com/300',
      allImages: _extractStringList(json['images']),
      discountText: json['discount_text'] as String?,
      originalPrice: (json['original_price'] as num?)?.toDouble(),
      reviewsSummary: json['catalog_reviews_summary'] as Map<String, dynamic>?,
      shareText: json['share_text'] as String?,
      subSubCategoryName: json['sub_sub_category_name'] as String?,
      isAddedToWishlist: json['is_added_to_wishlist'] as bool?,
      shippingDetails: json['shipping'] as Map<String, dynamic>?, // or shipping_2
      dealDetails: json['deal'] as Map<String, dynamic>?,
      productImagesData: _extractMapList(json['product_images']),
      specialOffers: json['special_offers'] as Map<String, dynamic>?,
      productAttributes: _extractStringList(json['product_attributes']),
      rawJson: json,
    );
  }

  // It's good practice to have toJson if you ever need to serialize it, though not strictly needed for this use case
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'full_details': fullDetails,
    'min_product_price': price,
    'image': imageUrl,
    'images': allImages,
    'discount_text': discountText,
    'original_price': originalPrice,
    'catalog_reviews_summary': reviewsSummary,
    'share_text': shareText,
    'sub_sub_category_name': subSubCategoryName,
    'is_added_to_wishlist': isAddedToWishlist,
    'shipping': shippingDetails,
    'deal': dealDetails,
    'product_images': productImagesData,
    'special_offers': specialOffers,
    'product_attributes': productAttributes,
    // rawJson is not typically part of toJson unless you specifically want to re-serialize it as is
  };
}

// Represents the overall search result from the API
class SearchResult {
  final AiAnalysis? aiAnalysis;
  final List<Product> products;

  List<String> get derivedShoppingQueries {
    List<String> queries = [];
    if (aiAnalysis?.styleSuggestion?.items != null) {
      for (var item in aiAnalysis!.styleSuggestion!.items) {
        queries.addAll(item.shoppingQueries);
      }
    }
    return queries.toSet().toList(); // Remove duplicates
  }

  List<String> get followUpSuggestions {
    return aiAnalysis?.followUpSuggestions ?? [];
  }

  const SearchResult({
    this.aiAnalysis,
    required this.products,
  });

// Note: A fromJson for SearchResult is typically handled directly in the ApiService
// because it involves parsing 'aiAnalysis' and 'products' from the 'data' field
// of the main response, not from a single map passed to SearchResult.fromJson.
// However, if you had a scenario where SearchResult was nested, you'd add it.
}
