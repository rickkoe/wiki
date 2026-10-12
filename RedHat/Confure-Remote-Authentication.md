---
title: Configuring Remote Authentication
description: RHEL LDAP 
published: true
date: 2026-10-12T22:01:34.341Z
tags: 
editor: markdown
dateCreated: 2026-10-12T21:59:44.483Z
---

# RHEL 9 Active Directory Remote Authentication 
## Purpose

This runbook combines all Linux-side and Active Directory-side implementation steps, troubleshooting activities, lessons learned, validation procedures, and delegated permissions requirements discovered during the successful integrations of GKLM02-HA and rhel-gklm02 into the ESILABS Active Directory domain.

---

# Part 1 - Active Directory Preparation
## Configure Active Directory

1. Open Active Directory Users and Computers (ADUC).
2. Enable View → Advanced Features.
3. Locate the target OU used for Linux servers.

Example:

esilabs.com
└── ESIComputers
    └── GKLM Servers

4. Verify the target computer object location using the Canonical Name property.
5. Create or identify a dedicated join account (binduser).

## OU Delegation

Grant:
- Read
- Write
- Read All Properties
- Write All Properties
- Create Computer Objects
- Delete Computer Objects
- Reset Password
- Validated Write to DNS Host Name
- Validated Write to Service Principal Name

# Part 2 - DNS and Active Directory Validation

```bash
dig -t SRV _ldap._tcp.esilabs.com
dig -t SRV _kerberos._tcp.esilabs.com
```

# Part 3 - Linux Host Preparation

```bash
hostnamectl set-hostname rhel-gklm02.esilabs.com
hostname
hostname -f
hostnamectl
```

Update /etc/hosts and validate name resolution.

# Part 4 - Install Required Packages

```bash
dnf install -y realmd sssd sssd-tools adcli oddjob oddjob-mkhomedir samba-common-tools krb5-workstation
```

# Part 5 - Domain Discovery and Kerberos

```bash
realm discover esilabs.com
kinit binduser@ESILABS.COM
klist
```

# Part 6 - Join Active Directory

```bash
realm join esilabs.com -U binduser
```

# Part 7 - Post Join Validation

```bash
realm list
adcli testjoin
systemctl status sssd
id pmoore@esilabs.com
getent passwd pmoore@esilabs.com
```

# Troubleshooting Commands

```bash
realm list
adcli testjoin
kinit binduser@ESILABS.COM
klist
kdestroy
sss_cache -E
systemctl restart sssd
journalctl -u sssd -f
```

# Lessons Learned

- Authentication permissions and join permissions are different.
- Proper hostname configuration is required.
- krb5-workstation is required.
- Validate DNS, Kerberos, and realm discovery before joining.
- Always validate with realm list and adcli testjoin.