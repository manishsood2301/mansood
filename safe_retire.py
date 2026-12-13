import csv
import json
from datetime import datetime

def export_stale_devices(input_file, output_csv, threshold=90):
    try:
        with open(input_file, "r", encoding="utf-8") as f:
            devices = json.load(f)

        stale_rows = []
        for dev in devices:
            if dev["daysSinceLastSync"] >= threshold:
                stale_rows.append({
                    "DeviceName": dev["deviceName"],
                    "Owner": dev["userPrincipalName"] or "Unassigned",
                    "DaysInactive": dev["daysSinceLastSync"],
                    "ActionStatus": "Flagged-For-Retire",
                    "Timestamp": datetime.now().strftime("%Y-%m-%d %H:%M:%S")
                })

        with open(output_csv, "w", newline="", encoding="utf-8") as csv_file:
            writer = csv.DictWriter(csv_file, fieldnames=stale_rows[0].keys())
            writer.writeheader()
            writer.writerows(stale_rows)

        print(f"Exported {len(stale_rows)} stale devices to {output_csv}")

    except Exception as err:
        print(f"Export failed: {err}")

export_stale_devices("intune_devices.json", "stale_devices_py.csv")
