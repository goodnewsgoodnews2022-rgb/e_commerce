// // ignore_for_file: unnecessary_underscores, deprecated_member_use

// import 'package:flutter/material.dart';
// import 'package:letshop/features/stores/store_profile_screen.dart';
// // UPDATE THIS IMPORT to match the actual path of your StoreProfileScreen file:


// class MyStoreScreen extends StatelessWidget {
//   const MyStoreScreen({super.key});

//   static const Color primaryPurple = Color(0xFF5E42C2);

//   @override
//   Widget build(BuildContext context) {
//     // Safely extract arguments passed to this route
//     final rawArgs = ModalRoute.of(context)?.settings.arguments;
//     final Map<String, dynamic> storeData = (rawArgs is Map<String, dynamic>)
//         ? rawArgs
//         : <String, dynamic>{
//             'name': 'Goodnews Gadgets',
//             'handle': '@goodnewsgadgets',
//           };

//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FC),
//       drawer: const StoreDrawer(),
//       appBar: AppBar(
//         backgroundColor: primaryPurple,
//         elevation: 0,
//         iconTheme: const IconThemeData(color: Colors.white),
//         title: const Text(
//           'My Store',
//           style: TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 18,
//           ),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.search, color: Colors.white),
//             onPressed: () {},
//           ),
//           Stack(
//             children: [
//               IconButton(
//                 icon: const Icon(Icons.notifications_none, color: Colors.white),
//                 onPressed: () => Navigator.pushNamed(context, '/notifications'),
//               ),
//               Positioned(
//                 right: 8,
//                 top: 8,
//                 child: Container(
//                   padding: const EdgeInsets.all(4),
//                   decoration: const BoxDecoration(
//                     color: Colors.red,
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Text(
//                     '8',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 10,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           Padding(
//             padding: const EdgeInsets.only(right: 12.0),
//             child: GestureDetector(
//               onTap: () => Navigator.pushNamed(context, '/profile'),
//               child: const CircleAvatar(
//                 radius: 16,
//                 backgroundColor: Colors.white24,
//                 child: Icon(Icons.person, color: Colors.white, size: 20),
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: StoreProfileScreen(store: storeData),
//     );
//   }
// }

// // Dedicated Store Drawer Component
// class StoreDrawer extends StatelessWidget {
//   const StoreDrawer({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: Column(
//         children: [
//           UserAccountsDrawerHeader(
//             decoration: const BoxDecoration(color: Color(0xFF5E42C2)),
//             currentAccountPicture: const CircleAvatar(
//               backgroundColor: Colors.white,
//               child: Text(
//                 'GG',
//                 style: TextStyle(
//                   color: Color(0xFF5E42C2),
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//             accountName: const Text(
//               'Goodnews Gadgets',
//               style: TextStyle(fontWeight: FontWeight.bold),
//             ),
//             accountEmail: OutlinedButton.icon(
//               onPressed: () {
//                 Navigator.pop(context);
//                 Navigator.pushNamed(
//                   context,
//                   '/store-profile',
//                   arguments: <String, dynamic>{
//                     'name': 'Goodnews Gadgets',
//                     'handle': '@goodnewsgadgets',
//                   },
//                 );
//               },
//               icon: const Icon(Icons.open_in_new, size: 12, color: Colors.white),
//               label: const Text(
//                 'View Store',
//                 style: TextStyle(color: Colors.white, fontSize: 10),
//               ),
//               style: OutlinedButton.styleFrom(
//                 side: const BorderSide(color: Colors.white54),
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
//               ),
//             ),
//           ),
//           Expanded(
//             child: ListView(
//               padding: EdgeInsets.zero,
//               children: [
//                 _buildNavItem(
//                   context,
//                   Icons.dashboard_outlined,
//                   'Dashboard',
//                   '/seller-dashboard',
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.shopping_bag_outlined,
//                   'Products',
//                   '/store-profile',
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.shopping_cart_outlined,
//                   'Orders',
//                   '/store-orders',
//                   badge: '12',
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.people_outline,
//                   'Customers',
//                   '/customers',
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.insights_outlined,
//                   'Analytics',
//                   '/store-analytics',
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.inventory_2_outlined,
//                   'Inventory',
//                   '/store-inventory',
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.attach_money_outlined,
//                   'Sales & Profit',
//                   '/sales-profit',
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.campaign_outlined,
//                   'Marketing',
//                   '/advertising',
//                   isNew: true,
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.local_offer_outlined,
//                   'Discounts',
//                   '/promotions',
//                 ),
//                 const Divider(),
//                 _buildNavItem(
//                   context,
//                   Icons.settings_outlined,
//                   'Store Settings',
//                   '/settings',
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.badge_outlined,
//                   'Staff',
//                   '/staff',
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.star_outline,
//                   'Reviews',
//                   '/reviews',
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.account_balance_wallet_outlined,
//                   'Payouts',
//                   '/wallet',
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.monetization_on_outlined,
//                   'Withdrawals',
//                   '/withdrawals',
//                 ),
//                 _buildNavItem(
//                   context,
//                   Icons.help_outline,
//                   'Support',
//                   '/help-support',
//                 ),
//               ],
//             ),
//           ),
//           Container(
//             margin: const EdgeInsets.all(12),
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: const Color(0xFF5E42C2).withOpacity(0.08),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   '👑 Upgrade Store',
//                   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
//                 ),
//                 const SizedBox(height: 2),
//                 const Text(
//                   'Unlock more features and grow your business faster.',
//                   style: TextStyle(fontSize: 10, color: Colors.grey),
//                 ),
//                 const SizedBox(height: 8),
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: () {},
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF5E42C2),
//                       foregroundColor: Colors.white,
//                     ),
//                     child: const Text('Upgrade Now', style: TextStyle(fontSize: 10)),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildNavItem(
//     BuildContext context,
//     IconData icon,
//     String title,
//     String route, {
//     String? badge,
//     bool isNew = false,
//   }) {
//     return ListTile(
//       leading: Icon(icon, size: 20),
//       title: Text(title, style: const TextStyle(fontSize: 13)),
//       trailing: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           if (badge != null)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//               decoration: BoxDecoration(
//                 color: const Color(0xFF5E42C2),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Text(
//                 badge,
//                 style: const TextStyle(color: Colors.white, fontSize: 10),
//               ),
//             ),
//           if (isNew)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//               decoration: BoxDecoration(
//                 color: Colors.blue,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 'New',
//                 style: TextStyle(color: Colors.white, fontSize: 9),
//               ),
//             ),
//         ],
//       ),
//       onTap: () {
//         Navigator.pop(context);
//         Navigator.pushNamed(
//           context,
//           route,
//           arguments: <String, dynamic>{
//             'name': 'Goodnews Gadgets',
//             'handle': '@goodnewsgadgets',
//           },
//         );
//       },
//     );
//   }
// }