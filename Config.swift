import Foundation

// SỬA 2 DÒNG NÀY trước khi build.
enum Config {
    // Địa chỉ máy chủ sau khi deploy (dùng wss:// nếu là https)
    static let serverURL = "wss://TEN-APP-CUA-BAN.onrender.com"
    // Mã phòng: người xem nhập đúng mã này trên web
    static let room = "phong1"
}
