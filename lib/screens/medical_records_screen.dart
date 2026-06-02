import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MedicalRecordsScreen extends StatelessWidget {
  const MedicalRecordsScreen({super.key});

  static const Color kBlue = Color(0xFF1A5599);

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      body: Column(
        children: [
          // Blue header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 52, 24, 24),
            decoration: const BoxDecoration(color: kBlue),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (Navigator.canPop(context))
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  ),
                if (Navigator.canPop(context)) const SizedBox(height: 10),
                const Text('Medical Records', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const Text('Your health timeline', style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),

          // Records timeline
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('medical_records')
                  .where('user_id', isEqualTo: uid)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.description_outlined, size: 70, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        const Text('No medical records yet', style: TextStyle(color: Colors.grey, fontSize: 16)),
                        const SizedBox(height: 8),
                        const Text('Your records will appear here', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                  );
                }

                final records = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: records.length,
                  itemBuilder: (context, i) {
                    final d = records[i].data() as Map<String, dynamic>;
                    final isLab = d['type'] == 'lab';
                    final color = isLab ? Colors.amber[700]! : kBlue;
                    final icon  = isLab ? Icons.science_rounded : Icons.medication_rounded;

                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Timeline line + icon
                          Column(
                            children: [
                              Container(
                                width: 40, height: 40,
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(icon, color: color, size: 20),
                              ),
                              if (i < records.length - 1)
                                Expanded(child: Container(width: 2, color: Colors.grey[200])),
                            ],
                          ),
                          const SizedBox(width: 14),

                          // Card
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(child: Text(d['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                                      Icon(Icons.download_rounded, color: Colors.grey[400], size: 20),
                                    ],
                                  ),
                                  if ((d['subtitle'] ?? '').isNotEmpty)
                                    Text(d['subtitle'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  if ((d['place'] ?? '').isNotEmpty)
                                    Text(d['place'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(children: [
                                        const Icon(Icons.calendar_today_rounded, size: 12, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(d['date'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                      ]),
                                      Text('View', style: TextStyle(color: kBlue, fontWeight: FontWeight.w600, fontSize: 13)),
                                    ],
                                  ),
                                ],
                              ),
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
}
