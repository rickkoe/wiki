---
title: FlashSystem Security / Firewall Rules (Ports)
description: 
published: true
date: 2026-11-03T23:16:41.766Z
tags: 
editor: markdown
dateCreated: 2026-11-03T19:35:06.690Z
---

> [!IMPORTANT]
> **Credential Security**
>
> Credentials used by IBM Copy Services Manager (CSM) to authenticate with IBM storage systems and external services are encrypted at rest within the CSM datastore, including datastore backups. Credentials are decrypted only for authentication operations and are transmitted exclusively over TLS-encrypted communications.

---

| Service | Direction | Protocol | Port | Requirement |
|----------|------------|----------|------|-------------|
| Email (SMTP) Notification & Inventory Reports | Outbound | TCP | 25 | ⚪ Optional |
| 🚨 SSH Command-Line Interface (CLI) Access | Inbound | TCP | 22 | 🔴 Required |
| IPv4 DHCP (Node Service Address) | Outbound | UDP | 68 | ⚪ Optional |
| HTTP to HTTPS Redirect (GUI) | Inbound | TCP | 80 | ⚪ Optional |
| Network Time Server (NTP) | Outbound | UDP | 123 | ⚪ Optional |
| SNMP Event Notifications | Outbound | UDP | 162 | ⚪ Optional |
| Remote User Authentication (LDAP) | Outbound | TCP | 389 | ⚪ Optional |
| 🚨 HTTPS Redirect (GUI) | Inbound | TCP | 443 | 🔴 Required |
| Syslog Event Notifications | Outbound | UDP | 514 | ⚪ Optional |
| IPv6 DHCP (Node Service Address) | Outbound | UDP | 547 | ⚪ Optional |
| iSCSI / iSNS / IP Partnership Management | Bidirectional | TCP | 3260 | ⚪ Optional |
| Partnership Replication Traffic (TCP and RDMA-based Partnerships) | Bidirectional | TCP | 3265 | ⚪ Optional |
| Syslog Event Notifications (Secure Syslog) | Outbound | TCP | 6514 | ⚪ Optional |
| RESTful API (HTTPS) | Inbound | TCP | 7443 | ⚪ Optional |
| HTTP to HTTPS Redirect (Alternate GUI Port) | Inbound | TCP | 8080 | ⚪ Optional |
| VASA Provider | Inbound | TCP | 8440 | ⚪ Optional |
| 🚨 HTTPS Management GUI Access | Inbound | TCP | 8443 | 🔴 Required |
| Remote User Authentication Service (HTTP) | Outbound | TCP | 16310 | ⚪ Optional |
| Remote User Authentication Service (HTTPS) | Outbound | TCP | 16311 | ⚪ Optional |
| Ethernet Clustering | Bidirectional | TCP | 21455-21456 | ⚪ Optional |

