param(
  [ValidateSet('fast', 'normal')]
  [string]$Mode = 'normal'
)

$envPath = "C:\Users\pyl\docker-apps\odoo-n8n\.env"
$fastVal = if ($Mode -eq 'fast') { 'true' } else { 'false' }

# 1. Update HS_DEMO_FAST in .env
$lines = Get-Content $envPath -Encoding UTF8 | Where-Object { $_ -notmatch '^HS_DEMO_FAST=' }
$lines += "HS_DEMO_FAST=$fastVal"
$lines | Set-Content $envPath -Encoding UTF8

# 2. Update Schedule Trigger intervals for HS* workflows (HS3b=10s, others=30s when fast; all=2m when normal)
$js = @"
const { execSync } = require('child_process');
const fs = require('fs');
const fast = '$fastVal' === 'true';
const targets = [
  { id: 'HS3bReplyAppr01', secs: 10 },
  { id: 'HS1LeadHubSpot01', secs: 30 },
  { id: 'HS2SiteSurvey01', secs: 30 },
  { id: 'HS3aReplyDraft01', secs: 30 },
  { id: 'HS4ClosedWonOdoo', secs: 30 },
  { id: 'HS5ShopifyHubSpot', secs: 30 },
  { id: 'HS6SupportTicket01', secs: 30 }
];
for (const t of targets) {
  const f = '/tmp/hs_dm_' + t.id + '.json';
  execSync('n8n export:workflow --id=' + t.id + ' --output=' + f, { stdio: 'inherit' });
  const arr = JSON.parse(fs.readFileSync(f, 'utf8'));
  const w = arr[0];
  const wasActive = !!w.active;
  for (const n of w.nodes) {
    if (n.type === 'n8n-nodes-base.scheduleTrigger') {
      n.parameters = fast
        ? { rule: { interval: [{ field: 'seconds', secondsInterval: t.secs }] } }
        : { rule: { interval: [{ field: 'minutes', minutesInterval: 2 }] } };
    }
  }
  fs.writeFileSync(f, JSON.stringify([w], null, 2));
  execSync('n8n import:workflow --input=' + f, { stdio: 'inherit' });
  if (wasActive) execSync('n8n publish:workflow --id=' + t.id, { stdio: 'inherit' });
}
"@

$js | docker exec -i odoo-n8n-n8n-1 node -
Set-Location "C:\Users\pyl\docker-apps\odoo-n8n"
docker compose up -d --force-recreate n8n
Write-Host "HS Demo mode set to $Mode (HS_DEMO_FAST=$fastVal) and n8n recreated."
