#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
INPUT="$(cat)"

TARGET_FILE="$(python3 - "$INPUT" << 'PYEOF'
import json, sys
try:
    payload = json.loads(sys.argv[1])
except Exception:
    sys.exit(0)
ti = payload.get("tool_input") or {}
print(ti.get("file_path") or ti.get("path") or "")
PYEOF
)"

if [[ -z "$TARGET_FILE" || ! -f "$TARGET_FILE" ]]; then
  exit 0
fi

# 1. 中文教程产出子仓校验
if [[ "$TARGET_FILE" == *"workspace/output/mattpocock-skills-tutorial/"*.md ]]; then
  if ! OUTPUT="$(python3 "$ROOT_DIR/workflow/scripts/check_style.py" "$TARGET_FILE" 2>&1)"; then
    echo "$OUTPUT" >&2
    echo "请立即修复上述教程风格问题（全中文、无类比词、无占位符、无自造新词）后重新保存。" >&2
    exit 2
  fi
  exit 0
fi

# 2. 中文版技能产出子仓校验
if [[ "$TARGET_FILE" == *"workspace/output/mattpocock-skills-zh/"* ]]; then
  if [[ "$TARGET_FILE" == *.md || "$TARGET_FILE" == *.mdx || "$TARGET_FILE" == *.json ]]; then
    if ! OUTPUT="$(cd "$ROOT_DIR" && python3 "$ROOT_DIR/workflow/scripts/check_zh_skills.py" --config "$ROOT_DIR/workflow/config.json" --file "$TARGET_FILE" 2>&1)"; then
      echo "$OUTPUT" >&2
      echo "请立即修复上述中文版技能仓校验问题后重新保存。" >&2
      exit 2
    fi
  fi
fi

exit 0
