/// Booking form widget embedded in the Worker detail screen.
///
/// Fields: job description (max 300 chars), date picker (≥ today),
/// time picker, and a "Book Now" button.
///
/// Requirements: 5.2–5.6
library booking_form;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/widgets/delayed_loading_overlay.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../models/booking_input.dart';
import '../../../providers/booking_provider.dart';

class BookingForm extends ConsumerStatefulWidget {
  const BookingForm({required this.workerId, super.key});

  final String workerId;

  @override
  ConsumerState<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends ConsumerState<BookingForm> {
  final _formKey = GlobalKey<FormState>();
  final _jobCtrl = TextEditingController();
  DateTime _preferredDate = DateTime.now();
  TimeOfDay _preferredTime = TimeOfDay.now();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _jobCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _preferredDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _preferredDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _preferredTime,
    );
    if (picked != null) setState(() => _preferredTime = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final customerId =
          Supabase.instance.client.auth.currentUser?.id ?? '';
      final preferredDateTime = DateTime(
        _preferredDate.year,
        _preferredDate.month,
        _preferredDate.day,
        _preferredTime.hour,
        _preferredTime.minute,
      );
      final input = BookingInput(
        customerId: customerId,
        workerId: widget.workerId,
        jobDescription: _jobCtrl.text.trim(),
        preferredDate: _preferredDate,
        preferredStartTime: preferredDateTime,
      );
      final booking =
          await ref.read(bookingActionNotifierProvider.notifier).createBooking(input);
      if (!mounted) return;
      if (booking != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking request sent successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        ref.invalidate(customerBookingsProvider(customerId));
        _jobCtrl.clear();
      }
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('dd MMM yyyy').format(_preferredDate);
    final timeStr = _preferredTime.format(context);

    return DelayedLoadingOverlay(
      isLoading: _loading,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Book This Worker',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              ErrorBanner(
                message: _error!,
                onDismiss: () => setState(() => _error = null),
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _jobCtrl,
              maxLength: 300,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Job Description',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Job description is required.'
                  : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: Text(dateStr),
                    onPressed: _pickDate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.access_time),
                    label: Text(timeStr),
                    onPressed: _pickTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loading ? null : _submit,
              icon: const Icon(Icons.bookmark_add),
              label: const Text('Book Now'),
            ),
          ],
        ),
      ),
    );
  }
}
