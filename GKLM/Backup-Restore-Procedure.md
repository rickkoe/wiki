---
title: GKLM Backup & Restore Migration Procedure
description: 
published: true
date: 2026-10-15T21:19:00.638Z
tags: 
editor: markdown
dateCreated: 2026-10-15T20:25:53.962Z
---

# GKLM Backup and Restore Migration Procedure

## Overview

This procedure describes how to back up and restore IBM Guardium Key Lifecycle Manager (GKLM) when migrating from an older version to a newer release.

> **Important:** Before upgrading from GKLM 2.5, 2.6, or 2.7 to GKLM 3.0 or later, verify that the master key size is set to **256 bits**.

### Verify and Update Master Key Size

Do **not** manually modify the `tklm.encryption.keysize` property.

Use the Master Key REST APIs instead:

View the current master key size.
```http
GET /GKLM/rest/v1/keys
```

Change the master key size if necessary. 

```http
PUT /GKLM/rest/v1/ckms/masterKey
```



---

# Backup Procedure

## Step 1 - Locate the Migration Utility on the New System

Locate the migration utility folder that corresponds to the GKLM version being backed up and copy the appropriate `sklmv##` directory.

### Windows

```text
SKLM_INSTALL_HOME\migration\utilities\sklmv##
```

Default location:

```text
C:\Program Files\IBM\GKLMV50\migration\utilities\sklmv##
```

### Linux

```text
SKLM_INSTALL_HOME/migration/utilities/sklmv##
```

Default location:

```text
/opt/IBM/GKLMV50/migration/utilities/sklmv##
```

---

## Step 2 - Copy the Migration Utility to the Old System

On the source (old) GKLM server:

1. Copy the appropriate `sklmv##` directory from the GKLM 5.x installation.
2. Place the directory in a local working location of your choice.

---

## Step 3 - Configure *backup.properties*

Edit the file:

```text
backup.properties
```

located in the `sklmv##` directory.

### Requirements

- All properties must be configured.
- `BACKUP_DIR` is optional.
- If `BACKUP_DIR` is omitted, the backup file is created in:

```text
./backup
```

under the directory where the backup utility is executed.

> **Windows Note:** Do not include leading or trailing spaces in property names or values.

---

### Sample backup.properties - Windows (GKLM 5.1)

```properties
WAS_HOME=C:\\Program Files\\IBM\\WebSphere\\Liberty
JAVA_HOME=C:\\Program Files\\IBM\\WebSphere\\Liberty\\java\\21.0\\bin
BACKUP_PASSWORD=passw0rd123
DB_PASSWORD=sklmdb2_password
WAS_USER_PWD=wasadmin_password
BACKUP_DIR=C:\\sklmv40_backup
```

### Sample backup.properties - Windows (GKLM 5.0)

```properties
WAS_HOME=C:\\Program Files (x86)\\IBM\\WebSphere\\Liberty
JAVA_HOME=C:\\Program Files\\IBM\\WebSphere\\Liberty\\java\\8.0\\bin
BACKUP_PASSWORD=passw0rd123
DB_PASSWORD=sklmdb2_password
WAS_USER_PWD=wasadmin_password
BACKUP_DIR=C:\\sklmv40_backup
```

### Sample backup.properties - Linux (GKLM 5.1)

```properties
WAS_HOME=/opt/IBM/WebSphere/Liberty
JAVA_HOME=/opt/IBM/WebSphere/Liberty/java/21.0
BACKUP_PASSWORD=passw0rd123
DB_PASSWORD=sklmdb2_password
WAS_USER_PWD=wasadmin_password
BACKUP_DIR=/sklmv40_backup
```

### Sample backup.properties - Linux (GKLM 5.0)

```properties
WAS_HOME=/opt/IBM/WebSphere/Liberty
JAVA_HOME=/opt/IBM/WebSphere/Liberty/java/8.0
BACKUP_PASSWORD=passw0rd123
DB_PASSWORD=sklmdb2_password
WAS_USER_PWD=wasadmin_password
BACKUP_DIR=/sklmv40_backup
```

### Windows Path Format Examples

Use either of the following formats:

```text
C:\\sklmv40_backup
```

or

```text
C:/sklmv40_backup
```

---

## Step 4 - Run the Backup Utility

### Windows

Navigate to the `sklmv##` directory and run:

```cmd
backupV##.bat
```

Example:

```cmd
backupV40.bat
```

---

### Linux

Navigate to the `sklmv##` directory.

Verify executable permissions:

```bash
chmod 755 backupV##.sh
```

Example:

```bash
chmod 755 backupV40.sh
```

Run the backup utility:

```bash
./backupV##.sh
```

Example:

```bash
./backupV40.sh
```

---

# Restore Procedure

## Prerequisites

Before performing a restore:

1. Place the system in a maintenance window.
2. Take a backup of the current GKLM environment.
3. Verify the migration backup file is available.

> The utility directory names and script names vary depending on the source GKLM version being restored.

