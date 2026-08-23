// // ignore_for_file: deprecated_member_use

// import 'package:flutter/material.dart';
// import 'package:letshop/features/cart/presentation/screens/cart_screen.dart';

// class StoreProfileScreen extends StatefulWidget {
//   final Map<String, dynamic> store;

//   const StoreProfileScreen({super.key, required this.store});

//   @override
//   State<StoreProfileScreen> createState() => _StoreProfileScreenState();
// }

// class _StoreProfileScreenState extends State<StoreProfileScreen> with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//   bool _isFollowing = false;

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 4, vsync: this);
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     const primaryPurple = Color(0xFF5E42C2);

//     final String storeName = widget.store['store_name'] ?? widget.store['name'] ?? 'Unnamed Store';
//     final String location = widget.store['location'] ?? widget.store['location_city'] ?? 'Location not available';
//     final String description = widget.store['description'] ?? 'No store description provided.';
//     final String? bannerUrl = widget.store['banner_url'];
//     final String? logoUrl = widget.store['logo_url'] ?? widget.store['avatar_url'];
//     final String phone = widget.store['phone'] ?? widget.store['phone_number'] ?? 'Not provided';
//     final String email = widget.store['email'] ?? 'Not provided';

//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FA),
//       body: CustomScrollView(
//         slivers: [
//           // Banner App Bar
//           SliverAppBar(
//             expandedHeight: 200,
//             pinned: true,
//             backgroundColor: const Color(0xFF1E0B36),
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
//               onPressed: () => Navigator.pop(context),
//             ),
//             actions: [
//               IconButton(icon: const Icon(Icons.bookmark_border, color: Colors.white), onPressed: () {}),
//               IconButton(icon: const Icon(Icons.more_vert, color: Colors.white), onPressed: () {}),
//             ],
//             flexibleSpace: FlexibleSpaceBar(
//               background: bannerUrl != null && bannerUrl.isNotEmpty
//                   ? Image.network(bannerUrl, fit: BoxFit.cover)
//                   : Container(
//                       decoration: const BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [Color(0xFF1E0B36), Color(0xFF5E42C2)],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                       ),
//                       child: Center(
//                         child: Text(
//                           storeName.toUpperCase(),
//                           style: const TextStyle(
//                             color: Colors.white24,
//                             fontSize: 32,
//                             fontWeight: FontWeight.bold,
//                             letterSpacing: 4,
//                           ),
//                         ),
//                       ),
//                     ),
//             ),
//           ),

//           // Main Profile Body Content
//           SliverToBoxAdapter(
//             child: Stack(
//               clipBehavior: Clip.none,
//               children: [
//                 // Background Card Container
//                 Container(
//                   margin: const EdgeInsets.only(top: 45),
//                   padding: const EdgeInsets.fromLTRB(16, 55, 16, 24),
//                   decoration: const BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Store Name & Verification Badge
//                       Row(
//                         children: [
//                           Flexible(
//                             child: Text(
//                               storeName,
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 20,
//                                 color: Colors.black,
//                               ),
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ),
//                           const SizedBox(width: 6),
//                           const Icon(Icons.verified, color: primaryPurple, size: 20),
//                         ],
//                       ),
//                       const SizedBox(height: 2),

//                       // Location
//                       Text(
//                         location,
//                         style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
//                       ),
//                       const SizedBox(height: 8),

//                       // Rating & Followers Summary
//                       Row(
//                         children: [
//                           const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
//                           const SizedBox(width: 4),
//                           const Text('4.8', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
//                           const SizedBox(width: 4),
//                           Text(
//                             '(1.2k reviews)  •  2.5k Followers',
//                             style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 20),

