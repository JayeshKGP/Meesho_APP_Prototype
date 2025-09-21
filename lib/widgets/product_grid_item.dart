// lib/widgets/product_grid_item.dart
import 'package:flutter/material.dart';
import '../models/product_model.dart';

class ProductGridItem extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductGridItem({super.key, required this.product, this.onTap});

  @override
  State<ProductGridItem> createState() => _ProductGridItemState();
}

class _ProductGridItemState extends State<ProductGridItem> {
  bool _isWishlisted = false;

  @override
  Widget build(BuildContext context) {
    double originalPrice = widget.product.price * 1.35;
    if (widget.product.originalPrice != null && widget.product.originalPrice! > widget.product.price) {
      originalPrice = widget.product.originalPrice!;
    }
    int discountPercentage = 0;
    if (originalPrice > widget.product.price) {
      discountPercentage = ((originalPrice - widget.product.price) / originalPrice * 100).round();
    }


    return Card(
      elevation: 1.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.0)),
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.all(0),
      child: InkWell(
        onTap: widget.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1 / 1.2,
                  child: Image.network(
                    widget.product.imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(child: CircularProgressIndicator(strokeWidth: 2, value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null));
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(color: Colors.grey[200], child: const Center(child: Icon(Icons.broken_image_outlined, color: Colors.grey, size: 30)));
                    },
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isWishlisted = !_isWishlisted;
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_isWishlisted ? '${widget.product.name} added to wishlist!' : '${widget.product.name} removed from wishlist.'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: CircleAvatar(
                        backgroundColor: Colors.white.withOpacity(0.75),
                        radius: 16,
                        child: Icon(
                          _isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: _isWishlisted ? Theme.of(context).primaryColor : Colors.grey[700],
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name,
                    style: TextStyle(fontSize: 13, color: Colors.grey[800], height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4.0),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '₹${widget.product.price.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 15.0, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                      if (originalPrice > widget.product.price) ...[
                        const SizedBox(width: 5),
                        Text(
                          '₹${originalPrice.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 11.0, color: Colors.grey[500],
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                      if (discountPercentage > 0 && widget.product.discountText == null) ...[
                        const SizedBox(width: 5),
                        Text(
                          '$discountPercentage% off',
                          style: TextStyle(fontSize: 11.0, color: Colors.orange.shade700, fontWeight: FontWeight.bold),
                        ),
                      ] else if (widget.product.discountText != null && widget.product.discountText!.isNotEmpty) ...[
                        const SizedBox(width: 5),
                        Text(widget.product.discountText!, style: TextStyle(fontSize: 11.0, color: Colors.orange.shade700, fontWeight: FontWeight.bold)),
                      ]
                    ],
                  ),
                  const SizedBox(height: 3.0),
                  Text(
                    "₹${(widget.product.price * 0.9).toStringAsFixed(0)} with 1 Special Offer",
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    'Free Delivery',
                    style: TextStyle(fontSize: 11.0, color: Colors.green[700], fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 5.0),
                  if(widget.product.reviewsSummary != null && widget.product.reviewsSummary!['average_rating_str'] != null)
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(color: Colors.green.shade600, borderRadius: BorderRadius.circular(3)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(widget.product.reviewsSummary!['average_rating_str'].toString(), style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
                            const Icon(Icons.star, color: Colors.white, size: 10.5),
                          ]),
                        ),
                        if(widget.product.reviewsSummary!['rating_count'] != null) ...[
                          const SizedBox(width: 4),
                          Text('(${widget.product.reviewsSummary!['rating_count']})', style: TextStyle(fontSize: 10.5, color: Colors.grey[600])),
                        ]
                      ],
                    )
                  else
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(3)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: const [
                            Text('N/A', style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
                            Icon(Icons.star_border, color: Colors.white, size: 10.5),
                          ]),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
