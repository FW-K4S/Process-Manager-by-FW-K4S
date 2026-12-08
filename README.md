# ProcessManager by FW-K4S

ProcessManager by FW-K4S is a Windows utility for managing selected Windows processes. It lets you select running processes, monitor their state, block or unblock an executable by renaming it, open its containing directory, and create Windows Firewall rules for related executables.

## Requirements

- Windows
- .NET 10 Desktop Runtime for published builds
- Administrator permission for executable renaming in protected folders and firewall operations
- PowerShell available on the system

## Main screen

The main screen contains up to ten process slots. At least three rows remain visible so additional processes can be selected easily.

![ProcessManager main screen before a process is selected](/images/main_select_screen.png "Main Screen Before Selection")

### Select a process

1. Click **Select process** in an empty row.
2. Choose an active process from the process selector.
3. The application stores the executable path and its containing directory.
4. The selected process name appears in the row.

![Process selector showing a selected process](/images/selected_process.png "Selected Process")

![Main screen with one process selected](/images/main_screen_select.png "Main Screen With Selected Process")

The stored data is kept in:

```text
resources/appdata/path.json
```

Each saved entry contains a `processPath` and a stable `directoryPath`. The directory path remains valid even when the executable is renamed with the `_OFF` suffix.

### Block or unblock a process

- **Block** renames the selected executable from `Process.exe` to `Process_OFF.exe`.
- **Unblock process** restores the original executable name.

The status indicator shows:

- Green: the executable is enabled and running.
- Orange: the executable is blocked but still running.
- Red: the executable is blocked and not running, or no process is selected.

The executable may need to be closed before it can be renamed. Protected locations may also require administrator permission.

![A process that has been blocked but is still running](/images/process_blocked.png "Blocked Process Still Running")

![A process that has been completely blocked and is no longer running](/images/process_blocked_full.png "Completely Blocked Process")

### Open the process directory

Click **Directory** to open the saved directory containing the selected executable in File Explorer. This uses the saved directory rather than the current executable filename, so it continues to work after blocking.

### Refresh status

Click **Refresh status** to rescan the selected processes and update their indicators.

## Advanced network options

Click **Advanced network options** beside the refresh button to open the network controls.

![Advanced network options before a process has been selected](/images/select_network_block.png "Select A Process For Network Blocking")

Each selected process is shown with its own **Block all network access** button. Clicking that button:

1. Shows an initial confirmation.
2. Scans the selected process directory and its subdirectories for `.exe` files.
3. Shows a preview containing every executable that will be affected.
4. Requests a second confirmation.
5. Creates inbound and outbound Windows Firewall block rules for the listed executables.

Network rules are placed in the `PGM_NETWORKBLOCK` firewall group.

![Advanced network options with processes selected](/images/advanced_network_block.png "Advanced Network Blocking")

![Confirmation that a process was successfully blocked](/images/advanced_network_block_blocked.png "Network Block Confirmation")

### Remove network blocks

The red **Remove All Network blocks by ProcessManager** button removes firewall rules created by this application.

The removal process:

1. Requests an initial confirmation.
2. Lists the matching firewall rules.
3. Requests confirmation again.
4. Removes the rules after confirmation.

![Processes and services found for network-block removal](/images/block_removal.png "Network Block Removal Preview")

![Firewall rules created for blocked processes](/images/firewall_rules.png "Firewall Rules")

## PowerShell scripts

The firewall operations use these scripts:

```text
resources/appdata/NetworkBlocker.ps1
resources/appdata/RemoveBlock.ps1
```

They require administrator privileges. The application launches them through an elevated PowerShell process and captures their output for display.

## Resource files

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

## Building and publishing

Open the solution in Visual Studio and build the project normally. The project targets `net10.0-windows` and uses Windows Forms.

For a command-line Release publish:

```powershell
dotnet publish ".\ProcessManager\ProcessManager.csproj" -c Release
```

Keep the `resources` folder beside the published application. It contains the saved process data, PowerShell scripts, signal images, and application icon.

## Safety notes

- Renaming an executable can prevent its application from starting until it is unblocked.
- Firewall changes affect all matching executables found recursively in the selected directory.
- Review both confirmation screens carefully before applying a network block or removing firewall rules.
- Do not remove or modify files under `resources/appdata` while the application is running unless you understand the effect on saved selections and firewall operations.
