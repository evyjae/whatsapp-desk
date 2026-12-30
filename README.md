# WhatsApp Desk

A lightweight, unofficial WhatsApp Desktop client for **macOS 10.15 Catalina** and newer, built with **Electron 32.3.3** (Chromium 128) so older Macs can continue using WhatsApp as a dedicated desktop app after official WhatsApp support ended for macOS 10.15.

## Features

- **Full WhatsApp Web Support:** Chats, media, voice notes, stickers, and file uploads powered by Chromium 128.
- **Persistent Login:** Uses a dedicated persistent session (`persist:whatsapp`) so you stay logged in across restarts.
- **Live Dock Unread Badge:** Automatically displays your unread message count on the macOS Dock icon.
- **Background Stay-Alive:** Closing the window hides it to the background so notifications keep arriving; click the Dock icon to reopen instantly (`⌘Q` quits).
- **Native macOS Menus & Shortcuts:** Copy/Paste (`⌘C`/`⌘V`), Reload (`⌘R`), Zoom (`⌘+`/`⌘-`/`⌘0`), and external links open in your default browser.
- **Custom App Icon & `.dmg` Packaging:** Native `.icns` conversion and `.dmg` creation using built-in macOS tools.

## Requirements

- macOS 10.15 (Catalina) or newer
- Node.js & npm (only if building from source)

## Install from Release

1. Download **`WhatsApp-Desk-1.0.dmg`** from the [Releases](https://github.com/evyjae/whatsapp-desk/releases) page.
2. Open the `.dmg` and drag **WhatsApp Desk** into your **Applications** folder.
3. Launch **WhatsApp Desk** from Applications or Spotlight.
   - *First launch on macOS:* If macOS warns that the app is from an unidentified developer, right-click **WhatsApp Desk** in Applications → click **Open** → confirm **Open**.
4. Scan the QR code once with your phone to link your account.

## Build from Source

```zsh
git clone [https://github.com/evyjae/whatsapp-desk.git](https://github.com/evyjae/whatsapp-desk.git)
cd whatsapp-desk
npm install
npm start
