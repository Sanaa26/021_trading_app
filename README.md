# 021 Trading App — Flutter Assignment

A self-contained Flutter trading simulation built for the Naukri Flutter Developer assignment.

## Features

- Multiple persistent watchlists
- Add/remove/reorder stocks with drag & drop
- Single shared mock market-data feed for all screens
- 10 required stocks:
  `RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`
- Live LTP, change and change %
- Update flash indicator
- Buy/Sell market orders
- Integer paise money representation to avoid floating-point money drift
- Wallet and order history persistence
- Holdings with live P&L
- Holdings sorting by P&L, symbol and current value
- Responsive dense-data UI
- No real backend

## Architecture

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   │   └── market_constants.dart
│   ├── models/
│   │   ├── holding.dart
│   │   ├── order.dart
│   │   ├── stock.dart
│   │   └── watchlist.dart
│   ├── services/
│   │   ├── local_storage.dart
│   │   └── market_feed.dart
│   └── utils/
│       └── money.dart
├── data/
│   └── repositories/
│       └── trading_repository.dart
├── presentation/
│   ├── controllers/
│   │   └── trading_controller.dart
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── market_screen.dart
│   │   ├── watchlist_screen.dart
│   │   ├── ticket_screen.dart
│   │   └── holdings_screen.dart
│   └── widgets/
│       ├── stock_row.dart
│       └── update_flash.dart
└── theme/
    └── app_theme.dart
```

## Money handling

All rupee amounts are represented internally as integer paise (`int`).

Example:

```dart
₹1,234.56 -> 123456 paise
```

This avoids visible floating-point drift in order values, balances, average prices and P&L calculations.

## Mock market feed

`MarketFeed` is the single source of truth for live prices.

- Emits ticks every 200 ms by default.
- Each tick changes one stock.
- The controller keeps the latest price map in memory.
- Every screen consumes the same latest prices.
- Debug stress mode can increase the rate to 20 ms.

The feed is intentionally deterministic enough for a demo while still looking like a live market.

## Persistence

`SharedPreferences` persists:

- watchlists and stock order
- wallet balance
- holdings
- order history

The live market feed itself is not persisted because it represents the current market.

## Run

```bash
flutter pub get
flutter run
```

If creating the project from these source files on a fresh machine, generate the standard Flutter platform folders once with:

```bash
flutter create .
```

Then run:

```bash
flutter pub get
flutter run
```

For an already-created Flutter repository containing the normal `android/`, `ios/`, `web/`, etc. folders, no additional setup is required.

## Suggested demo flow

1. Open Market and show all 10 stocks updating.
2. Create `My Watchlist`.
3. Add RELIANCE, TCS and INFY.
4. Reorder them with drag & drop.
5. Open RELIANCE and place a Buy order.
6. Show confirmation and Holdings.
7. Wait for price ticks and demonstrate live P&L.
8. Sell part/all of the holding.
9. Restart the app and demonstrate persistence.
10. Increase stress mode in debug settings and show the feed remains responsive.

## Important implementation decisions

### Correct tick binding after reorder

Rows are keyed by stock symbol, not by list index. Therefore moving a row cannot make another stock receive its price.

### Same stock across multiple watchlists

Prices live in the central market feed map. Two watchlists containing the same symbol read the exact same current LTP.

### Removed stock

A watchlist removal only removes the symbol from that watchlist. The central feed continues serving the ten-market universe because the Market screen still needs all ten stocks. The removed row has no listener/subscription of its own, so it disappears immediately and remains absent after restart.

### Holdings sorting

Sorting is calculated from the latest price snapshot. When a price crosses another holding's P&L, the visible order can change automatically.

## Assignment checklist

- [x] Flutter
- [x] Mock market data
- [x] 10 required stocks
- [x] Multiple watchlists
- [x] Reorder
- [x] Remove
- [x] Persistence
- [x] Live prices
- [x] Buy/Sell
- [x] Balance validation
- [x] Holdings
- [x] Live P&L
- [x] Sorting
- [x] Integer money arithmetic
- [x] Empty states
- [x] Inline validation
