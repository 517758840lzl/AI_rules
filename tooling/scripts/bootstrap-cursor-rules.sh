#!/usr/bin/env bash
# Copy practice-ready Cursor rules into a Flutter project.
# Usage: ./bootstrap-cursor-rules.sh /path/to/new-project
set -euo pipefail

DEST="${1:-}"
if [[ -z "$DEST" || ! -d "$DEST" ]]; then
  echo "Usage: $0 <new-project-root>" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
RULES="$DEST/.cursor/rules"
mkdir -p "$RULES" "$DEST/docs/ui"

copy_md() {
  local src="$1"
  local base
  base="$(basename "$src" .md)"
  cp "$src" "$RULES/${base}.mdc"
}

for f in \
  "$ROOT/coding/minimal-scoped-changes.md" \
  "$ROOT/coding/project-conventions.md" \
  "$ROOT/coding/app-strings.md" \
  "$ROOT/coding/network.md" \
  "$ROOT/coding/git.md" \
  "$ROOT/coding/security.md" \
  "$ROOT/architecture/flutter-modules.md" \
  "$ROOT/ui/flutter-ui-standards.md" \
  "$ROOT/ui/flutter-ui-tokens.md" \
  "$ROOT/ui/flutter-ui-components.md" \
  "$ROOT/ui/flutter-ui-page-layouts.md" \
  "$ROOT/ui/flutter-ui-delivery-checklist.md" \
  "$ROOT/ui/figma-ui-fidelity.md" \
  "$ROOT/ui/figma-svg-flutter.md" \
  "$ROOT/ui/figma-design.md" \
  "$ROOT/platform/android-conventions.md" \
  "$ROOT/platform/ios-adaptation-sop.md"
do
  copy_md "$f"
done

cp "$ROOT/ui/docs-templates/ui-page-doc-template.md" "$DEST/docs/ui/"

echo "Copied rules → $RULES"
echo "Next:"
echo "  1. Edit $RULES/figma-design.mdc  (fileKey / URL)"
echo "  2. Edit $RULES/android-conventions.mdc  (applicationId)"
echo "  3. Do NOT copy project-archives/ into .cursor/rules"
