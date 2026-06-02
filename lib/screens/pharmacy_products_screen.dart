import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PharmacyProductsScreen extends StatefulWidget {
  final String pharmacyId;
  final String pharmacyName;

  const PharmacyProductsScreen({super.key, required this.pharmacyId, required this.pharmacyName});

  @override
  State<PharmacyProductsScreen> createState() => _PharmacyProductsScreenState();
}

class _PharmacyProductsScreenState extends State<PharmacyProductsScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  static const Color kBlue = Color(0xFF1A5599);

  final List<String> _categories = ['All', 'Medicine', 'Supplements', 'Medical Devices', 'Cosmetics & Skin Care', 'Baby Care', 'First Aid'];

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final cardWidth = (sw - 16 * 2 - 12) / 2; // padding + spacing
    final imageHeight = cardWidth * 0.75;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: kBlue,
        foregroundColor: Colors.white,
        title: Text(widget.pharmacyName),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: kBlue,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search products...',
                hintStyle: const TextStyle(color: Colors.white60),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                filled: true,
                fillColor: Colors.white24,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),

          // Category filter
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _categories.length,
              itemBuilder: (context, i) {
                final cat = _categories[i];
                final selected = _selectedCategory == cat;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFFB8860B) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: selected ? const Color(0xFFB8860B) : Colors.grey[300]!),
                    ),
                    child: Text(cat, style: TextStyle(color: selected ? Colors.white : Colors.grey[700], fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                );
              },
            ),
          ),

          // Products grid
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('pharmacy_products')
                  .where('place_id', isEqualTo: widget.pharmacyId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No products in this pharmacy', style: TextStyle(color: Colors.grey)));
                }

                var products = snapshot.data!.docs.where((doc) {
                  final d = doc.data() as Map<String, dynamic>;
                  final matchCat = _selectedCategory == 'All' || d['category'] == _selectedCategory;
                  final matchSearch = _searchQuery.isEmpty ||
                      d['name'].toString().toLowerCase().contains(_searchQuery) ||
                      d['brand'].toString().toLowerCase().contains(_searchQuery);
                  return matchCat && matchSearch;
                }).toList();

                if (products.isEmpty) {
                  return const Center(child: Text('No products match your search', style: TextStyle(color: Colors.grey)));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.62,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final d = products[index].data() as Map<String, dynamic>;
                    final hasDesc = d['description'] != null && d['description'].toString().isNotEmpty;
                    final hasBrand = d['brand'] != null && d['brand'].toString().isNotEmpty;

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Image
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                            child: d['imageUrl'] != null && d['imageUrl'].toString().isNotEmpty
                                ? Image.network(
                                    d['imageUrl'],
                                    height: imageHeight,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => _imgPlaceholder(d['category'], imageHeight),
                                  )
                                : _imgPlaceholder(d['category'], imageHeight),
                          ),

                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Category badge
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(4)),
                                  child: Text(d['category'] ?? '', style: TextStyle(fontSize: 9, color: kBlue, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                                ),
                                const SizedBox(height: 4),
                                Text(d['name'] ?? '',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                if (hasBrand)
                                  Text(d['brand'],
                                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                if (hasDesc)
                                  Text(d['description'],
                                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('\$${d['price'] ?? 0}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: kBlue, fontSize: 13)),
                                    Text('Stock: ${d['stock'] ?? 0}',
                                        style: const TextStyle(color: Colors.grey, fontSize: 10)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _imgPlaceholder(String? category, double height) {
    final icons = {
      'Medicine': Icons.medication_rounded,
      'Supplements': Icons.eco_rounded,
      'Medical Devices': Icons.medical_services_rounded,
      'Cosmetics & Skin Care': Icons.face_retouching_natural,
      'Baby Care': Icons.child_care_rounded,
      'First Aid': Icons.healing_rounded,
    };
    return Container(
      height: height,
      width: double.infinity,
      color: Colors.blue[50],
      child: Center(child: Icon(icons[category] ?? Icons.local_pharmacy_rounded, size: 36, color: kBlue)),
    );
  }
}
