import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LabTestsScreen extends StatelessWidget {
  const LabTestsScreen({super.key});

  static const Color kTeal = Color(0xFF00796B);
  static const Color kBlue = Color(0xFF1A5599);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(MediaQuery.of(context).size.width*0.04, MediaQuery.of(context).padding.top + 16, MediaQuery.of(context).size.width*0.04, 20),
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
                const Text('Lab Tests', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const Text('Browse labs and book tests', style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),

          // Labs list
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('labs').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No labs available', style: TextStyle(color: Colors.grey)));
                }

                final labs = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: labs.length,
                  itemBuilder: (context, i) {
                    final d   = labs[i].data() as Map<String, dynamic>;
                    final id  = labs[i].id;

                    return GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => LabTestsDetailScreen(labId: id, labName: d['name'] ?? ''),
                      )),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                              child: d['imageUrl'] != null && d['imageUrl'].toString().isNotEmpty
                                  ? Image.network(d['imageUrl'], height: 130, width: double.infinity, fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => _placeholder())
                                  : _placeholder(),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(d['name'] ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 6),
                                  if ((d['location'] ?? '').isNotEmpty)
                                    Row(children: [
                                      const Icon(Icons.location_on_rounded, size: 14, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Expanded(child: Text(d['location'], style: const TextStyle(color: Colors.grey, fontSize: 13))),
                                    ]),
                                  if ((d['phone'] ?? '').isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Row(children: [
                                        const Icon(Icons.phone_rounded, size: 14, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(d['phone'], style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                      ]),
                                    ),
                                  if ((d['hours'] ?? '').isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Row(children: [
                                        const Icon(Icons.access_time_rounded, size: 14, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(d['hours'], style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                      ]),
                                    ),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () => Navigator.push(context, MaterialPageRoute(
                                        builder: (_) => LabTestsDetailScreen(labId: id, labName: d['name'] ?? ''),
                                      )),
                                      style: ElevatedButton.styleFrom(backgroundColor: kTeal, padding: const EdgeInsets.symmetric(vertical: 10)),
                                      child: const Text('View Tests'),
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
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
    height: 130, width: double.infinity, color: Colors.teal[50],
    child: const Center(child: Icon(Icons.science_rounded, size: 50, color: Color(0xFF00796B))),
  );
}

// ─────────────────────────────────────────────────────────────────
// Tests detail screen for a specific lab
// ─────────────────────────────────────────────────────────────────
class LabTestsDetailScreen extends StatefulWidget {
  final String labId;
  final String labName;

  const LabTestsDetailScreen({super.key, required this.labId, required this.labName});

  @override
  State<LabTestsDetailScreen> createState() => _LabTestsDetailScreenState();
}

class _LabTestsDetailScreenState extends State<LabTestsDetailScreen> {
  String _searchQuery = '';
  static const Color kBlue = Color(0xFF1A5599);
  static const Color kTeal = Color(0xFF00796B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.fromLTRB(MediaQuery.of(context).size.width*0.04, MediaQuery.of(context).padding.top + 16, MediaQuery.of(context).size.width*0.04, 16),
            decoration: const BoxDecoration(color: kBlue),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(widget.labName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                // Search
                TextField(
                  onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search tests...',
                    hintStyle: const TextStyle(color: Colors.white60),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white24,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
          ),

          // Tests
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('lab_tests')
                  .where('place_id', isEqualTo: widget.labId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No tests available for this lab', style: TextStyle(color: Colors.grey)));
                }

                var tests = snapshot.data!.docs.where((doc) {
                  if (_searchQuery.isEmpty) return true;
                  final d = doc.data() as Map<String, dynamic>;
                  return d['name'].toString().toLowerCase().contains(_searchQuery);
                }).toList();

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tests.length,
                  itemBuilder: (context, i) {
                    final d = tests[i].data() as Map<String, dynamic>;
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
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: (d['imageUrl'] != null && d['imageUrl'].toString().isNotEmpty)
                                ? Image.network(
                                    d['imageUrl'],
                                    width: 60, height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 60, height: 60,
                                      decoration: BoxDecoration(color: Colors.teal[50], borderRadius: BorderRadius.circular(12)),
                                      child: const Icon(Icons.science_rounded, color: Color(0xFF00796B), size: 26),
                                    ),
                                  )
                                : Container(
                                    width: 60, height: 60,
                                    decoration: BoxDecoration(color: Colors.teal[50], borderRadius: BorderRadius.circular(12)),
                                    child: const Icon(Icons.science_rounded, color: Color(0xFF00796B), size: 26),
                                  ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                const SizedBox(height: 3),
                                Row(children: [
                                  const Icon(Icons.location_on_rounded, size: 12, color: Colors.grey),
                                  const SizedBox(width: 3),
                                  Text(widget.labName, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                ]),
                                if ((d['duration'] ?? '').isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Row(children: [
                                      const Icon(Icons.access_time_rounded, size: 12, color: Colors.grey),
                                      const SizedBox(width: 3),
                                      Text(d['duration'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                    ]),
                                  ),
                                if ((d['description'] ?? '').isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(d['description'], style: const TextStyle(color: Colors.grey, fontSize: 11), maxLines: 2, overflow: TextOverflow.ellipsis),
                                  ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('\$${d['price'] ?? 0}', style: const TextStyle(color: kTeal, fontWeight: FontWeight.bold, fontSize: 16)),
                                    GestureDetector(
                                      onTap: () => _showBookingDialog(context, d['name'] ?? '', widget.labName),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                        decoration: BoxDecoration(color: kBlue, borderRadius: BorderRadius.circular(8)),
                                        child: Row(children: const [
                                          Icon(Icons.calendar_today_rounded, size: 13, color: Colors.white),
                                          SizedBox(width: 6),
                                          Text('Book Now', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                                        ]),
                                      ),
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

  void _showBookingDialog(BuildContext context, String testName, String labName) async {
    DateTime? selectedDate;
    TimeOfDay? selectedTime;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Book Lab Test', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Test: $testName', style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('Lab: $labName', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),

              // Date picker
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) setDialogState(() => selectedDate = date);
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
                  child: Row(children: [
                    const Icon(Icons.calendar_today_rounded, color: Colors.grey, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      selectedDate == null ? 'Select Date' : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                      style: TextStyle(color: selectedDate == null ? Colors.grey : Colors.black),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 10),

              // Time picker
              GestureDetector(
                onTap: () async {
                  final time = await showTimePicker(context: ctx, initialTime: TimeOfDay.now());
                  if (time != null) setDialogState(() => selectedTime = time);
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
                  child: Row(children: [
                    const Icon(Icons.access_time_rounded, color: Colors.grey, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      selectedTime == null ? 'Select Time' : selectedTime!.format(ctx),
                      style: TextStyle(color: selectedTime == null ? Colors.grey : Colors.black),
                    ),
                  ]),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (selectedDate == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select a date')),
                  );
                  return;
                }
                await FirebaseFirestore.instance.collection('medical_records').add({
                  'user_id':   FirebaseAuth.instance.currentUser?.uid ?? '',
                  'title':     'Lab Test Appointment',
                  'subtitle':  testName,
                  'place':     labName,
                  'date':      '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year} ${selectedTime?.format(context) ?? ''}',
                  'type':      'lab',
                  'status':    'upcoming',
                  'createdAt': FieldValue.serverTimestamp(),
                });
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Lab test booked successfully! ✓'), backgroundColor: Colors.green),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: kTeal),
              child: const Text('Confirm Booking'),
            ),
          ],
        ),
      ),
    );
  }
}
