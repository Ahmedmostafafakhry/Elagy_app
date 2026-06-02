import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'pharmacy_products_screen.dart';

class FindMedicineScreen extends StatefulWidget {
  const FindMedicineScreen({super.key});

  @override
  State<FindMedicineScreen> createState() => _FindMedicineScreenState();
}

class _FindMedicineScreenState extends State<FindMedicineScreen> {
  String _searchQuery = '';
  String _filter = 'All';
  static const Color kBlue = Color(0xFF1A5599);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Blue header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 52, 16, 16),
            decoration: const BoxDecoration(color: kBlue),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (Navigator.canPop(context))
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      ),
                    if (Navigator.canPop(context)) const SizedBox(width: 12),
                    const Text('Find Medicine', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 14),
                // Search
                TextField(
                  onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search for medicine...',
                    hintStyle: const TextStyle(color: Colors.white60),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    suffixIcon: const Icon(Icons.tune_rounded, color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white24,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                // Filter tabs
                Row(
                  children: ['All', 'Available', 'Alternatives'].map((f) {
                    final selected = _filter == f;
                    return GestureDetector(
                      onTap: () => setState(() => _filter = f),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFFB8860B) : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: selected ? const Color(0xFFB8860B) : Colors.white38),
                        ),
                        child: Text(f, style: TextStyle(color: selected ? Colors.white : Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // Products list across all pharmacies
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('pharmacy_products').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No medicines found', style: TextStyle(color: Colors.grey)));
                }

                var products = snapshot.data!.docs.where((doc) {
                  final d = doc.data() as Map<String, dynamic>;
                  if (_searchQuery.isEmpty) return true;
                  return d['name'].toString().toLowerCase().contains(_searchQuery) ||
                      d['brand'].toString().toLowerCase().contains(_searchQuery) ||
                      d['category'].toString().toLowerCase().contains(_searchQuery);
                }).toList();

                if (products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 60, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        const Text('No results found', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: products.length,
                  itemBuilder: (context, i) {
                    final d = products[i].data() as Map<String, dynamic>;
                    final inStock = (d['stock'] ?? 0) > 0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
                      ),
                      child: Row(
                        children: [
                          // Image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: d['imageUrl'] != null && d['imageUrl'].toString().isNotEmpty
                                ? Image.network(d['imageUrl'], width: 65, height: 65, fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => _imgBox())
                                : _imgBox(),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text(d['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                                    Icon(inStock ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                        color: inStock ? Colors.green : Colors.red, size: 18),
                                  ],
                                ),
                                if (d['brand'] != null && d['brand'].toString().isNotEmpty)
                                  Text(d['brand'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_rounded, size: 12, color: Colors.grey),
                                    const SizedBox(width: 3),
                                    Expanded(child: Text(d['place_name'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 12))),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('\$${d['price'] ?? 0}', style: TextStyle(color: kBlue, fontWeight: FontWeight.bold, fontSize: 15)),
                                    if (inStock)
                                      GestureDetector(
                                        onTap: () => Navigator.push(context, MaterialPageRoute(
                                          builder: (_) => PharmacyProductsScreen(
                                            pharmacyId: d['place_id'] ?? '',
                                            pharmacyName: d['place_name'] ?? '',
                                          ),
                                        )),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                          decoration: BoxDecoration(color: kBlue, borderRadius: BorderRadius.circular(8)),
                                          child: const Text('View Pharmacy', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                                        ),
                                      )
                                    else
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                                        child: const Text('Out of Stock', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w600)),
                                      ),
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

  Widget _imgBox() => Container(
    width: 65, height: 65, color: Colors.blue[50],
    child: const Center(child: Icon(Icons.medication_rounded, color: Color(0xFF1A5599), size: 30)),
  );
}
