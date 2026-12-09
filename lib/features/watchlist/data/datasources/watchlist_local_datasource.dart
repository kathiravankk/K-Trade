import 'dart:convert';

import 'package:k_trade/features/watchlist/domain/entities/watchlist.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists watchlists locally using [SharedPreferences].
class WatchlistLocalDataSource {
  WatchlistLocalDataSource({required SharedPreferences prefs}) : _prefs = prefs;

  static const String _storageKey = 'k_trade_watchlists_v1';
  final SharedPreferences _prefs;

  Future<List<Watchlist>> loadWatchlists() async {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      final defaults = _defaultWatchlists();
      await saveWatchlists(defaults);
      return defaults;
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((item) {
        final map = item as Map<String, dynamic>;
        return Watchlist(
          id: map['id'] as String,
          name: map['name'] as String,
          symbols: List<String>.from(map['symbols'] as List<dynamic>),
        );
      }).toList();
    } catch (_) {
      final defaults = _defaultWatchlists();
      await saveWatchlists(defaults);
      return defaults;
    }
  }

  Future<void> saveWatchlists(List<Watchlist> watchlists) async {
    final payload = watchlists
        .map(
          (w) => <String, dynamic>{
            'id': w.id,
            'name': w.name,
            'symbols': w.symbols,
          },
        )
        .toList();
    await _prefs.setString(_storageKey, jsonEncode(payload));
  }

  List<Watchlist> _defaultWatchlists() {
    return const <Watchlist>[
      Watchlist(
        id: 'wl_core',
        name: 'Core Leaders',
        symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'BHARTIARTL'],
      ),
      Watchlist(
        id: 'wl_banks',
        name: 'Banking & Infra',
        symbols: ['HDFCBANK', 'ICICIBANK', 'SBIN', 'AXISBANK', 'LT'],
      ),
    ];
  }
}
