import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/settings/presentation/locale_cubit.dart';
import '../../../../core/settings/presentation/token_cubit.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../di/injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/my_review.dart';
import '../../domain/entities/service_review.dart';
import '../../domain/usecases/create_service_review.dart';
import '../../domain/usecases/delete_service_review.dart';
import '../../domain/usecases/get_my_reviews.dart';
import '../../domain/usecases/update_service_review.dart';
import '../cubit/my_reviews_cubit.dart';
import '../cubit/service_review_write_cubit.dart';
import '../widgets/service_profile_shared.dart';
import '../widgets/service_review_sheet.dart';

/// `GET /user/my-reviews` — everything the signed-in reader rated, with the
/// service each rating belongs to and the two writes they may still do.
class MyReviewsPage extends StatelessWidget {
  const MyReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final signedIn = context.select<TokenCubit, bool>(
      (cubit) => cubit.state != null,
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              MyReviewsCubit(getIt<GetMyReviews>())..load(locale: locale),
        ),
        BlocProvider(
          create: (_) => ServiceReviewWriteCubit(
            getIt<CreateServiceReview>(),
            getIt<UpdateServiceReview>(),
            getIt<DeleteServiceReview>(),
          ),
        ),
      ],
      child: _MyReviewsView(signedIn: signedIn),
    );
  }
}

class _MyReviewsView extends StatelessWidget {
  const _MyReviewsView({required this.signedIn});

  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myReviewsTitle)),
      body: BlocListener<LocaleCubit, Locale>(
        listener: (context, locale) =>
            context.read<MyReviewsCubit>().load(locale: locale.languageCode),
        child: CenteredContent(
          child: !signedIn
              ? _Message(
                  icon: AppIcons.lock_outline_rounded,
                  message: l10n.myReviewsNeedLogin,
                  action: FilledButton.icon(
                    onPressed: () => context.push('/login'),
                    icon: const Icon(AppIcons.login_rounded),
                    label: Text(l10n.signIn),
                  ),
                )
              : BlocBuilder<MyReviewsCubit, MyReviewsState>(
                  builder: (context, state) => switch (state.status) {
                    MyReviewsStatus.initial ||
                    MyReviewsStatus.loading => const _ListShimmer(),
                    MyReviewsStatus.failure => _Message(
                      icon: AppIcons.cloud_off_rounded,
                      message: l10n.myReviewsError,
                      action: FilledButton.icon(
                        key: const ValueKey('my-reviews-retry'),
                        onPressed: () => context.read<MyReviewsCubit>().retry(),
                        icon: const Icon(AppIcons.refresh_rounded),
                        label: Text(l10n.retry),
                      ),
                    ),
                    MyReviewsStatus.ready =>
                      state.reviews.isEmpty
                          ? _Message(
                              icon: AppIcons.rate_review_outlined,
                              message: l10n.myReviewsEmpty,
                            )
                          : _ReviewList(state: state),
                  },
                ),
        ),
      ),
    );
  }
}

class _ReviewList extends StatelessWidget {
  const _ReviewList({required this.state});

  final MyReviewsState state;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return RefreshIndicator(
      onRefresh: () => context.read<MyReviewsCubit>().load(locale: locale),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        itemCount: state.reviews.length + (state.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == state.reviews.length) {
            return ServiceLoadMoreButton(
              isLoading: state.isLoadingMore,
              onPressed: () => context.read<MyReviewsCubit>().loadMore(),
            );
          }
          return _MyReviewCard(
            key: ValueKey('my-review-${state.reviews[index].id}'),
            review: state.reviews[index],
            locale: locale,
          );
        },
      ),
    );
  }
}

class _MyReviewCard extends StatelessWidget {
  const _MyReviewCard({super.key, required this.review, required this.locale});

  final MyReview review;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final service = review.service;
    final slug = service.slug;
    final grouping = [
      service.regionName,
      service.categoryName,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(' · ');
    final createdAt = review.createdAt;
    final comment = review.comment;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: ServicePhoto(url: service.imageUrl),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (grouping.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          grouping,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          ServiceStars(
                            rating: review.rating.toDouble(),
                            size: 15,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${review.rating}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (createdAt != null) ...[
              const SizedBox(height: 8),
              Text(
                DateFormat.yMMMd(locale).format(createdAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            if (comment != null) ...[
              const SizedBox(height: 6),
              Text(comment, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 4),
            BlocBuilder<ServiceReviewWriteCubit, ServiceReviewWriteState>(
              builder: (context, writeState) => Wrap(
                alignment: WrapAlignment.end,
                children: [
                  if (slug != null)
                    TextButton.icon(
                      key: ValueKey('my-review-open-${review.id}'),
                      onPressed: () => context.push(
                        '/service/${Uri.encodeComponent(slug)}'
                        '?name=${Uri.encodeComponent(service.name)}',
                      ),
                      icon: const Icon(AppIcons.storefront_outlined, size: 18),
                      label: Text(l10n.myReviewsOpenService),
                    ),
                  TextButton.icon(
                    key: ValueKey('my-review-edit-${review.id}'),
                    onPressed: writeState.isBusy ? null : () => _edit(context),
                    icon: const Icon(AppIcons.edit_outlined, size: 18),
                    label: Text(l10n.editReviewAction),
                  ),
                  TextButton.icon(
                    key: ValueKey('my-review-delete-${review.id}'),
                    onPressed: writeState.isBusy
                        ? null
                        : () => _delete(context),
                    style: TextButton.styleFrom(foregroundColor: scheme.error),
                    icon: const Icon(AppIcons.delete_outline_rounded, size: 18),
                    label: Text(l10n.deleteReviewAction),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final reviews = context.read<MyReviewsCubit>();
    final write = context.read<ServiceReviewWriteCubit>();

    final draft = await showServiceReviewSheet(
      context,
      isEditing: true,
      initialRating: review.rating,
      initialComment: review.comment,
    );
    if (draft == null || !context.mounted) return;

    final message = await write.edit(
      id: review.id,
      locale: locale,
      rating: draft.rating,
      comment: draft.comment,
    );
    if (!context.mounted) return;
    if (message != null) {
      _snack(context, message);
      return;
    }
    reviews.replace(
      ServiceReview(
        id: review.id,
        rating: draft.rating,
        comment: draft.comment,
      ),
    );
    _snack(context, l10n.reviewUpdated);
  }

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final reviews = context.read<MyReviewsCubit>();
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

    final message = await write.remove(id: review.id);
    if (!context.mounted) return;
    if (message != null) {
      _snack(context, message);
      return;
    }
    reviews.remove(review.id);
    _snack(context, l10n.reviewDeleted);
  }

  static void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ServiceSectionMessage(
          icon: icon,
          message: message,
          action: action,
        ),
      ),
    );
  }
}

class _ListShimmer extends StatelessWidget {
  const _ListShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const ShimmerBox(height: 150, borderRadius: 16),
    );
  }
}
