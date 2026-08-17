// ignore_for_file: sized_box_for_whitespace, use_build_context_synchronously

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateStoreWizardScreen extends StatefulWidget {
  const CreateStoreWizardScreen({super.key});

  @override
  State<CreateStoreWizardScreen> createState() => _CreateStoreWizardScreenState();
}

class _CreateStoreWizardScreenState extends State<CreateStoreWizardScreen> {
  final _supabase = Supabase.instance.client;
  
  int _currentStep = 1; // 1: Select Plan, 2: Store Details, 3: Review
  int _selectedPlanIndex = 0;
  bool _isCreatingStore = false;

  // Local picked image state variables
  XFile? _pickedImageFile;
  Uint8List? _pickedImageBytes;
  final ImagePicker _picker = ImagePicker();

  // Controllers for Store Details (Step 2)
  final _formKey = GlobalKey<FormState>();
  final _storeNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<Map<String, dynamic>> _plans = [
    {
      'title': 'Basic Plan',
      'price': '₦5,000 one-time',
      'features': ['List up to 100 products', 'Chat with customers', 'Basic analytics'],
    },
    {
      'title': 'Pro Plan',
      'price': '₦15,000 one-time',
      'features': ['List up to 500 products', 'Featured store badge', 'Advanced analytics'],
    },
    {
      'title': 'Premium Plan',
      'price': '₦30,000 one-time',
      'features': ['Unlimited products', 'Priority support', 'Custom domain link'],
    },
  ];

  /// Helper to convert a store name into a URL slug
  String _slugify(String text) {
    String slug = text.toLowerCase().trim();
    slug = slug.replaceAll(RegExp(r'[^a-z0-9\s-]'), '');
    slug = slug.replaceAll(RegExp(r'[\s-]+'), '-');
    slug = slug.replaceAll(RegExp(r'^-+|-+$'), '');
    return slug;
  }

  /// Generates a unique store_name and slug by checking Supabase DB
  Future<Map<String, String>> _generateUniqueStoreNameAndSlug(String inputName) async {
    String candidateName = inputName.trim();
    String baseSlug = _slugify(candidateName);
    if (baseSlug.isEmpty) baseSlug = 'store';

    String candidateSlug = baseSlug;
    int count = 0;
    bool isUnique = false;

    while (!isUnique) {
      final response = await _supabase
          .from('stores')
          .select('id')
          .or('store_name.eq."$candidateName",slug.eq."$candidateSlug"')
          .maybeSingle();

      if (response == null) {
        isUnique = true;
      } else {
        count++;
        candidateName = '${inputName.trim()} $count';
        candidateSlug = '$baseSlug-$count';
      }
    }

    return {
      'store_name': candidateName,
      'slug': candidateSlug,
    };
  }

