# Mount thu muc aws_folder trong S3 bucket thanh thu muc local_folder tren Desktop.
# Yeu cau: da cai WinFsp + rclone, da co %USERPROFILE%\.aws\credentials va %APPDATA%\rclone\rclone.conf
$bucket = "aws-folder-185281"
$mountPoint = "$env:USERPROFILE\Desktop\local_folder"

rclone mount "aws:$bucket/aws_folder" "$mountPoint" --vfs-cache-mode writes
# Thao mount: Ctrl+C trong cua so nay (hoac: Stop-Process -Name rclone)
