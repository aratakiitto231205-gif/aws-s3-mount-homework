# Kiem tra cai dat + cau hinh, roi mount S3 aws_folder thanh local_folder.
$Host.UI.RawUI.WindowTitle = "rclone-mount-s3"
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
$bucket = "aws-folder-185281"
$mountPoint = "$env:USERPROFILE\Desktop\local_folder"

Write-Host "=== 1. Cong cu da cai ===" -ForegroundColor Cyan
rclone version | Select-Object -First 1
"WinFsp: " + (Test-Path "C:\Program Files (x86)\WinFsp\bin\winfsp-x64.dll")

Write-Host "`n=== 2. Cau hinh rclone (khong chua khoa) ===" -ForegroundColor Cyan
Get-Content "$env:APPDATA\rclone\rclone.conf"

Write-Host "`n=== 3. Kiem tra ket noi S3 ===" -ForegroundColor Cyan
Write-Host "> rclone lsd aws:"
rclone lsd aws:
Write-Host "> rclone lsd aws:$bucket"
rclone lsd "aws:$bucket"

Write-Host "`n=== 4. Mount aws:$bucket/aws_folder -> local_folder ===" -ForegroundColor Cyan
Write-Host "> rclone mount aws:$bucket/aws_folder `"$mountPoint`" --vfs-cache-mode writes"
rclone mount "aws:$bucket/aws_folder" "$mountPoint" --vfs-cache-mode writes
