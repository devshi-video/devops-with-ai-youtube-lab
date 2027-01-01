"""The bill of QuickCart. It looks at the practice cloud, and counts what each thing costs in a month of 730 hours.
Prices: the public list of US East, January 2027, rounded. Other regions, such as Mumbai, have other prices."""
import configparser
import html
import ipaddress
import http.server
import json

import boto3

SERVER = {"t3.medium": 0.0416, "m5.xlarge": 0.192}      # dollars for one hour
DISK = 0.08         # one GB for one month
ADDRESS = 0.005     # one public address for one hour
NAT = 0.045         # one NAT gateway for one hour
HOURS = 730
BEFORE = 40.42      # the month before last

def cloud(service="ec2"):
    keys = configparser.ConfigParser(); keys.read("/keys/you/credentials"); you = keys["default"]
    return boto3.client(service, endpoint_url="http://cloud:5000", region_name="ap-south-1", aws_access_key_id=you["aws_access_key_id"], aws_secret_access_key=you["aws_secret_access_key"])

def name(thing): return next((t["Value"] for t in thing.get("Tags", []) if t["Key"] == "Name"), None)

def read():
    ec2 = cloud()
    servers = [i for r in ec2.describe_instances()["Reservations"] for i in r["Instances"] if i["State"]["Name"] != "terminated"]
    disks = ec2.describe_volumes()["Volumes"]; addresses = ec2.describe_addresses()["Addresses"]
    gateways = [g for g in ec2.describe_nat_gateways()["NatGateways"] if g["State"] not in ("deleted", "deleting")]
    lines = []
    for size, price in SERVER.items():
        running = sum(i["InstanceType"] == size and i["State"]["Name"] == "running" for i in servers)
        if running: lines.append((f"Servers, {size}", f"{running * HOURS} hours", running * HOURS * price))
    size = sum(d["Size"] for d in disks)
    if size: lines.append(("Disks, gp3", f"{size} GB", size * DISK))
    if addresses: lines.append(("Public addresses", f"{len(addresses) * HOURS} hours", len(addresses) * HOURS * ADDRESS))
    if gateways: lines.append(("NAT gateway", f"{len(gateways) * HOURS} hours", len(gateways) * HOURS * NAT))
    needed = {"The server of the shop": any(name(i) == "quickcart-shop" and i["State"]["Name"] == "running" for i in servers),
              "The disk of the shop": any(name(d) == "shop-disk" for d in disks), "The backup of the orders": any(name(d) == "order-backup" for d in disks)}
    return lines, sum(line[2] for line in lines), needed

def text():
    lines, total, needed = read()
    return "\n".join([f"{'What':<22}{'How much':>14}{'Dollars':>10}"] + [f"{a:<22}{b:>14}{c:>10.2f}" for a, b, c in lines] + [f"{'Total for a month':<36}{total:>10.2f}", f"{'The month before':<36}{BEFORE:>10.2f}", ""]
                     + [f"{'OK  ' if ok else 'GONE'}  {what}" for what, ok in needed.items()]) + "\n"

def page():
    lines, total, needed = read(); high = total > BEFORE * 1.1
    rows = "".join(f"<tr><td>{html.escape(a)}<td>{b}<td class=n>${c:.2f}" for a, b, c in lines)
    ok = "".join(f"<li class={'good' if good else 'bad'}>{'✔' if good else '✘ GONE:'} {what}</li>" for what, good in needed.items())
    return f"""<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1"><title>Bill of QuickCart</title>
<style>body{{font:18px/1.5 system-ui,sans-serif;max-width:680px;margin:0 auto;padding:20px;color:#1d2733;background:#f5f8fa}}h1{{margin:.2em 0}}.box{{background:#fff;border:1px solid #c5ced6;border-radius:12px;padding:8px 20px 16px;margin:16px 0;overflow-x:auto}}
table{{width:100%;border-collapse:collapse}}td,th{{text-align:left;padding:8px 6px;border-bottom:1px solid #e1e7ec}}.n{{text-align:right}}.sum{{font-size:42px;font-weight:700;margin:0}}.bad{{color:#b3261e}}.good{{color:#18794e}}ul{{list-style:none;padding:0}}</style>
<p>Practice cloud. Nobody pays this bill.</p><h1>Bill of QuickCart</h1><div class=box><p class="sum {'bad' if high else 'good'}">${total:.2f} a month</p><p>The month before: ${BEFORE:.2f}. {'<b class=bad>Now it is ' + f'{total / BEFORE:.1f}' + ' times as much.</b>' if high else '<b class=good>Back to normal.</b>'}</p></div>
<div class=box><table><tr><th>What<th>How much<th class=n>Price{rows}</table></div><div class=box><b>What QuickCart needs</b><ul>{ok}</ul></div>"""

def public_file(bucket, key):
    """What a stranger gets at the public address of our storage. The practice cloud cannot answer strangers itself, so this page follows the same two rules:
    the policy must allow everybody, and the public access block must be off."""
    s3 = cloud("s3")
    try: policy = json.loads(s3.get_bucket_policy(Bucket=bucket)["Policy"])
    except s3.exceptions.ClientError: policy = {"Statement": []}
    try: block = s3.get_public_access_block(Bucket=bucket)["PublicAccessBlockConfiguration"].get("RestrictPublicBuckets")
    except s3.exceptions.ClientError: block = False
    if block or not any(rule["Effect"] == "Allow" and rule["Principal"] in ("*", {"AWS": "*"}) for rule in policy["Statement"]): return None
    return s3.get_object(Bucket=bucket, Key=key)["Body"].read().decode()

def knock(who, port):
    """Would the firewall of the shop server let this address in? It reads the real rules, but there is no real server behind them."""
    ec2 = cloud(); server = next(i for r in ec2.describe_instances()["Reservations"] for i in r["Instances"] if name(i) == "quickcart-shop")
    rules = ec2.describe_security_group_rules(Filters=[{"Name": "group-id", "Values": [g["GroupId"] for g in server["SecurityGroups"]]}])["SecurityGroupRules"]
    fits = [r["CidrIpv4"] for r in rules if not r["IsEgress"] and r.get("CidrIpv4") and (r["IpProtocol"] == "-1" or r["FromPort"] <= int(port) <= r["ToPort"]) and ipaddress.ip_address(who) in ipaddress.ip_network(r["CidrIpv4"])]
    return f"OPEN    {who} may use door {port}. The rule: {fits[0]}\n" if fits else f"CLOSED  {who} may not use door {port}. No rule allows it\n"

class Page(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        browser = "text/html" in self.headers.get("Accept", "")
        try:
            if self.path.startswith("/public/"):
                browser = False; found = public_file(*self.path[8:].split("/", 1)); body, code = (found, 200) if found else ("403 Forbidden: AccessDenied\n", 403)
            elif self.path.startswith("/knock/"): browser = False; body, code = knock(*self.path[7:].split("/", 1)), 200
            else: body, code = (page() if browser else text()), 200
        except Exception as problem: body, code = f"The bill cannot read the cloud: {problem}\n", 500
        self.send_response(code); self.send_header("Content-Type", ("text/html" if browser and code == 200 else "text/plain") + "; charset=utf-8"); self.end_headers(); self.wfile.write(body.encode())
    def log_message(self, *_): pass

if __name__ == "__main__": http.server.ThreadingHTTPServer(("", 8001), Page).serve_forever()
