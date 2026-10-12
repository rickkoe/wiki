---
title: CSM Install on Rhel (Silent)
description: 
published: true
date: 2026-10-12T22:13:15.125Z
tags: 
editor: markdown
dateCreated: 2026-10-12T18:13:56.818Z
---

# IBM Copy Services Manager (CSM) Silent Installation Procedure

## 1. Size Server Resources
- Size Host memory and CPU according to IBM Copy Services Manager requirements.

## 2. Obtain Software and License
- Obtain the latest IBM Copy Services Manager installation package.
- Obtain the license key. 
  - If upgrading, export the existing license from the current deployment if available.
  - Otherwise, obtain the license from IBM Passport Advantage.

## 3. Determine CSM connection ports 
- Confirm whether default ports will be used or note changes. 

### Default Ports
- **9559** - Browser access to the GUI
- **9561** - IBM Copy Services Manager High Availability communication
- **9562** - IBM Copy Services Manager Authentication Server
- **389 or 636** (AD certificate required for LDAPS) - LDAP authentication
- **443 and 22** - FlashSystem copy services management
- **25 or 587** - SMTP (if used)
- **162 or custom port (1-65535)** - SNMP (if used)

## 4. Configure Network Settings
- Set server hostname
- Set server IP address
- Ser server DNS 

## 5. Validate Hostname and DNS
- Verify hostname configuration using `hostnamectl` cmd
	- Confirm DNS resolution is functioning correctl. 

## 6. Configure Firewall-cmd
- Open required firewall ports for communication. These should match step 3 above. 
- Validate connectivity.

## 7. Register the Operating System
- Register OS 
- Install Kerberos utilities (`kinit`) if required. 
		- Used for remote authentication

## 8. Upload Installation Files
- Upload the CSM installation package file to the server.
- Extract package to `/home/Install/IBM`

## 9. Verify Permissions
- Check folder and file permissions.
- Adjust ownership and permissions as needed.

## 10. Edit Silent Installation Properties File
Edit the `silent_CSMInstall.properties` file.
 - *License Accptance is the only parameter required.*

Configure the following parms where applicable:
- License Acceptance: LICENSE_ACCEPTED=true
- Port Definitions
- Install location 
- Default User and Password
 

## 11. Install IBM Copy Services Manager
Execute the silent installation command:
- root user is assumed and if not su to elevated rights
  - if using remote authentication setup before installation. See [RedHat/Confure-Remote-Authentication](/RedHat/Confure-Remote-Authentication).

`./csm-setup-6.3.18.2-linux-x86_64.bin -i silent -f silent_CSMInstall.properties`


## 12. Complete Installation
- Wait for the installation to complete.
- Review installation logs for any errors.
- Verify CSM services are running (csmServer & csmAuth).
- Access the GUI and validate login.

## Config Files
CSM config files and descriptions

> **bootstrap.properties file**
Two bootstrap.properties files contain the configuration attributes for the Copy Services Manager   servers. 
One bootstrap properties file sets the configuration for the management server and another for the authentication server.
==================================================================================================
	Management server: *`install_dir\liberty\wlp\usr\servers\csmServer\bootstrap.properties`*
	Authentication server: *`install_dir\liberty\wlp\usr\servers\csmAuth\bootstrap.properties`*
  
	Bootstrap.properties file on z/OS systems:
  Management server: *`path_prefix/opt/IBM/CSM/wlp/usr/servers/csmServer/bootstrap.properties`*
	Authentication server: *`path_prefix/opt/IBM/CSM/wlp/usr/servers/csmAuth/bootstrap.properties`*

> **csmConnections.properties file**
The csmConnections.properties file contains configuration information about Copy Services Manager graphical user interface (GUI) and management server connection information.
==================================================================================================
 *`install dir\liberty\wlp\usr\servers\csmServer\properties`*
 *`path_prefix/opt/IBM/CSM/wlp/usr/servers/csmServer/properties directory on z/OS`.*
 
> **diagnostics.properties file**
The diagnostics.properties file contains configuration information about Copy Services Manager log packages.
==================================================================================================
*`install dir\liberty\wlp\usr\servers\csmServer\properties`*
*`path_prefix/opt/IBM/CSM/wlp/usr/servers/csmServer/properties directory on z/OS.`*

> **javaoptions.properties file**
The javaoptions.properties file contains the information that is used by the Copy Services Manager CLI for Java runtime.
When the javaoptions.properties property file specifies the JAVA_OPTIONS parameter, Copy Services Manager uses those options when starting Java for the CLI.
==================================================================================================
*`install dir\CLI`*
*`path_prefix/opt/IBM/CSM/CLI directory for z/OS.`*

> **repcli.properties file**
The repcli.properties file contains the server and port information that is used to communicate with the Copy Services Manager server and the command-line interface.
==================================================================================================
*`install dir\CLI`*
*`path_prefix/opt/IBM/CSM/CLI directory for z/OS.`*

> **rmserver.properties file**
The rmserver.properties file contains various configuration settings for Copy Services Manager server.
==================================================================================================
*`install dir\liberty\wlp\usr\servers\csmServer\properties`*
`*path_prefix/opt/IBM/CSM/wlp/usr/servers/csmServer/properties directory on z/OS.`*