---
title: Encrypting Password Strings for GKLM Silent Installation
description: 
published: true
date: 2026-10-15T18:41:35.842Z
tags: 
editor: markdown
dateCreated: 2026-10-15T18:41:35.842Z
---

# Encrypting Password Strings for GKLM Silent Installation

Use the IBM Installation Manager (`imcl`) utility to encrypt passwords before storing them in configuration or silent installation files.

## Procedure

1. SSH to the system using either the `root` or `sklmadmin` account.

2. Change to the Installation Manager tools directory.

   **Linux**
   ```bash
   cd /home/install/disk1/im/tools/
   ```

   **Windows**
   ```cmd
   cd \SKLM\disk1\im\tools
   ```

3. Run the encryption utility, replacing `<password>` with the password you want to encrypt.

   **Linux**
   ```bash
   ./imcl encryptString <password>
   ```

   **Windows**
   ```cmd
   imcl.exe encryptString <password>
   ```

4. Copy and record the encrypted password string returned by the command.

## Example

```bash
./imcl encryptString MySecurePassword123!
```

Example output:

```text
{AES}EncryptedPasswordStringGoesHere==
```

## Common Use Case

The encrypted password string is typically used in a **GKLM silent installation response file** to prevent storing passwords in clear text.

Example:

```xml
<data key='user.password' value='{AES}EncryptedPasswordStringGoesHere=='/>
```

## Notes

- The original password cannot be retrieved from the encrypted string.
- Always generate the encrypted value on the target system using the installed `imcl` utility.
- Store encrypted password strings securely and limit access to response files containing credentials.