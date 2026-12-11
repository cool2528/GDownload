# GDownload

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="src/App/ui/Resource/images/logo/aurora-brand-dark.svg">
    <img src="src/App/ui/Resource/images/logo/aurora-brand-light.svg" alt="GDownload Logo" width="128" height="128"/>
  </picture>
</p>

<p align="center">
  <a href="LICENSE.txt"><img src="https://img.shields.io/badge/license-AGPL%20v3-blue.svg" alt="License"></a>
  <a href="#"><img src="https://img.shields.io/badge/platform-Windows%20|%20macOS%20|%20Linux-lightgrey.svg" alt="Platform"></a>
  <a href="#"><img src="https://img.shields.io/badge/language-C++20-orange.svg" alt="Language"></a>
  <a href="#"><img src="https://img.shields.io/badge/Qt-6.10.1+-green.svg" alt="Qt Version"></a>
</p>

<p align="center">
  <a href="https://github.com/cool2528/GDownload/stargazers">
    <img src="https://img.shields.io/github/stars/cool2528/GDownload?style=social" alt="Stars">
  </a>
  <a href="https://github.com/cool2528/GDownload/network/members">
    <img src="https://img.shields.io/github/forks/cool2528/GDownload?style=social" alt="Forks">
  </a>
</p>

English | [简体中文](README.md)

GDownload is a modern cross-platform download manager built with C++ and Qt. It combines a modern technology stack with excellent open-source components to provide users with an efficient and stable downloading experience.

## 📸 Screenshots

<p align="center">
  <img src="screenshot/screenshot-1.png" alt="Light Theme" width="45%"/>
  <img src="screenshot/screenshot-2.png" alt="Dark Theme" width="45%"/>
</p>
<p align="center"><i>Light Theme & Dark Theme</i></p>

## ✨ Key Features

### 🚀 Powerful Download Engine
- ⚡ High-performance download engine powered by aria2c
- 🔄 Support for multiple protocols (HTTP/HTTPS/FTP/BitTorrent/Metalink)
- 🚄 Multi-threaded concurrent downloads for maximum bandwidth utilization
- 📱 Resume capability - pause and resume anytime
- 🔗 Magnet links and torrent file support

