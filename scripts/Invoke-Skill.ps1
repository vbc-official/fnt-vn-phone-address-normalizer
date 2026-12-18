<#
.SYNOPSIS
PowerShell runner for standalone skill repository fnt-vn-phone-address-normalizer.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/fnt-vn-phone-address-normalizer'
)

$ErrorActionPreference = 'Stop'
$SkillId = '415'
$SkillSlug = 'fnt-vn-phone-address-normalizer'
$RepoUrl = 'https://github.com/vbc-official/fnt-vn-phone-address-normalizer.git'

$RequiredInputs = @(
    @{ Field = 'Chuỗi số điện thoại thô'; Detail = 'Dữ liệu người dùng nhập có thể chứa dấu chấm, gạch ngang, khoảng trắng, mã quốc gia +84, 84 hoặc 0084.' },
    @{ Field = 'Chuỗi địa chỉ tự do'; Detail = 'Địa chỉ viết liền 1 dòng có thể chứa viết tắt (HCM, HN, P., Q., X., Đ., KP., Tổ).' },
    @{ Field = 'Từ điển địa giới chuẩn'; Detail = 'Danh mục Tỉnh/Thành và Xã/Phường chuẩn (kèm bảng ánh xạ tên cũ nếu cần bóc tách địa chỉ lịch sử).' },
    @{ Field = 'Định dạng đầu ra mong muốn'; Detail = 'E.164 (+84912345678), ZNS (84912345678) hoặc nội địa (0912345678).' }
)
$Checklist = @(
    'Thư viện/Module normalizePhoneVN hỗ trợ validate, detect nhà mạng và format (local/E.164/ZNS).',
    'Module parseAddressVN bóc tách chuỗi địa chỉ tự do kèm confidence score.',
    'Bộ unit test với 30+ case số điện thoại dị dạng và địa chỉ viết tắt thực tế tại Việt Nam.',
    'Migration chuẩn hóa và đánh unique index trên cột phone_normalized.'
)

$WorkflowSteps = @(
    @{ Step = 'Làm sạch và chuẩn hóa số điện thoại Việt Nam'; Actions = @('Loại bỏ toàn bộ ký tự không phải số và dấu ''+'' ở đầu; xử lý tiền tố ''0084'', ''+84'', ''84'' (nếu theo sau là 9 chữ số hợp lệ) để đưa về dạng chuẩn 10 số bắt đầu bằng ''0''.', 'Xác minh đầu số thuộc danh sách đầu số di động/cố định hợp lệ tại Việt Nam; từ chối các chuỗi sai độ dài hoặc toàn số lặp.') },
    @{ Step = 'Chuyển đổi sang các định dạng tích hợp (E.164 / ZNS / Local)'; Actions = @('Tạo hàm tiện ích xuất ra 3 định dạng chuẩn từ cùng 1 số điện thoại: local (''0912345678''), zns (''84912345678'') và e164 (''+84912345678'').', 'Lưu cột `phone_normalized` (unique index) trong DB ở dạng E.164 hoặc 84xxx để chống trùng tài khoản.') },
    @{ Step = 'Tiền xử lý chuỗi địa chỉ tự do (Address Pre-processing)'; Actions = @('Chuẩn hóa các từ viết tắt phổ biến: ''TP.HCM'' / ''SG'' -> ''Thanh pho Ho Chi Minh'', ''HN'' -> ''Ha Noi'', ''P.'' -> ''Phuong'', ''X.'' -> ''Xa'', ''TT.'' -> ''Thi tran''.', 'Tách chuỗi theo dấu phẩy hoặc từ khóa phân cấp từ phải sang trái (Tỉnh/TP -> Xã/Phường -> Đường/Số nhà).') },
    @{ Step = 'Khớp mờ (Fuzzy Matching) với danh mục địa giới chuẩn'; Actions = @('So khớp tên Tỉnh/TP trước để thu hẹp không gian tìm kiếm, sau đó mới so khớp tên Xã/Phường thuộc Tỉnh đó bằng tên không dấu.', 'Tính điểm tin cậy (confidence score) của kết quả bóc tách; phần còn lại phía trước gán vào street_address.') },
    @{ Step = 'Xử lý ngoại lệ và xác nhận lại với người dùng'; Actions = @('Nếu confidence score thấp hơn ngưỡng cho phép hoặc trùng tên Xã ở nhiều nơi, đánh dấu cần xác nhận thủ công thay vì tự động gán sai.', 'Hiển thị gợi ý địa chỉ đã chuẩn hóa trên UI để người dùng bấm xác nhận 1 chạm.') }
)
$Rules = @(
    'Regex nhận diện số di động Việt Nam chuẩn 10 số: /^(0)(3[2-9]|5[25689]|7[06-9]|8[1-9]|9[0-9])\d{7}$/.',
    'Quy tắc đổi tiền tố: nếu bắt đầu bằng ''84'' và tổng độ dài === 11 (hoặc ''+84'' tổng 12), đổi ''84''/'' +84'' thành ''0'' trước khi kiểm tra Regex di động.',
    'Chiến lược parse địa chỉ: luôn parse từ cấp lớn nhất (Tỉnh/TP) ở cuối chuỗi ngược vào trong để giảm thiểu nhầm lẫn trùng tên đường/xã.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Chuẩn hóa số điện thoại (+84/09x) và bóc tách địa chỉ giao hàng Việt Nam'
            Category = 'Tích hợp Web/App & Fintech Việt Nam'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
