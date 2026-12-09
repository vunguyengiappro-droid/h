import ReplayKit
import CoreImage
import ImageIO

class SampleHandler: RPBroadcastSampleHandler {
    private var session: URLSession?
    private var task: URLSessionWebSocketTask?
    private let ciContext = CIContext()
    private var lastSent = Date.distantPast
    private var busy = false
    private var stopped = false
    private let maxWidth: CGFloat = 720
    private let minInterval: TimeInterval = 0.12   // ~8 khung hình/giây

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {
        stopped = false
        connect()
    }

    override func broadcastFinished() {
        stopped = true
        task?.cancel(with: .goingAway, reason: nil)
    }

    private func connect() {
        guard !stopped,
              let url = URL(string: "\(Config.serverURL)/ws?role=host&room=\(Config.room)") else { return }
        session = URLSession(configuration: .default)
        task = session?.webSocketTask(with: url)
        task?.resume()
        listen(task)
    }

    private func listen(_ t: URLSessionWebSocketTask?) {
        t?.receive { [weak self] result in
            guard let self = self, !self.stopped else { return }
            switch result {
            case .failure:
                self.busy = false
                DispatchQueue.global().asyncAfter(deadline: .now() + 2) { self.connect() }
            case .success:
                self.listen(t)
            }
        }
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video, !busy, !stopped else { return }
        let now = Date()
        guard now.timeIntervalSince(lastSent) >= minInterval else { return }
        guard let pixel = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        var image = CIImage(cvPixelBuffer: pixel)
        if let raw = CMGetAttachment(sampleBuffer, key: RPVideoSampleOrientationKey as CFString, attachmentModeOut: nil) as? NSNumber,
           let o = CGImagePropertyOrientation(rawValue: raw.uint32Value) {
            image = image.oriented(o)
        }
        let scale = min(1, maxWidth / image.extent.width)
        if scale < 1 { image = image.transformed(by: CGAffineTransform(scaleX: scale, y: scale)) }

        let opts = [kCGImageDestinationLossyCompressionQuality as CIImageRepresentationOption: 0.5]
        guard let jpeg = ciContext.jpegRepresentation(of: image,
                                                      colorSpace: CGColorSpaceCreateDeviceRGB(),
                                                      options: opts) else { return }
        busy = true
        lastSent = now
        task?.send(.data(jpeg)) { [weak self] _ in self?.busy = false }
    }
}
