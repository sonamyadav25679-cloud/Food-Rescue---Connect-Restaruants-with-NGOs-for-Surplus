import 'package:flutter/material.dart';
import '../models/rating.dart';
import '../utils/constants.dart';

class RatingDialog extends StatefulWidget {
  final String donationId;
  final String fromUserId;
  final String toUserId;
  final String userName;
  final Function(Rating) onSubmit;

  const RatingDialog({
    super.key,
    required this.donationId,
    required this.fromUserId,
    required this.toUserId,
    required this.userName,
    required this.onSubmit,
  });

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  int _rating = 0;
  final TextEditingController _reviewController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Rate ${widget.userName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'How was your experience with this donation?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),

          // Star Rating
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                onPressed: () {
                  setState(() {
                    _rating = index + 1;
                  });
                },
                icon: Icon(
                  index < _rating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 32,
                ),
              );
            }),
          ),

          const SizedBox(height: 20),

          // Review Text Field
          TextField(
            controller: _reviewController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Leave a review (optional)',
              border: OutlineInputBorder(),
              hintText: 'Share your experience...',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Skip'),
        ),
        ElevatedButton(
          onPressed: _rating > 0 ? _submitRating : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: Colors.white,
          ),
          child: const Text('Submit Rating'),
        ),
      ],
    );
  }

  void _submitRating() {
    final rating = Rating(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      donationId: widget.donationId,
      fromUserId: widget.fromUserId,
      toUserId: widget.toUserId,
      rating: _rating,
      review: _reviewController.text.trim().isEmpty ? null : _reviewController.text.trim(),
      timestamp: DateTime.now(),
    );

    widget.onSubmit(rating);
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }
}