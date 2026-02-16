#!/usr/bin/env python3
"""
Fetch MTA GTFS and produce L train stops in contract schema for Train Awake.
Output: TrainAwake/Resources/stops_l.json
Schema: { "directions": [ [Stop, ...], [Stop, ...] ] }, each Stop: id, name, lat, lon, sequence (0-based)
"""

import csv
import json
import os
import sys
import zipfile
from io import BytesIO, TextIOWrapper
from pathlib import Path
from urllib.request import urlopen

# MTA NYC Subway GTFS (static)
GTFS_URL = "http://web.mta.info/developers/data/nyct/subway/google_transit.zip"
# Alternative: https://rrgtfsfeeds.s3.amazonaws.com/gtfs_subway.zip

REPO_ROOT = Path(__file__).resolve().parent.parent
OUTPUT_PATH = REPO_ROOT / "TrainAwake" / "Resources" / "stops_l.json"


def download_gtfs() -> bytes:
    print("Downloading MTA GTFS...")
    with urlopen(GTFS_URL, timeout=60) as resp:
        return resp.read()


def parse_gtfs_l_train(zip_data: bytes) -> tuple[list[dict], list[dict]]:
    """Return (stops_direction_0, stops_direction_1) each list of {id, name, lat, lon, sequence}."""
    z = zipfile.ZipFile(BytesIO(zip_data), "r")

    # Read routes: find L train (route_short_name == "L" or route_id containing L)
    routes = {}
    with z.open("routes.txt") as f:
        for row in csv.DictReader(TextIOWrapper(f, encoding="utf-8")):
            rid = row.get("route_id", "")
            short = row.get("route_short_name", "")
            if short == "L" or (rid and "L" in rid.upper() and "L" in short.upper()):
                routes[rid] = row
    if not routes:
        # Try by short_name only
        with z.open("routes.txt") as f:
            for row in csv.DictReader(TextIOWrapper(f, encoding="utf-8")):
                if row.get("route_short_name") == "L":
                    routes[row["route_id"]] = row
    if not routes:
        raise SystemExit("L route not found in routes.txt")

    route_id = list(routes.keys())[0]
    print(f"Using route_id: {route_id}")

    # Read trips for this route; group by direction_id
    trips_by_dir = {0: [], 1: []}
    with z.open("trips.txt") as f:
        for row in csv.DictReader(TextIOWrapper(f, encoding="utf-8")):
            if row.get("route_id") != route_id:
                continue
            try:
                did = int(row.get("direction_id", 0))
            except ValueError:
                did = 0
            if did not in trips_by_dir:
                trips_by_dir[did] = []
            trips_by_dir[did].append(row["trip_id"])

    # Get one representative trip per direction (first trip)
    trip_0 = trips_by_dir[0][0] if trips_by_dir[0] else None
    trip_1 = trips_by_dir[1][0] if trips_by_dir[1] else None

    # Read stop_times: stop_id and stop_sequence for each trip
    stop_sequences = {}  # trip_id -> [(stop_id, sequence), ...]
    with z.open("stop_times.txt") as f:
        reader = csv.DictReader(TextIOWrapper(f, encoding="utf-8"))
        for row in reader:
            tid = row["trip_id"]
            if tid != trip_0 and tid != trip_1:
                continue
            if tid not in stop_sequences:
                stop_sequences[tid] = []
            stop_sequences[tid].append(
                (row["stop_id"], int(row["stop_sequence"]))
            )

    # Sort by sequence and dedupe by stop_id order
    for tid in stop_sequences:
        stop_sequences[tid].sort(key=lambda x: x[1])
        # Keep first occurrence of each stop_id to get unique ordered list
        seen = set()
        ordered = []
        for sid, seq in stop_sequences[tid]:
            if sid not in seen:
                seen.add(sid)
                ordered.append(sid)
        stop_sequences[tid] = ordered

    # Read stops: stop_id -> {stop_name, stop_lat, stop_lon}
    stops_info = {}
    with z.open("stops.txt") as f:
        for row in csv.DictReader(TextIOWrapper(f, encoding="utf-8")):
            stops_info[row["stop_id"]] = {
                "name": row.get("stop_name", row["stop_id"]).strip(),
                "lat": float(row["stop_lat"]),
                "lon": float(row["stop_lon"]),
            }

    def build_direction(trip_id: str) -> list[dict]:
        if not trip_id or trip_id not in stop_sequences:
            return []
        out = []
        for seq, stop_id in enumerate(stop_sequences[trip_id]):
            if stop_id not in stops_info:
                continue
            info = stops_info[stop_id]
            out.append({
                "id": stop_id,
                "name": info["name"],
                "lat": info["lat"],
                "lon": info["lon"],
                "sequence": seq,
            })
        return out

    dir0 = build_direction(trip_0) if trip_0 else []
    dir1 = build_direction(trip_1) if trip_1 else []
    return (dir0, dir1)


def main():
    zip_data = download_gtfs()
    dir0, dir1 = parse_gtfs_l_train(zip_data)
    payload = {"directions": [dir0, dir1]}

    OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    with open(OUTPUT_PATH, "w", encoding="utf-8") as f:
        json.dump(payload, f, indent=2, ensure_ascii=False)

    print(f"Wrote {len(dir0)} + {len(dir1)} stops to {OUTPUT_PATH}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
