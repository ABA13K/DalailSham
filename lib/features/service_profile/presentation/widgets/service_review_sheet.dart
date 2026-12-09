import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

/// What the reader wrote in the review sheet.
class ServiceReviewDraft {
  const ServiceReviewDraft({required this.rating, this.comment});

  final int rating;

  /// Null when the reader left the comment empty.
  final String? comment;
}

/// Asks the reader for a star value and an optional comment, then closes with
/// what was written — or with null when they backed out.
Future<ServiceReviewDraft?> showServiceReviewSheet(
  BuildContext context, {
  required bool isEditing,
  int initialRating = 0,
  String? initialComment,
}) => showModalBottomSheet<ServiceReviewDraft>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => ServiceReviewFormSheet(
    isEditing: isEditing,
    initialRating: initialRating,
    initialComment: initialComment,
  ),
);

class ServiceReviewFormSheet extends StatefulWidget {
  const ServiceReviewFormSheet({
    super.key,
    required this.isEditing,
    this.initialRating = 0,
    this.initialComment,
  });

  final bool isEditing;
  final int initialRating;
  final String? initialComment;

  @override
  State<ServiceReviewFormSheet> createState() => _ServiceReviewFormSheetState();
}

class _ServiceReviewFormSheetState extends State<ServiceReviewFormSheet> {
  late int _rating = widget.initialRating.clamp(0, 5);
  late final TextEditingController _comment = TextEditingController(
    text: widget.initialComment ?? '',
  );

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _comment.text.trim();
    Navigator.of(context).pop(
      ServiceReviewDraft(rating: _rating, comment: text.isEmpty ? null : text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.isEditing ? l10n.editReviewTitle : l10n.writeReviewTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.reviewRatingLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Row(
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    key: ValueKey('review-star-$star'),
                    tooltip: '$star',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setState(() => _rating = star),
                    icon: Icon(
                      star <= _rating
                          ? AppIcons.star_rounded
                          : AppIcons.star_outline_rounded,
                      size: 32,
                      color: const Color(0xFFFFB300),
                    ),
                  ),
              ],
            ),
            if (_rating == 0)
              Text(
                l10n.reviewRatingRequired,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('review-comment'),
              controller: _comment,
              minLines: 3,
              maxLines: 5,
              maxLength: 1000,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                labelText: l10n.reviewCommentLabel,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const ValueKey('review-submit'),
              onPressed: _rating == 0 ? null : _submit,
              child: Text(
                widget.isEditing ? l10n.saveChanges : l10n.submitReview,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
