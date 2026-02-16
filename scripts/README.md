# Scripts

## fetch_l_train_stops.py

Downloads MTA NYC Subway GTFS and produces **L train** stops in the app contract format.

**Output:** `TrainAwake/Resources/stops_l.json`

**Run:**

```bash
python3 scripts/fetch_l_train_stops.py
```

**Requirements:** Python 3.9+, network access (to download GTFS zip).

**Contract:** See `docs/CONTRACT.md` and `docs/data-contract.md`.
