// ignore_for_file: prefer_final_fields

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<File> _selectedMediaFiles = [];

  final TextEditingController _nameController = TextEditingController(text: 'Nike Air Max 270');
  final TextEditingController _priceController = TextEditingController(text: '85000');
  final TextEditingController _discountController = TextEditingController(text: '75000');
  final TextEditingController _stockController = TextEditingController(text: '50');

  String _selectedCategory = 'Men Shoes';

  /// Select Photos or Videos from Mobile Phone Gallery
  Future<void> _pickMediaFromGallery() async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      setState(() {
        _selectedMediaFiles.addAll(pickedFiles.map((x) => File(x.path)));
      });
    }
  }

  /// Select Video Clip from Mobile Phone Gallery
  Future<void> _pickVideoFromGallery() async {
    final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      setState(() {
        _selectedMediaFiles.add(File(video.path));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF5E42C2);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Add Product', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.black), onPressed: () => Navigator.pop(context)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Gallery Selector Horizontal Row
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ..._selectedMediaFiles.map((file) => Container(
                        width: 90,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          image: DecorationImage(image: FileImage(file), fit: BoxFit.cover),
                        ),
                      )),

                  // Plus Add Button (Triggers Mobile Phone Gallery)
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => Wrap(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.photo_library),
                              title: const Text('Pick Image from Phone Gallery'),
                              onTap: () {
                                Navigator.pop(context);
                                _pickMediaFromGallery();
                              },
                            ),
                            ListTile(
                              leading: const Icon(Icons.video_library),
                              title: const Text('Pick Video Reel from Phone Gallery'),
                              onTap: () {
                                Navigator.pop(context);
                                _pickVideoFromGallery();
                              },
                            ),
                          ],
                        ),
                      );
                    },
                    child: Container(
                      width: 90,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Center(child: Icon(Icons.add, size: 28, color: Colors.grey)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Form Inputs
            _buildInputGroup('Product Name', _nameController),
            const SizedBox(height: 16),

            _buildCategorySelector(),
            const SizedBox(height: 16),

            _buildInputGroup('Price', _priceController, prefix: '₦'),
            const SizedBox(height: 16),

            _buildInputGroup('Discount Price (Optional)', _discountController, prefix: '₦'),
            const SizedBox(height: 16),

            _buildInputGroup('Stock', _stockController),
            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: primaryPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product Published Successfully!')));
                  Navigator.pop(context);
                },
                child: const Text('Publish Product', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInputGroup(String label, TextEditingController controller, {String? prefix}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            prefixText: prefix,
            enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF5E42C2))),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Category', style: TextStyle(color: Colors.grey, fontSize: 12)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_selectedCategory, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
        const Divider(),
      ],
    );
  }
}