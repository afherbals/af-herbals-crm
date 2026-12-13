// AF Herbals CRM desktop app (Windows). Wraps crm/index.html in its own window.
const { app, BrowserWindow, Menu, shell, dialog, ipcMain } = require('electron');
const path = require('path');
const fs = require('fs');

const APP_ID = 'lk.afherbals.crm';
app.setAppUserModelId(APP_ID); // Windows notifications and taskbar grouping

if (!app.requestSingleInstanceLock()) {
  app.quit();
} else {
  let win = null;

  const stateFile = () => path.join(app.getPath('userData'), 'window-state.json');
  const loadState = () => {
    try {
      return JSON.parse(fs.readFileSync(stateFile(), 'utf8'));
    } catch {
      return { width: 1400, height: 900, maximized: true };
    }
  };
  const saveState = () => {
    if (!win) return;
    try {
      const b = win.getNormalBounds();
      fs.writeFileSync(stateFile(), JSON.stringify({ ...b, maximized: win.isMaximized() }));
    } catch {}
  };

  function crmPath() {
    // Packaged: resources/crm/index.html. Development: ../crm/index.html.
    const packaged = path.join(process.resourcesPath || '', 'crm', 'index.html');
    return fs.existsSync(packaged) ? packaged : path.join(__dirname, '..', 'crm', 'index.html');
  }

  function createWindow() {
    const s = loadState();
    win = new BrowserWindow({
      x: s.x,
      y: s.y,
      width: s.width || 1400,
      height: s.height || 900,
      minWidth: 980,
      minHeight: 640,
      title: 'AF Herbals CRM',
      icon: path.join(__dirname, 'build', 'icon.png'),
      backgroundColor: '#0f1117',
      show: false,
      autoHideMenuBar: true,
      webPreferences: {
        contextIsolation: true,
        nodeIntegration: false,
        spellcheck: false,
      },
    });
    if (s.maximized) win.maximize();
    win.once('ready-to-show', () => win.show());
    win.on('close', saveState);
    win.on('closed', () => (win = null));

    // Links meant for a new tab (tracking pages, notify.lk, wa.me) open in the normal browser.
    win.webContents.setWindowOpenHandler(({ url }) => {
      if (/^(https?:|mailto:|tel:)/i.test(url)) shell.openExternal(url);
      return { action: 'deny' };
    });
    win.webContents.on('will-navigate', (e, url) => {
      if (!url.startsWith('file:')) {
        e.preventDefault();
        shell.openExternal(url);
      }
    });

    win.loadFile(crmPath());
  }

  const menu = Menu.buildFromTemplate([
    {
      label: 'App',
      submenu: [
        { label: 'Reload', accelerator: 'CmdOrCtrl+R', click: () => win && win.webContents.reload() },
        { label: 'Hard reload', accelerator: 'CmdOrCtrl+Shift+R', click: () => win && win.webContents.reloadIgnoringCache() },
        { type: 'separator' },
        { label: 'Check for updates', click: () => checkForUpdates(true) },
        { label: 'About', click: () => dialog.showMessageBox(win, { title: 'AF Herbals CRM', message: `AF Herbals CRM ${app.getVersion()}`, detail: 'AF Herbals (Pvt) Ltd, Trincomalee' }) },
        { type: 'separator' },
        { role: 'quit' },
      ],
    },
    { role: 'editMenu' },
    {
      label: 'View',
      submenu: [
        { role: 'zoomIn', accelerator: 'CmdOrCtrl+=' },
        { role: 'zoomOut' },
        { role: 'resetZoom' },
        { type: 'separator' },
        { role: 'togglefullscreen' },
        { role: 'toggleDevTools', accelerator: 'CmdOrCtrl+Shift+I' },
      ],
    },
  ]);

  // ── Auto update from GitHub Releases (afherbals/af-herbals-crm) ──
  let autoUpdater = null;
  try {
    ({ autoUpdater } = require('electron-updater'));
    autoUpdater.autoDownload = true;
    autoUpdater.autoInstallOnAppQuit = true;
    autoUpdater.on('update-downloaded', async (info) => {
      const r = await dialog.showMessageBox(win, {
        type: 'info',
        buttons: ['Restart now', 'Later'],
        defaultId: 0,
        title: 'Update ready',
        message: `AF Herbals CRM ${info.version} is ready`,
        detail: 'Restart to use the new version. It also installs when you close the app.',
      });
      if (r.response === 0) autoUpdater.quitAndInstall();
    });
  } catch {
    autoUpdater = null;
  }

  async function checkForUpdates(manual = false) {
    if (!autoUpdater || !app.isPackaged) {
      if (manual) dialog.showMessageBox(win, { message: 'Updates work in the installed app only.' });
      return;
    }
    try {
      const res = await autoUpdater.checkForUpdates();
      if (manual && (!res || !res.isUpdateAvailable)) {
        dialog.showMessageBox(win, { message: `You have the latest version (${app.getVersion()}).` });
      }
    } catch (e) {
      if (manual) dialog.showMessageBox(win, { type: 'warning', message: 'Could not check for updates', detail: String(e.message || e) });
    }
  }

  app.on('second-instance', () => {
    if (!win) return;
    if (win.isMinimized()) win.restore();
    win.focus();
  });

  app.whenReady().then(() => {
    Menu.setApplicationMenu(menu);
    createWindow();
    setTimeout(() => checkForUpdates(false), 8000);
    setInterval(() => checkForUpdates(false), 4 * 60 * 60 * 1000);
  });

  app.on('window-all-closed', () => app.quit());
}
