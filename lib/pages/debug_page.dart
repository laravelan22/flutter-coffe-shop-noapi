import 'package:flutter/material.dart';
import 'package:shared_preferences_debugger/shared_preferences_debugger.dart';

class DebugPage extends StatelessWidget {
  const DebugPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Widget ini sudah berupa Scaffold lengkap dengan AppBar
    return const SharedPreferencesDebugPage();
  }
}
