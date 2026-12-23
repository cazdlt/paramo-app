import 'dart:convert';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../services/app_monitor_service.dart';
import '../theme/app_theme.dart';
import '../utils/icon_storage.dart';

class AppSelectionScreen extends StatefulWidget {
  final List<String> selectedApps;
  final Map<String, String> appNames;
  final bool isOnboarding;
  final VoidCallback? onOnboardingComplete;

  const AppSelectionScreen({
    super.key,
    required this.selectedApps,
    this.appNames = const {},
    this.isOnboarding = false,
    this.onOnboardingComplete,
  });

  @override
  State<AppSelectionScreen> createState() => _AppSelectionScreenState();
}

class _AppSelectionScreenState extends State<AppSelectionScreen> {
  List<LaunchableApp> _installedApps = [];
  List<LaunchableApp> _filteredApps = [];
  Set<String> _selectedPackages = {};
  Map<String, String> _appNames = {};
  bool _isLoading = true;
  bool _isSaving = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedPackages = Set.from(widget.selectedApps);
    _appNames = Map.from(widget.appNames);
    _loadInstalledApps();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInstalledApps() async {
    setState(() => _isLoading = true);

    try {
      final apps = await AppMonitorService.getLaunchableApps();
      if (!mounted) return;

      final sorted = _sortSelectedFirst(apps);
      setState(() {
        _installedApps = sorted;
        _filteredApps = _computeFilteredApps(sorted, _searchQuery);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.appSelectionLoadError('$e'))));
    }
  }

  List<LaunchableApp> _sortSelectedFirst(List<LaunchableApp> apps) {
    final copy = List<LaunchableApp>.from(apps);
    copy.sort((a, b) {
      final aSel = _selectedPackages.contains(a.packageName);
      final bSel = _selectedPackages.contains(b.packageName);
      if (aSel != bSel) return aSel ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return copy;
  }

  List<LaunchableApp> _computeFilteredApps(
    List<LaunchableApp> apps,
    String query,
  ) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return apps;
    }

    final queryLower = trimmed.toLowerCase();
    final matches = <({LaunchableApp app, int rank})>[];
    for (final app in apps) {
      final nameLower = app.name.toLowerCase();
      final pkgLower = app.packageName.toLowerCase();
      final int rank;
      if (nameLower == queryLower) {
        rank = 0;
      } else if (nameLower.startsWith(queryLower)) {
        rank = 1;
      } else if (nameLower.split(RegExp(r'\s+')).any((w) => w.startsWith(queryLower))) {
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
      final aSel = _selectedPackages.contains(a.app.packageName);
      final bSel = _selectedPackages.contains(b.app.packageName);
      if (aSel != bSel) return aSel ? -1 : 1;
      return a.app.name.toLowerCase().compareTo(b.app.name.toLowerCase());
    });

    return matches.map((entry) => entry.app).toList();
  }

  void _updateSearch(String value) {
    setState(() {
      _searchQuery = value;
      _filteredApps = _computeFilteredApps(_installedApps, value);
    });
  }

  void _toggleAppSelection(String packageName) {
    setState(() {
      if (_selectedPackages.contains(packageName)) {
        _selectedPackages.remove(packageName);
      } else {
        _selectedPackages.add(packageName);
      }
    });
  }

  Future<void> _saveSelection() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      await IconStorage.cleanupUnusedIcons(_selectedPackages);

      final updatedAppNames = <String, String>{};
      for (final app in _installedApps) {
        if (_selectedPackages.contains(app.packageName)) {
          updatedAppNames[app.packageName] = app.name;
          final existingIcon = _appNames['${app.packageName}_icon'];
          if (existingIcon != null && existingIcon.isNotEmpty) {
            updatedAppNames['${app.packageName}_icon'] = existingIcon;
          } else {
            final iconBytes = await AppMonitorService.getAppIcon(
              app.packageName,
            );
            if (iconBytes != null) {
              final path = await IconStorage.saveIcon(
                app.packageName,
                iconBytes,
              );
              updatedAppNames['${app.packageName}_icon'] = path;
            }
          }
        }
      }

      if (!mounted) return;
      if (widget.isOnboarding) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'selected_apps',
          json.encode(_selectedPackages.toList()),
        );
        await prefs.setString('app_names', json.encode(updatedAppNames));
        if (!prefs.containsKey('delay_seconds')) {
          await prefs.setInt('delay_seconds', 5);
        }
        if (!prefs.containsKey('time_limit_options')) {
          await prefs.setString('time_limit_options', json.encode([2, 5, 10]));
        }
        await prefs.setBool('is_monitoring', true);
        await prefs.setBool('has_seen_intro', true);
        await AppMonitorService.syncConfig();
        await AppMonitorService.startMonitoring();

        if (!mounted) return;
        widget.onOnboardingComplete?.call();
        return;
      }

      Navigator.pop(context, {
        'selectedApps': _selectedPackages.toList(),
        'appNames': updatedAppNames,
      });
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isOnboarding
              ? l10n.appSelectionOnboardingTitle
              : l10n.appSelectionTitle,
        ),
        actions: [
          if (_selectedPackages.isNotEmpty)
            TextButton(
              onPressed: () => setState(() => _selectedPackages.clear()),
              child: Text(l10n.clear),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.appSelectionSearchHint,
                  filled: true,
                  fillColor: p.surface,
                  prefixIcon: Icon(Icons.search_rounded, color: p.inkTertiary),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.close_rounded, color: p.inkTertiary),
                          onPressed: () {
                            _searchController.clear();
                            _updateSearch('');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(color: p.accentSoft, width: 1.5),
                  ),
                ),
                onChanged: _updateSearch,
              ),
            ),
            Expanded(
              child: _isLoading
                  ? Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: p.accent,
                        ),
                      ),
                    )
                  : _filteredApps.isEmpty
                  ? Center(
                      child: Text(
                        _searchQuery.isEmpty
                            ? l10n.appSelectionNoAppsFound
                            : l10n.appSelectionNoMatches,
                        style: TextStyle(fontSize: 15, color: p.inkSecondary),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      itemCount: _filteredApps.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: p.divider),
                      itemBuilder: (context, index) {
                        final app = _filteredApps[index];
                        final packageName = app.packageName;
                        final isSelected = _selectedPackages.contains(
                          packageName,
                        );

                        return InkWell(
                          onTap: () => _toggleAppSelection(packageName),
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                _LazyAppIcon(packageName: packageName),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    app.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: p.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? p.accent
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected
                                          ? p.accent
                                          : p.inkTertiary,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: isSelected
                                      ? Icon(
                                          Icons.check_rounded,
                                          size: 15,
                                          color: p.onAccent,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: p.canvas,
                border: Border(top: BorderSide(color: p.divider)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSaving ||
                          (widget.isOnboarding && _selectedPackages.isEmpty)
                      ? null
                      : _saveSelection,
                  child: Text(
                    _isSaving
                        ? l10n.saving
                        : widget.isOnboarding
                        ? (_selectedPackages.isEmpty
                              ? l10n.appSelectionOnboardingEmptyCta
                              : l10n.appSelectionOnboardingCta(
                                  _selectedPackages.length,
                                ))
                        : l10n.saveCount(_selectedPackages.length),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LazyAppIcon extends StatefulWidget {
  final String packageName;

  const _LazyAppIcon({required this.packageName});

  @override
  State<_LazyAppIcon> createState() => _LazyAppIconState();
}

class _LazyAppIconState extends State<_LazyAppIcon> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _loadIcon();
  }

  @override
  void didUpdateWidget(covariant _LazyAppIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.packageName != widget.packageName) {
      _bytes = null;
      _loadIcon();
    }
  }

  Future<void> _loadIcon() async {
    final pkg = widget.packageName;
    final bytes = await AppMonitorService.getAppIcon(pkg);
    if (mounted && widget.packageName == pkg && bytes != null) {
      setState(() => _bytes = bytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final bytes = _bytes;
    if (bytes == null) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: p.surfaceMuted,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(Icons.apps_rounded, size: 18, color: p.inkTertiary),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.memory(
        bytes,
        width: 36,
        height: 36,
        cacheWidth: 96,
        cacheHeight: 96,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: p.surfaceMuted,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.apps_rounded, size: 18, color: p.inkTertiary),
          );
        },
      ),
    );
  }
}
