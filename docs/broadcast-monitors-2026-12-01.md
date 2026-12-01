# SponsorDeck + WEED Graphics Remote monitoring (staged, not deployed)

This branch stages read-only monitoring in the **Race Operations** product. It does not modify or install either graphics application.

## Components

| Host | ID | Source | Healthy only when |
| --- | --- | --- | --- |
| Cloud | sponsor-cloud | loopback :8808/health | HTTP 200 and ok=true |
| Cloud | sponsor-obs-link | loopback :8808/health | ok=true and agent_connected=true |
| Cloud | weed-cloud | loopback :8820/health | HTTP 200 and ok=true |
| Cloud | weed-obs-link | loopback :8820/health | ok=true, agent_connected=true and obs_connected=true |
| OBS/DVR | sponsor-overlay | loopback :8810/health | HTTP 200, ok=true and cloud_connected=true |

These health checks are distinct. An online HTTP server with an offline agent is **not** considered fully healthy. The WEED agent does not expose a stable local HTTP health endpoint in the reviewed earlier release; its connection is assessed by the cloud relay rather than inventing a port. No automatic app restart is triggered by these monitors.

## Source and deployment safety

- The branch is based on the GitHub Race-Operations source tree, which may lag behind the deployed Cloud and OBS/DVR installations. Compare live source versions/checksums before deploying; **do not overwrite a newer production build**.
- Review `cloud/agent.py`, `dvr/dvr-agent.py`, and `cloud/web/app.js` as a single change. Existing component APIs and all existing app control actions remain unchanged.
- Once reviewed source is deployed on each machine, run `tools/Enable-Broadcast-Monitor-Configuration.ps1` on Cloud (dry run by default); use `-Apply` to back up JSON allowlists, enroll monitor IDs, and restart only Race Operations backend/agent tasks.
- Deploy the revised OBS/DVR Race Operations agent separately through its existing tested release process, preserving `C:\ProgramData\RaceOperationsDvrAgent\config.json`. No secret values go in Git.
- Run `tools/Audit-Broadcast-Startup.ps1 -Role Cloud` on Cloud and `-Role OBS` on OBS to check all relevant task start/recovery settings. Applying changes is opt-in with `-Apply`; existing task actions and credentials are not replaced.
- Confirm actual Windows reboots on both machines before claiming startup resilience.

## Independent source repositories

Each application should have its own private source repo: `SponsorDeck`, `WEED-Graphics-Remote`, and existing `Race-Operations`. Do **not** check credentials (`config-cloud.ps1`, `config-agent.ps1`, passwords, session keys, deployment JSON, virtualenvs, or live recordings) into Git. Export live production source from `C:\SponsorDeck` and `C:\WEEDGraphicsRemote` before treating the older versioned ZIP releases as current.

As of staging, only `Race-Operations` exists in the accessible GitHub repository list; this change does not claim that the two independent repositories were created or populated.
