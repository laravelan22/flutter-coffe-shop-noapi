import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coffee_shop_flutter/pages/information_page.dart';
import 'package:coffee_shop_flutter/pages/detail_page.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({
    super.key,
    required this.cartCount,
    required this.totalPrice,
    required this.cartItems,
  });

  final int cartCount;
  final int totalPrice;
  final List<Map<String, dynamic>> cartItems;

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final int taxFee = 2000;
  late List<Map<String, dynamic>> _cartItems;

  @override
  void initState() {
    super.initState();
    _cartItems = List<Map<String, dynamic>>.from(
      widget.cartItems.map((e) => Map<String, dynamic>.from(e)),
    );
    _loadCartFromPrefs();
  }

  String formatRupiah(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  Future<void> _loadCartFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartJson = prefs.getString('cart_items');
    if (cartJson != null) {
      final List<dynamic> decoded = jsonDecode(cartJson);
      setState(() {
        _cartItems = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
      });
    }
  }

  Future<void> _saveCartToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cart_items', jsonEncode(_cartItems));
    int count = 0;
    int total = 0;
    for (var item in _cartItems) {
      count += item['qty'] as int;
      total += (item['price'] as int) * (item['qty'] as int);
    }
    await prefs.setInt('cart_count', count);
    await prefs.setInt('total_price', total);
    await prefs.remove('cartItems');
  }

  int get totalPrice {
    int sum = 0;
    for (var item in _cartItems) {
      sum += (item['price'] as int) * (item['qty'] as int);
    }
    return sum;
  }

  int get cartCount {
    int count = 0;
    for (var item in _cartItems) {
      count += item['qty'] as int;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order')),
      body: Column(
        children: [
          // ── List item ──
          Expanded(
            child: _cartItems.isEmpty
                ? const Center(child: Text('Belum ada item di cart'))
                : Column(
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Ordered Items ($cartCount)',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                final prefs =
                                    await SharedPreferences.getInstance();
                                await prefs.remove('cart_items');
                                await prefs.remove('cart_count');
                                await prefs.remove('total_price');
                                setState(() => _cartItems.clear());
                              },
                            ),
                          ],
                        ),
                      ),

                      // Daftar item — custom Row, bukan ListTile
                      Expanded(
                        child: ListView.builder(
                          itemCount: _cartItems.length,
                          itemBuilder: (context, index) {
                            final item = _cartItems[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Icon kopi
                                  const Icon(
                                    Icons.coffee,
                                    color: Color(0xFF3085d6),
                                  ),
                                  const SizedBox(width: 12),

                                  // Nama + harga + notes (fleksibel)
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['name'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          'Rp ${formatRupiah(item['price'] as int)}',
                                        ),
                                        Text(
                                          (item['notes'] == null ||
                                                  (item['notes'] as String)
                                                      .isEmpty)
                                              ? 'No notes yet'
                                              : item['notes'],
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Qty control + Edit — pojok kanan
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      // [ - ] angka [ + ]
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _qtyButton(
                                            icon: Icons.remove,
                                            color: Colors.red,
                                            onPressed: () async {
                                              setState(() {
                                                if ((item['qty'] as int) > 1) {
                                                  item['qty'] =
                                                      (item['qty'] as int) - 1;
                                                } else {
                                                  _cartItems.removeAt(index);
                                                }
                                              });
                                              await _saveCartToPrefs();
                                            },
                                          ),
                                          Text(
                                            '${item['qty']}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF3085d6),
                                            ),
                                          ),
                                          _qtyButton(
                                            icon: Icons.add,
                                            color: Colors.green,
                                            onPressed: () async {
                                              setState(() {
                                                item['qty'] =
                                                    (item['qty'] as int) + 1;
                                              });
                                              await _saveCartToPrefs();
                                            },
                                          ),
                                        ],
                                      ),

                                      // Tombol Edit — geser ke kiri
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 24,
                                        ),
                                        child: GestureDetector(
                                          onTap: () async {
                                            await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    DetailPage(item: item),
                                              ),
                                            );

                                            // reload data setelah kembali dari halaman edit
                                            await _loadCartFromPrefs();
                                          },
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.edit,
                                                size: 13,
                                                color: Colors.blue,
                                              ),
                                              SizedBox(width: 2),
                                              Text(
                                                'Edit',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.blue,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
          ),

          // ── Order Summary ──
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Order Summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _summaryRow(
                  'Original Price',
                  'IDR ${formatRupiah(totalPrice)}',
                ),
                const SizedBox(height: 8),
                _summaryRow('Tax', 'IDR ${formatRupiah(taxFee)}'),
                const Divider(),
                _summaryRow(
                  'Total',
                  'IDR ${formatRupiah(totalPrice + taxFee)}',
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _cartItems.isEmpty
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => InformationPage(
                                  totalPrice: totalPrice + taxFee,
                                ),
                              ),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3085d6),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Continue Payment',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 18, color: color),
        onPressed: onPressed,
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
