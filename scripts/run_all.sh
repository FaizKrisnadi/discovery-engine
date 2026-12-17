#!/usr/bin/env bash
# Reproduce the milestone-1 pipeline end to end.
# Raw downloads are cached: re-running hits the network only for cache misses.
set -euo pipefail
cd "$(dirname "$0")/.."

export PYTHONPATH=src
if [ -n "${PYTHON:-}" ]; then
  PY="$PYTHON"
elif [ -x ".venv/bin/python" ]; then
  PY=".venv/bin/python"
else
  PY="python3"
fi

echo "== 1. raw data =="
if [ ! -f data/raw/AidDatas_CLG_LMIC_Dataset_v1.0.xlsx ]; then
  bash scripts/download_aiddata.sh
fi
if [ ! -f data/raw/gem_idn_assets.json ]; then
  "$PY" scripts/fetch_gem.py
fi
if [ ! -f data/raw/gem_idn_matched_locations.json ]; then
  "$PY" scripts/fetch_gem_sample.py
fi

echo "== 2. normalize =="
"$PY" -m discovery.normalize
echo "== 3. match =="
"$PY" -m discovery.matching
echo "== 4. labels =="
"$PY" scripts/make_labels.py
"$PY" scripts/make_heldout.py
echo "== 5. GLEIF =="
"$PY" -m discovery.gleif
echo "== 6. graph =="
"$PY" -m discovery.graph
echo "== 7. discover =="
"$PY" -m discovery.discover
echo "== 7b. AI-infra / RE scan (bounded next step) =="
"$PY" scripts/ai_infra_re_scan.py
echo "== 7c. GDS 106768 primary-source dossier =="
"$PY" scripts/gds106768_dossier.py
echo "== 7d. evidence engine ingest (two SEA DC cases + grid context) =="
"$PY" scripts/engine_ingest.py
echo "== 7e. JHB1 source-grounded investigation =="
"$PY" scripts/jhb1_investigation.py
echo "== 7f. DayOne Batam investigation (Indonesian case) =="
"$PY" scripts/dayone_batam_investigation.py
echo "== 7g. supersession audit (conservative withdrawal) =="
"$PY" scripts/audit_supersessions.py
echo "== 7h. role-matrix source-to-screen audit =="
"$PY" scripts/role_audit.py
echo "== 8. evaluate =="
"$PY" -m discovery.evaluate
echo "== 9. tests =="
"$PY" -m pytest tests -q

echo "DONE: findings/findings.json, findings/evaluation.json, data/processed/evidence_graph.json"
