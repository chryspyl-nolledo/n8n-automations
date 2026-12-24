param(
  [ValidateSet('fast', 'normal')]
  [string]$Mode = 'normal'
)

$envPath = "C:\Users\pyl\docker-apps\odoo-n8n\.env"
$fastVal = if ($Mode -eq 'fast') { 'true' } else { 'false' }

# 1. Update DEMO_FAST in .env
$lines = Get-Content $envPath -Encoding UTF8 | Where-Object { $_ -notmatch '^DEMO_FAST=' }
$lines += "DEMO_FAST=$fastVal"
$lines | Set-Content $envPath -Encoding UTF8

# 2. Update Schedule Trigger intervals in n8n DB workflows (PMS2=10s, others=30s when fast; all=2m when normal)
$js = @"
const { execSync } = require('child_process');
const fs = require('fs');
const fast = '$fastVal' === 'true';
const targets = [
  { id: 'XHuj7FuQF6jN0XY5', secs: 10 },
  { id: 'dzr3llKxJP57K8MQ', secs: 30 },
  { id: 'pK7j1sqxASEFtObS', secs: 30 },
  { id: 'SN4F4gRnSXNdpXFQ', secs: 30 },
  { id: '7xkvUdfnQzEsIDI1', secs: 30 },
  { id: 'VYGxgKdccDsI5A1M', secs: 30 },
  { id: 'ilvj4ZPuNuWO8xj7', secs: 30 }
];
for (const t of targets) {
  const f = '/tmp/dm_' + t.id + '.json';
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
Write-Host "Demo mode set to $Mode (DEMO_FAST=$fastVal) and n8n recreated."
