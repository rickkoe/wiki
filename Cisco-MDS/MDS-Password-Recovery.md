---
title: Cisco MDS Password Recovery
description: 
published: true
date: 2026-09-15T20:16:53.817Z
tags: 
editor: markdown
dateCreated: 2026-09-15T20:16:53.817Z
---

# Cisco MDS Password Recovery

Recovering a lost `admin` password on a fixed-configuration [[Cisco MDS]] fabric switch requires physical console access and a reload. There is no remote path. Verified against the MDS 9148; the same procedure applies to the 9148S, [[Cisco MDS 9148T]], 9124, 9134 and 9250i. Dual-supervisor directors (9500/9700 series) differ — see [[#Directors]] below.

## Prerequisites

| Requirement | Detail |
|---|---|
| Physical access | Required. No remote or in-band recovery exists. |
| Cable | Cisco rollover cable, RJ-45 to DB-9, or RJ-45 to USB serial adapter |
| Port | The RJ-45 labeled **CONSOLE** — not MGMT |
| Terminal settings | 9600 baud, 8 data bits, no parity, 1 stop bit, no flow control |
| Outage | The switch reloads. Every host path through it drops. |

Before starting, confirm multipathing is healthy on the peer fabric, and capture the boot variables (`show version`, `show boot`) if any session into the switch still works — the system image filename is needed in step 5.

### Check AAA first

If the switch authenticates against TACACS+ or RADIUS and that server is still reachable, confirm local fallback is configured:

```
aaa authentication login default group <server-group> local
```

Without the trailing `local`, the recovered local password still will not get you in.

## Procedure

### 1. Connect the console

Attach the rollover cable and open a terminal session at 9600/8/N/1, no flow control. Confirm output before rebooting.

### 2. Break into boot mode

Power-cycle the switch, or `reload` from another session if one is still open. As the boot banner appears, press **`Ctrl + ]`** (control + right square bracket) repeatedly until the boot prompt appears:

```
switch(boot)#
```

The interrupt window is only a few seconds. Reaching the normal `login:` prompt means it was missed — reload and start pressing at the first BIOS/loader output.

### 3. Identify the system image

```
switch(boot)# dir bootflash:
```

The **system** image looks like `m9100-s*ek9-mz.<version>.bin`. The kickstart image (`m9100-s*ek9-kickstart-mz.<version>.bin`) is a different file and is not what gets loaded in step 5.

**The system image version must match the kickstart that is currently running.** A switch that has been upgraded often holds two or more complete image pairs in bootflash, and picking the wrong system image is the most common way this procedure fails — see [[#Troubleshooting: DLFAILURE 127]].

Read the running kickstart off the boot banner scrolled past in step 2:

```
Booting bootflash:/m9100-s3ek9-kickstart-mz.6.2.23.bin ...
```

That switch must load `m9100-s3ek9-mz.6.2.23.bin` — not the 6.2.3 system image sitting beside it.

### 4. Reset the admin password

```
switch(boot)# configure terminal
switch(boot-config)# admin-password <newpassword>
switch(boot-config)# exit
switch(boot)#
```

Expect this confirmation — it means the command took:

```
WARNING! Enabling local authentication for login through console due to password recovery
```

The boot-mode parser rejects `$ % & ! ~ ` ( ) < >` with `Parameter contains one or more invalid characters`, and the rejection can scroll past unnoticed. Use letters and digits only for the recovery password; set the real one in step 6.

### 5. Boot the system image

```
switch(boot)# load bootflash:m9100-s3ek9-mz.8.4.2c.bin
```

Substitute the filename from step 3. Confirm the version echoed back is the one you intended:

```
Uncompressing system image: bootflash:/m9100-s3ek9-mz.6.2.23.bin
```

The switch then completes its boot into normal NX-OS. **Do not let it reboot before step 6 completes.** The `admin-password` set at the boot prompt lives only in the system image loaded from that same boot session — any reset in between discards it and the old password returns.

### 6. Re-set the password from config mode

Log in as `admin` with the new password, then apply it again normally:

```
switch# configure terminal
switch(config)# username admin password <newpassword> role network-admin
switch(config)# end
switch# copy running-config startup-config
```

### 7. Verify

```
switch# show user-account
switch# show running-config | include username
switch# show snmp user
```

Confirm `admin` carries role `network-admin` and that an SNMP user `admin` exists.

## Why step 6 is not optional

`admin-password` at the boot prompt updates the login credential but does not reliably resync the SNMPv3 user of the same name. Skipping step 6 produces the classic symptom: console and SSH login succeed with the new password, while DCNM/NDFC, SNMP polls and any monitoring tool still fail to authenticate.

Re-setting the password with `username admin password ... role network-admin` in normal config mode updates the local user and the SNMP user together.

## Troubleshooting: DLFAILURE 127

**Symptom.** The procedure appears to run cleanly, the switch boots, and `admin` still fails with `Login incorrect`. Repeating the procedure produces the same result every time.

**What to look for.** Immediately after `load`, the console shows service terminations and then the bootloader banner again:

```
Sep 15 12:31:40 %SYSMGR-3-SERVICE_TERMINATED Service "syslogd" (PID 2438) has
finished with error code SYSMGR_EXITCODE_DLFAILURE (127).

>> MDS-Bootloader-01.00.21 ...
Booting bootflash:/m9100-s3ek9-kickstart-mz.6.2.23.bin ...
```

**Cause.** `DLFAILURE 127` is a dynamic-link failure — the loaded system image cannot link against the running kernel because the kickstart and system versions do not match. The switch resets and performs a **normal autoboot** from its saved boot variables. A normal boot reads `startup-config`, which still carries the old password, so the recovery is silently discarded.

It is easy to miss because the second boot looks completely healthy. The only evidence is the DLFAILURE line and a second bootloader banner where there should have been a login prompt.

**Fix.** Redo the procedure, loading the system image whose version matches the running kickstart (step 3). Verify the `Uncompressing system image:` line names the version you expect, and that no `SYSMGR-3-SERVICE_TERMINATED` messages follow.

**Afterward.** Check the boot variables so the next reload is not a surprise:

```
switch# show boot
```

If they point at the stale pair, repoint and save:

```
switch# configure terminal
switch(config)# boot kickstart bootflash:m9100-s3ek9-kickstart-mz.6.2.23.bin
switch(config)# boot system bootflash:m9100-s3ek9-mz.6.2.23.bin
switch(config)# end
switch# copy running-config startup-config
```

## Gotchas

- **`Ctrl + ]` is the break sequence**, not `Ctrl + C` or Break. PuTTY and SecureCRT pass it through; some emulators intercept it — check the keymap if nothing happens.
- **Password complexity is enforced by default.** If `admin-password` is rejected, use at least eight characters with upper, lower, digit and special. `show password strength-check` confirms the setting after boot.
- **Do not save config from the boot prompt.** `copy running-config startup-config` belongs in step 6, after the switch has fully booted.
- **Two image pairs in bootflash is the norm, not the exception.** After an upgrade the old kickstart and system images usually stay behind. Match the system image to the running kickstart every time.
- **Fabric impact.** On reload the switch drops out of the fabric; principal switch election and zone merge occur when it rejoins. Check `show zone status` and `show fcdomain domain-list` afterward.

## Directors

On MDS 9500 and 9700 directors the standby supervisor must be physically removed or halted before starting. Left in place it resyncs the old configuration back over the recovered one. The rest of the flow is the same, but recovery is per-supervisor.

## Post-recovery checklist

- [ ] `copy running-config startup-config` completed
- [ ] New password stored in the password vault
- [ ] SNMP, DCNM and NDFC credentials updated to match
- [ ] AAA local fallback verified
- [ ] Fabric rejoined cleanly — `show zone status`, `show fcdomain domain-list`
- [ ] Host multipathing restored on attached servers

## Related

- [[Cisco MDS Factory Reset]] — wiping the configuration once access is restored
- [[Cisco MDS]] — product family overview
- [[Cisco MDS 9148T]] · [[Cisco MDS 9148V]] — current-generation 48-port models
- [[Fibre Channel]] · [[SAN Switch Licensing]]

## References

- Cisco Doc ID 29441 — Password Recovery Procedure for the MDS 9000 Series Multilayer Directors and Fabric Switches: https://www.cisco.com/c/en/us/support/docs/storage-networking/mds-9000-series-multilayer-switches/29441-8.html
- Password Recovery Procedure for Cisco NX-OS: https://www.cisco.com/c/en/us/td/docs/switches/datacenter/sw/password_recovery/password-recovery-procedure-for-cisco-nxos.html
- Cisco Community — After password recovery on an MDS 9148 (SNMP user mismatch): https://community.cisco.com/t5/storage-networking/after-password-recover-on-an-mds-9148/td-p/4058738
