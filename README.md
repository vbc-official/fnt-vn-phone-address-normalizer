# Chuẩn hóa số điện thoại (+84/09x) và bóc tách địa chỉ giao hàng Việt Nam

> **Nhóm chuyên môn:** Tích hợp Web/App & Fintech Việt Nam | **Kho độc lập:** `vbc-official/fnt-vn-phone-address-normalizer` | **Giấy phép:** MIT

Xây dựng bộ chuẩn hóa số điện thoại Việt Nam (E.164 +84, nội địa 0x, nhận diện đầu số nhà mạng mới) và bộ phân tích (parser) bóc tách địa chỉ giao hàng tự do thành cấu trúc số nhà, đường, phường/xã, tỉnh/thành.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Chuẩn hóa số điện thoại (+84/09x) và bóc tách địa chỉ giao hàng Việt Nam** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Hệ thống nhận dữ liệu khách hàng từ nhiều nguồn (Facebook Lead, Excel nhập tay, Landing Page, Sàn TMĐT) có định dạng số điện thoại và địa chỉ lộn xộn.
- Cần chống trùng lặp khách hàng dựa trên số điện thoại chuẩn hóa (ví dụ '0912.345.678', '+84 912 345 678' và '84912345678' là cùng 1 người).
- Cần tự động bóc tách chuỗi địa chỉ một dòng để đẩy sang API tính phí vận chuyển GHN/GHTK.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `fnt-vn-phone-address-normalizer` để thực hiện: Chuẩn hóa số điện thoại (+84/09x) và bóc tách địa chỉ giao hàng Việt Nam."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Chuẩn hóa số điện thoại (+84/09x) và bóc tách địa chỉ giao hàng Việt Nam."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Chuẩn hóa số điện thoại (+84/09x) và bóc tách địa chỉ giao hàng Việt Nam."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Quy hoạch kho số viễn thông Việt Nam (Thông tư 22/2014/TT-BTTTT và lộ trình chuyển đổi thuê bao 11 số về 10 số của Bộ TT&TT).
- Các đầu số di động hợp lệ hiện hành tại Việt Nam: Viettel (03x, 086, 096-098), Vinaphone (081-085, 088, 091, 094), MobiFone (070, 076-079, 089, 090, 093), Vietnamobile (056, 058, 092), Gmobile/Wintel/Reddi (055, 059, 099, 087).
- Chuẩn định dạng số điện thoại quốc tế ITU-T E.164 (+84xxxxxxxxx).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Chuỗi số điện thoại thô** | Dữ liệu người dùng nhập có thể chứa dấu chấm, gạch ngang, khoảng trắng, mã quốc gia +84, 84 hoặc 0084. |
| **Chuỗi địa chỉ tự do** | Địa chỉ viết liền 1 dòng có thể chứa viết tắt (HCM, HN, P., Q., X., Đ., KP., Tổ). |
| **Từ điển địa giới chuẩn** | Danh mục Tỉnh/Thành và Xã/Phường chuẩn (kèm bảng ánh xạ tên cũ nếu cần bóc tách địa chỉ lịch sử). |
| **Định dạng đầu ra mong muốn** | E.164 (+84912345678), ZNS (84912345678) hoặc nội địa (0912345678). |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Chuỗi số điện thoại thô": "<Dữ liệu người dùng nhập có thể chứa dấu chấm, gạ>",
  "Chuỗi địa chỉ tự do": "<Địa chỉ viết liền 1 dòng có thể chứa viết tắt (H>",
  "Từ điển địa giới chuẩn": "<Danh mục Tỉnh/Thành và Xã/Phường chuẩn (kèm bảng>",
  "Định dạng đầu ra mong muốn": "<E.164 (+84912345678), ZNS (84912345678) hoặc nội>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Làm sạch và chuẩn hóa số điện thoại Việt Nam
  - Loại bỏ toàn bộ ký tự không phải số và dấu '+' ở đầu; xử lý tiền tố '0084', '+84', '84' (nếu theo sau là 9 chữ số hợp lệ) để đưa về dạng chuẩn 10 số bắt đầu bằng '0'.
  - Xác minh đầu số thuộc danh sách đầu số di động/cố định hợp lệ tại Việt Nam; từ chối các chuỗi sai độ dài hoặc toàn số lặp.

