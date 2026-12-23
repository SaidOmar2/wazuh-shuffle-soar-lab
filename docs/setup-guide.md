# Setup guide

## 0. Machines
| VM | OS | Resources |
|---|---|---|
| wazuh-server | Ubuntu 24.04 | 4 vCPU, 8 GB RAM, 50 GB disk (4 GB RAM is the bare minimum) |
| linux-agent | Ubuntu 24.04 | 1 vCPU, 2 GB RAM |
| shuffle (only if self-hosted) | Ubuntu 24.04 | 4 vCPU, 8 GB RAM, 50 GB disk |

Use a bridged or host-only + NAT network so the VMs can reach each other and the internet.

## 1. Install Wazuh (on wazuh-server)
    sudo apt update && sudo apt install -y curl
    curl -sO https://packages.wazuh.com/4.14/wazuh-install.sh
    sudo bash ./wazuh-install.sh -a

Note the admin password printed at the end. Open `https://<WAZUH_IP>` (a certificate warning is normal in a lab).

## 2. Enroll the agent
1. On linux-agent: `sudo apt update && sudo apt install -y openssh-server`
2. In the dashboard, choose **Deploy new agent**, pick Linux DEB, enter the Wazuh IP and name it `linux-agent`.
3. Run the generated commands on linux-agent.
4. Check that the dashboard shows the agent as **Active**. Screenshot it.

## 3. Shuffle
**Option A, cloud (easiest):** create a free account at https://shuffler.io. Check the current free limits there.

**Option B, self-hosted:**

    # Install Docker Engine + Compose first: https://docs.docker.com/engine/install/ubuntu/
    git clone https://github.com/Shuffle/Shuffle
    cd Shuffle
    mkdir -p shuffle-database
    sudo chown -R 1000:1000 shuffle-database
    sudo swapoff -a
    sudo sysctl -w vm.max_map_count=262144
    sudo docker compose up -d

Open `http://<SHUFFLE_IP>:3001` and create the admin account.

## 4. Build the workflow
Follow `shuffle/workflow.md` and copy the webhook URL.

## 5. Connect Wazuh (on wazuh-server)
1. Add the rule from `wazuh/local_rules.xml` to `/var/ossec/etc/rules/local_rules.xml` (keep what is already there).
2. Add the block from `wazuh/ossec-integration.xml` inside `<ossec_config>` in `/var/ossec/etc/ossec.conf`, with your webhook URL.
3. Restart: `sudo systemctl restart wazuh-manager`

Never commit your real webhook URLs.

## 6. Test
1. Test Shuffle alone: `./scripts/test_webhook.sh '<SHUFFLE_WEBHOOK_URL>'`
2. Test the whole chain from wazuh-server: `./scripts/simulate_ssh_bruteforce.sh <AGENT_IP>`
3. In the dashboard, search `rule.id:100100`.

## Troubleshooting
| Symptom | Check |
|---|---|
| Agent not active | Ports 1514 and 1515 reachable; `sudo systemctl status wazuh-agent` |
| No rule 100100 | Search `rule.id:(5710 or 5712)`; check `sudo journalctl -u ssh` on the agent |
| Alert but no Shuffle run | `sudo tail -f /var/ossec/logs/integrations.log` and `ossec.log` |
| Manager does not restart | XML mistake; read `/var/ossec/logs/ossec.log` |
| Shuffle database keeps restarting | RAM, `vm.max_map_count`, folder ownership |

## 7. Publish
Add screenshots (hide passwords, webhook URLs and public IPs), then:

    git init -b main
    git add .
    git commit -m "Wazuh to Shuffle SOAR lab"
    git remote add origin https://github.com/<YOUR_USER>/wazuh-shuffle-soar-lab.git
    git push -u origin main