//                       // Action Buttons (Follow / Chat)
//                       Row(
//                         children: [
//                           Expanded(
//                             child: SizedBox(
//                               height: 44,
//                               child: ElevatedButton.icon(
//                                 onPressed: () => setState(() => _isFollowing = !_isFollowing),
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: _isFollowing ? Colors.grey.shade200 : primaryPurple,
//                                   foregroundColor: _isFollowing ? Colors.black : Colors.white,
//                                   elevation: 0,
//                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                                 ),
//                                 icon: Icon(_isFollowing ? Icons.check : Icons.person_add_outlined, size: 18),
//                                 label: Text(_isFollowing ? 'Following' : 'Follow', style: const TextStyle(fontWeight: FontWeight.bold)),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: SizedBox(
//                               height: 44,
//                               child: OutlinedButton.icon(
//                                 onPressed: () {},
//                                 style: OutlinedButton.styleFrom(
//                                   side: BorderSide(color: Colors.grey.shade300),
//                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                                 ),
//                                 icon: const Icon(Icons.chat_bubble_outline, size: 18, color: Colors.black87),
//                                 label: const Text('Chat', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 20),

//                       // TabBar
//                       Theme(
//                         data: Theme.of(context).copyWith(
//                           colorScheme: Theme.of(context).colorScheme.copyWith(surface: Colors.transparent),
//                         ),
//                         child: TabBar(
//                           controller: _tabController,
//                           labelColor: primaryPurple,
//                           unselectedLabelColor: Colors.grey.shade600,
//                           indicatorColor: primaryPurple,
//                           indicatorWeight: 2.5,
//                           indicatorSize: TabBarIndicatorSize.tab,
//                           overlayColor: MaterialStateProperty.all(Colors.transparent),
//                           labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//                           unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 14),
//                           tabs: const [
//                             Tab(text: 'Store'),
//                             Tab(text: 'Products'),
//                             Tab(text: 'Posts'),
//                             Tab(text: 'Reviews'),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 20),

//                       // About Store
//                       const Text('About Store', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
//                       const SizedBox(height: 6),
//                       Text(
//                         description,
//                         style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.4),
//                       ),
//                       const SizedBox(height: 24),

//                       // Shop Info Section
//                       const Text('Shop Info', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
//                       const SizedBox(height: 12),
//                       _buildInfoRow(Icons.access_time_outlined, 'Open', '9:00 AM – 8:00 PM'),
//                       _buildInfoRow(Icons.chat_outlined, 'Response time', 'Typically replies in 5 mins'),
//                       _buildInfoRow(Icons.phone_outlined, 'Phone', phone),
//                       _buildInfoRow(Icons.email_outlined, 'Email', email),

//                       const SizedBox(height: 28),

//                       // View Products Button (Navigates directly to CartScreen)
//                       SizedBox(
//                         width: double.infinity,
//                         height: 50,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: primaryPurple,
//                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//                             elevation: 0,
//                           ),
//                           onPressed: () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(builder: (_) => const CartScreen()),
//                             );
//                           },
//                           child: const Text(
//                             'View Products',
//                             style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 // Profile Avatar Overlapping Banner
//                 Positioned(
//                   top: 0,
//                   left: 16,
//                   child: Container(
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       border: Border.all(color: Colors.white, width: 3),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.1),
//                           blurRadius: 8,
//                           offset: const Offset(0, 4),
//                         )
//                       ],
//                     ),
//                     child: CircleAvatar(
//                       radius: 40,
//                       backgroundColor: Colors.black,
//                       backgroundImage: logoUrl != null && logoUrl.isNotEmpty ? NetworkImage(logoUrl) : null,
//                       child: logoUrl == null || logoUrl.isEmpty
//                           ? Text(
//                               storeName.length >= 2 ? storeName.substring(0, 2).toUpperCase() : storeName.toUpperCase(),
//                               textAlign: TextAlign.center,
//                               style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
//                             )
//                           : null,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Row(
//             children: [
//               Icon(icon, size: 18, color: Colors.grey.shade600),
//               const SizedBox(width: 10),
//               Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
//             ],
//           ),
//           Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87)),
//         ],
//       ),
//     );
//   }
// }