### Bước 2: Chuyển đổi sang các định dạng tích hợp (E.164 / ZNS / Local)
  - Tạo hàm tiện ích xuất ra 3 định dạng chuẩn từ cùng 1 số điện thoại: local ('0912345678'), zns ('84912345678') và e164 ('+84912345678').
  - Lưu cột `phone_normalized` (unique index) trong DB ở dạng E.164 hoặc 84xxx để chống trùng tài khoản.

### Bước 3: Tiền xử lý chuỗi địa chỉ tự do (Address Pre-processing)
  - Chuẩn hóa các từ viết tắt phổ biến: 'TP.HCM' / 'SG' -> 'Thanh pho Ho Chi Minh', 'HN' -> 'Ha Noi', 'P.' -> 'Phuong', 'X.' -> 'Xa', 'TT.' -> 'Thi tran'.
  - Tách chuỗi theo dấu phẩy hoặc từ khóa phân cấp từ phải sang trái (Tỉnh/TP -> Xã/Phường -> Đường/Số nhà).

### Bước 4: Khớp mờ (Fuzzy Matching) với danh mục địa giới chuẩn
  - So khớp tên Tỉnh/TP trước để thu hẹp không gian tìm kiếm, sau đó mới so khớp tên Xã/Phường thuộc Tỉnh đó bằng tên không dấu.
  - Tính điểm tin cậy (confidence score) của kết quả bóc tách; phần còn lại phía trước gán vào street_address.

### Bước 5: Xử lý ngoại lệ và xác nhận lại với người dùng
  - Nếu confidence score thấp hơn ngưỡng cho phép hoặc trùng tên Xã ở nhiều nơi, đánh dấu cần xác nhận thủ công thay vì tự động gán sai.
  - Hiển thị gợi ý địa chỉ đã chuẩn hóa trên UI để người dùng bấm xác nhận 1 chạm.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Regex nhận diện số di động Việt Nam chuẩn 10 số: /^(0)(3[2-9]|5[25689]|7[06-9]|8[1-9]|9[0-9])\d{7}$/.
- Quy tắc đổi tiền tố: nếu bắt đầu bằng '84' và tổng độ dài === 11 (hoặc '+84' tổng 12), đổi '84'/' +84' thành '0' trước khi kiểm tra Regex di động.
- Chiến lược parse địa chỉ: luôn parse từ cấp lớn nhất (Tỉnh/TP) ở cuối chuỗi ngược vào trong để giảm thiểu nhầm lẫn trùng tên đường/xã.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Cắt nhầm số điện thoại '84...' khi người dùng thực chất nhập số bàn hoặc nhập thiếu số.
- [!] Không cập nhật các đầu số mới (055, 087...) khiến khách hàng dùng mạng mới không thể đăng ký tài khoản.
- [!] Bóc tách địa chỉ từ trái sang phải làm nhầm tên đường mang tên tỉnh/phường (ví dụ '123 Đường Điện Biên Phủ, Phường ...' bị nhận nhầm là Tỉnh Điện Biên).

### Checklist đầu ra bắt buộc
- [ ] Thư viện/Module normalizePhoneVN hỗ trợ validate, detect nhà mạng và format (local/E.164/ZNS).
- [ ] Module parseAddressVN bóc tách chuỗi địa chỉ tự do kèm confidence score.
- [ ] Bộ unit test với 30+ case số điện thoại dị dạng và địa chỉ viết tắt thực tế tại Việt Nam.
- [ ] Migration chuẩn hóa và đánh unique index trên cột phone_normalized.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/fnt-vn-phone-address-normalizer.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\fnt-vn-phone-address-normalizer` (Windows) hoặc `~/.gemini/config/plugins/fnt-vn-phone-address-normalizer` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/fnt-vn-phone-address-normalizer/` vào `.agents/skills/fnt-vn-phone-address-normalizer` hoặc `.claude/skills/fnt-vn-phone-address-normalizer`.

### Cấu trúc tệp trong Repository
```text
fnt-vn-phone-address-normalizer/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/fnt-vn-phone-address-normalizer/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
