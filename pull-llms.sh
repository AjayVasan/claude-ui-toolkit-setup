#!/usr/bin/env sh
# Download the llms.txt of each tool in this toolkit into ~/.agents/llms
# so an agent can read them offline. Re-run any time to refresh.
set -u
DIR="${1:-$HOME/.agents/llms}"
mkdir -p "$DIR"

while read -r name url; do
  [ -z "$name" ] && continue
  if curl -fsSL -m 30 -A "Mozilla/5.0" -o "$DIR/$name.llms.txt" "$url"; then
    printf 'ok      %-20s %s\n' "$name" "$url"
  else
    rm -f "$DIR/$name.llms.txt"
    printf 'FAILED  %-20s %s\n' "$name" "$url"
  fi
done <<'EOF'
watermelon-ui      https://ui.watermelon.sh/llms.txt
coss-ui            https://coss.com/ui/llms.txt
base-ui            https://base-ui.com/llms.txt
shadcn-ui          https://ui.shadcn.com/llms.txt
react-bits         https://reactbits.dev/llms.txt
daisyui            https://daisyui.com/llms.txt
motion             https://motion.dev/llms.txt
motionsites        https://motionsites.ai/llms.txt
impeccable         https://impeccable.style/llms.txt
vgpu               https://vgpu.sh/llms.txt
threejs            https://threejs.org/docs/llms.txt
react-three-fiber  https://r3f.docs.pmnd.rs/llms.txt
figma-developers   https://developers.figma.com/llms.txt
EOF

echo "Saved to $DIR"
