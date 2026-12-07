# UniFi Beast SFP 2.5G (experimental)

**Experimental, device-specific software.** The status and success response formats were observed on one device. The user reports a successful reboot with the 2.5G link and Internet access restored automatically on one device. The precise boot mechanism and the scripts have not been independently verified on hardware. Read the safety and rollback instructions before use.

## Evidence and scope

The user reported success on a UniFi Beast UDMEA4C, UniFi OS 6.1.7, kernel `6.6.46-ui-cn10k`: Linux `eth10`, CPSS device 0 port 8, SFP slot 11, VLAN 4086 via `switch0`. The manual `ports/reconfigure/8` request with mode 55, speed 5 and FEC 1 was accepted; CPSS reported LINK_UP and `ethtool` reported 2500 Full. The user confirmed PON and Internet access. The earlier 1G state was 6/2/1. SGMII 3/5 did not link, and native `eth12` was unsuccessful. This package never changes WAN, VLAN, UDAPI, firewall, or original CPSS files. It supports only eth10/port 8; eth11/port 9 was not tested. **Never change CPSS port 10**, the internal 50G uplink.

Throughput above 1 Gbit/s, sustained stability, repeated reboot reliability and firmware-update persistence have not been tested. Link rate is not a guarantee of application throughput. No other hardware, OS or firmware is supported. Kernel and model checks intentionally fail closed. The device-tree model must be exactly `UDM-Beast`; the local lagd configuration must report board `ea4c`, CPU port 10, and a unique eth10 CPSS entry with physical port 8 and VLAN 4086. This is a configuration check, not an independent hardware probe; the CPSS device number is not checked. The check cannot independently identify the UniFi OS release; verify 6.1.7 manually before proceeding.

## Requirements and safety

Root, `jq`, `timeout`, `flock`, `cpss-app-client`, systemd, `/data` and preferably `ethtool` are required. Obtain independent management/console access before any reconfiguration: an active WAN link can briefly disconnect, including the session used to administer it. No watchdog, automatic retry after mutation, global service restart or automatic rollback is used. CPSS success does not prove connectivity. A timeout or failed verification leaves the state **unknown**; inspect it rather than repeating blindly.

## Checks and limitations

Before a change, the script checks the exact kernel and device-tree model, the board mapping file, and a read-only CPSS status. The disassembled tested `cpss-app` uses CPSS device 0, but the scripts do not dynamically verify the client binary or device number. They accept only the two observed configurations, save a snapshot and require all three observed success fields. A firmware or binary change can invalidate these assumptions; do not use on other versions. Snapshot files record the port and mode/speed/FEC, not all CPSS attributes.

## Install and opt in

After transferring and extracting the archive on the device, inspect all files. As root:

```sh
cd unifi-beast-sfp-2.5g
./install.sh
/data/unifi-beast-sfp-2.5g/status.sh
```

Installation only copies files and registers the unit; it does not start or enable it. The status command reads CPSS port 8 using the observed status schema and reports configured enum values and operational status. The local lagd file is checked for the eth10 to physical port 8 mapping; the CPSS device number remains unverified. Explicitly apply once:

```sh
/data/unifi-beast-sfp-2.5g/force-sfp-2.5g.sh --apply
```

Verify CPSS, `ethtool eth10`, PON and Internet connectivity. If already 55/5/1, the command makes no change and does not invent an original state. For a separate, explicit boot opt-in only after successful manual validation:

```sh
systemctl enable beast-sfp-2.5g.service
```

The oneshot is ordered after `marvell-cpss.service`, `cpss-app.service` and `udapi-server.service`; ordering is not a readiness guarantee. Read-only readiness attempts are bounded. Enabling does not start it immediately. The user reported one successful reboot; the boot service logs were not independently verified. Behaviour after firmware updates is untested; `/data` persistence and the unit under `/etc/systemd/system` are not guaranteed across updates. Recheck compatibility after any update.

## Rollback

Each actual requested change first saves a JSON snapshot under `/data/unifi-beast-sfp-2.5g/state/`. Choose a specific, trustworthy pre-change snapshot; never assume that the latest snapshot represents the original state. For example, replace the path with the actual printed path:

```sh
/data/unifi-beast-sfp-2.5g/rollback.sh --snapshot /data/unifi-beast-sfp-2.5g/state/before.EXAMPLE.json
```

If no genuine 1G snapshot exists, the explicit tested starting configuration is available as a **manual fallback**:

```sh
/data/unifi-beast-sfp-2.5g/rollback.sh --fallback-1g
```

Both commands can interrupt WAN and save the current state before mutation. The fallback changes CPSS only; a manual 1G setting or autodetection in the UniFi UI may also be necessary. Never automatically substitute 1G when the observed state was already tweaked. Disable boot activation separately if rolling back:

```sh
systemctl disable beast-sfp-2.5g.service
```

## Uninstall

Run `./uninstall.sh` from the extracted project as root. It disables and removes the unit but does not change the port. It deliberately retains `/data/unifi-beast-sfp-2.5g`, adapters and snapshots for recovery. After backing up any needed files and completing rollback if desired, the operator may remove that directory manually. No original Ubiquiti files are replaced.

## Testing

`tests/test-offline.sh` checks shell syntax and exercises the response and port-state parsers using mock JSON input. It never contacts hardware. Mock tests do not verify device output, timing, systemd ordering or recovery.

## License

MIT; see [LICENSE](LICENSE).
