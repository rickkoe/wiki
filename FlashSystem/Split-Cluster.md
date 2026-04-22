---
title: Splitting a Cluster with 2x FlashSystems
description: 
published: true
date: 2026-04-22T22:59:58.407Z
tags: cluster, split
editor: markdown
dateCreated: 2024-11-06T22:39:35.699Z
---

# Splitting a Cluster with Multiple I/O Groups

With the introduction of  Flash Grids previous limitations have been lifted from the previous technology of clustering FlashSystems/SVC systems. Scale-out for I/O groups, having like hardware, objects counts, and migrations have been improved with introducing Flash Grid and Policy-Based Replication and HA. In In order to utilize IBM FlashSystem new advancements traditional clustering of systems must be removed.   
  
Below are procedures to split the cluster into separate I/O Groups or rather single system entities. 

This procedure can be applied to multiple volumes therefore scripting the process will more than likely be more efficient.   
 

---

The following names will be used:

**Target System Name =** FS5200

**Target IO Group =** iogrp0-FS200  

**Target Pool =** FS5200pool0*.* 

*\-----------------------------------------------------------*

**Source System Name =** FS5200\_DR 

**Source IO Group =** iogroup1-FS5200\_DR

**Source Pool Name =** FS5200\_DRpool0  
 

> *Ensure the following requirements are met before setting up*

-   *Zoning should be in place so Host connectivity is available to all systems that will be part of the setup if implementing HA or planning partition migration.*
-   *Code Level is at 8.7.0 or above*
-   *Remove all volume snapshots* 

##### Migrate Volumes  to "**iogrp0-FS200**”

1\. Identify All Volumes That Are Not in Pool **FS5200pool0** and Not in **iogrp0-5200**

-   The volumes should be only for **iogrp1-FS5200\_*****DR***  but there may be cases where volumes were moved from system **FS5200** to **FS5200\_DR**.

2\. Correct Outliers by Moving Volumes to Pool and Caching IO Group 0 for System **FS5200**

-   `svctask migratevdisk -copy 0 -mdiskgrp *FS5200pool0 *-vdisk *rhelsbx01_data04*`
    -   this command moves the entire volume to the targeted io group
    -   \* note: you can also use the vdisk\_id instead of the vdisk name
    -   `lsvdiskextent *rhelsbx01_data4*`
        -   can use this command to display the progress of the migration process
-   `svctask addvdiskaccess -iogrp *io_grp0-FS5200 rhelsbx01_data4* `
    -   this command adds host access for the migrated vdisk for io\_group0-5200 on system FS5200

3\. Rescan Multipath on Host system

*\* In this example we were running RHEL and used a script to scan for the new paths. We list the paths, rescan, then list them again to verify they were picked up.* 

Verify current paths

```plaintext
multipath -ll
```

Example

```plaintext
[root@rhelsbx01 ~]# multipath -ll
mpathr (3600507681281017df800000000006643) dm-5 IBM     ,2145
size=32G features='1 queue_if_no_path' hwhandler='0' wp=rw
|-+- policy='service-time 0' prio=50 status=enabled
| |- 2:0:1:4 sdk 8:160  active ready running
| `- 3:0:1:4 sdw 65:96  active ready running
`-+- policy='service-time 0' prio=10 status=enabled
  |- 2:0:0:4 sde 8:64   active ready running
  `- 3:0:0:4 sdq 65:0   active ready running
```

Pickup the new paths using this command:

```plaintext
rescan-scsi-bus -a
```

Verify new paths are discovered

```plaintext
multipath -ll
```

Example

```plaintext
[root@rhelsbx01 ~]# multipath -ll
mpathr (3600507681281017df800000000006643) dm-5 IBM     ,2145
size=32G features='1 queue_if_no_path' hwhandler='0' wp=rw
|-+- policy='service-time 0' prio=50 status=active
| |- 2:0:1:4 sdk  8:160  active ready running
| `- 3:0:1:4 sdw  65:96  active ready running
`-+- policy='service-time 0' prio=10 status=enabled
  |- 2:0:0:4 sde  8:64   active ready running
  |- 3:0:0:4 sdq  65:0   active ready running
  |- 2:0:2:4 sdac 65:192 active ready running
  |- 2:0:3:4 sdai 66:32  active ready running
  |- 3:0:2:4 sdao 66:128 active ready running
  `- 3:0:3:4 sdau 66:224 active ready running
```

4\. Transfer Host Workload to the System of the Migrated Volume 

-   `svctask movevdisk -iogrp *io_grp0-FS5200* *rhelsbx01_data4*`
    -   command moves host IO to vdisk now on system FS5200 which is the new IO group & pool

5\. Disconnect Host Access/Pathing to the Original Volume that Was Migrated

-   `svctask rmvdiskaccess -iogrp *io_grp1-FS5200_DR* *rhelsbx01_data04*`
    -   removes access to vdisk from current canister/node which would be ***iogrp1-FS200DR***

6\. Cleanup Disconnected Paths on Host

remove faulty paths

```plaintext
./remove_flaulty_path.sh
```

Verify old paths are gone 

```plaintext
multipath -ll
```

7\. Verify All Volumes Were Migrated to **FS5200** System

-   ensure all volumes are pointing to correct pool(FS5200\_pool0) and using correct io caching group (io\_grp0-FS5200)
-   ensure all volumes are balanced amongst the 2 canisters in system FS5200

8\. Remove all HA Volumes on **FS5200\_DR** System

9\. Change Cluster Topology from HA to Single Site

10\. Remove Pool **FS5200\_DRpool0** on FS5200\_DR System

11\. Remove assigned drives from **io\_grp1-FS5200\_D**R on FS5200\_DR System

12\. Remove IO Group **iogroup1-FS5200DR** on FS5200\_DR System

13\. Remove System FS5200\_DR from Cluster

**As superuser, ssh into service IP for node1 on system**

Put both nodes into service mode:

```plaintext
sainfo lsservicenodes
satask startservice -force <node2_panel_name>
satask startservice -force <node1_panel_name>
```

Log back into node 1 service IP and issue the following (ensure both nodes are in service):

```plaintext
sainfo lsservicenodes
satask leavecluster -force <node2_panel_name>
satask leavecluster -force <node1_panel_name>
```

  
\*\*\*\* Note  \*\*\*  
The previous steps will reset the superuser password back to factory defaults.  Use \*\*passw0rd\*\* as the password going forward

Log back into node 1 service IP and issue the following (ensure ‘cluster\_id’, ‘cluster\_name’, ‘node\_name’ are blank):

```plaintext
 sainfo lsservicenodes 
 satask chvpd -resetclusterid <node2_panel_name>
 satask chvpd -resetclusterid <node1_panel_name>
```

Reboot the nodes:

```plaintext
 satask stopnode -reboot <node2_panel_name>
 satask stopnode -reboot <node1_panel_name>
```

Log back into node 1 service IP and issue the following (both nodes should show 'node\_status' as _Candidate_ ):

```plaintext
 sainfo lsservicenodes 
```