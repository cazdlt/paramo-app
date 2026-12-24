import 'package:flutter_test/flutter_test.dart';
import 'package:paramo/services/app_monitor_service.dart';
import 'package:paramo/utils/app_search.dart';

void main() {
  group('filterAndRankApps', () {
    const apps = [
      LaunchableApp(packageName: 'com.pkg.match', name: 'Other'),
      LaunchableApp(packageName: 'com.example.a', name: 'Supermatch'),
      LaunchableApp(packageName: 'com.example.b', name: 'My Match App'),
      LaunchableApp(packageName: 'com.example.c', name: 'Matchbox'),
      LaunchableApp(packageName: 'com.example.d', name: 'Match'),
    ];

    test('ranks exact > startsWith > word startsWith > name contains > package contains', () {
      final result = filterAndRankApps(apps, 'match');
      expect(result.map((a) => a.name).toList(), [
        'Match',
        'Matchbox',
        'My Match App',
        'Supermatch',
        'Other',
      ]);
    });

    test('breaks rank ties with selected apps first then alphabetical', () {
      const tieApps = [
        LaunchableApp(packageName: 'com.example.z', name: 'Chat Zeta'),
        LaunchableApp(packageName: 'com.example.b', name: 'Chat Beta'),
        LaunchableApp(packageName: 'com.example.a', name: 'Chat Alpha'),
      ];

      final result = filterAndRankApps(
        tieApps,
        'chat',
        selectedPackages: const {'com.example.z'},
      );

      expect(result.map((a) => a.name).toList(), [
        'Chat Zeta',
        'Chat Alpha',
        'Chat Beta',
      ]);
    });

    test('returns copy of input list for empty or whitespace query', () {
      final result = filterAndRankApps(apps, '   ');
      expect(result.map((a) => a.packageName).toList(),
          apps.map((a) => a.packageName).toList());
      expect(identical(result, apps), isFalse);
    });
  });

  group('sortAppsSelectedFirst', () {
    test('places selected apps first sorted alphabetically', () {
      const apps = [
        LaunchableApp(packageName: 'com.example.c', name: 'YouTube'),
        LaunchableApp(packageName: 'com.example.b', name: 'Instagram'),
        LaunchableApp(packageName: 'com.example.a', name: 'Reddit'),
      ];

      final result = sortAppsSelectedFirst(
        apps,
        selectedPackages: const {'com.example.c', 'com.example.a'},
      );

      expect(result.map((a) => a.name).toList(), [
        'Reddit',
        'YouTube',
        'Instagram',
      ]);
    });
  });
}
