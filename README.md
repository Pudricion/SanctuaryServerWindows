# SanctuaryServerWindows

**A Windows port and user-friendly adaptation of SanctuaryServer.**

SanctuaryServerWindows makes hosting a private Diablo III server easier for Windows users by providing the required server components, configuration files, and a guided launcher.

Based on the original work by **Liam Williams and contributors**, this adaptation focuses on simplifying installation, configuration, and everyday server management.

> **Experimental project:** Tested in a limited setup. Compatibility with other systems, game versions, and network configurations has not yet been verified.

## Project Origin

This repository adapts the original [SanctuaryServer](https://github.com/liamwilliams93/SanctuaryServer) project for Windows.

The included `d3master.exe` and `d3demonware.exe` are Windows builds compiled from the original project's source code. They are not independent reimplementations.

The goal is to make the original server technology more accessible without changing its underlying purpose.

## A Simpler Windows Experience

SanctuaryServerWindows is designed for everyday Windows users who want to host a private server without dealing with programming tools or complicated setup procedures.

The package is **standalone**: it includes the server components and configuration files needed to run the Windows adaptation. There is no need to separately download, install, compile, or run the original SanctuaryServer project.

The launcher provides:

- Guided first-time network configuration.
- Server start and stop controls.
- Service status and health checks.
- Live session and lobby monitoring.
- Local network compatibility checks.
- Optional automatic Windows Firewall configuration.
- Built-in connection guide and troubleshooting.
- English and Spanish interface options.
- Advanced network settings.

No Go, Docker, source compilation, or command-line operation is required.

**Standalone refers to the server package only.** Diablo III and SanctuaryPort are not included. Players still need compatible versions of both.

## Requirements

- Windows 11 (tested host operating system).
- A compatible copy of Diablo III.
- A compatible SanctuaryPort installation with experimental private-server support.
- Network connectivity between players and the hosting computer.

Players can connect through a LAN, ZeroTier, Radmin VPN, or another network that provides the necessary connectivity.

A VPN is not mandatory. SanctuaryServerWindows does not provide or configure VPN services.

## Installation

1. Open this repository on GitHub.
2. Select **Code → Download ZIP**.
3. Extract the entire archive to a folder.
4. Keep the original folder structure intact.
5. Run `SanctuaryServerWindows.bat`.

No additional development tools or manual compilation are required.

## Network Configuration

On first launch, the launcher guides you through the initial setup.

You will need to select the local IPv4 address that players will use to reach your server. This may belong to your LAN or VPN interface, depending on your network.

All players must use the same server IP.

### Windows Firewall

Firewall configuration is optional. If enabled, the launcher creates inbound rules for:

- **TCP:** `3074`, `31313`, `31315`, `31316`
- **UDP:** `31317`, `31318`

Rules are restricted to the configured client network and the detected Windows network profile.

They modify Windows Firewall only, not your router, and do not generally expose these ports to the Internet.

### Advanced Settings

Network settings are stored in `sanctuary-network.ini`.

`CLIENT_NETWORK` defines the source network allowed by the Firewall rules. It is calculated automatically from the selected server interface and normally requires no manual changes.

If advanced users modify this value or change their network configuration, they must recreate the Firewall rules to apply the changes.

## Using the Launcher

The main menu includes:

| Option | Function |
|---|---|
| Start Server | Starts the PSN and Demonware components. |
| Stop Server | Stops processes named `d3master.exe` and `d3demonware.exe`. |
| Status and Health Check | Displays service status, TCP listeners, and local Demonware health. |
| Live Monitor | Displays session and lobby information while open. |
| Network Compatibility Checker | Checks important local network settings. |
| Connection Guide | Displays SanctuaryPort connection instructions. |
| Help and FAQ | Provides explanations and troubleshooting information. |
| Language | Switches between English and Spanish. |
| Network Configuration | Changes the advertised server IP and related settings. |
| Advanced Settings | Provides additional configuration information. |

**Note:** Stop Server terminates processes by executable name and may also affect other instances using those same names.

## Connecting Through SanctuaryPort

1. Open SanctuaryPort and go to the **GAME** section.
2. Enable **Online play on a private server (experimental)**.
3. Enter the server IP in the **Server** field. Do not add a port or `http://`.
4. Optionally configure your **Online name**.
5. Press **PLAY** to launch Diablo III.
6. Once inside the game, connected players should appear in your friends list.
7. From the Diablo III main menu, select a friend, press **Square**, and choose **Invite friends**.

## Troubleshooting

If players cannot connect:

- Verify that everyone is using the same server IP.
- Check that the selected IP belongs to the correct active network interface.
- Make sure players can reach the hosting computer.
- Run the Network Compatibility Checker.
- Verify that Windows Firewall rules exist and are enabled.
- Recreate the Firewall rules after changing network settings.

If the server does not start, check that the complete folder structure, executable files, and JSON configuration files are present. Use the launcher status and health information for further diagnostics.

**Important:** Health checks and network compatibility checks validate local conditions only. They cannot guarantee game compatibility, remote connectivity, or successful NAT/UDP communication.

## Testing Status

The following configuration has been tested:

| Component | Tested configuration |
|---|---|
| Host operating system | Windows 11 |
| Game | Diablo III PS4 |
| Game version | CUSA00242 v01.46 |
| SanctuaryPort | v0.7.9 |
| Network | ZeroTier |
| Multiplayer | Two computers connected successfully |

### Current Limitations

- Windows 10 has not been independently verified.
- A complete installation and setup by an external user has not yet been tested.
- Other game and SanctuaryPort versions have not been validated.
- Other network and VPN configurations have not been tested.

This is an experimental Windows adaptation. Feedback, bug reports, and compatibility reports are welcome.

## License

This Windows distribution retains the original project's licensing and copyright notices and includes the GNU General Public License, Version 2 (GPL-2.0).

The corresponding original source code is preserved in the [`source-code` branch](https://github.com/Pudricion/SanctuaryServerWindows/tree/source-code).

Please preserve the original authors' credits, license information, and applicable third-party notices when redistributing or modifying the project.
