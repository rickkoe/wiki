---
title: RedHat Cheat Sheet
description: 
published: true
date: 2026-10-12T18:04:14.149Z
tags: redhat
editor: markdown
dateCreated: 2025-04-03T15:23:01.472Z
---

Find out what is taking up space on your server

```plaintext
du -h -x / | sort -rh | head -20
```

# Linux / RHEL Quick Reference Cheat Sheet
### IBM CSM • GKLM • LDAP • AD Administration

---

## System Information

```bash
hostnamectl                 # Show hostname and OS info
hostnamectl set-hostname server.domain.com
cat /etc/os-release         # RHEL version
uname -a                    # Kernel info
uptime                      # System uptime
who -b                      # Last reboot
```

---

## Services

```bash
systemctl status <service>
systemctl start <service>
systemctl stop <service>
systemctl restart <service>
systemctl enable <service>

systemctl list-units --type=service --state=running
```

## Active Directory / Realm

```bash
realm discover esilabs.com
realm list
realm join esilabs.com -U administrator
realm leave esilabs.com
adcli info esilabs.com
adcli testjoin
```

## Kerberos

```bash
kinit administrator@ESILABS.COM
klist
kdestroy
```

## LDAP / LDAPS

```bash
ldapsearch -x -H ldap://dc2.esilabs.com \
-D "CN=csmbind,OU=ESIUsers,DC=esilabs,DC=com" \
-W -b "DC=esilabs,DC=com"

openssl s_client -connect dc2.esilabs.com:636
```

## User & Group Lookup

```bash
id username
getent passwd username
getent group groupname
groups username
```

## Networking

```bash
ip addr
ip route
nslookup dc2.esilabs.com
nslookup -type=SRV _ldap._tcp.esilabs.com
cat /etc/resolv.conf
ping server
nc -zv server 636
```

## Firewall

```bash
firewall-cmd --list-all
firewall-cmd --list-ports
firewall-cmd --permanent --add-port=9443/tcp
firewall-cmd --reload
firewall-cmd --permanent --remove-port=9443/tcp
firewall-cmd --reload
```

## File Permissions

```bash
ls -l
chmod -x file
chmod +x file
chmod 600 file
chmod 750 file
```

## SSSD

```bash
cat /etc/sssd/sssd.conf
sss_cache -E
systemctl restart sssd
```

## Logs

```bash
journalctl -xe
journalctl -f
journalctl -u sssd
journalctl -b
```

## Processes

```bash
ps -ef
ps -ef | grep java
top
kill -9 PID
```

## Storage & Memory

```bash
df -h
free -m
lsblk
mount
```

## VI Editor Quick Keys

```text
i      Insert
I      Insert at beginning of line
o      New line below
ESC    Command mode
:w     Save
:wq    Save & Quit
:q!    Quit without saving
/word  Search
n      Next occurrence
g      Insert line
```

## Common Ports

```text
22    SSH
53    DNS
80    HTTP
443   HTTPS
389   LDAP
636   LDAPS
9443  CSM/GKLM Web UI
```

## Useful Common Cmds

```bash
hostnamectl
realm list
adcli testjoin
klist
ip addr
cat /etc/resolv.conf
getent passwd username
systemctl status sssd
firewall-cmd --list-all
journalctl -xe
```

### AD / LDAP Troubleshooting Order
1. DNS (`nslookup`)
2. Hostname (`hostnamectl`)
3. Kerberos (`kinit`, `klist`)
4. AD Join (`adcli testjoin`)
5. SSSD (`systemctl status sssd`)
6. Firewall (`firewall-cmd --list-all`)
7. Logs (`journalctl -xe`)
