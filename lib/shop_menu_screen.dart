import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'globals.dart';
import 'create_menu_screen.dart';
import 'update_menu_screen.dart';

// Shop owner: list of my menu. Tap a food to edit or delete it.
class ShopMenuScreen extends StatefulWidget {
  const ShopMenuScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return _ShopMenuScreenState();
  }
}

class _ShopMenuScreenState extends State<ShopMenuScreen> {
  List<dynamic> _menu = [];

  @override
  void initState() {
    super.initState();
    _fetchMenu();
  }

  Future<void> _fetchMenu() async {
    // ?all=1 also shows food that is sold out
    final response = await http
        .get(Uri.parse('$baseUrl/shops/${currentShop!['id']}/menu?all=1'));
    if (!mounted) return;
    setState(() {
      _menu = json.decode(response.body);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Menu'),
      ),
      body: _menu.isEmpty
          ? const Center(child: Text('No menu yet. Press CREATE to add food.'))
          : ListView.builder(
              itemCount: _menu.length,
              itemBuilder: (context, index) {
                final food = _menu[index];
                final soldOut = food['available'] == 0;
                return Card(
                  child: ListTile(
                    leading: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.2,
                      child: foodImage(food['image']),
                    ),
                    title: Text(food['name']),
                    subtitle: Text(
                        '${toPrice(food['price']).toStringAsFixed(0)} Baht - ${food['category']}'),
                    trailing: soldOut
                        ? const Text(
                            'SOLD OUT',
                            style: TextStyle(
                                color: Colors.red, fontWeight: FontWeight.bold),
                          )
                        : const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  UpdateMenuScreen(id: food['id'])));
                    },
                  ),
                );
              },
            ),
      // CREATE button at the bottom of the page
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.deepOrange,
              padding: const EdgeInsets.all(16),
            ),
            onPressed: () {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const CreateMenuScreen()));
            },
            child: const Text('CREATE'),
          ),
        ),
      ),
    );
  }
}