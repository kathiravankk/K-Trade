# K-Trade — Flutter Real-Time Trading App

A clean-architecture Flutter trading application built with **BLoC**, **exact `Decimal` monetary arithmetic**, and a **single-source-of-truth mock market-data feed** supporting 10 NSE blue-chip stocks across iOS and Android.

## Quick Start

```bash
flutter pub get
flutter run
```

No extra setup, API keys, or backend services are required.

## Supported Stocks

`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`

## Features

1. **Multi-Watchlist Management**
   - Create, rename, and delete multiple watchlists.
   - Add or toggle stocks from the 10-stock picker.
   - Drag-and-drop reordering (`ReorderableListView`) keyed by symbol so live price bindings stay accurate.
   - Remove stocks and persist all watchlists locally via `SharedPreferences`.
   - Tap any row to open the Buy/Sell Ticket pre-filled with that stock.

2. **Live Prices Mimic (Single Source of Truth)**
   - Continuous mock market-data feed emitting 0.05-snapped NSE-style ticks.
   - Configurable tick rates: **Slow** (5/s), **Normal** (10/s), **Fast** (20/s), **Stress** (50/s), and **Extreme** (100/s).
   - Per-symbol `BlocSelector` + `RepaintBoundary` + animated green/red tick flash (`PriceFlashContainer`) ensure only the ticking row rebuilds, keeping scrolling smooth even under 50–100+ ticks/sec.

3. **Buy / Sell Order Ticket**
   - Pre-filled from Watchlist, Markets, or Holdings.
   - Real-time LTP and projected order value (`quantity × LTP`) with exact `Decimal` math (zero floating-point drift).
   - Inline validation for whole-number positive quantities, available wallet balance (Buy), and held quantity (Sell).
   - Executes at live LTP at submission time, updates weighted average cost / holdings, records persisted order history, and navigates to an Order Confirmation screen.

4. **Portfolio Holdings & Live P&L**
   - Real-time aggregate summary card (Total Invested, Current Value, Total P&L in ₹ and %).
   - Dynamic sorting by **P&L (High-Low)** (default), **Value (High-Low)**, and **Symbol (A-Z)** that reorders live as prices cross.
   - Persists wallet balance (starting at ₹5,00,000.00), holdings, and order history across app restarts.

## Architecture

```
lib/
├── core/           # Theme, exact Decimal math, INR formatters, DI, reusable widgets
└── features/
    ├── market/     # Mock feed datasource, MarketRepository, MarketBloc, MarketsScreen
    ├── watchlist/  # Local persistence, WatchlistBloc, WatchlistScreen, StockPickerSheet
    ├── portfolio/  # Holdings, OrderTicketSheet, OrderConfirmationScreen, OrderHistoryScreen
    └── home/       # MainShellScreen (Watchlist, Markets, Holdings)
```

## Verification

```bash
flutter analyze
flutter test
```
