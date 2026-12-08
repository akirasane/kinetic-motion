# Extras (personal setup, not part of the Marketplace package)

Fonts (JetBrains Mono, Inter, IBM Plex Sans Thai, Anton; OFL), UI effects, the Markdown Preview Enhanced style and an installer.

## Install everything (Windows)

Unzip the bundle (or use this folder), then run:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

The installer replaces your font settings with the Kinetic fonts. Changed files are backed up as `*.bak`.

## UI effects (optional, patches VS Code)

Warning: Custom CSS and JS Loader modifies VS Code's own files. VS Code will report that the
installation appears corrupt, and the extension's code can access your editor.

Run **Enable Custom CSS and JS** from the command palette and restart (as administrator if it
cannot write). After a VS Code update or an edit to `effects/kinetic.css`, run
**Reload Custom CSS and JS**. To remove, run **Disable Custom CSS and JS**.

## Build (from the repository root)

```powershell
node scripts/build.js
npx @vscode/vsce package --allow-missing-repository
.\extras\test-install.ps1
New-Item -ItemType Directory -Force dist | Out-Null
Compress-Archive .\extras\*, .\kinetic-motion-1.1.0.vsix .\dist\kinetic-bundle-1.1.0.zip -Force
```

## Automatic Marketplace publishing (optional)

1. In Azure, create a user-assigned managed identity.
2. Add a federated credential for GitHub Actions: repository `akirasane/kinetic-motion`, branch `main`.
3. Add the identity as a **Contributor** member of the `omelettesalmon` publisher.
4. In the GitHub repository, add the variables `AZURE_CLIENT_ID` and `AZURE_TENANT_ID`
   (Settings > Secrets and variables > Actions > Variables).

After that, each push to `main` with a new `version` in `package.json` is published publicly.
