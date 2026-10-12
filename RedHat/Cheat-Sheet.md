---
title: RedHat Cheat Sheet
description: 
published: true
date: 2026-10-12T18:00:50.276Z
tags: redhat
editor: markdown
dateCreated: 2025-04-03T15:23:01.472Z
---

Find out what is taking up space on your server

```plaintext
du -h -x / | sort -rh | head -20
```