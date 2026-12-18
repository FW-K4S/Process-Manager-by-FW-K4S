# ProcessManager by FW-K4S

ProcessManager by FW-K4S is a (portable) Windows utility for managing selected Windows processes. It lets you select running processes, monitor their state, block or unblock an executable by renaming it, open its containing directory, and block all in- and outgoing traffic for related executables/ programs.

# Installation options

> **Normal users (recommended)**

Run `PCMSetup.1.8.exe` to install Process Manager using the standard installation process, and have easy integration with Windows.

> **Advanced users**

If preferred, use the portable version, this does not require installation.


## Requirements

- Windows (10/ 11, x64 For portable, otherwise see .NET famework below)
- .NET 10 Desktop Runtime (only when encountering errors, should run portable on x64 systems)
- Administrator permission for executable renaming in protected folders and firewall operations
- PowerShell available on the system

## Main screen

The main screen contains up to ten process slots. At least three rows remain visible so additional processes can be selected easily.

![ProcessManager main screen before a process is selected](/images/main_select_screen.png "Main Screen Before Selection")

### Select a process

1. Click **Select process**.
2. Choose an active process from the process selector.
3. The application stores the executable path and its containing directory, and is portable because of this.
4. The selected process name appears in the row.

![Process selector showing a selected process](/images/selected_process.png "Selected Process")

![Main screen with one process selected](/images/main_screen_select.png "Main Screen With Selected Process")

### Block or unblock a process

- **Block** prevents the process from running automatically or manually (sometimes a restart is needed).
- **Unblock process** restores the process and lets it run again.

The status indicator shows:

- Green: the executable is enabled.
- Orange: the executable is blocked but still running.
- Red: the executable is blocked and not running, or no process is selected.

The process may have to be stopped before the tool can be ran. Protected files and locations might require administrator priveleges (run the tool as `administrator` for this).

![A process that has been blocked but is still running](/images/process_blocked.png "Blocked Process Still Running")

![A process that has been completely blocked and is no longer running](/images/process_blocked_full.png "Completely Blocked Process")

### Open the process directory

Click **Directory** to open the saved directory containing the selected executable in File Explorer. This uses the saved directory rather than the current executable filename, so it continues to work after blocking.

### Refresh status

Click **Refresh status** to rescan the selected processes and update their indicators.

## Advanced network options

Click **Advanced network options** beside the refresh button to open the network controls.

Each selected process is shown with its own **Block all network access** button. Clicking that button:

1. Shows an initial confirmation.
2. Scans the selected process directory and all subdirectories for `.exe` files.
3. Shows a preview containing every executable that will be affected.
4. Requests a second confirmation.
5. Blocks all incoming and outgoing traffic for matching files and programs. 

Network rules are placed in the `PGM_NETWORKBLOCK` firewall group.

![Advanced network options with processes selected](/images/advanced_network_block.png "Advanced Network Blocking")

![Confirmation that a process was successfully blocked](/images/advanced_network_block_blocked.png "Network Block Confirmation")

![Firewall rules created for blocked processes](/images/firewall_rules.png "Firewall Rules")

### Remove network blocks

The red **Remove All Network blocks by ProcessManager** button removes firewall rules created by this application.
#### Use this feature to unblock all processes blocked by ProcessManager.

![Advanced network options before a process has been selected](/images/select_network_block.png "Select A Process For Network Blocking")

The removal process:

1. Requests an initial confirmation.
2. Lists the matching firewall rules created.
3. Requests confirmation again.
4. Will delete all rules created by ProcessManager

![Processes and services found for network-block removal](/images/block_removal.png "Network Block Removal Preview")




## Resource files

The stored data is kept in:

```text
resources/appdata/path.json
```

Each saved entry contains a `processPath` and a stable `directoryPath`. The directory path remains valid even when the executable is renamed with the `_OFF` suffix.


The firewall operations use these scripts:
```text
resources/appdata/NetworkBlocker.ps1
resources/appdata/RemoveBlock.ps1
```

They require administrator privileges. The application launches them through an elevated PowerShell process and captures their output for display.

Signal images are loaded from:

```text
resources/signals/green.png
resources/signals/orange.png
resources/signals/red.png
```

The application icon is loaded from:

```text
resources/signals/icon.ico
```

These files are configured to copy to build and publish output when present.


## Safety notes

- Renaming an executable can prevent its application from starting until it is unblocked.
- Firewall changes affect all matching executables found recursively in the selected directory.
- Review both confirmation screens carefully before applying a network block or removing firewall rules.
- Do not remove or modify files under `resources/appdata` while the application is running unless you understand the effect on saved selections and firewall operations.
