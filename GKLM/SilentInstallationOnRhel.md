---
title: GKLM Silent Installation on Rhel
description: 
published: true
date: 2026-10-13T16:48:34.217Z
tags: 
editor: markdown
dateCreated: 2026-10-13T15:33:43.806Z
---

# IBM Guardium Key Lifecycle Manager (GKLM) Silent Installation on Linux (Rhel)

## Overview

This document provides a streamlined procedure for installing IBM Guardium Key Lifecycle Manager (GKLM) on Red Hat Enterprise Linux (RHEL) using a silent installation method. Procedures where created based of GKLM ver.5.1.0.0

---

# Phase 1 - Operating System Preparation

## 1. Register the RHEL Server

Verify that the system is registered with Red Hat Subscription Manager.

```bash
rhc connect
```

Provide the appropriate Red Hat username and password when prompted.

---

## 2. Install Korn Shell (ksh)

**GKLM installation utilities require ksh.*

Verify if ksh is installed:

```bash
which ksh
```

Install if necessary:

```bash
dnf install -y ksh
```

Verify:

```bash
ksh --version
```

---

## 3. Configure SELinux

**On Linux OS, SELinux must be disabled & umask set 022 for gklm installation*

Verify current SELinux status:

```bash
getenforce
```

If required for installation, change enforce to Permissive mode:

```bash
setenforce 0
```

Verify:

```bash
getenforce
```

Expected output:

```text
Permissive
```

To make "Permissive" persistent across reboots edit:
```text
/etc/selinux/config & set SELINUX to permissive
 Ex. SELINUX=permissive
```

> Note: Consult current GKLM documentation to determine whether SELinux Permissive mode is required for your version.

---

## 4. Configure User Umask

Display current value:

```bash
umask
```

Set umask to 022:

```bash
umask 022
```

Verify:

```bash
umask
```

Expected output:

```text
0022
```

** Reboot OS for above changes to be persistent

---

# Phase 2 - Stage Installation Files

## 5. Upload Installation Media

Upload GKLM installation packages to:

```text
/tmp
```

Example methods:

- SCP
- WinSCP
- MobaXterm
- SFTP

---

## 6. Create Installation Directory

Create a working directory:

```bash
mkdir -p /home/install/IBM
```

Verify:

```bash
ls -ld /home/install/IBM
```

---

## 7. Extract Installation Media

Extract the installation packages into:

```text
/home/install/IBM
```

Example:

```bash
tar -xvf <gklm_install_media>.tar -C /home/install/IBM
```

---

# Phase 3 - GKLM Temporary Directory Preparation

## 8. Create GKLM Temporary Directory

Create the temporary directory:

```bash
mkdir -p /tmp/gklm
```

Assign permissions:

```bash
chmod 777 /tmp/gklm
```

Verify:

```bash
ls -ld /tmp/gklm
```

Example output:

```text
drwxrwxrwx. 2 root root 6 Oct 5 13:19 /tmp/gklm
```

---

# Phase 4 - Generate Encrypted SKLM Administrator Password

## 9. Create Encrypted Password for Silent Installation

Navigate to Installation Manager tools:

```bash
cd /SKLM/disk1/im/tools
```

Generate an encrypted password:

```bash
./imcl encryptString <password>
```

Example:

```bash
./imcl encryptString IBMpassword123
```

Record the returned encrypted string. It will be required in the silent installation response file.

---

# Phase 5 - Firewall Configuration

## 10. Verify GKLM Ports

Primary GKLM ports:

| Port | Purpose |
|--------|----------|
| 9443 | GKLM Administration GUI |
| 5696 | Key Serving Port |

### Verify Firewall Status

```bash
firewall-cmd --list-all
```

```bash
firewall-cmd --list-ports
```

---

### Check Specific Ports

```bash
firewall-cmd --query-port=9443/tcp
```

```bash
firewall-cmd --query-port=5696/tcp
```

---

### Temporary Firewall Test (Optional)

If connectivity issues are suspected:

```bash
systemctl stop firewalld
```

Test browser access to the GKLM URL.

Restart Firewall:

```bash
systemctl start firewalld
```

---

### Open Port 9443

```bash
firewall-cmd --permanent --add-port=9443/tcp
```

Reload firewall:

```bash
firewall-cmd --reload
```

---

### Open Port 5696

```bash
firewall-cmd --permanent --add-port=5696/tcp
```

Reload firewall:

```bash
firewall-cmd --reload
```

---

### Verify Port Configuration

```bash
firewall-cmd --list-ports
```

Expected output should include:

```text
9443/tcp 5696/tcp
```

---

### Verify Connectivity from Windows

From PowerShell:

```powershell
Test-NetConnection <GKLM_IP_Address> -Port 9443
```

Example:

```powershell
Test-NetConnection 172.22.19.111 -Port 9443
```

---

# Phase 6 - Configure Silent Installation

## 11. Update Silent Response File

Edit:

```text
*install dir*/SKLM_Silent_Linux_Resp.xml
```

Update the following as necessary:

- Repository locations
- Installation paths
- Encrypted sklmadmin password
- Hostname information
- User settings

Verify all installation media paths are accurate before starting the installation.

---

# Phase 7 - Install GKLM

## 12. Run Silent Installation

Navigate to the installation repository and execute:

```bash
./silent_install.sh SKLM_Silent_Linux_Resp.xml -acceptLicense
```

Monitor installation output for errors.

---

## 13. Verify Installation

Verify GKLM services:

```bash
systemctl status gklm
```

or

```bash
ps -ef | grep -i gklm
```

Confirm access to:

```text
https://<hostname>:9443
```

---

## 14. Log In and Apply License

1. Open a browser.
2. Connect to the GKLM administrative console.
3. Log in using the configured sklmadmin account.
4. Apply the GKLM license.
5. Verify all services start successfully.

---

# Phase 8 - Post-Installation Health Check

## 15. Upload Health Check Script

Transfer the health check utility to the GKLM server.
[gklm_health_check.sh](/gklm_health_check.sh)

Example:

```text
gklm_health_check.sh
```

---

## 16. Convert Script from DOS to UNIX Format

Check current format:

```bash
file gklm_health_check.sh
```

Convert line endings:

```bash
dos2unix gklm_health_check.sh
```

Verify conversion:

```bash
file gklm_health_check.sh
```

---

## 17. Make Script Executable

```bash
chmod +x gklm_health_check.sh
```

Run the health check:

```bash
./gklm_health_check.sh
```

Review the output and remediate any reported issues.

---

# Final Validation Checklist

- [ ] RHEL registered and subscribed
- [ ] ksh installed
- [ ] SELinux configured per GKLM requirements
- [ ] Umask set to 022
- [ ] Installation media uploaded and extracted
- [ ] /tmp/gklm created with required permissions
- [ ] Encrypted sklmadmin password generated
- [ ] Firewall ports 9443 and 5696 opened
- [ ] Response file updated and validated
- [ ] Silent installation completed successfully
- [ ] GKLM license applied
- [ ] Browser access verified on port 9443
- [ ] Health check script executed
- [ ] GKLM services verified operational

# Useful Links

- Microsoft: Join a computer to a domain
	https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/join-computer-to-domain?source=recommendations&tabs=cmd&pivots=windows-server-2025
  
- Microsoft: Active Directory domain join permissions
https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/active-directory-domain-join-permissions

- Rhel: [Configuring Remote Authentication](/RedHat/Confure-Remote-Authentication)