---
title: LDAP Setup Using AD (Rhel)
description: 
published: true
date: 2026-11-19T18:37:44.372Z
tags: 
editor: markdown
dateCreated: 2026-11-19T18:33:59.599Z
---

# GKLM LDAP Authentication with Active Directory

**Test Environment**

- GKLM server: `rhel-gklm02.esilabs.com`
- AD domain controller: `DC1.esilabs.com`
- Bind account: `CN=gklmbind,OU=ESIUsers,DC=esilabs,DC=com`
- Admin group: `Storage_Admins` (in `OU=ESIGroups,DC=esilabs,DC=com`)
- Local fallback admin: `sklmadmin` (file-based)

## Prerequisites

1. Confirm the `gklmbind` account is enabled, not locked out, and that you know its password.
2. Confirm the `Storage_Admins` group exists in `OU=ESIGroups`.
3. Confirm you can log in to the GKLM GUI as `sklmadmin`. Keep this account available as a fallback.

## Part 1: Verify the bind from the GKLM server

4. SSH to `rhel-gklm02.esilabs.com` as root.
5. Run the bind test. It prompts for the `gklmbind` password:

   ```bash
   ldapsearch -H ldap://DC1.esilabs.com -D "CN=gklmbind,OU=ESIUsers,DC=esilabs,DC=com" -W -b "DC=esilabs,DC=com" "(&(cn=Storage_Admins)(objectCategory=group))" cn
   ```

6. Confirm the output includes `CN=Storage_Admins,OU=ESIGroups,DC=esilabs,DC=com` and `result: 0 Success`. If it doesn't, fix AD before continuing.

## Part 2: Configure LDAP in the GUI

7. Log in to `https://rhel-gklm02.esilabs.com:9443/ibm/GKLM/` as `sklmadmin`.
8. Open the authentication providers settings and go to the **LDAP/OIDC** tab.
9. Select **LDAP**, then check **Enable LDAP-based authentication**.
10. Set the basic fields:

    | Field | Value |
    |---|---|
    | LDAP server type | Microsoft Active Directory |
    | LDAP port | `389` |
    | LDAP host | `DC1.esilabs.com` |
    | Base entry | `DC=esilabs,DC=com` |

11. Expand **Advanced configuration** and set:

    | Field | Value |
    |---|---|
    | Bind DN | `CN=gklmbind,OU=ESIUsers,DC=esilabs,DC=com` |
    | Bind password / Confirm bind password | The `gklmbind` password (both fields required) |
    | PR obj class | `user` |
    | GR obj class | `group` |
    | Recursive search | Checked |
    | Enable TLS | Unchecked (matches port 389) |

12. Clear and re-enter the filters, using a plain `&` (not `&amp;`):

    | Field | Value |
    |---|---|
    | User filter | `(&(sAMAccountName=%v)(objectClass=user)(objectCategory=person))` |
    | Group filter | `(&(cn=%v)(objectCategory=group))` |

13. Set the attribute maps. Each one needs the `*:` prefix:

    | Field | Value |
    |---|---|
    | LDAP display name | `displayName` |
    | User ID map | `*:sAMAccountName` |
    | Group ID map | `*:cn` |
    | Group member ID map | `*:member` |

14. Click **Save**, then reopen the page and confirm the values match what you entered.

## Part 3: Restart and verify on the server

15. Restart GKLM using your usual method.
16. Check the startup log for adapter errors. No output means success:

    ```bash
    grep -E "CWIML4518W|CWWKE0701E" /opt/IBM/WebSphere/Liberty/usr/servers/gklm51server/logs/console.log | tail
    ```

17. Confirm the saved ID maps in the audit log. You should see `*:sAMAccountName`, `*:cn`, and `*:member`:

    ```bash
    tail -n 400 /opt/IBM/WebSphere/Liberty/products/sklm/logs/audit/sklm_audit.log | grep -o -E "LDAP_(USER|GROUP)_ID_MAP:[^,]*|LDAP_GROUP_MEMBER_ID_MAP:[^,]*" | tail -n 3
    ```

## Part 4: Assign groups and test

18. In the GUI, go to user management and select **Add user assignment**.
19. Select **Select LDAP group**, enter `Storage_Admins`, and click **Search**. The group should appear.
20. Assign the required roles and save.
21. Test a login with a domain user in `Storage_Admins`. Use the short logon name (sAMAccountName) with no domain prefix.

## Notes and follow-up

- **Known issue:** REST API calls as `sklmadmin` returned `401 CTGKM6004E` even though the GUI login worked. Make configuration changes through the GUI, and investigate the REST authentication separately, or open an IBM Support case.
- **Plaintext credentials:** The bind password travels unencrypted on port 389. Plan the move to LDAPS (port 636) and install the DC's certificate on GKLM.
- **Separate bind accounts:** Use a dedicated bind account per system, such as `gklmbind` for GKLM and `csmbind2` for Copy Services Manager.
- **Fallback access:** Keep the file-based `sklmadmin` account working. Change its password, since it was exposed in a screenshot shared in chat.
- **Config history:** The audit log entries show which values were saved and when. Check them after any change.