# Chia sẻ màn hình iPhone lên web (không cần Mac)

## Bước 1 — Chạy máy chủ (miễn phí)
1. Tạo tài khoản GitHub, tạo repo mới, tải toàn bộ thư mục này lên.
2. Vào render.com > New > Web Service > chọn repo.
   - Root Directory: `server`
   - Build Command: `npm install`
   - Start Command: `npm start`
3. Deploy xong sẽ có địa chỉ dạng `https://ten-app.onrender.com`.

## Bước 2 — Sửa cấu hình
Mở `Shared/Config.swift` trên GitHub, đổi:
- `serverURL` thành `wss://ten-app.onrender.com`
- `room` thành mã phòng bạn muốn
Bấm Commit.

## Bước 3 — Build ra file IPA
Trên GitHub: tab Actions > "Build IPA" > Run workflow. Chờ ~5 phút,
tải file `ScreenShare-ipa` ở mục Artifacts (giải nén ra `ScreenShare.ipa`).

## Bước 4 — Cài lên iPhone
Dùng Sideloadly (hoặc AltStore) trên máy tính Windows, đăng nhập Apple ID,
kéo `ScreenShare.ipa` vào. Vào Cài đặt > Cài đặt chung > VPN & Quản lý thiết bị để tin cậy.
Apple ID miễn phí: app hết hạn sau 7 ngày, cài lại là được.

## Dùng
Mở app > bấm "Bắt đầu phát" > chọn "Chia sẻ màn hình" > Bắt đầu phát sóng.
Trên máy tính mở `https://ten-app.onrender.com/#phong1`.
