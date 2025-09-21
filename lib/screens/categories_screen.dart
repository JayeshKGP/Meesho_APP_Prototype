// lib/screens/categories_screen.dart
import 'package:flutter/material.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> featuredCategories = [
      {'image': 'https://via.placeholder.com/150/FFC0CB/000000?Text=S', 'label': 'Smartphones'},
      {'image': 'https://via.placeholder.com/150/ADD8E6/000000?Text=T', 'label': 'Top Brands'},
      {'image': 'https://via.placeholder.com/150/90EE90/000000?Text=P', 'label': 'Premium Collection'},
    ];
    final List<Map<String, dynamic>> popularCategories = [
      {'image': 'https://via.placeholder.com/100/FFFACD/000000?Text=K', 'label': 'Kurtis & Dress'},
      {'image': 'https://via.placeholder.com/100/E6E6FA/000000?Text=S', 'label': 'Sarees'},
      {'image': 'https://via.placeholder.com/100/DDA0DD/000000?Text=W', 'label': 'Westernwear'},
      {'image': 'https://via.placeholder.com/100/F0E68C/000000?Text=J', 'label': 'Jewellery'},
      {'image': 'https://via.placeholder.com/100/F5DEB3/000000?Text=M', 'label': 'Men Fashion'},
      {'image': 'https://via.placeholder.com/100/FFE4C4/000000?Text=K', 'label': 'Kids'},
    ];

    final List<Map<String, dynamic>> sideBarCategories = [
      {'icon': Icons.star_border, 'label': 'Popular', 'selected': true},
      {'icon': Icons.woman_outlined, 'label': 'Kurti, Saree & Lehenga', 'selected': false},
      {'icon': Icons.watch_outlined, 'label': 'Women Western', 'selected': false},
      {'icon': Icons.diamond_outlined, 'label': 'Jewellery & Accessories', 'selected': false},
      {'icon': Icons.man_outlined, 'label': 'Men Fashion', 'selected': false},
      {'icon': Icons.child_care_outlined, 'label': 'Kids & Toys', 'selected': false},
      {'icon': Icons.chair_outlined, 'label': 'Home & Kitchen', 'selected': false},
      {'icon': Icons.health_and_safety_outlined, 'label': 'Beauty & Health', 'selected': false},
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Categories'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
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
                  decoration: BoxDecoration(color: Theme.of(context).primaryColor, shape: BoxShape.circle),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: const Text('3', style: TextStyle(color: Colors.white, fontSize: 10), textAlign: TextAlign.center),
                ),
              )
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Row(
        children: [
          Container(
            width: 90,
            color: Colors.grey[100],
            child: ListView.builder(
              itemCount: sideBarCategories.length,
              itemBuilder: (context, index) {
                final cat = sideBarCategories[index];
                return InkWell(
                  onTap: () { /* Handle category selection */ },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    decoration: BoxDecoration(
                      color: cat['selected'] as bool ? Colors.white : Colors.transparent,
                      border: cat['selected'] as bool
                          ? Border(left: BorderSide(color: Theme.of(context).primaryColor, width: 3))
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(cat['icon'] as IconData, size: 26, color: cat['selected'] as bool ? Theme.of(context).primaryColor : Colors.grey[700]),
                        const SizedBox(height: 4),
                        Text(cat['label'] as String, textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5, color: cat['selected'] as bool ? Theme.of(context).primaryColor : Colors.grey[700], height: 1.1)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12.0),
              children: [
                Text("POPULAR", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                Text("Featured On Meesho", style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: featuredCategories.length,
                  itemBuilder: (context, index) {
                    final cat = featuredCategories[index];
                    return Column(
                      children: [
                        Expanded(
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: Image.network(cat['image']!, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(cat['label']!, style: const TextStyle(fontSize: 12), textAlign: TextAlign.center),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text("All Popular", style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.9,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: popularCategories.length,
                  itemBuilder: (context, index) {
                    final cat = popularCategories[index];
                    return Column(
                      children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundImage: NetworkImage(cat['image']!),
                          backgroundColor: Colors.grey[200],
                        ),
                        const SizedBox(height: 6),
                        Text(cat['label']!, style: const TextStyle(fontSize: 11.5), textAlign: TextAlign.center),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
