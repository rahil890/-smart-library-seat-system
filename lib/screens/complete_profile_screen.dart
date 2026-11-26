
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/auth_service.dart';
import 'home_screen.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _branch = TextEditingController();
  final _year = TextEditingController();
  final _registrationNumber = TextEditingController();

  final _auth = AuthService();
  final _picker = ImagePicker();

  DateTime? _dateOfBirth;
  XFile? _profileImage;
  bool _loading = false;

  static const green = Color(0xFF28734D);

  @override
  void dispose() {
    _name.dispose();
    _branch.dispose();
    _year.dispose();
    _registrationNumber.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
      );

      if (image != null && mounted) {
        setState(() => _profileImage = image);
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select image: $error')),
      );
    }
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1980),
      lastDate: now,
    );

    if (picked != null) {
      setState(() => _dateOfBirth = picked);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your date of birth.')),
      );
      return;
    }

    final year = int.tryParse(_year.text.trim());

    if (year == null || year < 1 || year > 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid study year (1–6).')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      await _auth.updateProfile(
        name: _name.text,
        branch: _branch.text,
        year: year,
        registrationNumber: _registrationNumber.text,
        dateOfBirth:
            '${_dateOfBirth!.year.toString().padLeft(4, '0')}-'
            '${_dateOfBirth!.month.toString().padLeft(2, '0')}-'
            '${_dateOfBirth!.day.toString().padLeft(2, '0')}',
      );

      if (!mounted) return;

      // The selected photo is previewed locally for now.
      // The next step adds backend upload and persistent storage.

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFF6F8F6),
        title: const Text('Complete Profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _choosePhoto,
                        child: CircleAvatar(
                          radius: 52,
                          backgroundColor: const Color(0xFFE4F3E8),
                          backgroundImage: _profileImage == null
                              ? null
                              : FileImage(File(_profileImage!.path)),
                          child: _profileImage == null
                              ? const Icon(
                                  Icons.person_outline_rounded,
                                  size: 54,
                                  color: green,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: _choosePhoto,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Add profile picture (optional)'),
                        style: TextButton.styleFrom(
                          foregroundColor: green,
                        ),
                      ),
                      if (_profileImage != null)
                        TextButton(
                          onPressed: () {
                            setState(() => _profileImage = null);
                          },
                          child: const Text('Remove selected picture'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Tell us about yourself',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF20352A),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty
                          ? 'Enter your name'
                          : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _registrationNumber,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Registration number',
                    prefixIcon: Icon(Icons.badge_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty
                          ? 'Enter your registration number'
                          : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _branch,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Branch',
                    hintText: 'e.g. Engineering and Computational Mechanics',
                    prefixIcon: Icon(Icons.school_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty
                          ? 'Enter your branch'
                          : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _year,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Current study year (1–6)',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty
                          ? 'Enter your study year'
                          : null,
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _chooseDate,
                  icon: const Icon(Icons.cake_outlined),
                  label: Text(
                    _dateOfBirth == null
                        ? 'Select date of birth'
                        : '${_dateOfBirth!.day.toString().padLeft(2, '0')}/'
                            '${_dateOfBirth!.month.toString().padLeft(2, '0')}/'
                            '${_dateOfBirth!.year}',
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _loading ? null : _saveProfile,
                    style: FilledButton.styleFrom(
                      backgroundColor: green,
                    ),
                    child: _loading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text('Save and continue'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
