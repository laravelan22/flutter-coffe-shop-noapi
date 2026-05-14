import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailPage extends StatefulWidget {
  final Map<String, dynamic> item;

  const DetailPage({Key? key, required this.item}) : super(key: key);

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _notesController.text = widget.item['notes'] ?? '';
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String formatRupiah(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String notes = _notesController.text.trim();

    widget.item['notes'] = notes;

    final String? cartJson = prefs.getString('cart_items');
    if (cartJson != null) {
      final List<dynamic> decoded = jsonDecode(cartJson);
      final List<Map<String, dynamic>> cartItems = decoded
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      for (var cartItem in cartItems) {
        if (cartItem['name'] == widget.item['name']) {
          cartItem['notes'] = notes;
          break;
        }
      }

      await prefs.setString('cart_items', jsonEncode(cartItems));
    }

    if (!mounted) return;

    // Tampilkan dialog animasi ceklis
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const _SuccessDialog(message: 'Catatan berhasil disimpan'),
    );

    // Tutup dialog + kembali ke OrderPage setelah 1.5 detik
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;
    Navigator.pop(context); // tutup dialog
    Navigator.pop(context); // kembali ke OrderPage
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.item['name'],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Rp ${formatRupiah(widget.item['price'] as int)}',
              style: const TextStyle(fontSize: 18, color: Colors.green),
            ),
            const SizedBox(height: 8),
            Text(
              'Jumlah: ${widget.item['qty']}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text('Notes', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 2),
            const Text(
              'Optional',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                hintText: 'Tulis catatan disini',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.note_alt_outlined, color: Colors.white),
              label: const Text(
                'Simpan Catatan',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: _saveNotes,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dialog animasi ceklis ──────────────────────────────────────────────────
class _SuccessDialog extends StatefulWidget {
  final String message;

  const _SuccessDialog({required this.message});

  @override
  State<_SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<_SuccessDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _checkAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // Lingkaran muncul dengan scale
    _scaleAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
    );

    // Ceklis muncul setelah lingkaran
    _checkAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Lingkaran hijau + ceklis
            ScaleTransition(
              scale: _scaleAnim,
              child: Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Color(0xFF4CAF50),
                  shape: BoxShape.circle,
                ),
                child: FadeTransition(
                  opacity: _checkAnim,
                  child: const Icon(Icons.check, color: Colors.white, size: 48),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Pesan
            FadeTransition(
              opacity: _checkAnim,
              child: Text(
                widget.message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
