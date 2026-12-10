# Submission checklist

## Before pushing

- [ ] Run `flutter pub get`
- [ ] Run `flutter analyze`
- [ ] Run `flutter test`
- [ ] Run the app on Android/iOS
- [ ] Create a watchlist
- [ ] Add and reorder stocks
- [ ] Restart and verify persistence
- [ ] Place a buy order
- [ ] Verify holdings and wallet
- [ ] Place a sell order
- [ ] Verify zero-quantity holding disappears
- [ ] Test insufficient balance
- [ ] Test selling more than held
- [ ] Test zero/negative/invalid quantity
- [ ] Record walkthrough video

## Suggested Git history

Use small, meaningful commits instead of one giant commit:

1. `chore: scaffold trading app`
2. `feat: add shared mock market feed`
3. `feat: add persistent watchlists`
4. `feat: add live market screen`
5. `feat: add buy sell ticket`
6. `feat: add holdings and live pnl`
7. `test: add money and controller tests`
8. `docs: add assignment README`

## 2-minute walkthrough script

### 0:00–0:20 Market
Show all ten stocks. Point out that LTP, change and change % update continuously.

### 0:20–0:50 Watchlist
Create a watchlist, add RELIANCE/TCS/INFY, reorder them, remove one, then add the same stock to another watchlist.

### 0:50–1:20 Buy
Open a stock, show live LTP, enter quantity and buy. Show confirmation.

### 1:20–1:45 Holdings
Open Holdings. Show average cost, LTP, current value and live P&L. Change sorting.

### 1:45–2:00 Persistence
Restart the app and show that watchlists, wallet, holdings and order history remain.
