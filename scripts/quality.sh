#!/usr/bin/env bash
# Analyses the code with a temporary SonarQube and writes quality-report.md.
#   scripts/quality.sh          deletes SonarQube at the end
#   KEEP=1 scripts/quality.sh   leaves it open on http://localhost:9900 (admin / admin)
# Run the tests with coverage first; SonarQube reads their reports. Needs about 3 GB of free memory.
set -euo pipefail
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")/.."
root=$(pwd -W 2>/dev/null || pwd)
name=emsidrive-quality
url=http://localhost:9900
sonar() { curl -sf -u "${TOKEN:-admin:admin}" "$@"; }
# Reads one value from JSON on standard input.
json() { node -e 'const d=JSON.parse(require("fs").readFileSync(0)); console.log(eval("d."+process.argv[1]) ?? "")' "$1"; }

docker rm -fv "$name" >/dev/null 2>&1 || true
trap '[ -n "${KEEP:-}" ] || docker rm -fv "$name" >/dev/null' EXIT
docker run -d --name "$name" -p 127.0.0.1:9900:9000 -e SONAR_ES_BOOTSTRAP_CHECKS_DISABLE=true \
  "${SONAR_IMAGE:-sonarqube:community}" >/dev/null

echo "Starting SonarQube..."
for _ in $(seq 90); do
  [ "$(sonar "$url/api/system/status" 2>/dev/null | json status 2>/dev/null)" = UP ] && break
  sleep 3
done
TOKEN=$(sonar -X POST "$url/api/user_tokens/generate" -d name=scan -d type=GLOBAL_ANALYSIS_TOKEN | json token)
scan_token=$TOKEN; TOKEN=admin:admin

docker run --rm --network "container:$name" -v "$root:/usr/src" -e SONAR_TOKEN="$scan_token" \
  -e SONAR_HOST_URL=http://localhost:9000 sonarsource/sonar-scanner-cli:12 \
  -Dsonar.working.directory=/tmp/scannerwork -Dsonar.qualitygate.wait=true && gate=passed || gate=failed

metrics=ncloc,bugs,vulnerabilities,security_hotspots,code_smells,coverage,duplicated_lines_density
sonar "$url/api/measures/component?component=emsidrive&metricKeys=$metrics" > quality-measures.json
sonar "$url/api/issues/search?componentKeys=emsidrive&impactSeverities=HIGH,BLOCKER&ps=100" > quality-issues.json
node - "$gate" > quality-report.md <<'JS'
const read = f => JSON.parse(require('fs').readFileSync(f))
const names = {ncloc: 'Lines of code', bugs: 'Bugs', vulnerabilities: 'Vulnerabilities', security_hotspots: 'Security hotspots to review',
  code_smells: 'Code smells', coverage: 'Coverage (%)', duplicated_lines_density: 'Duplicated lines (%)'}
const values = Object.fromEntries(read('quality-measures.json').component.measures.map(m => [m.metric, m.value]))
console.log(`### SonarQube: quality gate ${process.argv[2]}\n\n| Measure | Value |\n|---|---|`)
for (const [key, label] of Object.entries(names)) console.log(`| ${label} | ${values[key] ?? 'n/a'} |`)
const issues = read('quality-issues.json')
console.log(`\n${issues.total} issues of high severity`)
for (const i of issues.issues.slice(0, 30)) console.log(`- ${i.component.split(':')[1]}:${i.line ?? 1} ${i.message}`)
JS
cat quality-report.md
[ "$gate" = passed ]
