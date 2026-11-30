# Đặt / đổi mật khẩu quản trị cho trang BDĐK, rồi đẩy lên GitHub.
# Mật khẩu không được lưu; trang chỉ giữ mã băm SHA-256.
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot
$a = Read-Host "Nhap mat khau quan tri moi" -AsSecureString
$b = Read-Host "Nhap lai mat khau" -AsSecureString
$pa = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($a))
$pb = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($b))
if ($pa -ne $pb) { Write-Host "Hai lan nhap khong khop. Chay lai." -ForegroundColor Red; exit 1 }
if ($pa.Length -lt 8) { Write-Host "Mat khau can it nhat 8 ky tu." -ForegroundColor Red; exit 1 }
$sha = [Security.Cryptography.SHA256]::Create()
$hash = -join ($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes("bddk-tb-dh|" + $pa)) | ForEach-Object { $_.ToString("x2") })
$pa = $null; $pb = $null
$f = Join-Path $PSScriptRoot "index.html"
$t = [IO.File]::ReadAllText($f, [Text.Encoding]::UTF8)
$t2 = [regex]::Replace($t, 'const ADMIN_HASH="[0-9a-f]*";', "const ADMIN_HASH=`"$hash`";")
if ($t2 -eq $t) { Write-Host "Khong tim thay dong ADMIN_HASH trong index.html." -ForegroundColor Red; exit 1 }
[IO.File]::WriteAllText($f, $t2, (New-Object Text.UTF8Encoding $false))
Write-Host "Da cap nhat mat khau trong index.html." -ForegroundColor Green
$push = Read-Host "Day len GitHub ngay? (y/n)"
if ($push -eq "y") {
  git add index.html
  git -c user.name="BDDK Dashboard" -c user.email="bddk@localhost" commit -q -m "Doi mat khau quan tri"
  git push
  Write-Host "Xong. Khoang 1-2 phut sau link se cap nhat." -ForegroundColor Green
}
