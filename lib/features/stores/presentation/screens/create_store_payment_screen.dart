// ignore_for_file: control_flow_in_finally, use_build_context_synchronously

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:letshop/features/screens/store_screen.dart';

class CreateStoreWizardScreen extends StatefulWidget {
  const CreateStoreWizardScreen({super.key});

  @override
  State<CreateStoreWizardScreen> createState() =>
      _CreateStoreWizardScreenState();
}

class _CreateStoreWizardScreenState
    extends State<CreateStoreWizardScreen> {
  final SupabaseClient _supabase =
      Supabase.instance.client;

  final ImagePicker _picker = ImagePicker();

  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  int _currentStep = 1;
  int _selectedPlanIndex = 0;

  bool _isCreatingStore = false;

  XFile? _pickedImageFile;
  Uint8List? _pickedImageBytes;

  // ============================================================
  // STORE CONTROLLERS
  // ============================================================

  final TextEditingController _storeNameController =
      TextEditingController();

  final TextEditingController _phoneController =
      TextEditingController();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _locationController =
      TextEditingController();

  final TextEditingController _descriptionController =
      TextEditingController();

  // ============================================================
  // PLANS
  // ============================================================

  final List<Map<String, dynamic>> _plans = [
    {
      'title': 'Basic Plan',
      'price': '₦5,000 one-time',
      'features': [
        'List up to 100 products',
        'Chat with customers',
        'Basic analytics',
      ],
    },
    {
      'title': 'Pro Plan',
      'price': '₦15,000 one-time',
      'features': [
        'List up to 500 products',
        'Featured store badge',
        'Advanced analytics',
      ],
    },
    {
      'title': 'Premium Plan',
      'price': '₦30,000 one-time',
      'features': [
        'Unlimited products',
        'Priority support',
        'Custom domain link',
      ],
    },
  ];

  // ============================================================
  // SLUGIFY
  // ============================================================

  String _slugify(String text) {
    String slug = text
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9\s-]'), '');

    slug = slug.replaceAll(
      RegExp(r'[\s-]+'),
      '-',
    );

    slug = slug.replaceAll(
      RegExp(r'^-+|-+$'),
      '',
    );

    return slug;
  }

  // ============================================================
  // GENERATE UNIQUE STORE NAME + SLUG
  // ============================================================

  Future<Map<String, String>>
      _generateUniqueStoreNameAndSlug(
    String inputName,
  ) async {
    final originalName = inputName.trim();

    if (originalName.isEmpty) {
      throw Exception(
        'Please enter a store name.',
      );
    }

    final baseSlug =
        _slugify(originalName).isEmpty
            ? 'store'
            : _slugify(originalName);

    String candidateName = originalName;
    String candidateSlug = baseSlug;

    int count = 0;

    while (true) {
      final existingStore = await _supabase
          .from('stores')
          .select('id')
          .or(
            'store_name.eq.${_escapePostgrestValue(candidateName)},slug.eq.${_escapePostgrestValue(candidateSlug)}',
          )
          .limit(1);

      if (existingStore.isEmpty) {
        return {
          'store_name': candidateName,
          'slug': candidateSlug,
        };
      }

      count++;

      candidateName =
          '$originalName $count';

      candidateSlug =
          '$baseSlug-$count';
    }
  }

  String _escapePostgrestValue(String value) {
    return '"${value.replaceAll('"', '\\"')}"';
  }

  // ============================================================
  // PICK STORE IMAGE
  // ============================================================

  Future<void> _pickStoreImage() async {
    try {
      final XFile? image =
          await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image == null) return;

      final bytes =
          await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _pickedImageFile = image;
        _pickedImageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Failed to select image: $e',
          ),
        ),
      );
    }
  }

  // ============================================================
  // UPLOAD STORE IMAGE
  // ============================================================

  Future<String?> _uploadStoreImage(
    User user,
  ) async {
    if (_pickedImageBytes == null) {
      return null;
    }

    final originalName =
        _pickedImageFile?.name ?? 'store.jpg';

    String extension = 'jpg';

    if (originalName.contains('.')) {
      extension =
          originalName
              .split('.')
              .last
              .toLowerCase();

      if (extension == 'jpeg') {
        extension = 'jpg';
      }
    }

    final fileName =
        '${user.id}_${DateTime.now().microsecondsSinceEpoch}.$extension';

    final storagePath =
        'store_banners/$fileName';

    final storage =
        _supabase.storage.from('stores');

    if (kIsWeb) {
      await storage.uploadBinary(
        storagePath,
        _pickedImageBytes!,
        fileOptions: FileOptions(
          contentType:
              _getImageContentType(
            extension,
          ),
          upsert: false,
        ),
      );
    } else {
      if (_pickedImageFile == null) {
        throw Exception(
          'Selected store image is unavailable.',
        );
      }

      await storage.upload(
        storagePath,
        File(
          _pickedImageFile!.path,
        ),
        fileOptions: FileOptions(
          contentType:
              _getImageContentType(
            extension,
          ),
          upsert: false,
        ),
      );
    }

    return storage.getPublicUrl(
      storagePath,
    );
  }

  String _getImageContentType(
    String extension,
  ) {
    switch (extension.toLowerCase()) {
      case 'png':
        return 'image/png';

      case 'webp':
        return 'image/webp';

      case 'gif':
        return 'image/gif';

      case 'jpg':
      case 'jpeg':
      default:
        return 'image/jpeg';
    }
  }

  // ============================================================
  // CREATE STORE
  // ============================================================

  Future<void> _createStoreInSupabase() async {
    final user =
        _supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'You are not logged in. Please login again.',
          ),
        ),
      );
      return;
    }

    if (_storeIdAlreadyExistsForUser()) {
      return;
    }

    setState(() {
      _isCreatingStore = true;
    });

    try {
      final rawStoreName =
          _storeNameController.text.trim();

      final phone =
          _phoneController.text.trim();

      final email =
          _emailController.text.trim();

      final location =
          _locationController.text.trim();

      final description =
          _descriptionController.text.trim();

      // ----------------------------------------------------------
      // CHECK IF USER ALREADY HAS A STORE
      // ----------------------------------------------------------

      final existingStores =
          await _supabase
              .from('stores')
              .select('id, store_name')
              .eq(
                'owner_id',
                user.id,
              )
              .limit(1);

      if (existingStores.isNotEmpty) {
        final existingStore =
            Map<String, dynamic>.from(
          existingStores.first,
        );

        final existingStoreId =
            existingStore['id']?.toString();

        if (existingStoreId != null &&
            existingStoreId.isNotEmpty) {
          if (!mounted) return;

          ScaffoldMessenger.of(context)
              .showSnackBar(
            const SnackBar(
              content: Text(
                'You already have a store.',
              ),
            ),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const StoreScreen(
                isOwner: true,
              ),
            ),
          );

          return;
        }
      }

      // ----------------------------------------------------------
      // GENERATE UNIQUE NAME + SLUG
      // ----------------------------------------------------------

      final uniqueData =
          await _generateUniqueStoreNameAndSlug(
        rawStoreName,
      );

      final uniqueStoreName =
          uniqueData['store_name']!;

      final uniqueSlug =
          uniqueData['slug']!;

      // ----------------------------------------------------------
      // UPLOAD STORE IMAGE
      // ----------------------------------------------------------

      final imageUrl =
          await _uploadStoreImage(user);

      // ----------------------------------------------------------
      // CREATE STORE
      // ----------------------------------------------------------

      final storeData =
          <String, dynamic>{
        'owner_id': user.id,
        'store_name': uniqueStoreName,
        'name': uniqueStoreName,
        'slug': uniqueSlug,
        'phone': phone,
        'email': email,
        'location': location,
        'location_city': location,
        'location_state': location,
        'description': description,
        'plan_name':
            _plans[_selectedPlanIndex]
                ['title'],
        'banner_url': imageUrl,
      };

      final response =
          await _supabase
              .from('stores')
              .insert(storeData)
              .select(
                'id, owner_id, store_name, name, slug, phone, email, location, location_city, location_state, description, plan_name, banner_url, created_at',
              )
              .single();

      final createdStore =
          Map<String, dynamic>.from(
        response,
      );

      final createdStoreId =
          createdStore['id']?.toString();

      if (createdStoreId == null ||
          createdStoreId.isEmpty) {
        throw Exception(
          'Store was created but no store ID was returned.',
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Store created successfully!',
          ),
          backgroundColor:
              Color(0xFF5E42C2),
        ),
      );

      // ========================================================
      // THIS IS THE IMPORTANT CONNECTION
      //
      // After creating the store, open StoreScreen.
      //
      // StoreScreen will query the stores table using owner_id
      // and will then load products using store_id.
      // ========================================================

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const StoreScreen(
            isOwner: true,
          ),
        ),
      );
    } on PostgrestException catch (e) {
      if (!mounted) return;

      String message =
          e.message;

      if (e.code == '23505') {
        message =
            'A store with this information already exists. Please use another store name.';
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Could not create store: $message',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Could not create store: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _isCreatingStore = false;
      });
    }
  }

  // ============================================================
  // CHECK STORE EXISTENCE
  // ============================================================

  bool _storeIdAlreadyExistsForUser() {
    return false;
  }

  // ============================================================
  // NEXT STEP
  // ============================================================

  void _handleNextStep() {
    if (_currentStep == 1) {
      setState(() {
        _currentStep = 2;
      });

      return;
    }

    if (_currentStep == 2) {
      if (_pickedImageFile == null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              'Please select a store image.',
            ),
          ),
        );

        return;
      }

      if (!_formKey.currentState!
          .validate()) {
        return;
      }

      setState(() {
        _currentStep = 3;
      });

      return;
    }

    if (_currentStep == 3) {
      _createStoreInSupabase();
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _storeNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    const primaryPurple =
        Color(0xFF5E42C2);

    return Scaffold(
      backgroundColor:
          const Color(0xFFF9FAFC),
      appBar: AppBar(
        title: const Text(
          'Create Your Store',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor:
            Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 18,
          ),
          onPressed: () {
            if (_isCreatingStore) {
              return;
            }

            if (_currentStep > 1) {
              setState(() {
                _currentStep--;
              });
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

            // STEP INDICATOR
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                _buildStepIndicator(
                  '1',
                  'Plan',
                  isActive:
                      _currentStep >= 1,
                ),
                _buildStepLine(
                  isActive:
                      _currentStep >= 2,
                ),
                _buildStepIndicator(
                  '2',
                  'Details',
                  isActive:
                      _currentStep >= 2,
                ),
                _buildStepLine(
                  isActive:
                      _currentStep >= 3,
                ),
                _buildStepIndicator(
                  '3',
                  'Review',
                  isActive:
                      _currentStep >= 3,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // CONTENT
            Expanded(
              child:
                  SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child:
                    _buildCurrentStepContent(),
              ),
            ),

            // FOOTER
            Container(
              padding:
                  const EdgeInsets.all(16),
              decoration:
                  const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset:
                        Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        primaryPurple,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        16,
                      ),
                    ),
                  ),
                  onPressed:
                      _isCreatingStore
                          ? null
                          : _handleNextStep,
                  child:
                      _isCreatingStore
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child:
                                  CircularProgressIndicator(
                                color:
                                    Colors.white,
                                strokeWidth:
                                    2,
                              ),
                            )
                          : Text(
                              _currentStep == 3
                                  ? 'Launch Store'
                                  : 'Continue',
                              style:
                                  const TextStyle(
                                color:
                                    Colors.white,
                                fontWeight:
                                    FontWeight.bold,
                                fontSize:
                                    16,
                              ),
                            ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CURRENT STEP
  // ============================================================

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 1:
        return _buildStep1PlanSelection();

      case 2:
        return _buildStep2StoreDetails();

      case 3:
        return _buildStep3ReviewAndPayment();

      default:
        return const SizedBox.shrink();
    }
  }

  // ============================================================
  // STEP 1
  // ============================================================

  Widget _buildStep1PlanSelection() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose a Plan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Select a plan to start selling',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 20),

        ...List.generate(
          _plans.length,
          (index) {
            final plan =
                _plans[index];

            return Padding(
              padding:
                  const EdgeInsets.only(
                bottom: 14,
              ),
              child:
                  _buildPlanCard(
                index: index,
                title:
                    plan['title']
                        .toString(),
                price:
                    plan['price']
                        .toString(),
                features:
                    List<String>.from(
                  plan['features'],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ============================================================
  // STEP 2
  // ============================================================

  Widget _buildStep2StoreDetails() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Store Details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Text(
            'Enter information for your store',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 20),

          // IMAGE
          GestureDetector(
            onTap: _pickStoreImage,
            child: Container(
              height: 140,
              width: double.infinity,
              decoration:
                  BoxDecoration(
                color:
                    Colors.grey.shade100,
                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
                border: Border.all(
                  color:
                      Colors.grey.shade300,
                ),
              ),
              child:
                  _pickedImageBytes != null
                      ? ClipRRect(
                          borderRadius:
                              BorderRadius.circular(
                            16,
                          ),
                          child:
                              Stack(
                            fit: StackFit
                                .expand,
                            children: [
                              Image.memory(
                                _pickedImageBytes!,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                right: 10,
                                top: 10,
                                child:
                                    CircleAvatar(
                                  backgroundColor:
                                      Colors.black54,
                                  radius: 16,
                                  child:
                                      IconButton(
                                    padding:
                                        EdgeInsets.zero,
                                    icon:
                                        const Icon(
                                      Icons.edit,
                                      color:
                                          Colors.white,
                                      size:
                                          16,
                                    ),
                                    onPressed:
                                        _pickStoreImage,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const Column(
                          mainAxisAlignment:
                              MainAxisAlignment
                                  .center,
                          children: [
                            Icon(
                              Icons
                                  .add_a_photo_outlined,
                              color:
                                  Color(0xFF5E42C2),
                              size: 32,
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            Text(
                              'Tap to select Banner/Logo',
                              style:
                                  TextStyle(
                                fontSize:
                                    13,
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),
                            SizedBox(
                              height: 2,
                            ),
                            Text(
                              'PNG, JPG or WEBP',
                              style:
                                  TextStyle(
                                color:
                                    Colors.grey,
                                fontSize:
                                    11,
                              ),
                            ),
                          ],
                        ),
            ),
          ),

          const SizedBox(height: 16),

          _buildTextField(
            controller:
                _storeNameController,
            label: 'Store Name',
            hint: 'e.g. Tech Hub',
          ),

          _buildTextField(
            controller:
                _phoneController,
            label: 'Phone Number',
            hint: '08123456789',
            keyboardType:
                TextInputType.phone,
          ),

          _buildTextField(
            controller:
                _emailController,
            label: 'Email Address',
            hint: 'techhub@gmail.com',
            keyboardType:
                TextInputType.emailAddress,
          ),

          _buildTextField(
            controller:
                _locationController,
            label:
                'Location / Address',
            hint: 'Uyo, Akwa Ibom',
          ),

          _buildTextField(
            controller:
                _descriptionController,
            label: 'About Store',
            hint:
                'Brief description...',
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STEP 3
  // ============================================================

  Widget _buildStep3ReviewAndPayment() {
    final selectedPlan =
        _plans[_selectedPlanIndex];

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          'Review Store Setup',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const Text(
          'Confirm your information before creating your store.',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 20),

        // PLAN
        Container(
          padding:
              const EdgeInsets.all(16),
          decoration:
              BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,
            children: [
              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    selectedPlan[
                            'title']
                        .toString(),
                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const Text(
                    'Selected Plan',
                    style:
                        TextStyle(
                      color:
                          Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Text(
                selectedPlan[
                        'price']
                    .toString(),
                style:
                    const TextStyle(
                  fontWeight:
                      FontWeight.bold,
                  color:
                      Color(0xFF5E42C2),
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // STORE INFO
        Container(
          padding:
              const EdgeInsets.all(16),
          decoration:
              BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              if (_pickedImageBytes != null) ...[
                const Text(
                  'Store Image',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),

                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                  child: SizedBox(
                    height: 100,
                    width: double.infinity,
                    child:
                        Image.memory(
                      _pickedImageBytes!,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                const Divider(
                  height: 24,
                ),
              ],

              _buildReviewRow(
                'Store Name',
                _storeNameController
                    .text,
              ),

              _buildReviewRow(
                'Phone',
                _phoneController.text,
              ),

              _buildReviewRow(
                'Email',
                _emailController.text,
              ),

              _buildReviewRow(
                'Location',
                _locationController
                    .text,
              ),

              _buildReviewRow(
                'Description',
                _descriptionController
                    .text,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // TEXT FIELD
  // ============================================================

  Widget _buildTextField({
    required TextEditingController
        controller,
    required String label,
    required String hint,
    TextInputType keyboardType =
        TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 12,
      ),
      child: TextFormField(
        controller: controller,
        keyboardType:
            keyboardType,
        maxLines: maxLines,
        validator: (value) {
          if (value == null ||
              value.trim().isEmpty) {
            return 'Please enter $label';
          }

          return null;
        },
        decoration:
            InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
              12,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // REVIEW ROW
  // ============================================================

  Widget _buildReviewRow(
    String title,
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 8,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              title,
              style:
                  const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty
                  ? '-'
                  : value,
              textAlign:
                  TextAlign.right,
              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STEP INDICATOR
  // ============================================================

  Widget _buildStepIndicator(
    String step,
    String label, {
    required bool isActive,
  }) {
    const primaryPurple =
        Color(0xFF5E42C2);

    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor:
              isActive
                  ? primaryPurple
                  : Colors.grey.shade300,
          child: Text(
            step,
            style:
                const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive
                ? primaryPurple
                : Colors.grey,
            fontWeight:
                FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // STEP LINE
  // ============================================================

  Widget _buildStepLine({
    required bool isActive,
  }) {
    return Container(
      width: 24,
      height: 2,
      margin:
          const EdgeInsets.symmetric(
        horizontal: 6,
      ),
      color: isActive
          ? const Color(0xFF5E42C2)
          : Colors.grey.shade300,
    );
  }

  // ============================================================
  // PLAN CARD
  // ============================================================

  Widget _buildPlanCard({
    required int index,
    required String title,
    required String price,
    required List<String> features,
  }) {
    const primaryPurple =
        Color(0xFF5E42C2);

    final isSelected =
        _selectedPlanIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPlanIndex = index;
        });
      },
      child: Container(
        padding:
            const EdgeInsets.all(16),
        decoration:
            BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(
            16,
          ),
          border: Border.all(
            color: isSelected
                ? primaryPurple
                : Colors.grey.shade200,
            width:
                isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
              children: [
                Text(
                  title,
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Icon(
                  isSelected
                      ? Icons
                          .check_circle
                      : Icons
                          .circle_outlined,
                  color: isSelected
                      ? primaryPurple
                      : Colors.grey,
                ),
              ],
            ),

            Text(
              price,
              style:
                  const TextStyle(
                color:
                    primaryPurple,
                fontWeight:
                    FontWeight.bold,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 8),

            ...features.map(
              (feature) {
                return Padding(
                  padding:
                      const EdgeInsets
                          .only(
                    bottom: 3,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check,
                        size: 14,
                        color:
                            Colors.green,
                      ),
                      const SizedBox(
                        width: 6,
                      ),
                      Expanded(
                        child: Text(
                          feature,
                          style:
                              const TextStyle(
                            fontSize: 12,
                            color: Colors
                                .black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}