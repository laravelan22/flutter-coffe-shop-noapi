import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coffee_shop_flutter/pages/order_page.dart';

void main() => runApp(const MyApp());

class CartStorage {
  static const _keyCartCount = 'cart_count';
  static const _keyTotalPrice = 'total_price';
  static const _keyCartItems = 'cart_items';

  static Future<void> saveCart({
    required List<Map<String, dynamic>> items,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    int count = 0;
    int total = 0;
    for (var item in items) {
      count += item['qty'] as int;
      total += (item['price'] as int) * (item['qty'] as int);
    }
    await prefs.setInt(_keyCartCount, count);
    await prefs.setInt(_keyTotalPrice, total);
    await prefs.setString(_keyCartItems, jsonEncode(items));
  }

  static Future<Map<String, dynamic>> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = prefs.getString(_keyCartItems) ?? '[]';
    final items = List<Map<String, dynamic>>.from(jsonDecode(itemsJson));
    int count = 0;
    int total = 0;
    for (var item in items) {
      count += item['qty'] as int;
      total += (item['price'] as int) * (item['qty'] as int);
    }
    return {'cartCount': count, 'totalPrice': total, 'items': items};
  }

  static Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCartCount);
    await prefs.remove(_keyTotalPrice);
    await prefs.remove(_keyCartItems);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: "A'coffe", home: HomePage());
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final SearchController _searchController = SearchController();
  int _cartCount = 0;
  int _totalPrice = 0;
  List<Map<String, dynamic>> _cartItems = [];

  // cart kosong = tombol disabled
  bool get _isCartEmpty => _cartItems.isEmpty;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final data = await CartStorage.loadCart();
    setState(() {
      _cartCount = data['cartCount'];
      _totalPrice = data['totalPrice'];
      _cartItems = data['items'];
    });
  }

  void _addToCart(int price, String name) async {
    setState(() {
      final existing = _cartItems.indexWhere((item) => item['name'] == name);
      if (existing != -1) {
        _cartItems[existing]['qty']++;
      } else {
        _cartItems.add({'name': name, 'price': price, 'qty': 1});
      }
    });
    await CartStorage.saveCart(items: _cartItems);
    await _loadCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("A'coffe")),
      bottomNavigationBar: _isCartEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3085d6),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Harga',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        Text(
                          'IDR ${_totalPrice.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),

                    // Tombol Order — hilang jika cart kosong
                    if (!_isCartEmpty)
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => OrderPage(
                                  cartCount: _cartCount,
                                  totalPrice: _totalPrice,
                                  cartItems: _cartItems,
                                ),
                              ),
                            ).then((_) => _loadCart());
                          },
                          borderRadius: BorderRadius.circular(12),
                          splashColor: const Color(0xFF3085d6).withOpacity(0.3),
                          highlightColor: const Color(
                            0xFF3085d6,
                          ).withOpacity(0.1),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                const Text(
                                  'Order',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3085d6),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '$_cartCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
      body: Stack(
        children: [
          SizedBox.expand(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.4, 0.4],
                  colors: [Color.fromARGB(255, 24, 23, 23), Colors.white],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: SearchBar(
                    controller: _searchController,
                    hintText: 'Search Coffee',
                    leading: const Icon(Icons.search),
                    trailing: [
                      IconButton(
                        onPressed: () => _searchController.clear(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                    onChanged: (value) => setState(() {}),
                  ),
                ),
                const ImageSection(),
                const CategorySection(),
                CardSection(onAdd: _addToCart),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ImageSection extends StatefulWidget {
  const ImageSection({super.key});

  @override
  State<ImageSection> createState() => _ImageSectionState();
}

class _ImageSectionState extends State<ImageSection> {
  int _currentIndex = 0;

  final List<String> _images = [
    'images/promo_kopi.png',
    'images/promo_kopi.png',
    'images/promo_kopi.png',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: CarouselSlider(
            options: CarouselOptions(
              height: 160,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 10),
              enlargeCenterPage: false,
              viewportFraction: 1.0,
              onPageChanged: (index, reason) {
                setState(() => _currentIndex = index);
              },
            ),
            items: _images.map((imagePath) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  imagePath,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_images.length, (index) {
            return Container(
              width: _currentIndex == index ? 16 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: _currentIndex == index
                    ? const Color(0xFF3085d6)
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class CategorySection extends StatefulWidget {
  const CategorySection({super.key});

  @override
  State<CategorySection> createState() => _CategorySectionState();
}

class _CategorySectionState extends State<CategorySection> {
  int _selectedIndex = 0;
  final List<String> _categories = ['All', 'Food', 'Drink'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: List.generate(_categories.length, (index) {
          final isSelected = _selectedIndex == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedIndex = index),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF3085d6) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF3085d6)
                      : Colors.grey.shade300,
                ),
              ),
              child: Text(
                _categories[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class CoffeeCard extends StatelessWidget {
  const CoffeeCard({
    super.key,
    required this.image,
    required this.name,
    required this.price,
    required this.priceValue,
    required this.onAdd,
  });

  final String image;
  final String name;
  final String price;
  final int priceValue;
  final Function(int price, String name) onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            child: Image.asset(
              image,
              width: double.infinity,
              height: 120,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
            child: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  price,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.black,
                  ),
                ),
                GestureDetector(
                  onTap: () => onAdd(priceValue, name),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3085d6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CardSection extends StatelessWidget {
  const CardSection({super.key, required this.onAdd});

  final Function(int price, String name) onAdd;

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> coffeeList = [
      {
        'image': 'images/promo_kopi.png',
        'name': 'Cappuccino',
        'price': 'Rp 25.000',
        'priceValue': 25000,
      },
      {
        'image': 'images/promo_kopi.png',
        'name': 'Latte',
        'price': 'Rp 22.000',
        'priceValue': 22000,
      },
      {
        'image': 'images/promo_kopi.png',
        'name': 'Espresso',
        'price': 'Rp 18.000',
        'priceValue': 18000,
      },
      {
        'image': 'images/promo_kopi.png',
        'name': 'Americano',
        'price': 'Rp 20.000',
        'priceValue': 20000,
      },
      {
        'image': 'images/promo_kopi.png',
        'name': 'Matcha Latte',
        'price': 'Rp 28.000',
        'priceValue': 28000,
      },
      {
        'image': 'images/promo_kopi.png',
        'name': 'V60',
        'price': 'Rp 30.000',
        'priceValue': 30000,
      },
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.78,
        ),
        itemCount: coffeeList.length,
        itemBuilder: (context, index) {
          final item = coffeeList[index];
          return CoffeeCard(
            image: item['image'],
            name: item['name'],
            price: item['price'],
            priceValue: item['priceValue'],
            onAdd: (price, name) => onAdd(price, name),
          );
        },
      ),
    );
  }
}
