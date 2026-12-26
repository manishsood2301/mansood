import csv
import os
import msal
import requests

TENANT_ID     = os.environ.get("TENANT_ID")
CLIENT_ID     = os.environ.get("CLIENT_ID")
CLIENT_SECRET = os.environ.get("CLIENT_SECRET")

if not all([TENANT_ID, CLIENT_ID, CLIENT_SECRET]):
    raise RuntimeError("Missing TENANT_ID, CLIENT_ID, or CLIENT_SECRET environment variables.")

GRAPH_HOST = "https://graph.microsoft.com"
AUTHORITY  = "https://login.microsoftonline.com/" + TENANT_ID
SCOPE      = [GRAPH_HOST + "/.default"]

app = msal.ConfidentialClientApplication(
    CLIENT_ID, authority=AUTHORITY, client_credential=CLIENT_SECRET
)
token_response = app.acquire_token_for_client(scopes=SCOPE)

if "access_token" not in token_response:
    raise RuntimeError(f"Auth failed: {token_response.get('error_description')}")

headers = {"Authorization": "Bearer " + token_response["access_token"]}
url = GRAPH_HOST + "/v1.0/deviceManagement/managedDevices"

devices = []
while url:
    resp = requests.get(url, headers=headers, timeout=30)
    resp.raise_for_status()
    data = resp.json()
    devices.extend(data.get("value", []))
    url = data.get("@odata.nextLink")

csv_path = "intune_device_audit.csv"
fields = [
    "deviceName",
    "operatingSystem",
    "osVersion",
    "complianceState",
    "ownerType",
    "lastSyncDateTime",
    "userPrincipalName",
]

with open(csv_path, "w", newline="", encoding="utf-8") as f:
    writer = csv.DictWriter(f, fieldnames=fields, extrasaction="ignore")
    writer.writeheader()
    writer.writerows(devices)

print(f"Exported {len(devices)} managed devices to {csv_path}")
for d in devices:
    print(f"- {d.get('deviceName')} | {d.get('operatingSystem')} {d.get('osVersion')} | {d.get('complianceState')}")
