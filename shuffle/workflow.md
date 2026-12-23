# Workflow: Wazuh SSH brute-force notification

1. In Discord: channel settings → Integrations → Webhooks → New webhook → copy the URL.
2. In Shuffle: create a workflow named `wazuh-ssh-bruteforce`.
3. Drag in a **Webhook** trigger, start it, and copy its URL (used by Wazuh).
4. Add the **HTTP** app, action **POST**, and connect the webhook to it.
   - URL: your Discord webhook URL
   - Headers: `Content-Type: application/json`
   - Body:

```json
{"content": "🚨 $exec.title\nAgent: $exec.all_fields.agent.name\nSource IP: $exec.all_fields.data.srcip\nRule: $exec.rule_id\nTime: $exec.all_fields.timestamp"}
```

5. Save. Run `scripts/test_webhook.sh` and check the Discord channel.
6. Export the workflow to this folder. Open the JSON and remove all webhook URLs and keys before committing.
