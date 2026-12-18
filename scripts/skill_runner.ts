import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
  "id": "415",
  "slug": "fnt-vn-phone-address-normalizer",
  "title": "Chuẩn hóa số điện thoại (+84/09x) và bóc tách địa chỉ giao hàng Việt Nam",
  "description": "Xây dựng bộ chuẩn hóa số điện thoại Việt Nam (E.164 +84, nội địa 0x, nhận diện đầu số nhà mạng mới) và bộ phân tích (parser) bóc tách địa chỉ giao hàng tự do thành cấu trúc số nhà, đường, phường/xã, tỉnh/thành.",
  "category": "Tích hợp Web/App & Fintech Việt Nam",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Chuỗi số điện thoại thô",
      "detail": "Dữ liệu người dùng nhập có thể chứa dấu chấm, gạch ngang, khoảng trắng, mã quốc gia +84, 84 hoặc 0084."
    },
    {
      "field": "Chuỗi địa chỉ tự do",
      "detail": "Địa chỉ viết liền 1 dòng có thể chứa viết tắt (HCM, HN, P., Q., X., Đ., KP., Tổ)."
    },
    {
      "field": "Từ điển địa giới chuẩn",
      "detail": "Danh mục Tỉnh/Thành và Xã/Phường chuẩn (kèm bảng ánh xạ tên cũ nếu cần bóc tách địa chỉ lịch sử)."
    },
    {
      "field": "Định dạng đầu ra mong muốn",
      "detail": "E.164 (+84912345678), ZNS (84912345678) hoặc nội địa (0912345678)."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Làm sạch và chuẩn hóa số điện thoại Việt Nam",
      "actions": [
        "Loại bỏ toàn bộ ký tự không phải số và dấu '+' ở đầu; xử lý tiền tố '0084', '+84', '84' (nếu theo sau là 9 chữ số hợp lệ) để đưa về dạng chuẩn 10 số bắt đầu bằng '0'.",
        "Xác minh đầu số thuộc danh sách đầu số di động/cố định hợp lệ tại Việt Nam; từ chối các chuỗi sai độ dài hoặc toàn số lặp."
      ]
    },
    {
      "stepTitle": "Chuyển đổi sang các định dạng tích hợp (E.164 / ZNS / Local)",
      "actions": [
        "Tạo hàm tiện ích xuất ra 3 định dạng chuẩn từ cùng 1 số điện thoại: local ('0912345678'), zns ('84912345678') và e164 ('+84912345678').",
        "Lưu cột `phone_normalized` (unique index) trong DB ở dạng E.164 hoặc 84xxx để chống trùng tài khoản."
      ]
    },
    {
      "stepTitle": "Tiền xử lý chuỗi địa chỉ tự do (Address Pre-processing)",
      "actions": [
        "Chuẩn hóa các từ viết tắt phổ biến: 'TP.HCM' / 'SG' -> 'Thanh pho Ho Chi Minh', 'HN' -> 'Ha Noi', 'P.' -> 'Phuong', 'X.' -> 'Xa', 'TT.' -> 'Thi tran'.",
        "Tách chuỗi theo dấu phẩy hoặc từ khóa phân cấp từ phải sang trái (Tỉnh/TP -> Xã/Phường -> Đường/Số nhà)."
      ]
    },
    {
      "stepTitle": "Khớp mờ (Fuzzy Matching) với danh mục địa giới chuẩn",
      "actions": [
        "So khớp tên Tỉnh/TP trước để thu hẹp không gian tìm kiếm, sau đó mới so khớp tên Xã/Phường thuộc Tỉnh đó bằng tên không dấu.",
        "Tính điểm tin cậy (confidence score) của kết quả bóc tách; phần còn lại phía trước gán vào street_address."
      ]
    },
    {
      "stepTitle": "Xử lý ngoại lệ và xác nhận lại với người dùng",
      "actions": [
        "Nếu confidence score thấp hơn ngưỡng cho phép hoặc trùng tên Xã ở nhiều nơi, đánh dấu cần xác nhận thủ công thay vì tự động gán sai.",
        "Hiển thị gợi ý địa chỉ đã chuẩn hóa trên UI để người dùng bấm xác nhận 1 chạm."
      ]
    }
  ],
  "rules": [
    "Regex nhận diện số di động Việt Nam chuẩn 10 số: /^(0)(3[2-9]|5[25689]|7[06-9]|8[1-9]|9[0-9])\\d{7}$/.",
    "Quy tắc đổi tiền tố: nếu bắt đầu bằng '84' và tổng độ dài === 11 (hoặc '+84' tổng 12), đổi '84'/' +84' thành '0' trước khi kiểm tra Regex di động.",
    "Chiến lược parse địa chỉ: luôn parse từ cấp lớn nhất (Tỉnh/TP) ở cuối chuỗi ngược vào trong để giảm thiểu nhầm lẫn trùng tên đường/xã."
  ],
  "pitfalls": [
    "Cắt nhầm số điện thoại '84...' khi người dùng thực chất nhập số bàn hoặc nhập thiếu số.",
    "Không cập nhật các đầu số mới (055, 087...) khiến khách hàng dùng mạng mới không thể đăng ký tài khoản.",
    "Bóc tách địa chỉ từ trái sang phải làm nhầm tên đường mang tên tỉnh/phường (ví dụ '123 Đường Điện Biên Phủ, Phường ...' bị nhận nhầm là Tỉnh Điện Biên)."
  ],
  "checklist": [
    "Thư viện/Module normalizePhoneVN hỗ trợ validate, detect nhà mạng và format (local/E.164/ZNS).",
    "Module parseAddressVN bóc tách chuỗi địa chỉ tự do kèm confidence score.",
    "Bộ unit test với 30+ case số điện thoại dị dạng và địa chỉ viết tắt thực tế tại Việt Nam.",
    "Migration chuẩn hóa và đánh unique index trên cột phone_normalized."
  ]
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
