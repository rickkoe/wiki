---
title: Cisco MDS Factory Reset
description: 
published: true
date: 2026-09-15T20:17:41.274Z
tags: 
editor: markdown
dateCreated: 2026-09-15T20:17:41.274Z
---

# Cisco MDS Factory Reset

Clearing the startup configuration on a [[Cisco MDS]] fabric switch to return it to factory defaults. Covers the configuration wipe only — boot variables, images and licenses are left in place. Setup of the wiped switch is a separate exercise.

Requires an `admin` login. If the password is unknown, recover it first — see [[Cisco MDS Password Recovery]].

## What `write erase` actually does

```
write erase [boot | debug]
```

| Variant | Effect |
|---|---|
| `write erase` | Erases the entire **startup** configuration **except** configuration affecting loader functionality |
| `write erase boot` | Erases **only** the loader configuration — boot variables and the mgmt0 IP settings |
| `write erase debug` | Clears the debug configuration only |

Two consequences that catch people out:

- **`write erase` does not touch the running configuration.** The switch keeps running its current config until it is reloaded. Nothing visibly changes when the command completes.
- **`write erase` preserves the mgmt0 IP address, netmask and default gateway**, along with the boot variables. Cisco classes those as loader functionality. A switch wiped this way still answers on its management IP after reload. Clearing them requires `write erase boot` as well — a different operation, and one that leaves the switch unable to autoboot.

## Survives the wipe

- NX-OS kickstart and system images in `bootflash:`
- Boot variables (`show boot`)
- mgmt0 IP address, netmask, default gateway
- Installed licenses and the `.lic` file in `bootflash:`
- Everything else in `bootflash:` — logs, scripts, saved configs

## Removed by the wipe

- Hostname, users and passwords, AAA and SNMP configuration
- VSANs, zoning, zonesets and the active zoneset
- Port configuration, port-channels, interface descriptions
- Device aliases, FC domain configuration, port monitor policies
- NTP, syslog, callhome and all other services configuration

## Before you start

The switch drops out of the fabric on reload, and comes back with no zoning. Confirm host multipathing is healthy on the peer fabric first.

Back the configuration up — on-box and off-box:

```
switch# copy running-config bootflash:pre-wipe-YYYYMMDD.cfg
switch# copy running-config sftp://user@host/path/mds9148-2-pre-wipe.cfg
```

Also capture the pieces that are painful to reconstruct from a config file alone:

```
switch# show running-config
switch# show zoneset active
switch# show flogi database
switch# show interface brief
switch# show boot
switch# show license
```

Save the console session to a log file. Once the switch is wiped there is no undo.

## Procedure

### 1. Erase the startup configuration

```
switch# write erase
```

Confirm at the prompt:

```
Warning: This command will erase the startup-configuration.
Do you wish to proceed anyway? (y/n)  [n] y
```

The command returns immediately. Nothing else appears to change — the running configuration is still live.

### 2. Reload without saving

```
switch# reload
```

```
This command will reboot the system. (y/n)?  [n] y
```

**If prompted to save the configuration, answer no.** Saving writes the running configuration back to startup and undoes the erase. This is the single most common way the procedure fails.

Never run `copy running-config startup-config` between step 1 and step 2, for the same reason.

### 3. Handle POAP on first boot

With no startup configuration, the switch attempts PowerOn Auto Provisioning on boot:

```
Abort Power On Auto Provisioning and continue with normal setup ?(yes/no)[n]:
```

Answer `yes` to drop into the normal setup dialog. Left unanswered, POAP runs its DHCP discovery cycle and delays the boot for several minutes before giving up.

The basic setup dialog follows. Escape it with `no` at the first question if configuration is being applied separately:

```
Would you like to enter the basic configuration dialog (yes/no): no
```

### 4. Verify the wipe

```
switch# show startup-config
switch# show running-config
switch# show zoneset
switch# show vsan
```

`show startup-config` should report an empty or default configuration. `show zoneset` should return nothing. The hostname reverts to `switch`.

Confirm what was deliberately preserved:

```
switch# show boot
switch# show license
switch# show interface mgmt0
```

## Gotchas

- **`write erase boot` is not "a more thorough write erase".** It erases *only* the loader configuration, and on its own leaves the startup configuration intact. Running it clears the boot variables, so the switch will not autoboot and needs a manual `boot` from the loader prompt at next power-up. Do not run it casually to "be safe".
- **The wipe is not visible until reload.** A switch sitting between `write erase` and `reload` looks completely normal. Anyone who saves the config in that window silently reverses the wipe.
- **Zoning is gone, but the fabric remembers.** When the wiped switch rejoins a fabric, a zone merge from the neighbouring switch can repopulate the zoneset. If the intent is a genuinely clean switch, keep the ISLs down until it is configured.
- **The mgmt0 IP survives.** Do not assume the switch is unreachable after the wipe, and do not hand a "wiped" switch to someone else assuming its management addressing is gone.
- **Licenses survive**, but verify with `show license` before returning the switch to service rather than discovering a missing feature later.

## Related

- [[Cisco MDS Password Recovery]] — recover `admin` first if the password is unknown
- [[Cisco MDS]] — product family overview
- [[Cisco MDS 9148T]] · [[Cisco MDS 9148V]]

## References

- Cisco MDS 9000 Series Command Reference, Release 8.x — W Commands: https://www.cisco.com/c/en/us/td/docs/switches/datacenter/mds9000/sw/8_x/command/cisco_mds9000_command_ref_8x/w_commands.html
- Cisco MDS 9000 Series Fundamentals Configuration Guide, Release 8.x — Working with Configuration Files: https://www.cisco.com/c/en/us/td/docs/switches/datacenter/mds9000/sw/8_x/config/fundamentals/cisco_mds9000_fundamentals_config_guide_8x/working_with_configuration_files.html