  /// Picker Action method to open Gallery
  Future<void> _pickStoreImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _pickedImageFile = image;
          _pickedImageBytes = bytes;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
    }
  }

  /// Complete store creation and insert into Supabase DB
  Future<void> _createStoreInSupabase() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not authenticated. Please login again.')),
      );
      return;
    }

    setState(() => _isCreatingStore = true);

    try {
      String? imageUrl;

      // 1. Upload Banner Image to Supabase Storage (if selected)
      if (_pickedImageBytes != null) {
        final fileName = '${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final storagePath = 'store_banners/$fileName';

        if (kIsWeb) {
          await _supabase.storage.from('stores').uploadBinary(storagePath, _pickedImageBytes!);
        } else {
          await _supabase.storage.from('stores').upload(storagePath, File(_pickedImageFile!.path));
        }

        imageUrl = _supabase.storage.from('stores').getPublicUrl(storagePath);
      }

      final rawStoreName = _storeNameController.text.trim();
      final locationText = _locationController.text.trim();

      // Generate unique name and slug to avoid duplicate key exceptions
      final uniqueData = await _generateUniqueStoreNameAndSlug(rawStoreName);
      final uniqueStoreName = uniqueData['store_name']!;
      final uniqueSlug = uniqueData['slug']!;

      // 2. Insert Store details into 'stores' table
      await _supabase.from('stores').insert({
        'owner_id': user.id,
        'store_name': uniqueStoreName,
        'name': uniqueStoreName,
        'slug': uniqueSlug,
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'location': locationText,
        'location_city': locationText,
        'location_state': locationText,
        'description': _descriptionController.text.trim(),
        'plan_name': _plans[_selectedPlanIndex]['title'],
        'banner_url': imageUrl,
        'created_at': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Store Created Successfully!'),
            backgroundColor: Color(0xFF5E42C2),
          ),
        );

        // Closes the wizard screen and returns to previous view safely
        if (Navigator.canPop(context)) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating store: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isCreatingStore = false);
    }
  }

  void _handleNextStep() {
    if (_currentStep == 1) {
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2) {
      if (_pickedImageFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a store image from your gallery!')),
        );
        return;
      }
      if (_formKey.currentState!.validate()) {
        setState(() => _currentStep = 3);
      }
    } else if (_currentStep == 3) {
      _createStoreInSupabase();
    }
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF5E42C2);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFC),
      appBar: AppBar(
        title: const Text('Create Your Store', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () {
            if (_currentStep > 1) {
              setState(() => _currentStep--);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Step Wizard Indicator Header
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStepIndicator('1', 'Plan', isActive: _currentStep >= 1),
                _buildStepLine(isActive: _currentStep >= 2),
                _buildStepIndicator('2', 'Details', isActive: _currentStep >= 2),
                _buildStepLine(isActive: _currentStep >= 3),
                _buildStepIndicator('3', 'Review', isActive: _currentStep == 3),
              ],
            ),
            const SizedBox(height: 16),

            // Dynamic Step Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                child: _buildCurrentStepContent(),
              ),
            ),

            // Fixed Action Footer
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryPurple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _isCreatingStore ? null : _handleNextStep,
                  child: _isCreatingStore
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          _currentStep == 3 ? 'Launch Store' : 'Continue',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 1:
        return _buildStep1PlanSelection();
      case 2:
        return _buildStep2StoreDetails();
      case 3:
        return _buildStep3ReviewAndPayment();
      default:
        return Container();
    }
  }

  /// Step 1: Select Plan
  Widget _buildStep1PlanSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Choose a Plan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Select a plan to start selling', style: TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 20),
        ...List.generate(_plans.length, (index) {
          final plan = _plans[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14.0),
            child: _buildPlanCard(
              index: index,
              title: plan['title'],
              price: plan['price'],
              features: List<String>.from(plan['features']),
            ),
          );
        }),
      ],
    );
  }

  /// Step 2: Input Store Details & Pick Image File
  Widget _buildStep2StoreDetails() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Store Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Text('Enter information for your store', style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 20),

          // Tappable Gallery Image Selector Container
          GestureDetector(
            onTap: _pickStoreImage,
            child: Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
              ),
              child: _pickedImageBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          kIsWeb
                              ? Image.memory(_pickedImageBytes!, fit: BoxFit.cover)
                              : Image.file(File(_pickedImageFile!.path), fit: BoxFit.cover),
                          Positioned(
                            right: 10,
                            top: 10,
                            child: CircleAvatar(
                              backgroundColor: Colors.black54,
                              radius: 16,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.edit, color: Colors.white, size: 16),
                                onPressed: _pickStoreImage,
                              ),
                            ),
                          )
                        ],
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.add_a_photo_outlined, color: Color(0xFF5E42C2), size: 32),
                        SizedBox(height: 8),
                        Text('Tap to select Banner/Logo from Gallery', style: TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w600)),
                        SizedBox(height: 2),
                        Text('PNG, JPG or WEBP formats allowed', style: TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),

          _buildTextField(controller: _storeNameController, label: 'Store Name', hint: 'e.g., Tech Hub'),
          _buildTextField(controller: _phoneController, label: 'Phone Number', hint: '08123456789', keyboardType: TextInputType.phone),
          _buildTextField(controller: _emailController, label: 'Email Address', hint: 'techhub@gmail.com', keyboardType: TextInputType.emailAddress),
          _buildTextField(controller: _locationController, label: 'Location / Address', hint: 'Uyo, Akwa Ibom'),
          _buildTextField(controller: _descriptionController, label: 'About Store', hint: 'Brief description...', maxLines: 3),
        ],
      ),
    );
  }

  /// Step 3: Confirmation Summary Screen
  Widget _buildStep3ReviewAndPayment() {
    final selectedPlan = _plans[_selectedPlanIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Review Store Setup', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const Text('Confirm your info before creating your store', style: TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 20),

        // Plan Summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(selectedPlan['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const Text('Selected Plan', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
              Text(selectedPlan['price'], style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5E42C2), fontSize: 15)),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Store Info & Chosen Image Preview Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_pickedImageBytes != null) ...[
                const Text('Store Banner Image Selected', style: TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 100,
                    width: double.infinity,
                    child: kIsWeb
                        ? Image.memory(_pickedImageBytes!, fit: BoxFit.cover)
                        : Image.file(File(_pickedImageFile!.path), fit: BoxFit.cover),
                  ),
                ),
                const Divider(height: 24),
              ],
              _buildReviewRow('Store Name', _storeNameController.text),
              _buildReviewRow('Phone', _phoneController.text),
              _buildReviewRow('Email', _emailController.text),
              _buildReviewRow('Location', _locationController.text),
              _buildReviewRow('Description', _descriptionController.text),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: (value) => (value == null || value.isEmpty) ? 'Please enter $label' : null,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        ),
      ),
    );
  }

  Widget _buildReviewRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value.isEmpty ? '-' : value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(String step, String label, {required bool isActive}) {
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: isActive ? const Color(0xFF5E42C2) : Colors.grey.shade300,
          child: Text(step, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: isActive ? const Color(0xFF5E42C2) : Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }

  Widget _buildStepLine({required bool isActive}) {
    return Container(
      width: 24,
      height: 2,
      color: isActive ? const Color(0xFF5E42C2) : Colors.grey.shade300,
      margin: const EdgeInsets.symmetric(horizontal: 6),
    );
  }

  Widget _buildPlanCard({required int index, required String title, required String price, required List<String> features}) {
    final isSelected = _selectedPlanIndex == index;
    const primaryPurple = Color(0xFF5E42C2);

    return GestureDetector(
      onTap: () => setState(() => _selectedPlanIndex = index),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? primaryPurple : Colors.grey.shade200, width: isSelected ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Icon(isSelected ? Icons.check_circle : Icons.circle_outlined, color: isSelected ? primaryPurple : Colors.grey),
              ],
            ),
            Text(price, style: const TextStyle(color: primaryPurple, fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            ...features.map((f) => Row(
                  children: [
                    const Icon(Icons.check, size: 14, color: Colors.green),
                    const SizedBox(width: 6),
                    Text(f, style: const TextStyle(fontSize: 12, color: Colors.black87)),
                  ],
                )),
          ],
        ),
      ),
    );
  }
}