import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../models/product_model.dart';
import '../widgets/product_grid_item.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isWishlisted = false;
  String? _selectedSize;
  List<String> _availableSizes = [];
  List<String> _productImages = [];
  int _currentImageIndex = 0;
  List<Product> _peopleAlsoViewed = [];

  late final PageController _pageController;

  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isListeningForAI = false;
  bool _isProcessingAI = false;
  String? _audioPath;

  final String _sarvamApiKey = "<SARVAM_API_KEY>";
  final String _geminiApiKey = "<GEMINI_API_KEY>";
  final String _sarvamApiUrl = "https://api.sarvam.ai/speech-to-text-translate";
  final String _geminiApiUrl = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent";

  @override
  void initState() {
    super.initState();
    _isWishlisted = widget.product.isAddedToWishlist ?? false;
    _pageController = PageController(initialPage: 0);
    _parseProductDetails();
    _loadSimilarProductsPlaceholder();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  void _parseProductDetails() {
    _productImages = [];

    if (widget.product.imageUrl.isNotEmpty) {
      _productImages.add(widget.product.imageUrl);
    }

    if (widget.product.productImagesData != null &&
        widget.product.productImagesData!.isNotEmpty) {
      for (var imgData in widget.product.productImagesData!) {
        try {
          final String? url = (imgData is Map && imgData['url'] is String) ? imgData['url'] as String : null;
          if (url != null && url.isNotEmpty && !_productImages.contains(url)) {
            _productImages.add(url);
          }
        } catch (_) {
        }
      }
    } else if (widget.product.allImages != null && widget.product.allImages!.isNotEmpty) {
      for (String imgUrl in widget.product.allImages!) {
        if (imgUrl.isNotEmpty && !_productImages.contains(imgUrl)) {
          _productImages.add(imgUrl);
        }
      }
    }

    if (widget.product.imageUrl.isNotEmpty && !_productImages.contains(widget.product.imageUrl)) {
      _productImages.insert(0, widget.product.imageUrl);
    }

    final seen = <String>{};
    _productImages = _productImages.where((e) => seen.add(e)).toList();

    if (_productImages.isEmpty && widget.product.imageUrl.isNotEmpty) {
      _productImages.add(widget.product.imageUrl);
    }

    _availableSizes = [];
    final String fullDetails = widget.product.fullDetails ?? "";
    const String sizesKeyword = "Sizes:";
    final int sizesIndex = fullDetails.toLowerCase().indexOf(sizesKeyword.toLowerCase());
    if (sizesIndex != -1) {
      String sizesSubstring = fullDetails.substring(sizesIndex + sizesKeyword.length);
      int endOfSizes = sizesSubstring.indexOf("\n\n");
      if (endOfSizes == -1) endOfSizes = sizesSubstring.toLowerCase().indexOf("\ndispatch:");
      if (endOfSizes == -1) endOfSizes = sizesSubstring.toLowerCase().indexOf("\nnet quantity");
      if (endOfSizes == -1) endOfSizes = sizesSubstring.length;
      String relevantSizesText = sizesSubstring.substring(0, endOfSizes).trim();
      _availableSizes = relevantSizesText
          .split(RegExp(r"[,/\\\n]"))
          .map((s) => s.trim().replaceAll(RegExp(r"[^a-zA-Z0-9\-\. ]"), ""))
          .where((s) => s.isNotEmpty && s.length < 12)
          .toSet()
          .toList();
    }

    if (_availableSizes.isEmpty) {
      _availableSizes = ["IND-6", "IND-7", "IND-8", "IND-9", "S", "M", "L", "XL"];
    }

    if (_availableSizes.isNotEmpty) {
      _selectedSize = _availableSizes.first;
    }
  }

  void _loadSimilarProductsPlaceholder() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _peopleAlsoViewed = [
            Product(
              id: 1001,
              name: "Similar Stylish Flip-flop",
              description: "Comfortable and trendy",
              fullDetails: "Sizes: S, M, L",
              imageUrl: "https://via.placeholder.com/200x250/FFE0B2/000000?Text=Similar+1",
              price: (widget.product.price * 0.9).roundToDouble(),
              originalPrice: widget.product.price,
              discountText: "10% off",
              reviewsSummary: {"average_rating_str": "4.2", "rating_count": 150},
            ),
            Product(
              id: 1002,
              name: "Another Trendy Sandal",
              description: "Great for daily use",
              fullDetails: "Sizes: M, L, XL",
              imageUrl: "https://via.placeholder.com/200x250/C8E6C9/000000?Text=Similar+2",
              price: (widget.product.price * 1.1).roundToDouble(),
              originalPrice: (widget.product.price * 1.2).roundToDouble(),
              discountText: "₹50 off",
              reviewsSummary: {"average_rating_str": "4.0", "rating_count": 205},
            ),
            Product(
              id: 1003,
              name: "Fashion Footwear Choice",
              description: "Elegant design",
              fullDetails: "Sizes: S, L, XL",
              imageUrl: "https://via.placeholder.com/200x250/B3E5FC/000000?Text=Similar+3",
              price: (widget.product.price * 0.85).roundToDouble(),
              reviewsSummary: {"average_rating_str": "3.9", "rating_count": 98},
            ),
            Product(
              id: 1004,
              name: "Comfy Slip-on Sandal",
              description: "Perfect for outdoors",
              fullDetails: "Sizes: M, XL",
              imageUrl: "https://via.placeholder.com/200x250/F8BBD0/000000?Text=Similar+4",
              price: (widget.product.price * 1.05).roundToDouble(),
              originalPrice: (widget.product.price * 1.15).roundToDouble(),
              discountText: "5% off",
              reviewsSummary: {"average_rating_str": "4.5", "rating_count": 312},
            ),
          ];
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Product product = widget.product;

    String discountPercentageString = "";
    if (product.originalPrice != null && product.originalPrice! > product.price) {
      double discount = ((product.originalPrice! - product.price) / product.originalPrice!) * 100;
      discountPercentageString = "${discount.toStringAsFixed(0)}% off";
    }
    if (product.discountText != null && product.discountText!.isNotEmpty) {
      discountPercentageString = product.discountText!;
    }

    String colorHighlight = "N/A";
    String materialHighlight = "N/A";
    String patternHighlight = "N/A";
    String netQuantityHighlight = "N/A";

    if (product.productAttributes != null) {
      for (String attr in product.productAttributes!) {
        final lower = attr.toLowerCase();
        if (lower.contains("color")) {
          final parts = attr.split(':');
          colorHighlight = parts.length > 1 ? parts.sublist(1).join(':').trim() : attr.trim();
        }
        if (lower.contains("material")) {
          final parts = attr.split(':');
          materialHighlight = parts.length > 1 ? parts.sublist(1).join(':').trim() : attr.trim();
        }
        if (lower.contains("pattern")) {
          final parts = attr.split(':');
          patternHighlight = parts.length > 1 ? parts.sublist(1).join(':').trim() : attr.trim();
        }
      }
    }

    if ((product.fullDetails ?? "").isNotEmpty) {
      final fd = product.fullDetails!;
      Map<String, RegExp> highlightPatterns = {
        "Color": RegExp(r"Color:\s*([^\n,]+)", caseSensitive: false),
        "Material": RegExp(r"Material:\s*([^\n,]+)", caseSensitive: false),
        "Pattern": RegExp(r"Pattern:\s*([^\n,]+)", caseSensitive: false),
        "Net Quantity (N)": RegExp(r"Net Quantity \(N\):\s*([^\n,]+)", caseSensitive: false),
        "Fabric": RegExp(r"Fabric:\s*([^\n,]+)", caseSensitive: false),
        "Sleeve Length": RegExp(r"Sleeve Length:\s*([^\n,]+)", caseSensitive: false),
      };
      if (colorHighlight == "N/A") {
        colorHighlight = highlightPatterns["Color"]?.firstMatch(fd)?.group(1)?.trim() ?? "N/A";
      }
      if (materialHighlight == "N/A") {
        materialHighlight = highlightPatterns["Material"]?.firstMatch(fd)?.group(1)?.trim()
            ?? highlightPatterns["Fabric"]?.firstMatch(fd)?.group(1)?.trim() ?? "N/A";
      }
      if (patternHighlight == "N/A") {
        patternHighlight = highlightPatterns["Pattern"]?.firstMatch(fd)?.group(1)?.trim() ?? "N/A";
      }
      if (netQuantityHighlight == "N/A") {
        netQuantityHighlight = highlightPatterns["Net Quantity (N)"]?.firstMatch(fd)?.group(1)?.trim() ?? "N/A";
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          product.name ?? '',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(
            icon: Icon(_isWishlisted ? Icons.favorite : Icons.favorite_border, color: _isWishlisted ? Colors.pinkAccent : null),
            onPressed: () => setState(() => _isWishlisted = !_isWishlisted),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(icon: const Icon(Icons.shopping_cart_outlined), onPressed: () {}),
              Positioned(
                top: 8, right: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(color: theme.primaryColor, borderRadius: BorderRadius.circular(8)),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: const Text('3', style: TextStyle(color: Colors.white, fontSize: 10), textAlign: TextAlign.center),
                ),
              )
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_productImages.isNotEmpty)
              Container(
                height: MediaQuery.of(context).size.width * 0.95,
                color: Colors.grey[200],
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    PageView.builder(
                      controller: _pageController,
                      itemCount: _productImages.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentImageIndex = index;
                        });
                      },
                      itemBuilder: (context, itemIndex) {
                        return Container(
                          width: MediaQuery.of(context).size.width,
                          color: Colors.white,
                          child: Center(
                            child: Image.network(
                              _productImages[itemIndex],
                              fit: BoxFit.contain,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const Center(child: CircularProgressIndicator(strokeWidth: 2.0));
                              },
                              errorBuilder: (context, error, stackTrace) =>
                              const Center(child: Icon(Icons.broken_image_outlined, size: 50, color: Colors.grey)),
                            ),
                          ),
                        );
                      },
                    ),
                    if (_productImages.length > 1)
                      Positioned(
                        bottom: 12.0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: _productImages.asMap().entries.map((entry) {
                            final bool active = _currentImageIndex == entry.key;
                            return GestureDetector(
                              onTap: () {
                                _pageController.animateToPage(entry.key, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                                setState(() => _currentImageIndex = entry.key);
                              },
                              child: Container(
                                width: active ? 10.0 : 8.0,
                                height: active ? 10.0 : 8.0,
                                margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: (Theme.of(context).brightness == Brightness.dark ? Colors.white : theme.primaryColor)
                                      .withOpacity(active ? 0.9 : 0.4),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              )
            else
              Container(
                height: MediaQuery.of(context).size.width * 0.95,
                color: Colors.grey[200],
                child: const Center(child: Icon(Icons.image_not_supported_outlined, size: 60, color: Colors.grey)),
              ),

            if (_productImages.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${_productImages.length} Similar Products", style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 60,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _productImages.length,
                        itemBuilder: (context, index) {
                          bool isSelected = index == _currentImageIndex;
                          return GestureDetector(
                            onTap: () {
                              _pageController.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                              setState(() {
                                _currentImageIndex = index;
                              });
                            },
                            child: Container(
                              width: 60,
                              margin: const EdgeInsets.only(right: 8.0),
                              decoration: BoxDecoration(
                                border: Border.all(color: isSelected ? theme.primaryColor : Colors.grey.shade300, width: isSelected ? 2 : 1),
                                borderRadius: BorderRadius.circular(4),
                                image: DecorationImage(
                                  image: NetworkImage(_productImages[index]),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name ?? '', style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.normal, color: Colors.black87, height: 1.3)),
                  const SizedBox(height: 4),

                  const SizedBox(height: 16),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text('₹${product.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black)),
                      const SizedBox(width: 10),
                      if (product.originalPrice != null && product.originalPrice! > product.price)
                        Text('₹${product.originalPrice!.toStringAsFixed(0)}', style: TextStyle(fontSize: 15, color: Colors.grey[500], decoration: TextDecoration.lineThrough)),
                      const SizedBox(width: 10),
                      if (discountPercentageString.isNotEmpty)
                        Text(discountPercentageString, style: TextStyle(fontSize: 15, color: Colors.green.shade700, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 6),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.green.shade200)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("Discount Applied", style: TextStyle(color: Colors.green.shade800, fontSize: 11, fontWeight: FontWeight.w500)),
                        const SizedBox(width: 4),
                        Icon(Icons.check_circle, color: Colors.green.shade700, size: 13),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (product.specialOffers?['display_text'] != null)
                    Text(product.specialOffers!['display_text'], style: TextStyle(color: Colors.orange.shade800, fontSize: 12.5, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  if (product.dealDetails?['end_time'] != null)
                    Text("Deal ends in 01h : 38m : 45s", style: TextStyle(color: Colors.red.shade700, fontSize: 11.5, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 10),

                  if(product.shippingDetails?['show_free_delivery'] == true)
                    Text("Free Delivery", style: TextStyle(color: Colors.green.shade700, fontSize: 13.5, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(3)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(product.reviewsSummary?['average_rating_str']?.toString() ?? "N/A", style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 3),
                            const Icon(Icons.star, color: Colors.white, size: 13),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text("${product.reviewsSummary?['rating_count']?.toString() ?? '0'} ratings & ${product.reviewsSummary?['review_count']?.toString() ?? '0'} reviews", style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    ],
                  ),
                  const Divider(height: 30, thickness: 0.8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildServiceGuaranteeItem(Icons.replay_circle_filled_outlined, "7 Days\nEasy Return", theme.primaryColor),
                      _buildServiceGuaranteeItem(Icons.local_shipping_outlined, "Cash on\nDelivery", Colors.blue.shade700),
                      _buildServiceGuaranteeItem(Icons.verified_user_outlined, "Lowest\nPrice", Colors.orange.shade700),
                    ],
                  ),
                  const Divider(height: 30, thickness: 0.8),

                  Text("Select Size", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10.0,
                    runSpacing: 10.0,
                    children: _availableSizes.map((size) {
                      final bool isSelected = _selectedSize == size;
                      return ChoiceChip(
                        label: Text(size),
                        selected: isSelected,
                        onSelected: (selected) => setState(() => _selectedSize = selected ? size : _selectedSize),
                        selectedColor: theme.primaryColor.withOpacity(0.12),
                        labelStyle: TextStyle(
                          color: isSelected ? theme.primaryColorDark : Colors.black87,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                          side: BorderSide(
                            color: isSelected ? theme.primaryColor : Colors.grey.shade400,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(onPressed: () {}, child: Text("Size Chart", style: TextStyle(color: theme.primaryColor))),
                  ),
                  const Divider(height: 24, thickness: 0.8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Sold by PARI. ENTERPRISES.", style: TextStyle(fontSize: 14.5)),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                decoration: BoxDecoration(color: Colors.blueGrey.shade700, borderRadius: BorderRadius.circular(3)),
                                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                                  Text("3.8", style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
                                  Icon(Icons.star, color: Colors.white, size: 10.5),
                                ]),
                              ),
                              const SizedBox(width: 5),
                              Text("(1.2k+ ratings)", style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                            ],
                          )
                        ],
                      ),
                      OutlinedButton(
                        onPressed: (){},
                        child: Text("View Shop", style: TextStyle(color: theme.primaryColor)),
                        style: OutlinedButton.styleFrom(side: BorderSide(color: theme.primaryColor.withOpacity(0.4))),
                      ),
                    ],
                  ),
                  const Divider(height: 30, thickness: 0.8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Product Highlights", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      TextButton(onPressed: (){}, child: const Text("COPY")),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildHighlightRow("Color", colorHighlight, context),
                  _buildHighlightRow("Material", materialHighlight, context),
                  _buildHighlightRow("Pattern", patternHighlight, context),
                  _buildHighlightRow("Net Quantity (N)", netQuantityHighlight, context),
                  const Divider(height: 30, thickness: 0.8),

                  _buildCustomerRatings(product, theme),
                  const SizedBox(height: 16),
                  const Divider(height: 24, thickness: 0.8),
                ],
              ),
            ),

            if (_peopleAlsoViewed.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 12.0),
                child: Text("PEOPLE ALSO VIEWED", style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: Colors.grey[850])),
              ),
              SizedBox(
                height: 300,
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  scrollDirection: Axis.horizontal,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    childAspectRatio: 1.5,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: _peopleAlsoViewed.length,
                  itemBuilder: (context, index) {
                    return SizedBox(
                      width: MediaQuery.of(context).size.width * 0.45,
                      child: ProductGridItem(
                        product: _peopleAlsoViewed[index],
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => ProductDetailScreen(product: _peopleAlsoViewed[index])),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isProcessingAI ? null : _handleFabTap,
        backgroundColor: theme.primaryColor,
        tooltip: 'Ask AI Assistant',
        child: _buildFabIcon(),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.25), spreadRadius: 0, blurRadius: 6, offset: const Offset(0,-2))],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add_shopping_cart_outlined),
                label: const Text("ADD TO CART"),
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.primaryColor,
                  side: BorderSide(color: theme.primaryColor),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                label: const Text("BUY NOW", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceGuaranteeItem(IconData icon, String text, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 26, color: color.withOpacity(0.85)),
        const SizedBox(height: 5),
        Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5, color: Colors.grey[700], height: 1.15)),
      ],
    );
  }

  Widget _buildHighlightRow(String title, String value, BuildContext context) {
    if (value == "N/A" || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.3,
            child: Text(title, style: TextStyle(fontSize: 13.5, color: Colors.grey[600])),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13.5, color: Colors.black87, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerRatings(Product product, ThemeData theme) {
    final reviewsSummary = product.reviewsSummary as Map<String, dynamic>?;
    if (reviewsSummary == null) return const SizedBox.shrink();
    final String averageRatingStr = reviewsSummary['average_rating_str']?.toString() ?? "0.0";
    final int totalRatings = (reviewsSummary['rating_count'] as num?)?.toInt() ?? 0;
    final int totalReviews = (reviewsSummary['review_count'] as num?)?.toInt() ?? 0;
    final Map<String, dynamic>? ratingCountMap = (reviewsSummary['rating_count_map'] is Map) ? Map<String, dynamic>.from(reviewsSummary['rating_count_map']) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Customer Ratings & Reviews", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text(averageRatingStr, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.green)),
                    const SizedBox(width: 3),
                    const Icon(Icons.star, color: Colors.green, size: 28),
                  ],
                ),
                Text("$totalRatings ratings", style: TextStyle(fontSize: 11.5, color: Colors.grey[600])),
                Text("$totalReviews reviews", style: TextStyle(fontSize: 11.5, color: Colors.grey[600])),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                children: [
                  if (ratingCountMap != null && totalRatings > 0) ...[
                    _buildRatingBar("5", (ratingCountMap['5'] as num?)?.toInt() ?? 0, totalRatings, Colors.green),
                    _buildRatingBar("4", (ratingCountMap['4'] as num?)?.toInt() ?? 0, totalRatings, Colors.lightGreen.shade600),
                    _buildRatingBar("3", (ratingCountMap['3'] as num?)?.toInt() ?? 0, totalRatings, Colors.yellow.shade700),
                    _buildRatingBar("2", (ratingCountMap['2'] as num?)?.toInt() ?? 0, totalRatings, Colors.orange.shade600),
                    _buildRatingBar("1", (ratingCountMap['1'] as num?)?.toInt() ?? 0, totalRatings, Colors.red.shade600),
                  ] else Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text("No rating details available.", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  )
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8.0,
          runSpacing: 6.0,
          children: [
            Chip(label: const Text("Ok-Ok Comfort (67)", style: TextStyle(fontSize: 11)), backgroundColor: theme.primaryColor.withOpacity(0.08), padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0), visualDensity: VisualDensity.compact),
            Chip(label: const Text("Good Size/Fit", style: TextStyle(fontSize: 11)), backgroundColor: theme.primaryColor.withOpacity(0.08), padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0), visualDensity: VisualDensity.compact),
            Chip(label: const Text("Good Colour", style: TextStyle(fontSize: 11)), backgroundColor: theme.primaryColor.withOpacity(0.08), padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0), visualDensity: VisualDensity.compact),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 70,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildReviewImage("https://via.placeholder.com/150/FFCA28/000000?Text=ReviewImg1"),
              _buildReviewImage("https://via.placeholder.com/150/AED581/000000?Text=ReviewImg2"),
              _buildReviewImage("https://via.placeholder.com/150/90CAF9/000000?Text=ReviewImg3"),
              Container(
                width: 70, height: 70, margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(4)),
                child: Center(child: Text("+63\nMore", textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey[700], fontWeight: FontWeight.w500))),
              )
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildIndividualReviewItem("Riyaz A.", "5", "Posted 11 days ago", "Family happy to this product ❤️😊", "https://via.placeholder.com/100/4DB6AC/FFFFFF?Text=User1", theme),
        const Divider(height: 1, indent: 16, endIndent: 16),
        _buildIndividualReviewItem("A***n K**r", "4", "Posted 17 Jun", "The order no 6 bt came 7 quality is good bt the no lvt wrong.", "https://via.placeholder.com/100/FFB74D/FFFFFF?Text=User2", theme),
        const SizedBox(height: 10),
        Center(
          child: OutlinedButton(
            onPressed: () {},
            child: Text("View All Reviews (${totalReviews > 0 ? totalReviews : '...'})"),
            style: OutlinedButton.styleFrom(foregroundColor: theme.primaryColor, side: BorderSide(color: theme.primaryColor.withOpacity(0.5))),
          ),
        ),
      ],
    );
  }

  Widget _buildRatingBar(String label, int count, int total, Color color) {
    double percentage = total > 0 ? (count / total) : 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        children: [
          SizedBox(width: 15, child: Text(label, style: TextStyle(fontSize: 10.5, color: Colors.grey[700]))),
          const SizedBox(width: 2),
          const Icon(Icons.star, color: Colors.grey, size: 10),
          const SizedBox(width: 8),
          Expanded(
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 7,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(width: 30, child: Text(count.toString(), style: TextStyle(fontSize: 10.5, color: Colors.grey[700]))),
        ],
      ),
    );
  }

  Widget _buildReviewImage(String imageUrl) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.network(imageUrl, width: 70, height: 70, fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(width: 70, height:70, color: Colors.grey[100], child: const Icon(Icons.broken_image_outlined, color: Colors.grey, size: 24)),
        ),
      ),
    );
  }

  Widget _buildIndividualReviewItem(String username, String rating, String timeAgo, String reviewText, String? reviewerImageUrl, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(3)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(rating, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  const Icon(Icons.star, color: Colors.white, size: 10),
                ]),
              ),
              const SizedBox(width: 8),
              Text(username, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              const Spacer(),
              Text(timeAgo, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(reviewText, style: TextStyle(fontSize: 13.5, color: Colors.grey[850], height: 1.35))),
              if (reviewerImageUrl != null) ...[
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.network(reviewerImageUrl, width: 60, height: 60, fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(width: 60, height:60, color: Colors.grey[100], child: const Icon(Icons.person_outline, color: Colors.grey, size: 24)),
                  ),
                )
              ]
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.thumb_up_alt_outlined, size: 17, color: Colors.grey[600]),
              const SizedBox(width: 5),
              Text("Helpful", style: TextStyle(fontSize: 12.5, color: Colors.grey[700])),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFabIcon() {
    if (_isProcessingAI) {
      return const Padding(
        padding: EdgeInsets.all(12.0),
        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
      );
    }
    if (_isListeningForAI) {
      return const Icon(Icons.stop, color: Colors.white, size: 30);
    }
    return const Icon(Icons.mic, color: Colors.white, size: 28);
  }

  Future<void> _handleFabTap() async {
    PermissionStatus status = await Permission.microphone.request();
    if (status.isGranted) {
      if (_isListeningForAI) {
        await _stopAndProcessAudio();
      } else {
        await _startRecording();
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission is required to ask questions.')),
      );
    }
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getTemporaryDirectory();
        _audioPath = '${directory.path}/question_${DateTime.now().millisecondsSinceEpoch}.wav';
        await _audioRecorder.start(const RecordConfig(encoder: AudioEncoder.wav), path: _audioPath!);
        setState(() => _isListeningForAI = true);
      }
    } catch (e) {
      print("Error starting recording: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error starting recording: ${e.toString()}')));
    }
  }

  Future<void> _stopAndProcessAudio() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isListeningForAI = false;
        _isProcessingAI = true;
      });

      if (path != null) {
        _audioPath = path;
        await _transcribeAudioSarvam(_audioPath!);
      } else {
        setState(() => _isProcessingAI = false);
      }
    } catch (e) {
      print("Error stopping/processing audio: $e");
      setState(() => _isProcessingAI = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error processing audio: ${e.toString()}')));
    }
  }

  Future<void> _transcribeAudioSarvam(String filePath) async {
    File audioFile = File(filePath);
    if (!await audioFile.exists()) {
      setState(() => _isProcessingAI = false);
      return;
    }

    try {
      var request = http.MultipartRequest('POST', Uri.parse(_sarvamApiUrl));
      request.headers['api-subscription-key'] = _sarvamApiKey;
      request.fields['model'] = 'saaras:v2.5';
      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      print("sarvam called");
      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        String? transcript = decodedResponse?['transcript'] as String?;
        if (transcript != null && transcript.isNotEmpty) {
          await _getSalespersonResponse(transcript);
        } else {
          throw Exception("Transcription returned empty.");
        }
      } else {
        throw Exception('Sarvam AI STT failed with status ${response.statusCode}');
      }
    } catch (e) {
      print("Error transcribing with Sarvam AI: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not understand: ${e.toString()}')));
      setState(() => _isProcessingAI = false);
    } finally {
      if (await audioFile.exists()) {
        try { await audioFile.delete(); } catch (_) {}
      }
    }
  }

  Future<void> _getSalespersonResponse(String customerQuery) async {
    if (_geminiApiKey == "YOUR_GEMINI_API_KEY_HERE" || _geminiApiKey.isEmpty) {
      const dummyResponse = "Of course! This is a fantastic choice. It's made from a very durable material and comes with a 7-day easy return policy, so you can buy with confidence.";
      await Future.delayed(const Duration(seconds: 2));
      _showAiResponseBottomSheet(dummyResponse);
      await _speak(dummyResponse);
      setState(() => _isProcessingAI = false);
      return;
    }

    final product = widget.product;
    final prompt = """You are a helpful and expert e-commerce salesperson. A customer is looking at a product and has a question.
    Be friendly, concise, and helpful. Do not make up information that isn't provided. If the answer isn't in the product details, say you don't have that specific information but highlight other great features.
    Keep it in 2 line short.
    PRODUCT NAME: ${product.name ?? 'N/A'}
    PRODUCT DESCRIPTION: ${product.description ?? 'N/A'}
    PRICE: ₹${product.price}
    PRODUCT DETAILS: ${product.fullDetails ?? 'N/A'}

    CUSTOMER'S QUESTION: "$customerQuery"

    YOUR RESPONSE:""";

    try {
      final response = await http.post(
        Uri.parse('$_geminiApiUrl?key=$_geminiApiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'contents': [{'parts': [{'text': prompt}]}]}),
      );

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        final String salesResponse = decodedResponse?['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? "I'm sorry, I couldn't generate a response right now.";
        _showAiResponseBottomSheet(salesResponse);
        print("Response geminier");
        print(salesResponse);
        await _speak(salesResponse);
      } else {
        final errorResponse = "I'm having a little trouble finding that information. Could you try asking in a different way?";
        _showAiResponseBottomSheet(errorResponse);
        await _speak(errorResponse);
      }
    } catch (e) {
      final errorResponse = "It seems I'm unable to connect at the moment. Please check your connection and try again.";
      _showAiResponseBottomSheet(errorResponse);
      await _speak(errorResponse);
    } finally {
      if (mounted) setState(() => _isProcessingAI = false);
    }
  }

  Future<void> _speak(String text) async {
    print("speech called");
    const String sarvamApiKey = "<SARVAM_API_KEY>";
    const String apiUrl = "https://api.sarvam.ai/text-to-speech";

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("🤖 Generating AI voice...")),
    );

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'api-subscription-key': sarvamApiKey,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "text": text,
          "target_language_code": "en-IN",
          "speaker": "anushka",
          "model": "bulbul:v2"
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedResponse = jsonDecode(response.body);

        final List<dynamic>? audiosList = decodedResponse['audios'];

        if (audiosList != null && audiosList.isNotEmpty) {
          final String base64AudioString = audiosList[0];

          final audioBytes = base64Decode(base64AudioString);

          final tempDir = await getTemporaryDirectory();
          final filePath = '${tempDir
              .path}/bulbul_v2_output.wav';
          final file = File(filePath);
          await file.writeAsBytes(audioBytes);

          debugPrint("Audio saved temporarily to: $filePath");

          final audioPlayer = AudioPlayer();
          await audioPlayer.setFilePath(filePath);
          audioPlayer.play();

          audioPlayer.playbackEventStream.listen((_) {}, onDone: () {
            audioPlayer.dispose();
          });
        }

      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['detail'] ?? 'Unknown API error';
        debugPrint("Sarvam API Error: ${response.statusCode} - $errorMessage");
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error generating audio: $errorMessage")),
          );
        }
      }
    } catch (e) {
      debugPrint("An exception occurred: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("An error occurred: $e")),
        );
      }
    }
  }

  void _showAiResponseBottomSheet(String response) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.psychology_alt_outlined, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 10),
                  Text("AI Sales Assistant", style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
              const Divider(height: 24),
              Flexible(
                child: SingleChildScrollView(
                    child: Text(response, style: const TextStyle(fontSize: 16, height: 1.4))
                ),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: () => Navigator.pop(context), child: const Text("CLOSE")),
              ),
            ],
          ),
        );
      },
    );
  }
}