import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import '../models/stats_models.dart';
import '../services/app_monitor_service.dart';
import '../theme/app_theme.dart';

class StatsScreen extends StatefulWidget {
  final Map<String, String> appNames;

  const StatsScreen({super.key, required this.appNames});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  StatsRange _selectedRange = StatsRange.today;
  MindfulStats _stats = const MindfulStats();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    final data = await AppMonitorService.getStats(_selectedRange);
    if (!mounted) return;
    setState(() {
      _stats = data;
      _isLoading = false;
    });
  }

  void _selectRange(StatsRange range) {
    if (_selectedRange == range) return;
    setState(() => _selectedRange = range);
    _loadStats();
  }

  String _rangeLabel(AppLocalizations l10n, StatsRange range) {
    switch (range) {
      case StatsRange.today:
        return l10n.statsRangeToday;
      case StatsRange.week:
        return l10n.statsRangeWeek;
      case StatsRange.month:
        return l10n.statsRangeMonth;
      case StatsRange.all:
        return l10n.statsRangeAll;
    }
  }

  String _slotLabel(AppLocalizations l10n, String slot) {
    switch (slot) {
      case 'morning':
        return l10n.statsSlotMorning;
      case 'afternoon':
        return l10n.statsSlotAfternoon;
      case 'evening':
        return l10n.statsSlotEvening;
      default:
        return l10n.statsSlotNight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.stats)),
      body: SafeArea(
        child: RefreshIndicator(
          color: p.accent,
          onRefresh: _loadStats,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildRangeSelector(p, l10n),
                const SizedBox(height: 20),
                if (_isLoading)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 64),
                    child: Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: p.accent,
                        ),
                      ),
                    ),
                  )
                else if (!_stats.hasActivity)
                  _buildEmptyState(p, l10n)
                else ...[
                  _buildOverviewCard(p, l10n),
                  if (_stats.totalLimitDecisions > 0) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle(p, l10n.statsLimitRespect),
                    const SizedBox(height: 10),
                    _buildLimitRespectCard(p, l10n),
                  ],
                  if (_stats.totalAttempts > 0) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle(p, l10n.statsPeakHours),
                    const SizedBox(height: 10),
                    _buildPeakHoursCard(p, l10n),
                  ],
                  if (_stats.apps.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle(p, l10n.statsByApp),
                    const SizedBox(height: 10),
                    _buildAppsBreakdownCard(p, l10n),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRangeSelector(MistPalette p, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: StatsRange.values.map((range) {
          final selected = range == _selectedRange;
          return Expanded(
            child: GestureDetector(
              onTap: () => _selectRange(range),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? p.surfaceMuted : Colors.transparent,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  _rangeLabel(l10n, range),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? p.ink : p.inkSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(MistPalette p, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Icon(Icons.insights_rounded, size: 32, color: p.inkTertiary),
          const SizedBox(height: 12),
          Text(
            l10n.statsEmptyTitle,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.statsEmptyDesc,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: p.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(MistPalette p, AppLocalizations l10n) {
    final brakePercent = (_stats.brakeRate * 100).round();
    final attemptsSubtitle = _stats.totalAttempts == 0
        ? l10n.statsNoOpensAttempted
        : l10n.statsPercentOfAttempts(brakePercent, _stats.totalAttempts);
    final limitLabel = _stats.totalLimitDecisions == 0
        ? '—'
        : '${(_stats.limitRespectRate * 100).round()}%';
    final limitSub = _stats.totalLimitDecisions == 0
        ? l10n.statsNoLimitsReached
        : l10n.statsClosedOfTotal(
            _stats.limitRespectedCount,
            _stats.totalLimitDecisions,
          );

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeEntriesAvoided,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: p.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_stats.avoidedCount}',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.8,
                        height: 1.05,
                        color: p.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      attemptsSubtitle,
                      style: TextStyle(fontSize: 12.5, color: p.inkSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeMindfulTime,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: p.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      MindfulStats.formatDuration(_stats.mindfulPauseMs),
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.8,
                        height: 1.05,
                        color: p.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.statsInBreathingMoments,
                      style: TextStyle(fontSize: 12.5, color: p.inkSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.statsMonitoredAppTime,
                      style: TextStyle(fontSize: 12.5, color: p.inkSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      MindfulStats.formatDuration(_stats.appUsageMs),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.statsActiveScreenTime,
                      style: TextStyle(fontSize: 12, color: p.inkTertiary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.statsLimitsRespected,
                      style: TextStyle(fontSize: 12.5, color: p.inkSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      limitLabel,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      limitSub,
                      style: TextStyle(fontSize: 12, color: p.inkTertiary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLimitRespectCard(MistPalette p, AppLocalizations l10n) {
    final total = _stats.totalLimitDecisions;
    final respectedRatio = total == 0 ? 0.0 : _stats.limitRespectedCount / total;
    final respectedFlex = (respectedRatio * 1000).round().clamp(0, 1000);
    final extendedFlex = 1000 - respectedFlex;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  if (respectedFlex > 0)
                    Expanded(
                      flex: respectedFlex,
                      child: Container(color: p.accent),
                    ),
                  if (extendedFlex > 0)
                    Expanded(
                      flex: extendedFlex,
                      child: Container(color: p.warning),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLegendItem(
                p,
                color: p.accent,
                label: l10n.statsClosedOnTime,
                value: '${_stats.limitRespectedCount}',
              ),
              _buildLegendItem(
                p,
                color: p.warning,
                label: l10n.statsExtended,
                value: '${_stats.limitExtendedCount}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(
    MistPalette p, {
    required Color color,
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(fontSize: 13.5, color: p.inkSecondary),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: p.ink,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildPeakHoursCard(MistPalette p, AppLocalizations l10n) {
    var maxAttempts = 1;
    for (final slot in _stats.timeSlots) {
      if (slot.attempts > maxAttempts) {
        maxAttempts = slot.attempts;
      }
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_stats.peakHour >= 0) ...[
            Text(
              l10n.statsMostAttemptsAround(
                MindfulStats.formatHour(_stats.peakHour),
              ),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: p.ink,
              ),
            ),
            const SizedBox(height: 14),
          ],
          for (var i = 0; i < _stats.timeSlots.length; i++) ...[
            _buildTimeSlotRow(p, l10n, _stats.timeSlots[i], maxAttempts),
            if (i < _stats.timeSlots.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeSlotRow(
    MistPalette p,
    AppLocalizations l10n,
    TimeSlotStats slot,
    int maxAttempts,
  ) {
    final ratio = slot.attempts / maxAttempts;
    final detail = slot.attempts == 0
        ? '0'
        : l10n.statsSlotDetail(slot.attempts, slot.avoided);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  _slotLabel(l10n, slot.slot),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: p.ink,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  slot.hoursLabel,
                  style: TextStyle(fontSize: 12, color: p.inkTertiary),
                ),
              ],
            ),
            Text(
              detail,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: slot.attempts == 0 ? p.inkTertiary : p.inkSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 7,
            color: p.surfaceMuted,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: ratio.clamp(0.0, 1.0),
              child: Container(color: p.accent),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppsBreakdownCard(MistPalette p, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          for (var i = 0; i < _stats.apps.length; i++) ...[
            _buildAppRow(p, l10n, _stats.apps[i]),
            if (i < _stats.apps.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Divider(color: p.divider, height: 1),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildAppRow(
    MistPalette p,
    AppLocalizations l10n,
    AppUsageStats app,
  ) {
    final brakePercent = (app.brakeRate * 100).round();
    final usageLabel = MindfulStats.formatDuration(app.usageMs);
    final pauseLabel = MindfulStats.formatDuration(app.mindfulPauseMs);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildAppIcon(app.packageName, p),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  app.appName,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
              ),
              if (app.totalAttempts > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: p.surfaceMuted,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.statsPercentAvoided(brakePercent),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: p.accent,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (app.totalAttempts > 0) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 6,
                color: p.surfaceMuted,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: app.brakeRate.clamp(0.0, 1.0),
                  child: Container(color: p.accent),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            l10n.statsAppSummary(
              app.avoidedCount,
              app.totalAttempts,
              usageLabel,
              pauseLabel,
            ),
            style: TextStyle(
              fontSize: 12.5,
              color: p.inkSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(MistPalette p, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: p.inkSecondary,
        ),
      ),
    );
  }

  Widget _buildAppIcon(String packageName, MistPalette p) {
    final iconPath = widget.appNames['${packageName}_icon'];

    if (iconPath != null && iconPath.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(iconPath),
          width: 32,
          height: 32,
          cacheWidth: 96,
          cacheHeight: 96,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) {
            return _fallbackIcon(p);
          },
        ),
      );
    }

    return _fallbackIcon(p);
  }

  Widget _fallbackIcon(MistPalette p) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(Icons.apps_rounded, size: 18, color: p.inkSecondary),
    );
  }
}
