import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'globals.dart';
import 'profile_screen.dart';

// Shop owner: edit shop name, description and photo
class EditShopScreen extends StatefulWidget {
  const EditShopScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return EditShopScreenState();
  }
}

class EditShopScreenState extends State<EditShopScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();
  bool _isOpen = true;

  @override
  void initState() {
    super.initState();
    _fetchShop();
  }

  Future<void> _fetchShop() async {
    final url = Uri.parse('$baseUrl/shops/${currentShop!['id']}');
    final response = await http.get(url);
    if (!mounted) return;
    if (response.statusCode == 200) {
      final shopData = jsonDecode(response.body);
      _loadShopData(shopData);
    } else {
      _showSnackBar('Failed to fetch shop data');
    }
  }

  void _loadShopData(Map<String, dynamic> shopData) {
    _nameController.text = shopData['name'] ?? '';
    _descriptionController.text = shopData['description'] ?? '';
    _imageController.text = shopData['image'] ?? '';
    _isOpen = shopData['is_open'] == 1;
    setState(() {});
  }

  Future<void> _update() async {
    final url = Uri.parse('$baseUrl/shops/${currentShop!['id']}');
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({
      'name': _nameController.text,
      'description': _descriptionController.text,
      'image': _imageController.text,
      'is_open': _isOpen, // keep open / closed the same
    });
    final res = await http.put(url, headers: headers, body: body);
    if (!mounted) return;
    if (res.statusCode == 200) {
      currentShop = jsonDecode(res.body);
      _showSnackBar('Update shop success');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfileScreen(),
        ),
      );
    } else {
      _showSnackBar('Error updating shop');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Shop'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(children: [
            // Shop photo preview (changes when the URL changes)
            SizedBox(
              height: 160,
              child: foodImage(_imageController.text, icon: Icons.store),
            ),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Shop Name'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your shop name';
                } else {
                  return null;
                }
              },
            ),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 2,
            ),
            TextFormField(
              controller: _imageController,
              decoration:
                  const InputDecoration(labelText: 'Shop Photo (picture URL)'),
              onChanged: (value) {
                setState(() {});
              },
            ),
            const SizedBox(
              height: 20,
            ),
            SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _update();
                      }
                    },
                    child: const Text('SAVE')))
          ]),
        ),
      ),
    );
  }
}