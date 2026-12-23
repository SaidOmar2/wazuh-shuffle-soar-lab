# Wazuh → Shuffle SOAR Lab: SSH Brute-Force Alerting

A home SOC lab where Wazuh detects an SSH brute-force attempt on a Linux endpoint and Shuffle automatically sends the analyst a notification.

> **Status:** working end to end (December 2026).

## Architecture

```mermaid
flowchart LR
    T[Test script] -->|failed SSH logins| A[Ubuntu agent]
    A -->|logs| M[Wazuh manager]
    M -->|rule 100100 webhook| S[Shuffle workflow]
    S -->|message| D[Discord channel]
```

## Stack
| Component | Role |
|---|---|
| Wazuh 4.14.12 | SIEM/XDR: log collection and detection |
| Wazuh agent (Ubuntu 24.04) | Monitored endpoint |
| Shuffle (cloud) | SOAR: automation |
| Discord webhook | Analyst notification |

## Detection
- Custom rule `100100` (level 12) builds on Wazuh's SSH brute-force rules 5712 and 5763.
- MITRE ATT&CK: [T1110 Brute Force](https://attack.mitre.org/techniques/T1110/)

## Repository
- `docs/setup-guide.md`: build steps
- `wazuh/`: custom rule and integration block
- `shuffle/workflow.md`: workflow configuration
- `scripts/`: attack simulation and webhook test

## Evidence
![Agent active](screenshots/01-agent-active.png)

![Alert 100100](screenshots/02-alert.png)

![Shuffle run](screenshots/03-shuffle-run.png)

![Discord message](screenshots/04-discord.png)

## Problems I solved
- The Wazuh indexer stalled while starting on a 4 GB VM. I raised the memory to 8 GB and reinstalled.
- Ubuntu used only half of the virtual disk, so I extended the logical volume.
- The agent service did not exist because the package was not installed. I installed it and confirmed it was active.
- Wazuh had been given the Discord URL instead of the Shuffle one. Checking only the start of the URL revealed it without exposing the secret.

## Possible improvements
- Enrich public source IPs with AbuseIPDB
- Open a case in DFIR-IRIS
- Block the source IP with Wazuh active response, after analyst approval

*Lab use only. Run the simulation only against machines you own.*
