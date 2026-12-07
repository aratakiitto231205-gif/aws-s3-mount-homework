# Mount AWS S3 về máy cá nhân (Windows)

**Họ tên:** Phạm Việt Huy | **MSSV:** 23001612
**Môi trường AWS:** AWS Academy Cloud Foundations, Sandbox (region `us-east-1`)

## Đề bài

Mount một storage của AWS về máy cá nhân để khi thả file vào thư mục mount thì file được upload lên AWS.

```
Before:  aws_folder: <empty>        local_folder: <empty>
After:   local_folder: abc.txt  ->  aws_folder: abc.txt
```

## 1. Storage nào mount được? S3 được không?

Amazon S3 là **object storage**: dữ liệu được truy cập qua API HTTP chứ không phải qua hệ thống tệp, nên hệ điều hành không mount S3 trực tiếp được. Muốn mount thì phải dùng phần mềm trung gian, giả lập S3 thành một hệ thống tệp (FUSE).

| Lựa chọn | Mount về Windows cá nhân? | Ghi chú |
|---|---|---|
| **S3 + rclone + WinFsp** | **Được** | Miễn phí, mã nguồn mở. **Cách dùng trong bài này.** |
| S3 + Mountpoint for Amazon S3 / s3fs-fuse | Không | Chỉ chạy trên Linux/macOS |
| Amazon EFS (NFS) | Khó | Chỉ mount được từ bên trong VPC (EC2); từ máy nhà phải có VPN hoặc Direct Connect |
| Amazon FSx for Windows (SMB) | Khó, tốn phí | Cũng nằm trong VPC, chi phí cao |
| AWS Storage Gateway (File Gateway) | Được nhưng phức tạp | Phải dựng máy ảo gateway, có tính phí |

**Kết luận:** S3 mount được, nhưng chỉ gián tiếp, qua **rclone + WinFsp**. rclone đọc và ghi bucket qua API của S3. WinFsp tạo ra một thư mục ảo trên Windows. File thả vào thư mục này sẽ được rclone upload lên S3.

## 2. Các bước thực hiện

1. Vào AWS Academy → **Sandbox Environment** → **Start Lab**.
2. Vào S3 → **Create bucket**, đặt tên `aws-folder-185281`, giữ mặc định *Block all public access*. Tên bucket S3 không cho dùng dấu `_`, nên mình tạo tiếp **thư mục `aws_folder`** bên trong bucket (**Create folder**). Thư mục này chính là `aws_folder` của đề.

   ![](images/01_tao_aws_folder.png)
3. Cài WinFsp và rclone:
   ```powershell
   winget install WinFsp.WinFsp
   winget install Rclone.Rclone
   ```
4. Lấy khóa tạm thời của lab (*Details → Show → AWS CLI*), lưu vào `%USERPROFILE%\.aws\credentials`. **File này không được đưa lên repo.**
5. Tạo cấu hình rclone `%APPDATA%\rclone\rclone.conf`, xem file [`config/rclone.conf`](config/rclone.conf). File cấu hình không chứa khóa: rclone tự đọc khóa từ file credentials ở bước 4 (`env_auth = true`).
6. Mount thư mục `aws_folder` trên S3 thành thư mục `local_folder` trên Desktop (xem file [`mount.ps1`](mount.ps1)):
   ```powershell
   rclone mount aws:aws-folder-185281/aws_folder "$env:USERPROFILE\Desktop\local_folder" --vfs-cache-mode writes
   ```
   Ảnh dưới là cửa sổ chạy [`mount_demo.ps1`](mount_demo.ps1): kiểm tra công cụ đã cài, cấu hình rclone (không chứa khóa), kết nối S3, rồi mount. Dòng `ERROR : symlinks not supported` chỉ là cảnh báo mặc định của rclone trên Windows, không ảnh hưởng gì.

   ![](images/02_cai_dat_cau_hinh_mount.png)
7. Copy [`abc.txt`](abc.txt) vào `local_folder`. Sau vài giây, file xuất hiện trong `aws_folder` trên S3.

## 3. Kết quả

### Before

| local_folder (trống) | aws_folder trên S3 (trống) |
|---|---|
| ![](images/03_truoc_local_folder.png) | ![](images/04_truoc_s3_aws_folder_trong.png) |

### After

| Copy `abc.txt` vào local_folder | `abc.txt` đã có trong aws_folder trên S3 |
|---|---|
| ![](images/05_sau_local_folder.png) | ![](images/06_sau_s3_aws_folder_co_abc.png) |

## 4. Nhận xét

- Đồng bộ `local_folder` → `aws_folder` hoạt động: thả file vào thư mục trên máy thì sau vài giây file được upload lên S3.
- Thư mục mount chỉ tồn tại khi tiến trình rclone đang chạy. Tắt rclone thì thư mục biến mất, nhưng dữ liệu vẫn còn trên S3.
- AWS Academy Sandbox dùng khóa tạm thời. Hết phiên lab (3 giờ) thì khóa hết hạn và tài nguyên bị xóa.
