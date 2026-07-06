# Linux Security Labs — Host Firewall & File-Integrity Monitoring

Two hands-on defensive-security labs from **CIT 20300 (Information Security)** at Purdue
University Indianapolis, done on Kali Linux. Each includes the original graded lab report
plus a **clean, reproducible script** I wrote from the same steps so the work can be run
again.

---

## 1. Host firewall with `iptables` (default-deny)

Configured a stateful host firewall on Kali using a **deny-by-default** posture — the
most important firewall principle: drop everything, then explicitly allow only what's
needed.

- Set `INPUT`, `OUTPUT`, `FORWARD` default policies to **DROP** (IPv4 **and** IPv6, so v6
  can't be used to bypass the rules)
- Allowed only required services: **DNS (53), HTTP (80), HTTPS (443), SSH (22), ICMP echo,
  and a dev web server on 8080**
- Added a **stateful** rule (`-m state --state RELATED,ESTABLISHED`) so reply traffic for
  connections we started is allowed back in
- Verified end-to-end: pinged host↔VM, SSH'd in, and reached a Python `http.server` on
  8080 from the host
- Confirmed with `iptables -vnL --line-numbers`

▶️ **Reconstructed ruleset:** [`firewall/scripts/iptables_rules.sh`](firewall/scripts/iptables_rules.sh)
📄 **Full report:** [`firewall/Firewall-Lab-Report.pdf`](firewall/Firewall-Lab-Report.pdf)

| Default DROP policy | Allowed-traffic rules | Stateful rules |
|---------------------|-----------------------|----------------|
| ![drop](firewall/screenshots/Set%20Default%20Policies%20to%20Drop.png) | ![allow](firewall/screenshots/Add%20Iptables%20Rules%20for%20Allowed%20Traffic.png) | ![state](firewall/screenshots/Add%20State-Related%20Rules.png) |

## 2. File-integrity monitoring / tamper detection

Built a simple **host-based intrusion detection** workflow using cryptographic checksums
— the same principle behind tools like AIDE and Tripwire.

- Generated 25 test files, then **baselined** them with `sha256sum * > baseline.sums`
- Later re-verified with `sha256sum -c baseline.sums`
- **Modified 3 files**, re-ran the check, and the tool correctly reported
  `file001..003: FAILED` with `WARNING: 3 computed checksums did NOT match` — while the
  other 22 stayed `OK`

This demonstrates how a defender detects unauthorized file changes (malware, backdoors,
tampering) even when the attacker leaves no other trace.

▶️ **Reusable tool:** [`file-integrity-monitor/scripts/file_integrity_check.sh`](file-integrity-monitor/scripts/file_integrity_check.sh)

```bash
./file_integrity_check.sh baseline /etc     # record known-good hashes
# ... time passes / attacker modifies a file ...
./file_integrity_check.sh verify   /etc     # flags anything that changed
```

📄 **Full report:** [`file-integrity-monitor/File-Integrity-Lab-Report.pdf`](file-integrity-monitor/File-Integrity-Lab-Report.pdf)

## Skills demonstrated

`iptables` / `ip6tables` · stateful firewalls · default-deny design · Linux hardening ·
file-integrity monitoring · `sha256sum` · host-based IDS concepts · Kali Linux · Bash

---

*Part of my B.S. in Cybersecurity coursework at Purdue University Indianapolis.*
