---
title: FlashSystem Ports for Firewall Rules
description: 
published: true
date: 2026-11-03T19:35:06.690Z
tags: 
editor: markdown
dateCreated: 2026-11-03T19:35:06.690Z
---

| Service                                               | Direction | Protocol | Port  | Requirement |
|-------------------------------------------------------|-----------|----------|-------|-------------|
| Email (SMTP) notification and inventory reports       | Outbound  | TCP      | 25    | ⚪ Optional |
| SNMP event notification                               | Outbound  | UDP      | 162   | ⚪ Optional |
| Syslog event notification                             | Outbound  | TCP      | 6514  | ⚪ Optional |
| Syslog event notification                             | Outbound  | UDP      | 514   | ⚪ Optional |
| IPv4 DHCP (Node service address)                      | Outbound  | UDP      | 68    | ⚪ Optional |
| IPv6 DHCP (Node service address)                      | Outbound  | UDP      | 547   | ⚪ Optional |
| Network Time Server (NTP)                             | Outbound  | UDP      | 123   | ⚪ Optional |
| <span style="color:red"><b>SSH for Command-Line Interface (CLI) access</b></span> | Inbound | TCP | 22 | 🔴 Required |
| HTTP to HTTPS redirect for GUI access                 | Inbound   | TCP      | 80    | ⚪ Optional |
| <span style="color:red"><b>HTTPS redirect for GUI access</b></span> | Inbound | TCP | 443 | 🔴 Required |
| HTTP to HTTPS redirect for GUI access                 | Inbound   | TCP      | 8080  | ⚪ Optional |
| <span style="color:red"><b>HTTPS for GUI access</b></span> | Inbound | TCP | 8443 | 🔴 Required |
| Remote user authentication service (HTTP)            | Outbound  | TCP      | 16310 | ⚪ Optional |
| Remote user authentication service (HTTPS)           | Outbound  | TCP      | 16311 | ⚪ Optional |
| Remote user authentication service (LDAP)            | Outbound  | TCP      | 389   | ⚪ Optional |
| iSCSI                                                 | Inbound   | TCP      | 3260  | ⚪ Optional |
| iSCSI iSNS                                            | Outbound  | TCP      | 3260  | ⚪ Optional |
| IP Partnership management IP communication           | Inbound   | TCP      | 3260  | ⚪ Optional |
| IP Partnership management IP communication           | Outbound  | TCP      | 3260  | ⚪ Optional |
| Long-distance partnerships using TCP data path connections | Inbound | TCP | 3265 | ⚪ Optional |
| Long-distance partnerships using TCP data path connections | Outbound | TCP | 3265 | ⚪ Optional |
| Ethernet Clustering data path connections            | Inbound   | TCP      | 21455 | ⚪ Optional |
| Ethernet Clustering data path connections            | Outbound  | TCP      | 21456 | ⚪ Optional |
| Short-distance partnerships using RDMA data path connections | Inbound | TCP | 3265 | ⚪ Optional |
| Short-distance partnerships using RDMA data path connections | Outbound | TCP | 3265 | ⚪ Optional |
| VASA Provider                                         | Inbound   | TCP      | 8440  | ⚪ Optional |
| RESTful API (HTTPS)                                   | Inbound   | TCP      | 7443  | ⚪ Optional |