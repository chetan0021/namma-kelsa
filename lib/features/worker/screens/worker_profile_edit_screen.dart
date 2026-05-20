/// Worker profile edit/create screen.
///
/// Provides a form for the worker to enter their full name, phone, bio,
/// skills (multi-select chips), hourly rate, city, and profile photo.
///
/// Requirements: 2.1–2.11
library worker_profile_edit_screen;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants.dart';
import '../../../core/widgets/delayed_loading_overlay.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../models/enums.dart';
import '../../../models/worker_profile_input.dart';
import '../../../providers/worker_provider.dart';
import '../../profile/widgets/profile_photo_picker.dart';

class WorkerProfileEditScreen extends ConsumerStatefulWidget {
  const WorkerProfileEditScreen({super.key});

  @override
  ConsumerState<WorkerProfileEditScreen> createState() =>
      _WorkerProfileEditScreenState();
}

class _WorkerProfileEditScreenState
    extends ConsumerState<WorkerProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _rateCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final List<SkillCategory> _selectedSkills = [];
  String? _photoUrl;
  bool _loading = false;
  String? _error;
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    _rateCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  /// Pre-fill the form when an existing profile is loaded.
  void _initFromProfile(dynamic profile) {
    if (_initialized || profile == null) return;
    _initialized = true;
    _nameCtrl.text = profile.fullName;
    _phoneCtrl.text = profile.phone;
    _bioCtrl.text = profile.bio ?? '';
    _rateCtrl.text = profile.hourlyRate.toString();
    _cityCtrl.text = profile.city;
    _selectedSkills
      ..clear()
      ..addAll(profile.skills.cast<SkillCategory>());
    _photoUrl = profile.photoUrl;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSkills.isEmpty) {
      setState(() => _error = 'Please select at least one skill.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final input = WorkerProfileInput(
        fullName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        bio: _bioCtrl.text.trim().isEmpty ? null : _bioCtrl.text.trim(),
        skills: List.from(_selectedSkills),
        hourlyRate: double.tryParse(_rateCtrl.text.trim()) ?? 0,
        city: _cityCtrl.text.trim(),
      );

      await ref.read(workerServiceProvider).createOrUpdateProfile(input);
      if (!mounted) return;
      // Invalidate cached profile so home screen re-fetches.
      final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
      ref.invalidate(workerProfileProvider(userId));
      context.pop();
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    final profileAsync = ref.watch(workerProfileProvider(userId));

    // Pre-fill from existing profile.
    profileAsync.whenData(_initFromProfile);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: DelayedLoadingOverlay(
        isLoading: _loading,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Photo picker ──────────────────────────────────────────
                  ProfilePhotoPicker(
                    userId: userId,
                    currentPhotoUrl: _photoUrl,
                    onPhotoUploaded: (url) =>
                        setState(() => _photoUrl = url),
                  ),
                  const SizedBox(height: 24),

                  if (_error != null) ...[
                    ErrorBanner(
                      message: _error!,
                      onDismiss: () => setState(() => _error = null),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ── Full name ─────────────────────────────────────────────
                  TextFormField(
                    controller: _nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Full Name'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Full name is required.'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // ── Phone ─────────────────────────────────────────────────
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration:
                        const InputDecoration(labelText: 'Phone Number'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Phone number is required.';
                      }
                      final regex = RegExp(r'^\+?[0-9]{7,15}$');
                      if (!regex.hasMatch(v.trim())) {
                        return 'Invalid phone number format.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // ── Bio ───────────────────────────────────────────────────
                  TextFormField(
                    controller: _bioCtrl,
                    maxLength: 500,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Bio (optional)',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Hourly rate ───────────────────────────────────────────
                  TextFormField(
                    controller: _rateCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Hourly Rate (₹)',
                      prefixText: '₹ ',
                    ),
                    validator: (v) {
                      final rate = double.tryParse(v?.trim() ?? '');
                      if (rate == null) return 'Enter a valid rate.';
                      if (rate < 1 || rate > 99999) {
                        return 'Hourly rate must be between 1 and 99,999 INR.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // ── City ──────────────────────────────────────────────────
                  TextFormField(
                    controller: _cityCtrl,
                    decoration:
                        const InputDecoration(labelText: 'City / Area'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'City is required.'
                        : null,
                  ),
                  const SizedBox(height: 24),

                  // ── Skill chips ───────────────────────────────────────────
                  Text(
                    'Skills',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: SkillCategory.values.map((skill) {
                      final selected = _selectedSkills.contains(skill);
                      return FilterChip(
                        label: Text(skill.toJson()),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedSkills.add(skill);
                            } else {
                              _selectedSkills.remove(skill);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),

                  ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: const Text('Save Profile'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
