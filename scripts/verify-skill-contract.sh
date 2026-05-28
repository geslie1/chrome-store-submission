#!/usr/bin/env bash
set -euo pipefail

skill_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
skill_file="$skill_dir/SKILL.md"

required_patterns=(
  '<扩展名>-store-assets/fill-text.md'
  '<扩展名>-store-assets/upload-files/'
  '<扩展名>-store-assets/upload-files/store-icon-128.png'
  '<扩展名>-store-assets/upload-files/screenshots/'
  '<扩展名>-store-assets/upload-files/privacy-page/index.html'
  '<扩展名>-store-assets/upload-files/<扩展名>-v<版本号>.zip'
  '<扩展名>-store-assets/language-versions/'
  'language-versions/fill-text.en.md'
  'language-versions/fill-text.zh.md'
  '填文字打开 `fill-text.md`；上传图片和 ZIP 打开 `upload-files/`'
  '默认基准目录是用户能直接找到的主目录'
  '不要默认放在扩展源码目录内'
)

for pattern in "${required_patterns[@]}"; do
  if ! grep -Fq "$pattern" "$skill_file"; then
    echo "Missing required contract text: $pattern" >&2
    exit 1
  fi
done

stale_required_patterns=(
  '00-second-submit/dashboard-paste-fields.md'
  '01-english/dashboard-paste-fields.en.md'
  '02-chinese/dashboard-paste-fields.zh.md'
  '03-assets/store-icon-128.png'
  '03-assets/screenshots/'
  '04-privacy-site/index.html'
  '05-package/<扩展名>-v<版本号>.zip'
  '99-working/'
  'README 是否告诉用户优先打开 `00-second-submit/dashboard-paste-fields.md`'
)

for stale in "${stale_required_patterns[@]}"; do
  if grep -Fq "$stale" "$skill_file"; then
    echo "Stale numbered-output contract remains: $stale" >&2
    exit 1
  fi
done

echo "chrome-store-submission skill contract OK"
