import 'package:dali_alsham/core/utils/distance_formatter.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';

import '../domain/entities/service_summary.dart';

/// The distance a listing may show for one service: the backend's own wording
/// when it sent one, or the kilometers it measured formatted for this locale.
String? serviceDistanceLabel(AppLocalizations l10n, ServiceSummary service) {
  final text = service.distanceText?.trim();
  if (text != null && text.isNotEmpty) return text;

  final km = service.distanceKm;
  if (km == null) return null;
  return formatDistance(l10n, (km * 1000).round());
}
