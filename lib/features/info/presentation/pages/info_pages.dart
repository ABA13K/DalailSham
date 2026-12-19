import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:dali_alsham/core/widgets/centered_content.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../info_texts.dart';

/// Who stands behind the guide, and how to reach it.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';

    return _InfoScaffold(
      title: l10n.aboutTitle,
      sections: arabic ? AppInfoTexts.aboutAr : AppInfoTexts.aboutEn,
      footer: const _ContactCard(),
    );
  }
}

/// What the guide collects and what it does with it.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';

    return _InfoScaffold(
      title: l10n.privacyTitle,
      sections: arabic ? AppInfoTexts.privacyAr : AppInfoTexts.privacyEn,
      introduction: arabic ? AppInfoTexts.privacyIntroAr : AppInfoTexts.privacyIntroEn,
      updatedDate: AppInfoTexts.privacyLastUpdated,
      showUpdated: true,
      footer: const _PrivacyContact(),
    );
  }
}

/// The rules of using the guide, for readers and place owners alike.
class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';

    return _InfoScaffold(
      title: l10n.termsTitle,
      sections: arabic ? AppInfoTexts.termsAr : AppInfoTexts.termsEn,
      showUpdated: true,
    );
  }
}

class _InfoScaffold extends StatelessWidget {
  const _InfoScaffold({
    required this.title,
    required this.sections,
    this.footer,
    this.introduction,
    this.updatedDate,
    this.showUpdated = false,
  });

  final String title;
  final List<InfoSection> sections;
  final Widget? footer;
  final String? introduction;
  final String? updatedDate;
  final bool showUpdated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: CenteredContent(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          children: [
            if (showUpdated) ...[
              Text(
                '${l10n.lastUpdatedLabel}: ${updatedDate ?? AppInfoTexts.lastUpdated}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (introduction != null) ...[
              const SizedBox(height: 18),
              Text(
                introduction!,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.65),
              ),
            ],
            for (final section in sections) ...[
              const SizedBox(height: 18),
              Text(
                section.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                section.body,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.65),
              ),
            ],
            if (footer != null) ...[const SizedBox(height: 24), footer!],
          ],
        ),
      ),
    );
  }
}

/// A direct email action for privacy requests and complaints.
class _PrivacyContact extends StatelessWidget {
  const _PrivacyContact();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        key: const ValueKey('privacy-contact-email'),
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          final l10n = AppLocalizations.of(context);
          var opened = false;
          try {
            opened = await launchUrl(Uri(scheme: 'mailto', path: AppInfoTexts.email));
          } catch (_) {
            opened = false;
          }
          if (!opened) {
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.unsupportedAction)));
          }
        },
        icon: const Icon(Icons.email_outlined),
        label: const Text(AppInfoTexts.email),
      ),
    );
  }
}

/// The guide's lines: where it sits, how to call, write or open its map.
class _ContactCard extends StatelessWidget {
  const _ContactCard();

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.unsupportedAction)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            key: const ValueKey('about-address'),
            leading: Icon(
              AppIcons.location_on_rounded,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n.labelAddress),
            subtitle: Text(
              arabic ? AppInfoTexts.address : AppInfoTexts.addressEn,
            ),
          ),
          ListTile(
            key: const ValueKey('about-phone'),
            leading: Icon(
              AppIcons.call_rounded,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n.labelPhone),
            subtitle: const Text(AppInfoTexts.phone),
            trailing: const Icon(AppIcons.link_rounded, size: 18),
            onTap: () => _open(
              context,
              Uri(
                scheme: 'tel',
                path: AppInfoTexts.phone.replaceAll(RegExp(r'[^0-9+]'), ''),
              ),
            ),
          ),
          ListTile(
            key: const ValueKey('about-email'),
            leading: Icon(
              AppIcons.email_outlined,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n.labelEmail),
            subtitle: const Text(AppInfoTexts.email),
            trailing: const Icon(AppIcons.link_rounded, size: 18),
            onTap: () => _open(context, Uri(scheme: 'mailto', path: AppInfoTexts.email)),
          ),
          ListTile(
            key: const ValueKey('about-map'),
            leading: Icon(
              AppIcons.map_outlined,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n.labelMap),
            trailing: const Icon(AppIcons.link_rounded, size: 18),
            onTap: () => _open(context, Uri.parse(AppInfoTexts.mapUrl)),
          ),
        ],
      ),
    );
  }
}
