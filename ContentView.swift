import SwiftUI
import ReplayKit

struct BroadcastPicker: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let v = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        v.showsMicrophoneButton = false
        // Lấy đúng bundle id của extension đã nhúng (đúng cả khi bị ký lại)
        if let dir = Bundle.main.builtInPlugInsURL,
           let urls = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil),
           let ext = urls.first(where: { $0.pathExtension == "appex" }),
           let id = Bundle(url: ext)?.bundleIdentifier {
            v.preferredExtension = id
        }
        return v
    }
    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}

struct ContentView: View {
    @State private var picker: RPSystemBroadcastPickerView?

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "rectangle.on.rectangle")
                .font(.system(size: 56))
            Text("Chia sẻ màn hình lên web")
                .font(.title2.bold())
            VStack(spacing: 6) {
                Text("Mã phòng").font(.caption).foregroundColor(.secondary)
                Text(Config.room).font(.system(size: 32, weight: .bold, design: .monospaced))
            }
            Text("Mở trên máy tính/trình duyệt:\n\(webLink)")
                .multilineTextAlignment(.center)
                .font(.footnote)
                .textSelection(.enabled)

            ZStack {
                Text("Bắt đầu phát")
                    .font(.headline).foregroundColor(.white)
                    .frame(maxWidth: .infinity).padding()
                    .background(Color.blue).cornerRadius(14)
                    .allowsHitTesting(false)
                BroadcastPicker().opacity(0.02)
                    .frame(maxWidth: .infinity, maxHeight: 54)
            }
            .padding(.horizontal, 32)

            Text("Bấm nút, chọn \"Chia sẻ màn hình\" rồi Bắt đầu phát sóng. Sau đó bạn có thể thoát ra dùng app khác, màn hình vẫn được chia sẻ. Dừng bằng thanh đỏ/viên thuốc đỏ phía trên màn hình.")
                .font(.caption).foregroundColor(.secondary)
                .multilineTextAlignment(.center).padding(.horizontal, 24)
            Spacer()
        }
    }

    var webLink: String {
        Config.serverURL
            .replacingOccurrences(of: "wss://", with: "https://")
            .replacingOccurrences(of: "ws://", with: "http://") + "/#" + Config.room
    }
}
