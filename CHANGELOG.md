# Changelog

## Unreleased

- User reports that the 2.5G link and Internet access returned automatically after a reboot on the tested device. The boot mechanism was not independently verified.

- Match the observed exact device-tree model `UDM-Beast` and check the observed lagd board and eth10 mapping.
- Implement read-only port parsing and write-response verification using observed responses; boot and script operation remain untested on hardware.

## 0.1.0 — 2026-12-07

- Initial experimental package. The CPSS read and response verification adapters are intentionally disabled pending verified device-specific schemas. No boot or long-term validation has been performed.
