import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'find_medicine_screen.dart';
import 'pharmacies_screen.dart';
import 'blood_request_screen.dart';
import 'lab_tests_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  static const Color kBlue = Color(0xFF1A5599);

  final List<Widget> _screens = [
    const _HomeTab(),
    const FindMedicineScreen(),
    const BloodRequestScreen(),
    const LabTestsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: kBlue,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.water_drop_rounded), label: 'Requests'),
          BottomNavigationBarItem(icon: Icon(Icons.science_rounded), label: 'Lab Tests'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Home Tab
// ─────────────────────────────────────────────────────────────────
class _HomeTab extends StatelessWidget {
  const _HomeTab();
  static const Color kBlue = Color(0xFF1A5599);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? 'User';
    final uid  = user?.uid ?? '';

    final sw   = MediaQuery.of(context).size.width;
    final sh   = MediaQuery.of(context).size.height;
    final pad  = sw * 0.05;
    final hPad = sh * 0.06;

    return Scaffold(
      body: Column(
        children: [
          // Blue header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(pad, hPad, pad, pad),
            decoration: const BoxDecoration(color: kBlue),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('علاجي', style: TextStyle(color: Colors.white70, fontSize: sw * 0.035)),
                    SizedBox(height: sh * 0.005),
                    Text('Hello, $name',
                        style: TextStyle(color: Colors.white, fontSize: sw * 0.055, fontWeight: FontWeight.bold)),
                    Text('How can we help you today?',
                        style: TextStyle(color: Colors.white70, fontSize: sw * 0.033)),
                  ],
                ),
                Stack(
                  children: [
                    Icon(Icons.notifications_rounded, color: Colors.white, size: sw * 0.07),
                    Positioned(
                      right: 0, top: 0,
                      child: Container(
                        width: sw * 0.04, height: sw * 0.04,
                        decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
                        child: Center(child: Text('3', style: TextStyle(color: Colors.white, fontSize: sw * 0.025))),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quick Actions',
                      style: TextStyle(fontSize: sw * 0.045, fontWeight: FontWeight.bold)),
                  SizedBox(height: sh * 0.015),

                  GridView.count(
                    crossAxisCount: sw > 600 ? 4 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: sw * 0.03,
                    mainAxisSpacing: sw * 0.03,
                    childAspectRatio: sw > 600 ? 1.4 : 1.3,
                    children: [
                      _QuickActionCard(
                        icon: Icons.medication_rounded,
                        iconColor: kBlue,
                        title: 'Find Medicine',
                        subtitle: 'Search medicines and check availability',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FindMedicineScreen())),
                      ),
                      _QuickActionCard(
                        icon: Icons.local_pharmacy_rounded,
                        iconColor: const Color(0xFFB8860B),
                        title: 'Pharmacies',
                        subtitle: 'Find nearby pharmacies',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PharmaciesScreen())),
                      ),
                      _QuickActionCard(
                        icon: Icons.water_drop_rounded,
                        iconColor: Colors.red,
                        title: 'Blood Request',
                        subtitle: 'Submit urgent blood requests',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BloodRequestScreen())),
                      ),
                      _QuickActionCard(
                        icon: Icons.science_rounded,
                        iconColor: const Color(0xFF00796B),
                        title: 'Lab Tests',
                        subtitle: 'Book lab appointments',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LabTestsScreen())),
                      ),
                    ],
                  ),

                  SizedBox(height: sh * 0.03),

                  // Recent Activity header with See All button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recent Activity',
                          style: TextStyle(fontSize: sw * 0.045, fontWeight: FontWeight.bold)),
                      GestureDetector(
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => AllReservationsScreen(uid: uid))),
                        child: Text('See All',
                            style: TextStyle(
                                fontSize: sw * 0.035,
                                color: kBlue,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  SizedBox(height: sh * 0.015),

                  _RecentActivity(uid: uid),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// All Reservations Screen — shows ALL lab + blood bookings
// ─────────────────────────────────────────────────────────────────
class AllReservationsScreen extends StatelessWidget {
  final String uid;
  const AllReservationsScreen({super.key, required this.uid});

  static const Color kBlue = Color(0xFF1A5599);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Blue header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 16, 16, 20),
            decoration: const BoxDecoration(color: kBlue),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                ),
                const SizedBox(height: 10),
                const Text('My Reservations',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const Text('All your lab test and blood request bookings',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('medical_records')
                  .where('user_id', isEqualTo: uid)
                  .snapshots(),
              builder: (context, labSnapshot) {
                return StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('blood_requests')
                      .where('user_id', isEqualTo: uid)
                      .snapshots(),
                  builder: (context, bloodSnapshot) {
                    final List<Map<String, dynamic>> allRecords = [];

                    // Add all lab bookings
                    if (labSnapshot.hasData) {
                      for (var doc in labSnapshot.data!.docs) {
                        final d = doc.data() as Map<String, dynamic>;
                        allRecords.add({
                          'id':       doc.id,
                          'title':    d['title'] ?? 'Lab Test Booking',
                          'subtitle': d['subtitle'] ?? '',
                          'place':    d['place'] ?? '',
                          'date':     d['date'] ?? '',
                          'status':   d['status'] ?? 'upcoming',
                          'type':     'lab',
                          'collection': 'medical_records',
                        });
                      }
                    }

                    // Add all blood requests
                    if (bloodSnapshot.hasData) {
                      for (var doc in bloodSnapshot.data!.docs) {
                        final d = doc.data() as Map<String, dynamic>;
                        allRecords.add({
                          'id':       doc.id,
                          'title':    'Blood Request',
                          'subtitle': d['blood_type'] ?? '',
                          'place':    d['hospital'] ?? '',
                          'date':     '',
                          'status':   d['status'] ?? 'pending',
                          'type':     'blood',
                          'collection': 'blood_requests',
                        });
                      }
                    }

                    if (labSnapshot.connectionState == ConnectionState.waiting ||
                        bloodSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (allRecords.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.calendar_today_rounded, size: 70, color: Colors.grey[300]),
                            const SizedBox(height: 16),
                            const Text('No reservations yet',
                                style: TextStyle(color: Colors.grey, fontSize: 16)),
                            const SizedBox(height: 8),
                            const Text('Book a lab test or submit a blood request',
                                style: TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: allRecords.length,
                      itemBuilder: (context, i) {
                        final d       = allRecords[i];
                        final isBlood = d['type'] == 'blood';
                        final color   = isBlood ? Colors.red[700]! : const Color(0xFF00796B);
                        final icon    = isBlood ? Icons.water_drop_rounded : Icons.science_rounded;
                        final status  = d['status'] as String;

                        return Dismissible(
                          key: Key(d['id']),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.delete_rounded, color: Colors.white),
                          ),
                          onDismissed: (_) {
                            FirebaseFirestore.instance
                                .collection(d['collection'])
                                .doc(d['id'])
                                .delete();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Reservation cancelled')),
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48, height: 48,
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(icon, color: color, size: 24),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(d['title'],
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                      if ((d['subtitle'] as String).isNotEmpty)
                                        Text(d['subtitle'],
                                            style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                      if ((d['place'] as String).isNotEmpty)
                                        Row(children: [
                                          const Icon(Icons.location_on_rounded, size: 12, color: Colors.grey),
                                          const SizedBox(width: 3),
                                          Expanded(child: Text(d['place'],
                                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                                              overflow: TextOverflow.ellipsis)),
                                        ]),
                                      if ((d['date'] as String).isNotEmpty)
                                        Row(children: [
                                          const Icon(Icons.calendar_today_rounded, size: 12, color: Colors.grey),
                                          const SizedBox(width: 3),
                                          Text(d['date'],
                                              style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                        ]),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: isBlood ? Colors.red[50] : Colors.green[50],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(status,
                                          style: TextStyle(
                                              color: isBlood ? Colors.red[700] : Colors.green[700],
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                    const SizedBox(height: 6),
                                    Text('Swipe to cancel',
                                        style: TextStyle(color: Colors.grey[400], fontSize: 10)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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

// ─────────────────────────────────────────────────────────────────
// Recent Activity Widget — shows latest 5
// ─────────────────────────────────────────────────────────────────
class _RecentActivity extends StatelessWidget {
  final String uid;
  const _RecentActivity({required this.uid});

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('medical_records')
          .where('user_id', isEqualTo: uid)
          .snapshots(),
      builder: (context, labSnapshot) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('blood_requests')
              .where('user_id', isEqualTo: uid)
              .snapshots(),
          builder: (context, bloodSnapshot) {
            final List<Map<String, dynamic>> allRecords = [];

            if (labSnapshot.hasData) {
              for (var doc in labSnapshot.data!.docs) {
                final d = doc.data() as Map<String, dynamic>;
                allRecords.add({
                  'title':    d['title'] ?? 'Lab Test Booking',
                  'subtitle': '${d['subtitle'] ?? ''} • ${d['place'] ?? ''}',
                  'status':   d['status'] ?? 'upcoming',
                  'date':     d['date'] ?? '',
                  'type':     d['type'] ?? 'lab',
                });
              }
            }

            if (bloodSnapshot.hasData) {
              for (var doc in bloodSnapshot.data!.docs) {
                final d = doc.data() as Map<String, dynamic>;
                allRecords.add({
                  'title':    'Blood Request',
                  'subtitle': '${d['blood_type'] ?? ''} • ${d['hospital'] ?? ''}',
                  'status':   d['status'] ?? 'pending',
                  'date':     '',
                  'type':     'blood',
                });
              }
            }

            if (allRecords.isEmpty) {
              return Container(
                padding: EdgeInsets.all(sw * 0.05),
                decoration: BoxDecoration(
                    color: Colors.grey[50], borderRadius: BorderRadius.circular(12)),
                child: const Center(
                    child: Text('No recent activity', style: TextStyle(color: Colors.grey))),
              );
            }

            return Column(
              children: allRecords.take(5).map((d) {
                final isBlood = d['type'] == 'blood';
                final color   = isBlood ? Colors.red[700]! : const Color(0xFF00796B);
                final icon    = isBlood ? Icons.water_drop_rounded : Icons.science_rounded;
                final status  = d['status'] as String;

                return Container(
                  margin: EdgeInsets.only(bottom: sw * 0.025),
                  padding: EdgeInsets.all(sw * 0.035),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: sw * 0.1, height: sw * 0.1,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: color, size: sw * 0.05),
                      ),
                      SizedBox(width: sw * 0.03),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d['title'],
                                style: TextStyle(fontWeight: FontWeight.w600, fontSize: sw * 0.035)),
                            Text(d['subtitle'],
                                style: TextStyle(color: Colors.grey, fontSize: sw * 0.03),
                                overflow: TextOverflow.ellipsis),
                            if ((d['date'] as String).isNotEmpty)
                              Row(children: [
                                Icon(Icons.calendar_today_rounded, size: sw * 0.028, color: Colors.grey),
                                SizedBox(width: sw * 0.01),
                                Text(d['date'],
                                    style: TextStyle(color: Colors.grey, fontSize: sw * 0.028)),
                              ]),
                          ],
                        ),
                      ),
                      SizedBox(width: sw * 0.02),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: sw * 0.02, vertical: sw * 0.01),
                        decoration: BoxDecoration(
                          color: isBlood ? Colors.red[50] : Colors.green[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(status,
                            style: TextStyle(
                                color: isBlood ? Colors.red[700] : Colors.green[700],
                                fontSize: sw * 0.025,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Quick Action Card
// ─────────────────────────────────────────────────────────────────
class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(sw * 0.035),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F4F8),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: sw * 0.07),
            SizedBox(height: sw * 0.02),
            Text(title,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: sw * 0.033)),
            SizedBox(height: sw * 0.005),
            Text(subtitle,
                style: TextStyle(color: Colors.grey, fontSize: sw * 0.026),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
