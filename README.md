# Windows dotfiles

Use PowerShell 7 with Git and Neovim (vim.pack support required). Install Starship and zoxide for the profile, plus Lazygit, delta and Commitizen for the Git workflow. The installer configures applications already installed.

## Install

Open PowerShell 7 in the checkout. Preview the changes, then run the installer.

```powershell
.\install.ps1 -WhatIf
.\install.ps1
```

| Component | How it loads |
| --- | --- |
| Neovim | %LOCALAPPDATA%\nvim junction to nvim, including nvim-pack-lock.json |
| Lazygit | %LOCALAPPDATA%\lazygit junction to lazygit. Local state.yml is ignored. |
| Git | ~/.gitconfig includes git/.gitconfig. Keep your identity in the home file. |
| Herdr | %APPDATA%\herdr\config.toml hard link to herdr/config.toml. Sessions and logs stay local. |
| PowerShell | The current host profile dot-sources powershell/profile.ps1. Restart the shell after installing. |
| Terminal | Windows Terminal stable LocalState\settings.json symlink to windows-terminal/settings.json |

Use `./install.ps1 -Only Neovim,Lazygit` to select components. The installer leaves matching connections alone. It saves replaced entries beside their original paths with a timestamped .backup- suffix. A backed-up junction still points to the original directory.

Start Windows Terminal once to create LocalState. Compare your live settings with the repo before linking. Run `./install.ps1 -Only Terminal` with permission to create symbolic links (Developer Mode or an elevated PowerShell 7 session). Use -TerminalPath for another settings file. If link creation fails, the original stays in place.

Herdr opens new panes with `pwsh.exe`. The hard link requires the repo and AppData on the same volume. If an editor or Git replaces the file, rerun `./install.ps1 -Only Herdr` to reconnect it. Run `herdr config check` and `herdr server reload-config` in the session after edits.

## Maintenance

Edit the files here and review git status and git diff before committing. Local links contain absolute paths. If you move the checkout, remove the old Git include from ~/.gitconfig and rerun the installer. To roll back, remove only the installed links, restore the adjacent backups and remove the Git include. Preserve the target directories.

The old ~/.config/nvim and ~/.config/lazygit folders are independent of these Windows connections. WezTerm is no longer installed or tracked by this setup. Existing local files are ignored.
