# Broadcast application operating contract

Purpose: Keep independent broadcast applications consistent without merging their source code or overwriting production unexpectedly.

## Shared requirements

1. Cloud relay and OBS-side agent remain separate. OBS agent uses outbound relay connection.
2. Document exact scheduled-task name, host role, principal, command, boot trigger, and recovery policy.
3. Health distinguishes HTTP reachable, agent connected, and OBS connected. An HTTP 200 alone is not fully healthy.
4. Startup after reboot requires an unattended boot trigger and a confirmed application connection. A Ready task is not proof.
5. Display Cloud and OBS versions. Publish compatibility and never silently downgrade.
6. Every deployment starts with read-only preflight and hashes, creates a dated backup, patches only verified code structures, tests health and offers rollback.
7. Race Operations owns monitoring only. SponsorDeck and WEED retain independent codebases and configurations.
8. Never commit secrets, tokens, passwords, local configuration, sessions, virtual environments, or recordings.
9. Installed production source takes precedence over an earlier downloaded release ZIP.
10. Review impacts across Cloud and OBS, including task startup, health, UI flows, performance, logs, ports, and overlap with other services.

## Ownership and ports

- SponsorDeck: relay 8808, OBS agent and overlay 8810.
- WEED Graphics Remote: relay 8820, outbound OBS agent and graphics controller.
- Race Operations: dashboard 8799 and read-only health adapters.

## Evidence as of December 1, 2026

SponsorDeck OBS agent reports ok=true, cloud_connected=true, revision 321. WEED cloud reports v1.1.1, agent_connected=true and obs_connected=true. Race Operations cloud backend reports v0.10.0, ok=true after the monitoring patch. Separate Cloud and OBS startup supervisor tasks were installed; complete reboot validation on both machines is not independently documented here.

## Source provenance

Initial Git files and older release packages are not necessarily identical to currently installed production. Before designating a repository commit as deployable production, compare its SHA-256 manifest and functional behavior against both machines. This contract does not claim that production source has already been archived.
