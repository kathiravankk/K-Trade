import 'package:flutter/material.dart';
import 'package:k_trade/core/theme/app_colors.dart';
import 'package:k_trade/core/theme/app_text_styles.dart';
import 'package:k_trade/features/watchlist/domain/entities/watchlist.dart';

/// Horizontal selector bar for switching, creating, and managing watchlists.
class WatchlistSelectorBar extends StatelessWidget {
  const WatchlistSelectorBar({
    super.key,
    required this.watchlists,
    required this.activeWatchlist,
    required this.onSelect,
    required this.onCreate,
    required this.onRename,
    required this.onDelete,
    required this.onAddStocks,
  });

  final List<Watchlist> watchlists;
  final Watchlist? activeWatchlist;
  final ValueChanged<String> onSelect;
  final VoidCallback onCreate;
  final ValueChanged<Watchlist> onRename;
  final ValueChanged<Watchlist> onDelete;
  final ValueChanged<Watchlist> onAddStocks;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: watchlists.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == watchlists.length) {
                    return ActionChip(
                      onPressed: onCreate,
                      avatar: const Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      label: const Text('New'),
                      backgroundColor: AppColors.surfaceElevated,
                      side: const BorderSide(color: AppColors.border),
                      labelStyle: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }

                  final wl = watchlists[index];
                  final isSelected = wl.id == activeWatchlist?.id;
                  return ChoiceChip(
                    selected: isSelected,
                    onSelected: (_) => onSelect(wl.id),
                    label: Text('${wl.name} (${wl.symbols.length})'),
                    selectedColor: AppColors.primarySoft,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    showCheckmark: false,
                  );
                },
              ),
            ),
          ),
          if (activeWatchlist != null) ...[
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Add stocks',
              onPressed: () => onAddStocks(activeWatchlist!),
              icon: const Icon(
                Icons.playlist_add_rounded,
                color: AppColors.accent,
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Manage watchlist',
              icon: const Icon(
                Icons.more_vert_rounded,
                color: AppColors.textSecondary,
              ),
              color: AppColors.surfaceElevated,
              onSelected: (value) {
                final wl = activeWatchlist!;
                if (value == 'rename') onRename(wl);
                if (value == 'delete') onDelete(wl);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'rename',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18),
                      SizedBox(width: 10),
                      Text('Rename watchlist', style: AppTextStyles.subtitle),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: AppColors.loss,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Delete watchlist',
                        style: TextStyle(
                          color: AppColors.loss,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
