# AF Herbals CRM – Windows app

Electron wrapper around `crm/index.html`.

- **Install:** download `AF-Herbals-CRM-Setup-x.y.z.exe` from the repository's Releases page and run it. Windows may show "Windows protected your PC" because the app is not code-signed: click **More info → Run anyway**.
- **Updates:** every change to `crm/index.html` (or `desktop/`) on `main` builds a new release through GitHub Actions. The installed app checks for it on start and every 4 hours, downloads it, and asks to restart. *App → Check for updates* checks right away.
- **Local run:** `cd desktop && npm install && npm start`

Links that open a new tab (tracking pages, Notify.lk) open in the normal browser. Waybill printing uses the normal Windows print dialog.