---

## Step 1 - Log In

Log in to the target GKLM server using the non-root account that owns the Db2 and Liberty services.

Example:

```text
sklmdb50
```

---

## Step 2 - Copy the Backup File

Copy the migration backup file into the `SKLM_DATA` directory on the target server.
- 	/opt/IBM/WebSphere/Liberty/products/sklm/data
-   C:\ProgramFiles\IBM\WebSphere\Liberty\products\sklm\data


Example:

```text
SKLM_DATA/sklm_v4.0_20210429013250-0400_migration_backup.jar
```

---

## Step 3 - Configure restore.properties

Locate the restore utility directory.

### Windows

```text
SKLM_INSTALL_HOME\migration\utilities\sklmv##
```

Example:

```text
C:\Program Files\IBM\SKLMV50\migration\utilities\sklmv50
```

### Linux

```text
SKLM_INSTALL_HOME/migration/utilities/sklmv##
```

Example:

```text
/opt/IBM/SKLMV50/migration/utilities/sklmv50
```

Edit:

```text
restore.properties
```

> **Windows Note:** Do not include leading or trailing spaces in property names or values.

---

### Sample restore.properties - Windows (GKLM 5.1)

```properties
WAS_HOME=C:\\Program Files\\IBM\\WebSphere\\Liberty
JAVA_HOME=C:\\Program Files\\IBM\\WebSphere\\Liberty\\java\\21.0
BACKUP_PASSWORD=passw0rd123
DB_PASSWORD=db2_password
RESTORE_FILE=SKLM_DATA\\sklm_v4.0_20210429013250-0400_migration_backup.jar
WAS_USER_PWD=wasadmin_password
RESTORE_USER_ROLES=y
#pkcs11_config=C:\\luna.cfg
```

### Sample restore.properties - Windows (GKLM 5.0)

```properties
WAS_HOME=C:\\Program Files\\IBM\\WebSphere\\Liberty
JAVA_HOME=C:\\Program Files\\IBM\\WebSphere\\Liberty\\java\\8.0
BACKUP_PASSWORD=passw0rd123
DB_PASSWORD=db2_password
RESTORE_FILE=SKLM_DATA\\sklm_v4.0_20210429013250-0400_migration_backup.jar
WAS_USER_PWD=wasadmin_password
RESTORE_USER_ROLES=y
#pkcs11_config=C:\\luna.cfg
```

### Sample restore.properties - Linux (GKLM 5.1)

```properties
WAS_HOME=/opt/IBM/WebSphere/Liberty
JAVA_HOME=/opt/IBM/WebSphere/Liberty/java/21.0
BACKUP_PASSWORD=passw0rd123
DB_PASSWORD=db2_password
RESTORE_FILE=SKLM_DATA/sklm_v4.0_20210429013250-0400_migration_backup.jar
WAS_USER_PWD=wasadmin_password
RESTORE_USER_ROLES=y
#pkcs11_config=/luna.cfg
```

### Sample restore.properties - Linux (GKLM 5.0)

```properties
WAS_HOME=/opt/IBM/WebSphere/Liberty
JAVA_HOME=/opt/IBM/WebSphere/AppServer/java/8.0
BACKUP_PASSWORD=passw0rd123
DB_PASSWORD=db2_password
RESTORE_FILE=SKLM_DATA/sklm_v4.0_20210429013250-0400_migration_backup.jar
WAS_USER_PWD=wasadmin_password
RESTORE_USER_ROLES=y
#pkcs11_config=/luna.cfg
```

---

# Step 4A - Restore Using the Command Line

> Reboot the server after the restore completes.

## Windows

Navigate to:

```text
SKLM_INSTALL_HOME\migration\utilities\sklmv##
```

Run:

```cmd
restoreV##.bat
```

Example:

```cmd
restoreV40.bat
```

---

## Linux

Navigate to:

```bash
SKLM_INSTALL_HOME/migration/utilities/sklmv##
```

Verify executable permissions:

```bash
chmod 755 restoreV##.sh
```

Example:

```bash
chmod 755 restoreV50.sh
```

Run the restore utility:

```bash
./restoreV##.sh
```

Example:

```bash
./restoreV50.sh
```

After the restore completes:

```bash
reboot
```

---

# Step 4B - Restore Using the GKLM GUI

1. Log in to the GKLM web interface.
2. Navigate to:

   ```text
   Data Redundancy → Backup and Restore
   ```

3. Click **Upload Backup**.
4. Upload the migration backup file.
5. Select the uploaded backup from the Backup and Restore table.
6. Click **Restore From Backup**.
7. Enter the backup password that was used when the backup was created.
8. Click **Restore Backup**.
9. Wait for the restore to complete.

> GKLM automatically restarts when the restore process finishes.

---

# Post-Restore Recommendation

For security reasons
> **Note:** For greater security, change the IBM Guardium Key Lifecycle Manager user password soon after the data migration process.