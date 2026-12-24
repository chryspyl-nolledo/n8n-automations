# n8n Automations (Fleet Ops, PMS Reminders & Email-to-AWS)

Portfolio: https://d123alnn5vo5uv.cloudfront.net/automation-projects.html

| Folder | Workflow | Purpose |
|---|---|---|
| `00-error-alert/` | Error Alert & Handler | Centralized n8n error trigger -> Telegram ops alert |
| `02-pms-reminder/` | Fleet PMS Reminder | Scheduled check for overdue shipboard PMS jobs -> email & alert |
| `03-customer-inquiry-form/` | Customer Inquiry Form | Webhook inquiry intake -> CRM/sheet logging & reply |
| `04-sample-alert-signup/` | Sample Alert Signup | Demo alert subscription flow |
| `05-daily-fleet-alert/` | Daily Fleet Alert | Daily fleet status digest |
| `06-change-request-to-aws/` | Change Request to AWS | Email attachment / CR intake -> AWS S3 upload |
| `scripts/` | Demo Mode Switchers | PowerShell helpers to toggle active n8n demo workflows via API |

> All credential IDs, webhook tokens, and personal emails/phones have been sanitized.
