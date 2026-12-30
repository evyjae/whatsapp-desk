const fs = require("fs");
const path = require("path");
const { app, BrowserWindow, Menu, shell, session } = require("electron");

const WHATSAPP_URL = "https://web.whatsapp.com";
const CHROME_USER_AGENT =
  "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36";
const ICON_PATH = path.join(__dirname, "icon.png");

let mainWindow = null;
let isQuitting = false;

// Ensure only one instance runs at a time.
const gotLock = app.requestSingleInstanceLock();
if (!gotLock) {
  app.quit();
} else {
  app.on("second-instance", () => {
    if (mainWindow) {
      if (mainWindow.isMinimized()) mainWindow.restore();
      mainWindow.show();
      mainWindow.focus();
    }
  });
}

function createMenu() {
  const template = [
    {
      label: "WhatsApp Desk",
      submenu: [
        { role: "about", label: "About WhatsApp Desk" },
        { type: "separator" },
        { role: "hide", label: "Hide WhatsApp Desk" },
        { role: "hideOthers" },
        { role: "unhide" },
        { type: "separator" },
        {
          label: "Quit WhatsApp Desk",
          accelerator: "Command+Q",
          click: () => {
            isQuitting = true;
            app.quit();
          },
        },
      ],
    },
    {
      label: "Edit",
      submenu: [
        { role: "undo" },
        { role: "redo" },
        { type: "separator" },
        { role: "cut" },
        { role: "copy" },
        { role: "paste" },
        { role: "selectAll" },
      ],
    },
    {
      label: "View",
      submenu: [
        {
          label: "Reload WhatsApp",
          accelerator: "Command+R",
          click: () => {
            if (mainWindow) mainWindow.webContents.reload();
          },
        },
        {
          label: "Force Reload",
          accelerator: "Command+Shift+R",
          click: () => {
            if (mainWindow) mainWindow.webContents.reloadIgnoringCache();
          },
        },
        { type: "separator" },
        { role: "resetZoom" },
        { role: "zoomIn" },
        { role: "zoomOut" },
        { type: "separator" },
        { role: "togglefullscreen" },
      ],
    },
    {
      label: "Window",
      submenu: [
        { role: "minimize" },
        { role: "zoom" },
        { type: "separator" },
        { role: "close" },
      ],
    },
  ];

  Menu.setApplicationMenu(Menu.buildFromTemplate(template));
}

function createWindow() {
  const ses = session.fromPartition("persist:whatsapp");

  ses.setUserAgent(CHROME_USER_AGENT);

  const allowedPermissions = new Set([
    "notifications",
    "media",
    "microphone",
    "camera",
    "clipboard-read",
    "clipboard-sanitized-write",
  ]);

  ses.setPermissionRequestHandler((_webContents, permission, callback) => {
    callback(allowedPermissions.has(permission));
  });

  mainWindow = new BrowserWindow({
    width: 1160,
    height: 760,
    minWidth: 680,
    minHeight: 500,
    title: "WhatsApp Desk",
    icon: fs.existsSync(ICON_PATH) ? ICON_PATH : undefined,
    backgroundColor: "#111b21",
    webPreferences: {
      partition: "persist:whatsapp",
      contextIsolation: true,
      nodeIntegration: false,
      spellcheck: true,
    },
  });

  // Open links clicked in chats in the default macOS browser.
  mainWindow.webContents.setWindowOpenHandler(({ url }) => {
    if (url.startsWith("http://") || url.startsWith("https://")) {
      shell.openExternal(url);
    }
    return { action: "deny" };
  });

  // Update macOS Dock unread badge from page title (e.g. "(4) WhatsApp").
  mainWindow.on("page-title-updated", (_event, title) => {
    const match = title.match(/^\((\d+)\)/);
    if (process.platform === "darwin" && app.dock) {
      app.dock.setBadge(match ? match[1] : "");
    }
  });

  // Hide to background when clicking the red close button; Cmd+Q quits.
  mainWindow.on("close", (event) => {
    if (!isQuitting && process.platform === "darwin") {
      event.preventDefault();
      mainWindow.hide();
    }
  });

  mainWindow.loadURL(WHATSAPP_URL, { userAgent: CHROME_USER_AGENT });
}

app.whenReady().then(() => {
  if (process.platform === "darwin" && app.dock && fs.existsSync(ICON_PATH)) {
    app.dock.setIcon(ICON_PATH);
  }

  createMenu();
  createWindow();

  app.on("activate", () => {
    if (mainWindow) {
      mainWindow.show();
      mainWindow.focus();
    } else {
      createWindow();
    }
  });
});

app.on("before-quit", () => {
  isQuitting = true;
});

app.on("window-all-closed", () => {
  if (process.platform !== "darwin") {
    app.quit();
  }
});
