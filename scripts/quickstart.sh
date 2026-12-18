#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="415"
SKILL_SLUG="fnt-vn-phone-address-normalizer"
REPO_URL="https://github.com/vbc-official/fnt-vn-phone-address-normalizer.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Chuỗi số điện thoại thô" "Dữ liệu người dùng nhập có thể chứa dấu chấm, gạch ngang, khoảng trắng, mã quốc gia +84, 84 hoặc 0084."
  printf '  - %s: %s\n' "Chuỗi địa chỉ tự do" "Địa chỉ viết liền 1 dòng có thể chứa viết tắt (HCM, HN, P., Q., X., Đ., KP., Tổ)."
  printf '  - %s: %s\n' "Từ điển địa giới chuẩn" "Danh mục Tỉnh/Thành và Xã/Phường chuẩn (kèm bảng ánh xạ tên cũ nếu cần bóc tách địa chỉ lịch sử)."
  printf '  - %s: %s\n' "Định dạng đầu ra mong muốn" "E.164 (+84912345678), ZNS (84912345678) hoặc nội địa (0912345678)."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Thư viện/Module normalizePhoneVN hỗ trợ validate, detect nhà mạng và format (local/E.164/ZNS)."
  printf '%s\n' "2. [ ] Module parseAddressVN bóc tách chuỗi địa chỉ tự do kèm confidence score."
  printf '%s\n' "3. [ ] Bộ unit test với 30+ case số điện thoại dị dạng và địa chỉ viết tắt thực tế tại Việt Nam."
  printf '%s\n' "4. [ ] Migration chuẩn hóa và đánh unique index trên cột phone_normalized."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
