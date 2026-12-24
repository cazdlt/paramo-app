import '../services/app_monitor_service.dart';

List<LaunchableApp> sortAppsSelectedFirst(
  List<LaunchableApp> apps, {
  Set<String> selectedPackages = const {},
}) {
  final copy = List<LaunchableApp>.from(apps);
  copy.sort((a, b) {
    final aSel = selectedPackages.contains(a.packageName);
    final bSel = selectedPackages.contains(b.packageName);
    if (aSel != bSel) return aSel ? -1 : 1;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return copy;
}

List<LaunchableApp> filterAndRankApps(
  List<LaunchableApp> apps,
  String query, {
  Set<String> selectedPackages = const {},
}) {
  final trimmed = query.trim();
  if (trimmed.isEmpty) {
    return List<LaunchableApp>.from(apps);
  }

  final queryLower = trimmed.toLowerCase();
  final wordSplit = RegExp(r'\s+');
  final matches = <({LaunchableApp app, int rank})>[];
  for (final app in apps) {
    final nameLower = app.name.toLowerCase();
    final pkgLower = app.packageName.toLowerCase();
    final int rank;
    if (nameLower == queryLower) {
      rank = 0;
    } else if (nameLower.startsWith(queryLower)) {
      rank = 1;
    } else if (nameLower.split(wordSplit).any((w) => w.startsWith(queryLower))) {
      rank = 2;
    } else if (nameLower.contains(queryLower)) {
      rank = 3;
    } else if (pkgLower.contains(queryLower)) {
      rank = 4;
    } else {
      continue;
    }
    matches.add((app: app, rank: rank));
  }

  matches.sort((a, b) {
    if (a.rank != b.rank) return a.rank.compareTo(b.rank);
    final aSel = selectedPackages.contains(a.app.packageName);
    final bSel = selectedPackages.contains(b.app.packageName);
    if (aSel != bSel) return aSel ? -1 : 1;
    return a.app.name.toLowerCase().compareTo(b.app.name.toLowerCase());
  });

  return matches.map((entry) => entry.app).toList();
}
