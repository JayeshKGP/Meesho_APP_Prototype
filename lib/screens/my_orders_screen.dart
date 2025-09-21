// lib/screens/my_orders_screen.dart
import 'package:flutter/material.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My Orders'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: TextField(
                      decoration: InputDecoration(
                          hintText: 'Search orders',
                          prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey[600]),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0)
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                TextButton.icon(
                  icon: Icon(Icons.filter_list, size: 20, color: Theme.of(context).hintColor),
                  label: Text('Filters', style: TextStyle(color: Theme.of(context).hintColor)),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Image.network(
                'https://via.placeholder.com/200x150/E8EAF6/000000?Text=No+Orders+Illustration',
                height: 150,
              ),
              const SizedBox(height: 24),
              const Text(
                'You haven\'t placed any orders',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'All your orders will appear here',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  print("View Products Tapped");
                },
                child: const Text('View Products'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
