# MyApplication

A SwiftUI companion dashboard for iPad users who want a clear view of device information, preparation tasks, package notes, and recovery guidance.

> **Safety and platform boundary:** MyApplication is an informational companion app. It does not jailbreak iPadOS, exploit vulnerabilities, bypass Apple's security controls, install packages, or modify the operating system. iPadOS apps are sandboxed and cannot reliably inspect system-level jailbreak state or other apps' private data.

## Features

- **Dashboard:** device model, iPadOS version, app version, and battery level when available.
- **Compatibility notes:** a place to record and review manually verified tool/device compatibility.
- **Preparation checklist:** backup, power, storage, and research reminders.
- **Security center:** practical guidance for backups, passcodes, updates, and trusted sources.
- **Package notes:** locally stored example package/source notes; no package installation.
- **Recovery guide:** high-level steps for restoring from a backup or using Apple's supported recovery process.
- **Settings:** appearance preference and app information.

## Requirements

- Xcode 15 or later
- iPadOS 17.0 or later
- Swift 5.9 or later

## Build

1. Clone this repository.
2. Open `MyApplication.xcodeproj` in Xcode.
3. Select the **MyApplication** scheme and an iPad simulator or connected iPad.
4. Choose your development team under **Signing & Capabilities** if installing on a physical device.
5. Build and run.

## Project structure

```
App/
  MyApplicationApp.swift
  ContentView.swift
  AppTheme.swift
  Models.swift
MyApplication.xcodeproj/
  project.pbxproj
```

## Privacy

The app does not require network access, analytics, tracking, or account sign-in. Checklist and preference data are stored locally with UserDefaults. Device details shown are limited to public app-accessible APIs.

## Disclaimer

This is an independent educational utility and is not affiliated with or endorsed by Apple. Always maintain a current backup and consult official Apple support documentation before attempting device recovery or making security-sensitive changes.
