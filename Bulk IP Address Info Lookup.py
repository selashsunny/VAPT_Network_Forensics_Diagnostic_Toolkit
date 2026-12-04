# Bulk IP Address Info Lookup
# Usage:
# 1. Put IPs inside ips.txt (one IP per line)
# 2. Run: python bulk_ip_info.py
# 3. Output saved to ip_results.csv

import requests
import csv
import time

INPUT_FILE = "ips.txt"
OUTPUT_FILE = "ip_results.csv"

def get_ip_info(ip):
    url = f"https://ipinfo.io/{ip}/json"

    try:
        response = requests.get(url, timeout=5)

        if response.status_code == 200:
            data = response.json()

            return {
                "IP": ip,
                "Hostname": data.get("hostname", ""),
                "City": data.get("city", ""),
                "Region": data.get("region", ""),
                "Country": data.get("country", ""),
                "Location": data.get("loc", ""),
                "Organization": data.get("org", ""),
                "Postal": data.get("postal", ""),
                "Timezone": data.get("timezone", "")
            }

        else:
            return {
                "IP": ip,
                "Error": f"HTTP {response.status_code}"
            }

    except Exception as e:
        return {
            "IP": ip,
            "Error": str(e)
        }

def load_ips():
    with open(INPUT_FILE, "r") as f:
        return [line.strip() for line in f if line.strip()]

def save_results(results):
    keys = set()

    for r in results:
        keys.update(r.keys())

    keys = list(keys)

    with open(OUTPUT_FILE, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=keys)
        writer.writeheader()
        writer.writerows(results)

def main():
    ips = load_ips()

    print(f"[+] Loaded {len(ips)} IPs")

    results = []

    for ip in ips:
        print(f"[*] Checking {ip}")

        info = get_ip_info(ip)
        results.append(info)

        time.sleep(0.5)

    save_results(results)

    print(f"[+] Results saved to {OUTPUT_FILE}")

if __name__ == "__main__":
    main()