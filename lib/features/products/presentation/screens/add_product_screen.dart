// ignore_for_file: unnecessary_import, deprecated_member_use, unused_field

import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SelectedImageData {
  final String path;
  final String name;
  final Uint8List bytes;

  SelectedImageData({
    required this.path,
    required this.name,
    required this.bytes,
  });
}

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;
  final ImagePicker _picker = ImagePicker();

  // Form State
  String _productType = 'physical'; // 'physical' or 'digital'
  String _selectedCategory = 'Footwear'; // Default category
  final List<String> _categories = [
    'Footwear',
    'Clothing',
    'Electronics',
    'Digital Goods',
    'Accessories',
    'General',
  ];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _discountPriceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController(text: '1');

  // Dynamic Product Link
  String _generatedLink = '';

  // Media Files picked from Gallery
  final List<SelectedImageData> _selectedImages = [];
  XFile? _selectedVideo;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _generateUniqueShareLink();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _discountPriceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _generateUniqueShareLink() {
    final randomCode = Random().nextInt(900000) + 100000;
    setState(() {
      _generatedLink = 'https://markethub.ng/p/PRD-$randomCode';
    });
  }

  double? _parsePriceString(String text) {
    final cleaned = text.replaceAll(',', '').trim();
    return double.tryParse(cleaned);
  }

  Future<void> _pickImagesFromGallery() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(imageQuality: 80);
      if (images.isNotEmpty) {
        for (var image in images) {
          final bytes = await image.readAsBytes();
          setState(() {
            _selectedImages.add(
              SelectedImageData(
                path: image.path,
                name: image.name,
                bytes: bytes,
              ),
            );
          });
        }
      }
    } catch (e) {
      _showSnackBar('Error selecting images: $e', isError: true);
    }
  }

  Future<void> _pickVideoFromGallery() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 2),
      );
      if (video != null) {
        setState(() {
          _selectedVideo = video;
        });
      }
    } catch (e) {
      _showSnackBar('Error selecting video: $e', isError: true);
    }
  }

  Future<void> _publishProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImages.isEmpty) {
      _showSnackBar('Please select at least one product image from your gallery', isError: true);
      return;
    }

    final double? parsedPrice = _parsePriceString(_priceController.text);
    if (parsedPrice == null) {
      _showSnackBar('Please enter a valid numeric price', isError: true);
      return;
    }

    double? parsedDiscountPrice;
    if (_discountPriceController.text.trim().isNotEmpty) {
      parsedDiscountPrice = _parsePriceString(_discountPriceController.text);
      if (parsedDiscountPrice == null) {
        _showSnackBar('Please enter a valid numeric discount price', isError: true);
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final userId = _supabase.auth.currentUser?.id;

      final List<dynamic> storeResponse = await _supabase
          .from('stores')
          .select('id')
          .eq('owner_id', userId ?? '')
          .limit(1);

      final String storeId = storeResponse.isNotEmpty
          ? storeResponse.first['id']
          : '00000000-0000-0000-0000-000000000000';

      // 1. Upload Images
      final List<String> imageUrls = [];
      for (int i = 0; i < _selectedImages.length; i++) {
        final imageData = _selectedImages[i];
        final fileExt = imageData.name.contains('.') ? imageData.name.split('.').last : 'jpg';
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_$i.$fileExt';

        await _supabase.storage
            .from('product-media')
            .uploadBinary('images/$fileName', imageData.bytes);

        final publicUrl = _supabase.storage.from('product-media').getPublicUrl('images/$fileName');
        imageUrls.add(publicUrl);
      }

      // 2. Upload Video
      String? videoUrl;
      if (_selectedVideo != null) {
        final videoBytes = await _selectedVideo!.readAsBytes();
        final fileExt = _selectedVideo!.name.contains('.') ? _selectedVideo!.name.split('.').last : 'mp4';
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_video.$fileExt';

        await _supabase.storage
            .from('product-media')
            .uploadBinary('videos/$fileName', videoBytes);

        videoUrl = _supabase.storage.from('product-media').getPublicUrl('videos/$fileName');
      }

      // 3. Insert Product (Category included)
      final productRecord = await _supabase.from('products').insert({
        'store_id': storeId,
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category': _selectedCategory, // Fixed: Added category column
        'product_type': _productType,
        'price': parsedPrice,
        'discount_price': parsedDiscountPrice,
        'stock_quantity': _productType == 'digital' ? 9999 : int.tryParse(_stockController.text.trim()) ?? 0,
        'share_link': _generatedLink,
        'is_active': true,
      }).select().single();

      final String productId = productRecord['id'];

      // 4. Insert Images
      for (int i = 0; i < imageUrls.length; i++) {
        await _supabase.from('product_images').insert({
          'product_id': productId,
          'image_url': imageUrls[i],
          'display_order': i,
        });
      }

      // 5. Insert Video
      if (videoUrl != null) {
        await _supabase.from('product_videos').insert({
          'product_id': productId,
          'video_url': videoUrl,
        });
      }

      if (mounted) {
        _showSnackBar('Product published successfully!');
        Navigator.pop(context);
      }
    } catch (e) {
      _showSnackBar('Failed to post product: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Theme.of(context).colorScheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Product'),
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: theme.colorScheme.primary),
                  const SizedBox(height: 16),
                  const Text('Uploading media & publishing listing...'),
                ],
              ),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Product Type',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTypeCard(
                          title: 'Physical',
                          subtitle: 'Shoes, Clothing, Electronics',
                          icon: Icons.local_shipping_outlined,
                          isSelected: _productType == 'physical',
                          onTap: () => setState(() => _productType = 'physical'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTypeCard(
                          title: 'Digital',
                          subtitle: 'E-books, Courses, Software',
                          icon: Icons.file_download_outlined,
                          isSelected: _productType == 'digital',
                          onTap: () => setState(() => _productType = 'digital'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    'Product Media (From Phone Gallery)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 100,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        GestureDetector(
                          onTap: _pickImagesFromGallery,
                          child: Container(
                            width: 90,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: theme.colorScheme.primary.withOpacity(0.3)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo, color: theme.colorScheme.primary),
                                const SizedBox(height: 4),
                                const Text('Add Images', style: TextStyle(fontSize: 11)),
                              ],
                            ),
                          ),
                        ),

                        GestureDetector(
                          onTap: _pickVideoFromGallery,
                          child: Container(
                            width: 90,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: Colors.pink.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.pink.withOpacity(0.3)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _selectedVideo == null ? Icons.video_call : Icons.check_circle,
                                  color: Colors.pink,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _selectedVideo == null ? 'Add Video' : 'Video Added',
                                  style: const TextStyle(fontSize: 11, color: Colors.pink),
                                ),
                              ],
                            ),
                          ),
                        ),

                        ..._selectedImages.map((img) => Stack(
                              children: [
                                Container(
                                  width: 90,
                                  height: 100,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.memory(
                                      img.bytes,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 12,
                                  child: GestureDetector(
                                    onTap: () => setState(() => _selectedImages.remove(img)),
                                    child: const CircleAvatar(
                                      radius: 10,
                                      backgroundColor: Colors.red,
                                      child: Icon(Icons.close, size: 12, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Product Title',
                      hintText: 'e.g., Nike Air Force 1 or Python Programming Course',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: _categories
                        .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategory = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Describe features, size, specs...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Price (₦)',
                            prefixText: '₦ ',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Price is required';
                            if (_parsePriceString(v) == null) return 'Invalid price format';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _discountPriceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Discount Price (₦)',
                            prefixText: '₦ ',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v != null && v.trim().isNotEmpty && _parsePriceString(v) == null) {
                              return 'Invalid price format';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_productType == 'physical') ...[
                    TextFormField(
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Available Stock Quantity',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (_productType == 'physical' && (v == null || v.trim().isEmpty)) {
                          return 'Stock quantity is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.link, color: theme.colorScheme.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Auto-Generated Product Link',
                                style: TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                              Text(
                                _generatedLink,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh, size: 20),
                          onPressed: _generateUniqueShareLink,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  ElevatedButton(
                    onPressed: _publishProduct,
                    child: const Text('Post Product to Marketplace'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTypeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? theme.colorScheme.primary : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: isSelected ? theme.colorScheme.primary : Colors.grey.shade600,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? theme.colorScheme.primary : Colors.black87,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}