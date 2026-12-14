import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../services/app_monitor_service.dart';
import '../utils/icon_storage.dart';

class AppSelectionScreen extends StatefulWidget {
  final List<String> selectedApps;
  final Map<String, String> appNames;

  const AppSelectionScreen({
    super.key,
    required this.selectedApps,
    this.appNames = const {},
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

      setState(() {
        _installedApps = apps;
        _filteredApps = _computeFilteredApps(apps, _searchQuery);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading apps: $e')));
    }
  }

  List<LaunchableApp> _computeFilteredApps(
    List<LaunchableApp> apps,
    String query,
  ) {
    if (query.isEmpty) {
      return apps;
    }

    final queryLower = query.toLowerCase();
    return apps
        .where(
          (app) =>
              app.name.toLowerCase().contains(queryLower) ||
              app.packageName.toLowerCase().contains(queryLower),
        )
        .toList();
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
            final iconBytes = await AppMonitorService.getAppIcon(app.packageName);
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Apps to Monitor'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _saveSelection,
            icon: const Icon(Icons.check, color: Colors.white),
            label: Text(
              'Save (${_selectedPackages.length})',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search apps...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _updateSearch('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: _updateSearch,
            ),
          ),
          if (_selectedPackages.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.deepPurple[50],
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.deepPurple[700]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${_selectedPackages.length} app${_selectedPackages.length == 1 ? '' : 's'} selected',
                      style: TextStyle(
                        color: Colors.deepPurple[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _selectedPackages.clear());
                    },
                    child: const Text('Clear All'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredApps.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty
                              ? 'No apps found'
                              : 'No apps match your search',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredApps.length,
                    itemBuilder: (context, index) {
                      final app = _filteredApps[index];
                      final packageName = app.packageName;
                      final isSelected = _selectedPackages.contains(packageName);

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        elevation: isSelected ? 3 : 1,
                        color: isSelected
                            ? Colors.deepPurple[50]
                            : Colors.white,
                        child: ListTile(
                          leading: _LazyAppIcon(packageName: packageName),
                          title: Text(
                            app.name,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          subtitle: Text(
                            packageName,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Checkbox(
                            value: isSelected,
                            onChanged: (_) => _toggleAppSelection(packageName),
                            activeColor: Colors.deepPurple,
                          ),
                          onTap: () => _toggleAppSelection(packageName),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: _selectedPackages.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _isSaving ? null : _saveSelection,
              backgroundColor: Colors.deepPurple,
              icon: const Icon(Icons.check, color: Colors.white),
              label: Text(
                _isSaving ? 'Saving...' : 'Save Selection',
                style: const TextStyle(color: Colors.white),
              ),
            )
          : null,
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
    final bytes = _bytes;
    if (bytes == null) {
      return const Icon(Icons.android, size: 40, color: Colors.green);
    }

    return Image.memory(
      bytes,
      width: 40,
      height: 40,
      cacheWidth: 96,
      cacheHeight: 96,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.android, size: 40, color: Colors.green);
      },
    );
  }
}
