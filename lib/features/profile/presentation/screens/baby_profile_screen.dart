import 'dart:io';

import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/features/profile/presentation/controllers/profile_provider.dart';
import 'package:cry_sense/shared/widgets/app_button.dart';
import 'package:cry_sense/shared/widgets/app_textfield.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

enum BabyProfileMode { creation, edit }

class BabyProfileScreen extends StatefulWidget {
  final BabyProfileMode mode;

  const BabyProfileScreen({super.key, this.mode = BabyProfileMode.edit});

  @override
  State<BabyProfileScreen> createState() => _BabyProfileScreenState();
}

class _BabyProfileScreenState extends State<BabyProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _imagePicker = ImagePicker();
  File? _selectedImage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = context.read<ProfileProvider>();
    _nameController.text = provider.babyProfile.name;
    _ageController.text = provider.babyProfile.ageMonths.toString();
    _weightController.text = provider.babyProfile.weightKg?.toString() ?? '';
    // In edit mode, load existing image
    if (widget.mode == BabyProfileMode.edit && provider.babyProfile.imagePath != null) {
      _selectedImage = File(provider.babyProfile.imagePath!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _imagePicker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to pick image')));
      }
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Baby Photo'),
        content: const Text('Choose a source for baby photo'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
            child: const Text('Camera'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            },
            child: const Text('Gallery'),
          ),
        ],
      ),
    );
  }

  String? _validateAge(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Baby age is required';
    }
    final age = int.tryParse(text);
    if (age == null) {
      return 'Enter age in whole months';
    }
    if (age < 0 || age > 36) {
      return 'Age must be between 0 and 36 months';
    }
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final age = int.tryParse(_ageController.text.trim()) ?? 0;
    final weight = double.tryParse(_weightController.text.trim());
    final profileProvider = context.read<ProfileProvider>();
    
    if (widget.mode == BabyProfileMode.creation) {
      // First-time setup: mark onboarding as complete
      await profileProvider.saveBabyWithOnboarding(
        _nameController.text.trim(),
        age,
        weight,
        _selectedImage?.path,
      );
    } else {
      // Edit mode: just update profile
      await profileProvider.saveBaby(
        _nameController.text.trim(),
        age,
        weight,
        _selectedImage?.path,
      );
    }
    
    if (!mounted) {
      return;
    }
    
    if (widget.mode == BabyProfileMode.creation) {
      // Navigate to home and mark onboarding complete
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      // Edit mode: show message and go back
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Baby profile updated')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SizedBox(height: 40),
                  Text(
                    widget.mode == BabyProfileMode.creation ? 'Create Baby Profile' : 'Edit Baby Profile',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 30), // Image Picker Section
                  GestureDetector(
                    onTap: _showImageSourceDialog,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).colorScheme.surface,
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                          width: 2,
                        ),
                      ),
                      child: _selectedImage != null
                          ? ClipOval(
                              child: Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.camera_alt_rounded,
                                  size: 40,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Add Photo',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tap to add or change photo',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Help us understand your baby\'s needs',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Age and weight help personalize AI predictions for accurate cry translation.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Theme.of(context).dividerColor),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black.withValues(alpha: 0.25)
                              : const Color(0x112C3E50),
                          blurRadius: 14,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          AppTextField(
                            label: 'Baby Name',
                            controller: _nameController,
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'Age (months)',
                            controller: _ageController,
                            keyboardType: TextInputType.number,
                            validator: _validateAge,
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'Weight (kg, optional)',
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    text: widget.mode == BabyProfileMode.creation ? 'Continue to Cry Analysis' : 'Save Changes',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _save,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
