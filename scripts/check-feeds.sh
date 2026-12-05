#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "$0")" && pwd)
source_repo=$(cd "${1:?Provide a Streamhub checkout}" && pwd)
output_dir="${2:-output}"
mkdir -p "$output_dir"
output_dir=$(cd "$output_dir" && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

cp "$source_repo"/{index.html,feeds.json,channels.json,iptv_channels_grouped.json} "$work_dir/"
cp -R "$source_repo/scripts" "$work_dir/"
if [[ -f "$output_dir/iptv_channels_grouped.json" ]]; then
  node "$script_dir/seed-catalog.cjs" "$work_dir/iptv_channels_grouped.json" "$output_dir/iptv_channels_grouped.json"
fi
if [[ -f "$output_dir/source-checks.json" ]]; then
  cp "$output_dir/source-checks.json" "$work_dir/"
elif [[ -f "$source_repo/source-checks.json" ]]; then
  cp "$source_repo/source-checks.json" "$work_dir/"
fi
cd "$work_dir"

report="$output_dir/report.md"
printf '# Kết quả kiểm tra nguồn Streamhub\n\n' > "$report"
printf 'Commit Streamhub: `%s`\n\n' "$(git -C "$source_repo" rev-parse HEAD)" >> "$report"
jq -er '.references[] | [.name, .url, .mode] | @tsv' feeds.json > feeds.tsv
failures=0
while IFS=$'\t' read -r name url mode; do
  printf 'Checking %s\n' "$name"
  if curl --fail --silent --show-error --location --proto '=https,http' --proto-redir '=https,http' \
      --max-time 40 --max-filesize 20000000 "$url" -o playlist &&
      result=$(node scripts/check-sources.cjs "$url" playlist "$mode"); then
    printf -- '- **%s** (%s) %s\n' "$name" "$mode" "${result:-Đã kiểm tra thay đổi nội dung.}" >> "$report"
  else
    printf -- '- **%s** (%s) Kiểm tra thất bại. Giữ dữ liệu hiện có.\n' "$name" "$mode" >> "$report"
    failures=$((failures + 1))
  fi
done < feeds.tsv

node scripts/group-catalog.cjs
cp iptv_channels_grouped.json "$output_dir/"
if [[ -f source-checks.json ]]; then cp source-checks.json "$output_dir/"; fi
printf '\nSố nguồn lỗi: %s.\n' "$failures" >> "$report"
cat "$report"
if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then cat "$report" >> "$GITHUB_STEP_SUMMARY"; fi
if [[ "$failures" -gt 0 ]]; then exit 2; fi
