// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../widgets/product_grid_item.dart'; // Corrected import
import '../models/product_model.dart';   // Corrected import

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy data for categories strip
    final List<Map<String, dynamic>> categoriesStrip = [
      {'icon': 'https://via.placeholder.com/50/FFC0CB/000000?Text=K', 'label': 'Kurtis'},
      {'icon': 'https://via.placeholder.com/50/ADD8E6/000000?Text=S', 'label': 'Sarees'},
      {'icon': 'https://via.placeholder.com/50/90EE90/000000?Text=K', 'label': 'Kids & Toys'},
      {'icon': 'https://via.placeholder.com/50/FFFFE0/000000?Text=W', 'label': 'Women'},
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 10,
        title: Row(
          children: [
            const CircleAvatar(
              backgroundImage: NetworkImage('https://via.placeholder.com/80?text=User'),
              radius: 16,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Hello, User', style: TextStyle(fontSize: 14, color: Colors.grey[700], fontWeight: FontWeight.normal)),
                Text('+917709174653', style: TextStyle(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.normal)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.favorite_border), onPressed: () {}),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(icon: const Icon(Icons.shopping_cart_outlined), onPressed: () {}),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: const Text('3', style: TextStyle(color: Colors.white, fontSize: 10), textAlign: TextAlign.center),
                ),
              )
            ],
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: TextField(
                      readOnly: true,
                      decoration: InputDecoration(
                          hintText: 'Search by Keyword or Product ID',
                          prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey[600]),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10)
                      ),
                      onTap: () { /* Navigate to search or show overlay */ },
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(Icons.camera_alt_outlined, color: Colors.grey[700], size: 26),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(0),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [const Color(0xFFfde2ee), const Color(0xFFfce8f1).withOpacity(0.5)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoStripItem(Icons.replay_circle_filled_outlined, "7 Days\nEasy Return"),
                _buildInfoStripItem(Icons.local_shipping_outlined, "Cash on\nDelivery"),
                _buildInfoStripItem(Icons.verified_outlined, "Lowest\nPrice"),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 85,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: categoriesStrip.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 15.0),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 25,
                        backgroundImage: NetworkImage(categoriesStrip[index]['icon']!),
                        backgroundColor: Colors.grey[200],
                      ),
                      const SizedBox(height: 6),
                      Text(categoriesStrip[index]['label']!, style: const TextStyle(fontSize: 11.5)),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: AspectRatio(
              aspectRatio: 16 / 7,
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Image.network(
                  'https://via.placeholder.com/800x350/FFD700/000000?Text=Mega+Blockbuster+Sale',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.red[50],
            child: Row(
              children: [
                Icon(Icons.timer_outlined, color: Colors.red[700], size: 20),
                const SizedBox(width: 8),
                Text("Sale Ends In ", style: TextStyle(color: Colors.red[700], fontWeight: FontWeight.bold)),
                const Spacer(),
                _buildTimerBox("07", "D"), const Text(" : "),
                _buildTimerBox("21", "H"), const Text(" : "),
                _buildTimerBox("55", "M"), const Text(" : "),
                _buildTimerBox("46", "S"),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text("Recently Viewed", style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 290,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: 4,
              itemBuilder: (context, index) {
                return SizedBox(
                  width: 170,
                  child: ProductGridItem(
                    product: Product(
                      id: 200 + index,
                      name: 'Recently Viewed Item ${index + 1}',
                      description: 'Popular choice',
                      fullDetails: 'Fabric: Cotton, Sizes available',
                      imageUrl: 'https://via.placeholder.com/300x400/E0E0E0/000000?Text=Product+${index+1}',
                      price: (200 + index * 75).toDouble(),
                    ),
                    onTap: () { print("Tapped on recently viewed product ${index+1}"); },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildInfoStripItem(IconData icon, String text) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFF87255B), size: 28),
        const SizedBox(height: 4),
        Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5, color: Colors.grey[700], height: 1.2)),
      ],
    );
  }

  Widget _buildTimerBox(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(3)
      ),
      child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
    );
  }
}

