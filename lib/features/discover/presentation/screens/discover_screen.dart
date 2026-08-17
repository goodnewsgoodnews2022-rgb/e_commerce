// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:letshop/features/stores/store_profile_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();

  String _selectedState = 'All';
  String _selectedCategory = 'All';

  final List<String> _states = ['All', 'Lagos', 'Abuja', 'Anambra', 'Kano', 'Rivers', 'Oyo', 'Akwa Ibom'];
  final List<String> _categories = ['All', 'Fashion', 'Electronics', 'Digital Courses', 'Services', 'Beauty'];

  late Future<List<Map<String, dynamic>>> _storesFuture;

  @override
  void initState() {
    super.initState();
    _storesFuture = _fetchStores();
  }

  /// Fetches all stores from Supabase table safely without requiring Realtime replication
  Future<List<Map<String, dynamic>>> _fetchStores() async {
    final response = await _supabase
        .from('stores')
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  /// Refresh stores manually on pull-down
  Future<void> _refreshStores() async {
    setState(() {
      _storesFuture = _fetchStores();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Marketplace', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshStores,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshStores,
        child: CustomScrollView(
          slivers: [
            // 1. Search Bar & Location / Category Filters
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search Bar
                    TextField(
                      controller: _searchController,
                      onChanged: (val) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search stores by name, location, or keyword...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Filter by State Chips
                    const Text('Filter by State', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 38,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _states.length,
                        itemBuilder: (context, index) {
                          final state = _states[index];
                          final isSelected = _selectedState == state;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: FilterChip(
                              selected: isSelected,
                              label: Text(state),
                              selectedColor: theme.colorScheme.primary.withOpacity(0.15),
                              checkmarkColor: theme.colorScheme.primary,
                              labelStyle: TextStyle(
                                color: isSelected ? theme.colorScheme.primary : Colors.black87,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              onSelected: (bool selected) {
                                setState(() => _selectedState = state);
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Categories Filter List
                    const Text('Categories', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 38,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        itemBuilder: (context, index) {
                          final cat = _categories[index];
                          final isSelected = _selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              selected: isSelected,
                              label: Text(cat),
                              selectedColor: theme.colorScheme.primary,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              onSelected: (selected) {
                                setState(() => _selectedCategory = cat);
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Stores Dynamic Grid
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: FutureBuilder<List<Map<String, dynamic>>>(
                future: _storesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Text(
                            'Error loading stores: ${snapshot.error}',
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  }

                  final allStores = snapshot.data ?? [];

                  // Apply combined filtering (Search Text, State, Category)
                  final filteredStores = allStores.where((store) {
                    final name = (store['store_name'] ?? store['name'] ?? '').toString().toLowerCase();
                    final description = (store['description'] ?? '').toString().toLowerCase();
                    final location = (store['location'] ?? store['location_state'] ?? store['location_city'] ?? '').toString().toLowerCase();
                    final category = (store['category'] ?? store['plan_name'] ?? '').toString().toLowerCase();

                    final searchQuery = _searchController.text.trim().toLowerCase();

                    // 1. Search Bar Match
                    final matchesSearch = searchQuery.isEmpty ||
                        name.contains(searchQuery) ||
                        description.contains(searchQuery) ||
                        location.contains(searchQuery);

                    // 2. State Filter Match
                    final matchesState = _selectedState == 'All' ||
                        location.contains(_selectedState.toLowerCase());

                    // 3. Category Filter Match
                    final matchesCategory = _selectedCategory == 'All' ||
                        category.contains(_selectedCategory.toLowerCase()) ||
                        description.contains(_selectedCategory.toLowerCase());

                    return matchesSearch && matchesState && matchesCategory;
                  }).toList();

                  if (filteredStores.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(40.0),
                          child: Text(
                            'No stores found matching your search criteria.',
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                        ),
                      ),
                    );
                  }

                  return SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.78,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final store = filteredStores[index];
                        return _buildStoreCard(context, store);
                      },
                      childCount: filteredStores.length,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Store Display Card Widget
  Widget _buildStoreCard(BuildContext context, Map<String, dynamic> store) {
    final theme = Theme.of(context);
    final String storeName = store['store_name'] ?? store['name'] ?? 'Unnamed Store';
    final String location = store['location'] ?? 'Location not set';
    final String? bannerUrl = store['banner_url'];
    final String planName = store['plan_name'] ?? 'Basic';

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: () {
          // Navigates to StoreProfileScreen and passes the tapped store map
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StoreProfileScreen(store: store),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Store Banner Image Header
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.grey.shade200,
                child: bannerUrl != null && bannerUrl.isNotEmpty
                    ? Image.network(
                        bannerUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(child: Icon(Icons.storefront, size: 40, color: Colors.grey)),
                      )
                    : const Center(child: Icon(Icons.storefront, size: 40, color: Colors.grey)),
              ),
            ),

            // Store Information Footer
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          storeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Location Tag
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 12, color: theme.colorScheme.primary),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Plan Badge Tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      planName,
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}