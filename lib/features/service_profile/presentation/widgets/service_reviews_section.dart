import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/settings/presentation/token_cubit.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/service_review.dart';
import '../cubit/service_review_write_cubit.dart';
import '../cubit/service_reviews_cubit.dart';
import 'service_profile_shared.dart';
import 'service_review_sheet.dart';

/// What readers said: the spread of stars, the order they asked for, and the
/// comments themselves, page by page.
///
/// A signed-in reader also gets the one write they may do here: rate the
/// service once, then rewrite or remove that review.
class ServiceReviewsSection extends StatelessWidget {
  const ServiceReviewsSection({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signedIn = context.select<TokenCubit, bool>(
      (cubit) => cubit.state != null,
    );

    return BlocBuilder<ServiceReviewsCubit, ServiceReviewsState>(
      builder: (context, state) {
        ServiceReview? mine;
        for (final review in state.reviews) {
          if (review.isMine) {
            mine = review;
            break;
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ServiceSectionHeader(
              icon: AppIcons.reviews_rounded,
              title: l10n.sectionReviews,
              trailing: state.status == ServiceReviewsStatus.ready
                  ? Text(
                      l10n.reviewsCount(state.summary.totalReviews),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    )
                  : null,
            ),
            if (state.status == ServiceReviewsStatus.ready) ...[
              const SizedBox(height: 10),
              BlocBuilder<ServiceReviewWriteCubit, ServiceReviewWriteState>(
                builder: (context, writeState) => _ReviewActions(
                  signedIn: signedIn,
                  mine: mine,
                  isBusy: writeState.isBusy,
                  onWrite: () => _writeReview(context, mine),
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (state.status == ServiceReviewsStatus.ready &&
                state.summary.totalReviews > 0) ...[
              _SummaryCard(summary: state.summary),
              const SizedBox(height: 12),
            ],
            if (state.status != ServiceReviewsStatus.initial) ...[
              _SortPills(sort: state.sort),
              const SizedBox(height: 12),
            ],
            switch (state.status) {
              ServiceReviewsStatus.initial ||
              ServiceReviewsStatus.loading => const _ReviewsShimmer(),
              ServiceReviewsStatus.failure => ServiceSectionMessage(
                icon: AppIcons.cloud_off_rounded,
                message: l10n.reviewsError,
                action: FilledButton.tonalIcon(
                  onPressed: () => context.read<ServiceReviewsCubit>().retry(),
                  icon: const Icon(AppIcons.refresh_rounded),
                  label: Text(l10n.retry),
                ),
              ),
              ServiceReviewsStatus.ready =>
                state.reviews.isEmpty
                    ? ServiceSectionMessage(
                        icon: AppIcons.rate_review_outlined,
                        message: l10n.reviewsEmpty,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final review in state.reviews) ...[
                            _ReviewCard(
                              review: review,
                              onEdit: review.isMine
                                  ? () => _writeReview(context, review)
                                  : null,
                              onDelete: review.isMine
                                  ? () => _deleteReview(context, review)
                                  : null,
                            ),
                            const SizedBox(height: 10),
                          ],
                          if (state.hasMore)
                            ServiceLoadMoreButton(
                              isLoading: state.isLoadingMore,
                              onPressed: () => context
                                  .read<ServiceReviewsCubit>()
                                  .loadMore(),
                            ),
                        ],
                      ),
            },
          ],
        );
      },
    );
  }

  Future<void> _writeReview(BuildContext context, ServiceReview? mine) async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final reviews = context.read<ServiceReviewsCubit>();
    final write = context.read<ServiceReviewWriteCubit>();

    final draft = await showServiceReviewSheet(
      context,
      isEditing: mine != null,
      initialRating: mine?.rating ?? 0,
      initialComment: mine?.comment,
    );
    if (draft == null || !context.mounted) return;

    final id = mine?.id;
    final message = mine == null || id == null
        ? await write.add(
            slug: slug,
            locale: locale,
            rating: draft.rating,
            comment: draft.comment,
          )
        : await write.edit(
            id: id,
            locale: locale,
            rating: draft.rating,
            comment: draft.comment,
          );
    if (!context.mounted) return;

    if (message == null) {
      await reviews.retry();
      if (!context.mounted) return;
      _snack(context, mine == null ? l10n.reviewAdded : l10n.reviewUpdated);
    } else {
      _snack(context, message);
    }
  }

  Future<void> _deleteReview(BuildContext context, ServiceReview review) async {
    final l10n = AppLocalizations.of(context);
    final reviews = context.read<ServiceReviewsCubit>();
    final write = context.read<ServiceReviewWriteCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteReview),
        content: Text(l10n.deleteReviewQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: Text(l10n.deleteReview),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final id = review.id;
    if (id == null) return;

    final message = await write.remove(id: id);
    if (!context.mounted) return;

    if (message == null) {
      await reviews.retry();
      if (!context.mounted) return;
      _snack(context, l10n.reviewDeleted);
    } else {
      _snack(context, message);
    }
  }

  static void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// The line that lets the reader write their one review, or says they must
/// sign in first.
class _ReviewActions extends StatelessWidget {
  const _ReviewActions({
    required this.signedIn,
    required this.mine,
    required this.isBusy,
    required this.onWrite,
  });

  final bool signedIn;
  final ServiceReview? mine;
  final bool isBusy;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (!signedIn) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () => context.push('/login'),
          icon: const Icon(AppIcons.login_rounded),
          label: Text(l10n.loginToReview),
        ),
      );
    }

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilledButton.tonalIcon(
        key: const ValueKey('review-write'),
        onPressed: isBusy ? null : onWrite,
        icon: Icon(
          mine == null ? AppIcons.rate_review_outlined : AppIcons.edit_outlined,
        ),
        label: Text(mine == null ? l10n.writeReview : l10n.editYourReview),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final ServiceReviewSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = summary.totalReviews;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              children: [
                Text(
                  summary.averageRating.toStringAsFixed(1),
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                ServiceStars(rating: summary.averageRating, size: 18),
                const SizedBox(height: 4),
                Text(
                  l10n.reviewsCount(total),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                children: [
                  for (var stars = 5; stars >= 1; stars--)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 14,
                            child: Text(
                              '$stars',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const Icon(
                            AppIcons.star_rounded,
                            size: 12,
                            color: Color(0xFFFFB300),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: total == 0
                                    ? 0
                                    : summary.countFor(stars) / total,
                                minHeight: 6,
                                backgroundColor: scheme.surfaceContainerHighest,
                                color: const Color(0xFFFFB300),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 24,
                            child: Text(
                              '${summary.countFor(stars)}',
                              textAlign: TextAlign.end,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortPills extends StatelessWidget {
  const _SortPills({required this.sort});

  final ServiceReviewSort sort;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ServiceReviewsCubit>();
    final options = <(ServiceReviewSort, String, IconData)>[
      (ServiceReviewSort.latest, l10n.sortLatest, AppIcons.schedule_rounded),
      (
        ServiceReviewSort.highest,
        l10n.sortHighest,
        AppIcons.trending_up_rounded,
      ),
      (
        ServiceReviewSort.lowest,
        l10n.sortLowest,
        AppIcons.trending_down_rounded,
      ),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (value, label, icon) in options) ...[
            if (value != ServiceReviewSort.latest) const SizedBox(width: 8),
            ChoiceChip(
              key: ValueKey('reviews-sort-${value.wire}'),
              avatar: Icon(icon, size: 16),
              label: Text(label),
              selected: sort == value,
              onSelected: (_) => cubit.changeSort(value),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review, this.onEdit, this.onDelete});

  final ServiceReview review;

  /// Set only on the reader's own review, which they may rewrite or remove.
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final name = review.userName ?? l10n.reviewAnonymous;
    final createdAt = review.createdAt;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: scheme.primaryContainer,
                  foregroundImage: review.userAvatar != null
                      ? NetworkImage(review.userAvatar!)
                      : null,
                  onForegroundImageError: review.userAvatar != null
                      ? (_, _) {}
                      : null,
                  child: Text(
                    name.trim().isEmpty
                        ? '?'
                        : name.trim().substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (createdAt != null)
                        Text(
                          DateFormat.yMMMd(locale).format(createdAt),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (review.isMine)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.reviewMine,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ServiceStars(rating: review.rating.toDouble(), size: 15),
            if (review.comment != null) ...[
              const SizedBox(height: 6),
              Text(review.comment!, style: theme.textTheme.bodyMedium),
            ],
            if (onEdit != null || onDelete != null) ...[
              const SizedBox(height: 2),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Wrap(
                  children: [
                    if (onEdit != null)
                      TextButton.icon(
                        key: ValueKey('review-edit-${review.id}'),
                        onPressed: onEdit,
                        icon: const Icon(AppIcons.edit_outlined, size: 18),
                        label: Text(l10n.editReview),
                      ),
                    if (onDelete != null)
                      TextButton.icon(
                        key: ValueKey('review-delete-${review.id}'),
                        onPressed: onDelete,
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.error,
                        ),
                        icon: const Icon(
                          AppIcons.delete_outline_rounded,
                          size: 18,
                        ),
                        label: Text(l10n.deleteReview),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReviewsShimmer extends StatelessWidget {
  const _ReviewsShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        ShimmerBox(height: 120, borderRadius: 16),
        SizedBox(height: 10),
        ShimmerBox(height: 90, borderRadius: 16),
        SizedBox(height: 10),
        ShimmerBox(height: 90, borderRadius: 16),
      ],
    );
  }
}