### 🔗 eD2k / eMule Network
- 🐘 Full eD2k / eMule client — download, search, server management, file sharing, and Kad DHT
- 📥 Download from `ed2k://` links with multi-source pipelining, upload-queue waiting, resume, and Kad source discovery
- 🔍 Search files across eD2k servers and the Kad network
- 🖥️ Server management (connect / add / remove / update `server.met`, Kad status)
- 📤 File sharing with upload statistics and queue management
- ⚙️ Powered by a self-developed in-process eD2k engine — [**ed2k-engine-cpp**](https://github.com/cool2528/ed2k-engine-cpp)

### 🎨 Modern Interface
- 🖥️ Cross-platform support (Windows, macOS, Linux)
- 🌓 Automatic light/dark theme switching
- 🎯 Aurora UI design system
- 🌍 Multi-language support (Simplified Chinese, Traditional Chinese, English, 日本語, 한국어)
- 💫 Smooth animations and interactions

### ⚙️ Advanced Features

#### Speed Control
- 📊 Global download speed limit
- 📈 Global upload speed limit (BT/torrents)
- 🎚️ Real-time speed adjustment

#### Connection & Performance Optimization
- 🔌 Maximum connections per server configuration
- 🔢 Minimum segment size settings
- 🧩 File segment count control
- 📦 Disk cache size optimization
- 🔄 Maximum concurrent downloads

#### BitTorrent Enhancements
- 🌐 Automatic BT Tracker server synchronization
- 📡 Custom Tracker sources
- ⏱️ DHT timeout configuration
- 🔁 Automatic retry on timeout

#### Post-Download Actions
- 🔔 System notifications
- 🎵 Custom notification sounds
- 🔊 Voice announcements
- 📂 Auto-open download folder
- 💻 Run custom commands
- 🔌 Auto shutdown/hibernate/sleep

### 🗂️ Cloud Storage Integration
Parse and download shared links from major cloud drives via the built-in plugin system:
- 📦 **Baidu Netdisk** — ⚠️ standard speed only; subscribe to Baidu SVIP for high speed
- ☁️ **Aliyun Drive** — direct-link first, transfer fallback
- 🐿️ **Quark Netdisk**
- 📁 **123 Pan**
- 🌸 **Lanzou Cloud**

> 📖 Per-drive usage guides are in the [Plugin Marketplace](#-plugin-marketplace) section below. The plugin architecture makes adding more cloud drives easy.

### 🧩 Browser Extension (Experimental)

> 💡 **Boost Download Efficiency**: Capture download links directly from your browser, no copy-paste needed

#### Supported Browsers
- 🌐 **Chrome** / **Edge** / **Firefox**

#### Key Features
- 🔗 **One-Click Capture**: Automatically detect download links on web pages
- 📋 **Batch Download**: Select multiple links and send them all at once to GDownload
- 🎨 **Unified Design**: Perfectly matches GDownload's Aurora UI interface style
- 🔒 **Secure Connection**: Direct WebSocket connection to aria2c via JSON-RPC
- 🎯 **Smart Filtering**: Filter links by file size, type, and custom rules
- ⚡ **Works Out-of-the-Box**: Pre-configured with optimal settings

#### Quick Installation

**Step 1: Download Extension**
- Visit the extension repository: [gd-browser-extension](https://github.com/cool2528/gd-browser-extension/releases)
- Or use in-app guide: `Settings` → `Lab` → `Browser Extension`

**Step 2: Install in Browser**

<details>
<summary>Chrome / Edge Installation</summary>

1. Open extension management page:
   - Chrome: `chrome://extensions/`
   - Edge: `edge://extensions/`
2. Enable **"Developer mode"** toggle in the top right
3. Click **"Load unpacked"**
4. Select the extracted `dist` folder
</details>

<details>
<summary>Firefox Installation</summary>

1. Open `about:debugging#/runtime/this-firefox`
2. Click **"Load Temporary Add-on"**
3. Select `manifest.json` from the `dist` folder
</details>

**Step 3: Start Using**
- ✅ Extension automatically connects to GDownload
- ✅ Click the extension icon while browsing to capture download links
- ✅ Select links and send them to GDownload with one click

> 📖 **Full Documentation**: Go to `Settings` → `Lab` in the app for complete installation guide and configuration details

## 🔌 Plugin Marketplace

GDownload uses a JS plugin architecture — cloud storage parsing features are all delivered as sandboxed, hot-updatable plugins.

### 📖 Plugin Usage Guides

- [Baidu Netdisk Plugin Setup Guide](docs/plugin-guides/baidu-netdisk.md)
- [Quark Netdisk Plugin Setup Guide](docs/plugin-guides/quark-netdisk.md)
- [Alibaba Cloud Drive Plugin Setup Guide](docs/plugin-guides/aliyundrive-netdisk.md)
- [123 Pan Plugin Setup Guide](docs/plugin-guides/pan123-netdisk.md)

### 🔧 Plugin Development

Want to build a cloud storage plugin for GDownload? Read the [JS Plugin System Design Document](docs/JS_PLUGIN_SYSTEM_DESIGN.md) to learn about the plugin architecture, SDK APIs, and development guidelines.

## 🛠️ Technology Stack

- 🎯 **UI Framework**: Qt Quick (QML) + Qt C++
- ⚙️ **Core Engine**: aria2c
- 🌐 **Network Library**: Boost.Asio + Beast (WebSocket)
- 🔗 **BT Download**: LibtorrentRasterbar
- 🐘 **eD2k / eMule**: Self-developed engine — [ed2k-engine-cpp](https://github.com/cool2528/ed2k-engine-cpp)
- 💾 **Data Storage**: SQLite3
- 📝 **Logging**: spdlog
- 📄 **Data Parsing**: nlohmann-json, PugiXML
- 🪟 **Frameless Window**: FramelessHelper
- 🏗️ **Build System**: CMake + vcpkg

## 📦 Installation

[Releases](https://github.com/cool2528/GDownload/releases) Page to download the latest version

### macOS Troubleshooting

If you encounter "App is damaged" or "Cannot open application" warnings on macOS, this is due to security restrictions for applications without developer signatures. You can resolve this by:

1. Open "System Preferences" > "Security & Privacy" > "General", and click "Open Anyway" button (if shown)
2. If the above method doesn't work, open Terminal and enter the following command:
   ```
   sudo xattr -r -d com.apple.quarantine /Applications/GDownload.app
   ```
   Note: Please replace the path with your actual installation location

3. Enter your administrator password, then try opening the application again

## 🔨 Building from Source

If you want to compile GDownload from source, we provide detailed build guides for developers.

👉 **[View Full Build Documentation](build-guides/BUILD_EN.md)**

The documentation includes:
- 📋 System requirements and dependency installation
- 🚀 Quick build using CMake Presets
- 🔧 Platform-specific detailed instructions (Windows, macOS, Linux)
- ⚙️ Build options configuration
- 🐛 Troubleshooting solutions
- 💡 Recommended developer workflow

## 🚀 Quick Start

1. Download the installer for your system from [Releases](https://github.com/cool2528/GDownload/releases)
2. Launch GDownload
3. Add a download task:
   - Click the ➕ button or use the shortcut `Ctrl+N`
   - Enter the download link (supports HTTP/HTTPS/FTP/magnet links/torrent files)
   - Choose the save location
   - Configure download options (optional)
4. Click "Start Download"
5. Customize your download experience in Settings

### 💡 Tips & Tricks

- **Batch Downloads**: In the new task dialog, enter one link per line
- **Clipboard Monitoring**: When enabled, automatically captures copied download links
- **🔥 Browser Extension**: Go to `Settings` → `Lab` to install the browser extension for a more convenient download experience
  - No need to copy links, capture directly from web pages
  - Batch selection and smart filtering
  - One-click send to GDownload
- **Custom User-Agent**: Configure HTTP request headers in Advanced Settings to bypass download restrictions on some websites
- **BT Acceleration**: Add and update Tracker server lists in Settings to boost BitTorrent download speeds

## 🤝 Contributing & Feedback

Bug reports, feature requests and usage questions are welcome via **Issues** — please use the repository's issue templates (OS, app version, reproduction steps, etc.) so issues can be triaged quickly. Please strip cookies, tokens, email addresses and other sensitive data from logs/screenshots before posting them.

This repository **does not accept external pull requests**: PRs from non-maintainers are closed automatically, please do not resubmit them. Discuss change ideas in an Issue first, or fork the repository for your own use. Commercial licensing enquiries can still be sent via Issues (see the License section below).

## 📄 License

GDownload is licensed under the [GNU Affero General Public License v3.0](LICENSE.txt) (AGPL-3.0).

- ✅ Free to use, modify, and distribute this software (including commercial distribution)
- ⚠️ If you distribute a modified version, or offer this software (or a modified version) as a network service, you must make the complete source code available under the same license
- ⚠️ Original copyright notices and the license text must be preserved

For use outside the terms of AGPL-3.0 (e.g., closed-source integration, or commercial scenarios where server-side code cannot be published), please contact the author via [Issues](https://github.com/cool2528/GDownload/issues) to discuss a commercial license.

> Note: Historical releases up to and including v1.0.8 remain governed by the Apache License 2.0 they shipped with; versions after that are licensed under AGPL-3.0.

### Third-Party Components

This project uses several excellent open-source components, including:

- Qt Framework (LGPL v3)
- FramelessHelper (MIT)
- Boost Libraries (Boost Software License)
- LibtorrentRasterbar (BSD)
- PugiXML (MIT)

For detailed third-party component information and license notices, please check the [NOTICE](NOTICE) file.

## 🌟 Acknowledgements

Thanks to all developers and users who have contributed to this project!

## 📱 Contact Us

- [GitHub](https://github.com/cool2528/GDownload)
- [Issue Tracking](https://github.com/cool2528/GDownload/issues)

## 🔗 Friendly Links

- [Linux.do](https://linux.do)
- [V2EX](https://www.v2ex.com)

## 🔏 Code signing policy

Free code signing provided by [SignPath.io](https://signpath.io), certificate by [SignPath Foundation](https://signpath.org).

- **Committers and reviewers**: [@cool2528](https://github.com/cool2528) (repository owner)
- **Approvers**: [@cool2528](https://github.com/cool2528)
- **Privacy policy**: This program will not transfer any information to any other networked systems unless specifically requested by the user or the person installing or operating it. The in-app update check only contacts GitHub Releases for version information and can be disabled in the settings.

The SignPath production certificate is pending. This Windows release ships unsigned installers and application binaries; test certificates are not used for releases. Production signing is disabled by default until the production certificate is ready and explicitly enabled. Ed25519 update-manifest signatures and package SHA-256 checks remain enabled. See [docs/SIGNPATH_SETUP.md](docs/SIGNPATH_SETUP.md) for details.

## ⚠️ Disclaimer

GDownload is provided solely as a download tool for users to legally download Internet resources. Please comply with local laws and regulations when using this software.

- This software does not collect any user privacy information
- The copyright of all resources downloaded by users belongs to the original author or their legal holders
- The developers are not responsible for the content downloaded by users, nor for any losses or damages that may result from using this software
- The Baidu Netdisk shared link parsing function is only intended for legally accessing your own files and should not be used to infringe on others' intellectual property rights
- If any function violates relevant laws and regulations, please contact us promptly through Issues, and we will address it immediately

By using this software, you acknowledge that you have read and agreed to all terms of this disclaimer.
