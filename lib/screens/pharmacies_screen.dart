import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'pharmacy_products_screen.dart';

class PharmaciesScreen extends StatelessWidget {
  const PharmaciesScreen({super.key});

  static const Color kBlue = Color(0xFF1A5599);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: kBlue,
        foregroundColor: Colors.white,
        title: const Text('Pharmacies'),
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('pharmacies').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No pharmacies available', style: TextStyle(color: Colors.grey)));
          }

          final pharmacies = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pharmacies.length,
            itemBuilder: (context, index) {
              final data = pharmacies[index].data() as Map<String, dynamic>;
              final id   = pharmacies[index].id;

              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PharmacyProductsScreen(pharmacyId: id, pharmacyName: data['name'] ?? '')),
                ),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty
                            ? Image.network(data['imageUrl'], height: 140, width: double.infinity, fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _placeholder())
                            : _placeholder(),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data['name'] ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            if (data['location'] != null && data['location'].toString().isNotEmpty)
                              Row(children: [
                                const Icon(Icons.location_on_rounded, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Expanded(child: Text(data['location'], style: const TextStyle(color: Colors.grey, fontSize: 13))),
                              ]),
                            const SizedBox(height: 4),
                            if (data['phone'] != null && data['phone'].toString().isNotEmpty)
                              Row(children: [
                                const Icon(Icons.phone_rounded, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(data['phone'], style: const TextStyle(color: Colors.grey, fontSize: 13)),
                              ]),
                            const SizedBox(height: 4),
                            if (data['hours'] != null && data['hours'].toString().isNotEmpty)
                              Row(children: [
                                const Icon(Icons.access_time_rounded, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(data['hours'], style: const TextStyle(color: Colors.grey, fontSize: 13)),
                              ]),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => PharmacyProductsScreen(pharmacyId: id, pharmacyName: data['name'] ?? '')),
                                ),
                                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
                                child: const Text('View Products'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _placeholder() => Container(
    height: 140, width: double.infinity,
    color: Colors.blue[50],
    child: const Center(child: Icon(Icons.local_pharmacy_rounded, size: 50, color: Color(0xFF1A5599))),
  );
}
