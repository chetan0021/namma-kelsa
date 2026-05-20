/// Rating prompt card shown to customers on completed bookings.
///
/// Visible only when:
///   - Booking status == completed
///   - No existing rating for this booking
///   - ≤ 30 days have elapsed since completion
///
/// Contains: star input (1–5 tap), optional review text (max 300 chars),
/// and a "Submit Rating" button.
///
/// Requirements: 8.1–8.7
library rating_prompt_card;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../models/booking.dart';
import '../../../models/enums.dart';
import '../../../models/rating_input.dart';
import '../../../providers/rating_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RatingPromptCard extends ConsumerStatefulWidget {
  const RatingPromptCard({required this.booking, super.key});

  final Booking booking;

  @override
  ConsumerState<RatingPromptCard> createState() => _RatingPromptCardState();
}

class _RatingPromptCardState extends ConsumerState<RatingPromptCard> {
  int _score = 0;
  final _reviewCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  bool _shouldShow(Booking booking) {
    if (booking.status != BookingStatus.completed) return false;
    final completedAt = booking.updatedAt ?? booking.createdAt;
    final daysSince = DateTime.now().difference(completedAt).inDays;
    if (daysSince > kRatingWindowDays) return false;
    return true;
  }

  Future<void> _submit() async {
    if (_score == 0) {
      setState(() => _error = 'Please select a rating score.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final customerId =
          Supabase.instance.client.auth.currentUser?.id ?? '';
      final input = RatingInput(
        bookingId: widget.booking.id,
        workerId: widget.booking.workerId,
        customerId: customerId,
        score: _score,
        reviewText: _reviewCtrl.text.trim().isEmpty
            ? null
            : _reviewCtrl.text.trim(),
      );
      await ref.read(ratingNotifierProvider.notifier).submit(input);
      if (mounted) {
        ref.invalidate(bookingRatingProvider(widget.booking.id));
        ref.invalidate(workerRatingsProvider(widget.booking.workerId));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rating submitted. Thank you!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldShow(widget.booking)) return const SizedBox.shrink();

    // Check if already rated.
    final existingRating =
        ref.watch(bookingRatingProvider(widget.booking.id));
    if (existingRating.valueOrNull != null) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.primaryContainer.withOpacity(0.4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Rate Your Experience',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (_error != null) ...[
              ErrorBanner(
                message: _error!,
                onDismiss: () => setState(() => _error = null),
              ),
              const SizedBox(height: 8),
            ],
            // Star input
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return GestureDetector(
                  onTap: () => setState(() => _score = i + 1),
                  child: Icon(
                    i < _score ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 40,
                    color: Colors.amber,
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reviewCtrl,
              maxLength: 300,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Review (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Submit Rating'),
            ),
          ],
        ),
      ),
    );
  }
}
