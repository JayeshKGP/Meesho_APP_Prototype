// lib/main.dart
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/ai_search_screen.dart';
import 'screens/my_orders_screen.dart';
import 'screens/account_screen.dart';

class MeeshoIcons {
  static const IconData meesho = Icons.storefront;
  static const IconData sharedProducts = Icons.share_outlined;
  static const IconData followedShops = Icons.store_mall_directory_outlined;
  static const IconData meeshoBalance = Icons.account_balance_wallet_outlined;
  static const IconData becomeSupplier = Icons.business_center_outlined;
  static const IconData language = Icons.language;
  static const IconData bank = Icons.account_balance;
  static const IconData payment = Icons.payment;
  static const IconData help = Icons.help_outline;
}

void main() {
  runApp(const MyApp());
}

final ThemeData meeshoAppTheme = ThemeData(
  primaryColor: const Color(0xFFf43397),
  hintColor: const Color(0xFF87255B),
  scaffoldBackgroundColor: Colors.white,
  fontFamily: 'Roboto',
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.white,
    elevation: 1.0,
    iconTheme: IconThemeData(color: Colors.grey[800]),
    actionsIconTheme: IconThemeData(color: Colors.grey[800]),
    titleTextStyle: TextStyle(
        color: Colors.grey[800], fontSize: 18, fontWeight: FontWeight.w500),
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    selectedItemColor: const Color(0xFFf43397),
    unselectedItemColor: Colors.grey[600],
    backgroundColor: Colors.white,
    type: BottomNavigationBarType.fixed,
    showUnselectedLabels: true,
    selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
    unselectedLabelStyle: const TextStyle(fontSize: 10),
    elevation: 8.0,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.grey[100],
    hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: const BorderSide(color: Color(0xFFf43397), width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF87255B),
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6.0),
      ),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
          foregroundColor: const Color(0xFFf43397),
          textStyle: const TextStyle(fontWeight: FontWeight.w500)
      )
  ),
  cardTheme: CardThemeData(
      elevation: 1.5,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0)
  ),
  dividerTheme: DividerThemeData(
    color: Colors.grey[200],
    thickness: 1,
  ),
  listTileTheme: ListTileThemeData(
    iconColor: Colors.grey[700],
    titleTextStyle: TextStyle(fontSize: 15, color: Colors.grey[850], fontWeight: FontWeight.w400),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: const Color(0xFFf43397).withOpacity(0.1),
    labelStyle: TextStyle(color: const Color(0xFFf43397).withOpacity(0.9), fontWeight: FontWeight.w500, fontSize: 13),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: const Color(0xFFf43397).withOpacity(0.3))
    ),
  ),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meesho Prototype',
      theme: meeshoAppTheme,
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const HomeScreen(),
    const CategoriesScreen(),
    const AiSearchScreen(),
    const MyOrdersScreen(),
    const AccountScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined), activeIcon: Icon(Icons.grid_view_sharp), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.travel_explore_outlined), activeIcon: Icon(Icons.shopping_bag_outlined), label: 'Dukandar'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), activeIcon: Icon(Icons.shopping_bag), label: 'My Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Account'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
