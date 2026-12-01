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


## CommandBridge: live machine source of truth

CommandBridgePersonal is the intended machine-access and evidence channel for Cloud and OBS PCs. When its tools are available, use it **before** asking for copied console output or basing decisions on old release packages. Git stores reviewable source, while CommandBridge reports current deployment state. Neither substitutes for the other.

Read-only inventory contract, per machine:
- Device identity, online status, last heartbeat and health/degraded components
- Installed application directories, source file SHA-256 hashes, release versions, and startup task names/triggers/principals
- Active listening ports, health URLs, Cloud-to-OBS agent connection status and associated log locations
- Time-stamped observation and provenance: CommandBridge result, endpoint observation, or user-provided output

Managed applications:
- Cloud: SponsorDeck Cloud, WEED Graphics Remote Cloud, Race Operations Backend and Cloud Agent
- OBS: SponsorDeck OBS Agent and WEED Graphics Remote OBS Agent
- Race Operations DVR Agent is NOT a prerequisite for SponsorDeck/WEED monitoring

Reconciliation workflow:
1. Read machine inventories through CommandBridge, if available.
2. Compare live files with the corresponding private app Git repo; publish any newer source only after secret scanning and review.
3. Produce a per-app drift report (machine version/hash vs Git version/hash).
4. Make one scoped change, test it, and stage a Git commit or pull request in the owning repo.
5. Deploy with explicit approval, backup and rollback; verify both machines through CommandBridge and health endpoints.
6. Update the cross-project inventory so the next change does not repeat discovery.

No remote operation should be inferred to have succeeded from a plan or a Git commit. CommandBridge remote access depends on the connector being installed and exposed in the current ChatGPT session; missing availability must be called out. Do not claim that creating this document provides live access or automates synchronization.

