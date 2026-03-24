import 'package:flutter/material.dart';

import '../game/building_type.dart';
import '../game/game_state.dart';
import '../game/upgrade.dart';
import 'purchase_flash.dart';
import 'pulse_text.dart';

/// Shop rows as animated containers that expand in place to show description and stats.
class ShopList extends StatefulWidget {
  const ShopList({super.key, required this.gameState});

  final GameState gameState;

  @override
  State<ShopList> createState() => _ShopListState();
}

class _ShopListState extends State<ShopList> {
  int? _expandedIndex;
  final Map<String, bool> _pulsingCounts = {};

  static String _formatPoints(double n) {
    if (n >= 1e24) return '${(n / 1e24).toStringAsFixed(2)}Sp';
    if (n >= 1e21) return '${(n / 1e21).toStringAsFixed(2)}Sx';
    if (n >= 1e18) return '${(n / 1e18).toStringAsFixed(2)}Qn';
    if (n >= 1e15) return '${(n / 1e15).toStringAsFixed(2)}Qd';
    if (n >= 1e12) return '${(n / 1e12).toStringAsFixed(2)}T';
    if (n >= 1e9) return '${(n / 1e9).toStringAsFixed(2)}B';
    if (n >= 1e6) return '${(n / 1e6).toStringAsFixed(2)}M';
    if (n >= 1e3) return '${(n / 1e3).toStringAsFixed(2)}K';
    return n >= 1 ? n.toStringAsFixed(0) : n.toStringAsFixed(1);
  }

  void _onPurchase(String buildingId, int newCount) {
    if (newCount > 1) {
      setState(() {
        _pulsingCounts[buildingId] = true;
      });
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) {
          setState(() {
            _pulsingCounts[buildingId] = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.gameState,
      builder: (context, _) {
        final visible = BuildingType.all
            .where((t) => widget.gameState.isUnlocked(t))
            .toList();
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: visible.length,
          itemBuilder: (context, index) {
            final type = visible[index];
            final isExpanded = _expandedIndex == index;
            final afford = widget.gameState.canAfford(type);
            final count = widget.gameState.buildingCount(type);
            final nextCost = widget.gameState.costOfNext(type);
            final isOwned = count >= 1;
            final isPurchasing = widget.gameState.wasRecentlyPurchased(type.id);
            final isUnlocking = widget.gameState.wasRecentlyUnlocked(type.id);
            final mutedColor = theme.colorScheme.onSurface.withValues(
              alpha: 0.5,
            );
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: PurchaseFlash(
                isFlashing: isPurchasing || isUnlocking,
                child: Material(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: isExpanded ? 0.6 : 0.35,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _expandedIndex = isExpanded ? null : index;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      alignment: Alignment.topCenter,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color:
                                        theme.colorScheme.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    type.icon,
                                    size: 28,
                                    color: isOwned
                                        ? theme.colorScheme.primary
                                        : mutedColor,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        type.displayName,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: isOwned
                                                  ? null
                                                  : mutedColor,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      PulseText(
                                        isPulsing:
                                            _pulsingCounts[type.id] == true,
                                        child: Text(
                                          'Owned: $count · Next: ${_formatPoints(nextCost)}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: isOwned
                                                    ? theme
                                                          .colorScheme
                                                          .onSurfaceVariant
                                                    : mutedColor,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: afford
                                      ? () {
                                          widget.gameState.buyBuilding(type);
                                          _onPurchase(type.id, count + 1);
                                        }
                                      : null,
                                  child: const Text('Buy'),
                                ),
                              ],
                            ),
                          ),
                          if (isExpanded)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: _BuildingDetailContent(
                                buildingType: type,
                                gameState: widget.gameState,
                                formatPoints: _formatPoints,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _BuildingDetailContent extends StatelessWidget {
  const _BuildingDetailContent({
    required this.buildingType,
    required this.gameState,
    required this.formatPoints,
  });

  final BuildingType buildingType;
  final GameState gameState;
  final String Function(double) formatPoints;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: gameState,
      builder: (context, _) {
        final count = gameState.buildingCount(buildingType);
        final totalFromType = gameState.productionFromBuilding(buildingType);
        final totalPps = gameState.totalProductionPerSecond;
        final shareOfTotal = totalPps > 0
            ? (totalFromType / totalPps * 100)
            : 0.0;
        final nextCost = gameState.costOfNext(buildingType);
        final canAfford = gameState.canAfford(buildingType);
        final unlocked = gameState.isUnlocked(buildingType);
        final upgradesForBuilding = Upgrade.forBuilding(buildingType.id);
        final purchasedUpgrades = upgradesForBuilding
            .where((u) => gameState.hasUpgrade(u.id))
            .toList();
        final availableUpgrades = upgradesForBuilding
            .where(
              (u) =>
                  !gameState.hasUpgrade(u.id) && gameState.isUpgradeUnlocked(u),
            )
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (count > 0) ...[
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: List.generate(
                  count,
                  (_) => Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      buildingType.icon,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              buildingType.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (purchasedUpgrades.isNotEmpty) ...[
              const SizedBox(height: 12),
              ...purchasedUpgrades.map(
                (u) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    u.description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
            if (count >= 1 && availableUpgrades.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Level Up',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...availableUpgrades.map(
                (u) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          u.name,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      FilledButton(
                        onPressed: gameState.canAffordUpgrade(u)
                            ? () => gameState.buyUpgrade(u)
                            : null,
                        child: Text(formatPoints(u.cost)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 16),
            Text(
              'Statistics',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _StatRow(label: 'Owned', value: '$count'),
            _StatRow(
              label: 'Production per unit',
              value: count > 0
                  ? '${formatPoints(totalFromType / count)} / sec'
                  : '${formatPoints(buildingType.productionPerSecond)} / sec (base)',
            ),
            _StatRow(
              label: 'Total production',
              value: '${formatPoints(totalFromType)} / sec',
            ),
            _StatRow(
              label: 'Share of total production',
              value: totalPps > 0 ? '${shareOfTotal.toStringAsFixed(1)}%' : '—',
            ),
            _StatRow(label: 'Next purchase', value: formatPoints(nextCost)),
            if (unlocked) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: canAfford
                    ? () => gameState.buyBuilding(buildingType)
                    : null,
                icon: const Icon(Icons.add_shopping_cart, size: 18),
                label: Text(
                  canAfford
                      ? 'Buy one (${formatPoints(nextCost)})'
                      : 'Need ${formatPoints(nextCost)}',
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'Unlock by owning one of the previous building type.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.right,
          ),
        ],
      ),
    );
  }
}
