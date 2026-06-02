import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

class BloodRequestScreen extends StatefulWidget {
  const BloodRequestScreen({super.key});

  @override
  State<BloodRequestScreen> createState() => _BloodRequestScreenState();
}

class _BloodRequestScreenState extends State<BloodRequestScreen> {
  final _patientController = TextEditingController();
  final _phoneController   = TextEditingController();
  final _notesController   = TextEditingController();

  String _selectedBloodType = 'A+';
  String? _selectedHospital;
  List<String> _hospitals   = [];
  bool _loadingHospitals    = true;

  bool _loading   = false;
  bool _submitted = false;
  File? _prescriptionImage;
  String? _base64Image;

  static const Color kBlue = Color(0xFF1A5599);
  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchHospitals();
  }

  /// Fetch blood bank names from the `blood_bank` collection
  Future<void> _fetchHospitals() async {
    setState(() => _loadingHospitals = true);
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('blood_bank')
          .get();

      final names = snapshot.docs
          .map((doc) => (doc.data()['donor_name'] ?? '').toString().trim())
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList()
        ..sort();

      setState(() {
        _hospitals        = names;
        _selectedHospital = names.isNotEmpty ? names.first : null;
        _loadingHospitals = false;
      });
    } catch (e) {
      setState(() => _loadingHospitals = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load hospitals: $e')),
        );
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 50,
        maxWidth: 800,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _prescriptionImage = File(image.path);
          _base64Image       = base64Encode(bytes);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Upload Prescription',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.camera);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.camera_alt_rounded, size: 32, color: kBlue),
                          SizedBox(height: 8),
                          Text('Camera', style: TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.gallery);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.photo_library_rounded, size: 32, color: Colors.green),
                          SizedBox(height: 8),
                          Text('Gallery', style: TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _submitRequest() async {
    if (_patientController.text.trim().isEmpty || _selectedHospital == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please fill in all required fields'),
            backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await FirebaseFirestore.instance.collection('blood_requests').add({
        'patient_name':     _patientController.text.trim(),
        'blood_type':       _selectedBloodType,
        'hospital':         _selectedHospital,
        'phone':            _phoneController.text.trim(),
        'notes':            _notesController.text.trim(),
        'prescription_img': _base64Image ?? '',
        'user_id':          FirebaseAuth.instance.currentUser?.uid ?? '',
        'status':           'pending',
        'createdAt':        FieldValue.serverTimestamp(),
      });

      setState(() => _submitted = true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Blue header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
                16, MediaQuery.of(context).padding.top + 16, 16, 20),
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
                const Text('Blood Request',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                const Text('Submit a blood donation request',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),

          Expanded(
            child: _submitted
                ? _successWidget()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // Patient Name
                        const Text('Patient Name *',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _patientController,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.person_outline, color: Colors.grey),
                            hintText: 'Full name of patient',
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Blood Type
                        const Text('Blood Type *',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedBloodType,
                              isExpanded: true,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded),
                              items: _bloodTypes
                                  .map((type) => DropdownMenuItem(
                                        value: type,
                                        child: Row(
                                          children: [
                                            const Icon(Icons.water_drop_rounded,
                                                color: Colors.red, size: 18),
                                            const SizedBox(width: 8),
                                            Text(type,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w600)),
                                          ],
                                        ),
                                      ))
                                  .toList(),
                              onChanged: (val) =>
                                  setState(() => _selectedBloodType = val!),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ── HOSPITAL DROPDOWN (from blood_bank collection) ──
                        const Text('Blood Bank / Hospital *',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        const SizedBox(height: 8),

                        if (_loadingHospitals)
                          Container(
                            height: 56,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          )
                        else if (_hospitals.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.orange[300]!),
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.orange[50],
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.warning_amber_rounded,
                                    color: Colors.orange[700]),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'No blood banks available. Please try again later.',
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _fetchHospitals,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedHospital,
                                isExpanded: true,
                                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                                hint: const Text('Select blood bank / hospital'),
                                items: _hospitals
                                    .map((name) => DropdownMenuItem(
                                          value: name,
                                          child: Row(
                                            children: [
                                              const Icon(
                                                  Icons.local_hospital_outlined,
                                                  color: Colors.red,
                                                  size: 18),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  name,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (val) =>
                                    setState(() => _selectedHospital = val),
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),

                        // Phone
                        const Text('Contact Phone',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.phone_outlined, color: Colors.grey),
                            hintText: '+20 1xx xxx xxxx',
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Notes
                        const Text('Notes (Optional)',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _notesController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(bottom: 24),
                              child: Icon(Icons.note_outlined, color: Colors.grey),
                            ),
                            hintText: 'Any additional information...',
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Prescription Image Upload
                        const Text('Prescription (Optional)',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: _showImageSourceDialog,
                          child: _prescriptionImage != null
                              ? Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.file(
                                        _prescriptionImage!,
                                        height: 180,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(
                                      top: 8, right: 8,
                                      child: GestureDetector(
                                        onTap: () => setState(() {
                                          _prescriptionImage = null;
                                          _base64Image       = null;
                                        }),
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                              color: Colors.red,
                                              shape: BoxShape.circle),
                                          child: const Icon(Icons.close_rounded,
                                              color: Colors.white, size: 18),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 8, right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                            color: Colors.black54,
                                            borderRadius: BorderRadius.circular(8)),
                                        child: const Text('Tap to change',
                                            style: TextStyle(
                                                color: Colors.white, fontSize: 11)),
                                      ),
                                    ),
                                  ],
                                )
                              : Container(
                                  height: 130,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[50],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: Colors.grey[300]!, width: 1.5),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.upload_file_rounded,
                                          size: 40, color: Colors.grey[400]),
                                      const SizedBox(height: 8),
                                      Text('Tap to upload prescription',
                                          style: TextStyle(
                                              color: Colors.grey[500],
                                              fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 4),
                                      Text('Camera or Gallery',
                                          style: TextStyle(
                                              color: Colors.grey[400],
                                              fontSize: 12)),
                                    ],
                                  ),
                                ),
                        ),
                        const SizedBox(height: 28),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _submitRequest,
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red[700]),
                            child: _loading
                                ? const SizedBox(
                                    height: 20, width: 20,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2))
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.water_drop_rounded, size: 18),
                                      SizedBox(width: 8),
                                      Text('Submit Blood Request',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _successWidget() => Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 90, height: 90,
                decoration: const BoxDecoration(
                    color: Color(0xFFFFEBEE), shape: BoxShape.circle),
                child: const Icon(Icons.water_drop_rounded,
                    size: 45, color: Colors.red),
              ),
              const SizedBox(height: 24),
              const Text('Request Submitted!',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text(
                'Your blood request has been submitted. Nearby donors will be notified.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, height: 1.5),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => setState(() {
                    _submitted        = false;
                    _selectedHospital = _hospitals.isNotEmpty ? _hospitals.first : null;
                    _patientController.clear();
                    _phoneController.clear();
                    _notesController.clear();
                    _prescriptionImage = null;
                    _base64Image       = null;
                  }),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700]),
                  child: const Text('Submit Another Request'),
                ),
              ),
            ],
          ),
        ),
      );
}
