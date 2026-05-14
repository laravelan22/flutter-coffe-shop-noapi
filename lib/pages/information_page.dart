import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coffee_shop_flutter/pages/debug_page.dart';
import 'package:coffee_shop_flutter/pages/summary_page.dart';

class InformationPage extends StatefulWidget {
  final int totalPrice;

  const InformationPage({super.key, required this.totalPrice});

  @override
  State<InformationPage> createState() => _InformationPageState();
}

class _InformationPageState extends State<InformationPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _tableController = TextEditingController();

  // Tombol aktif hanya jika semua field terisi
  bool get _isFormFilled =>
      _nameController.text.trim().isNotEmpty &&
      _emailController.text.trim().isNotEmpty &&
      _phoneController.text.trim().isNotEmpty &&
      _tableController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _tableController.dispose();
    super.dispose();
  }

  String formatRupiah(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  Future<void> _saveProfileBuyer() async {
    final prefs = await SharedPreferences.getInstance();

    final Map<String, dynamic> profileBuyer = {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone_number': _phoneController.text.trim(),
      'table': _tableController.text.trim(),
      'payment_total': widget.totalPrice,
    };

    await prefs.setString('profile_buyer', jsonEncode(profileBuyer));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Information Payment",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              const Text(
                "The data is used for order process and delivery. Make sure you enter the valid data.",
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 20),

              // Name
              TextFormField(
                controller: _nameController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: "Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Nama tidak boleh kosong" : null,
              ),
              const SizedBox(height: 16),

              // Email
              TextFormField(
                controller: _emailController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.contains("@") ? null : "Email tidak valid",
              ),
              const SizedBox(height: 16),

              // Phone Number
              TextFormField(
                controller: _phoneController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: "Phone Number",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly, // hanya angka
                ],
                validator: (value) =>
                    value!.isEmpty ? "Nomor HP harus diisi" : null,
              ),
              const SizedBox(height: 16),

              // Table Number
              TextFormField(
                controller: _tableController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: "Table Number",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly, // hanya angka
                ],
                validator: (value) =>
                    value!.isEmpty ? "Nomor Meja harus diisi" : null,
              ),

              const SizedBox(height: 16),

              // Total + Tombol Pay
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.lightBlue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Total Payment",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'IDR ${formatRupiah(widget.totalPrice)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: _isFormFilled
                          ? () async {
                              if (_formKey.currentState!.validate()) {
                                await _saveProfileBuyer();

                                if (!mounted) return;

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const SummaryPage(),
                                  ),
                                );
                              }
                            }
                          : null, // disable jika form belum lengkap
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isFormFilled
                            ? Colors.lightBlue
                            : Colors.grey,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("Pay at Cashier"),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DebugPage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Open Debug Page"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
