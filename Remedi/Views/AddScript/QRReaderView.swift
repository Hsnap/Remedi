import SwiftUI
import AVFoundation

// MARK: - QR Scanner View (UIViewRepresentable)
struct QRScannerView: UIViewRepresentable {
    let onScanned: (String) -> Void

    func makeUIView(context: Context) -> ScannerUIView {
        let view = ScannerUIView()
        view.onScanned = onScanned
        return view
    }

    func updateUIView(_ uiView: ScannerUIView, context: Context) {}
}

// MARK: - Underlying UIView with AVFoundation
class ScannerUIView: UIView, AVCaptureMetadataOutputObjectsDelegate {
    var onScanned: ((String) -> Void)?

    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    /// Set after the first code is read, so one QR code can't be handled twice
    private var hasScanned = false

    // This also runs when the scanner is removed (superview is nil then),
    // so only start the camera when shown, and stop it when removed.
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        if superview == nil {
            captureSession?.stopRunning()
        } else if captureSession == nil {
            setupSession()
        }
    }

    private func setupSession() {
        let session = AVCaptureSession()

        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else { return }

        session.addInput(input)

        let output = AVCaptureMetadataOutput()
        guard session.canAddOutput(output) else { return }
        session.addOutput(output)

        output.setMetadataObjectsDelegate(self, queue: .main)
        let desired: [AVMetadataObject.ObjectType] = [
            .qr, .ean8, .ean13, .upce,
            .code39, .code39Mod43, .code93, .code128,
            .pdf417, .aztec, .dataMatrix,
            .itf14, .interleaved2of5
        ]
        output.metadataObjectTypes = desired.filter { output.availableMetadataObjectTypes.contains($0) }

        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        preview.frame = bounds
        layer.addSublayer(preview)

        self.previewLayer = preview
        self.captureSession = session

        DispatchQueue.global(qos: .userInitiated).async {
            session.startRunning()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = bounds
    }

    // MARK: - AVCaptureMetadataOutputObjectsDelegate
    func metadataOutput(_ output: AVCaptureMetadataOutput,
                        didOutput metadataObjects: [AVMetadataObject],
                        from connection: AVCaptureConnection) {
        // The camera can report the same code again before it stops, so only act on the first
        guard !hasScanned,
              let object = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              let value = object.stringValue else { return }

        hasScanned = true
        captureSession?.stopRunning()
        onScanned?(value)
    }
}

// MARK: - Camera Access Denied
/// Shown instead of the camera when the person has said no to camera access.
/// iOS only asks once, so after a "no" the only way to turn it on is in Settings.
/// Used by the Enter Token page.
struct CameraAccessDeniedView: View {
    /// Closes the message. Leave it out to hide the "Not now" button.
    var onClose: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.slash.fill")
                .font(.system(size: 50))
                .foregroundStyle(Color("TextSupporting"))
            Text("Camera Access Required")
                .font(.title3.bold())
            Text("Remedi needs your camera to scan your eScript's QR code. To turn it on, tap Open Settings, then turn on Camera.")
                .multilineTextAlignment(.center)
                .foregroundStyle(Color("TextSupporting"))
            // Opens Remedi's own page in the Settings app
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
            if let onClose {
                Button("Not now", action: onClose)
                    .buttonStyle(.bordered)
            }
        }
        .tint(Color.remediCrimson)
        .padding()
    }
}

// MARK: - Viewfinder Overlay
struct ViewfinderOverlay: View {
    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height) * 0.65
            ZStack {
                // Dimmed background
                Color.black.opacity(0.5)
                    .mask(
                        Rectangle()
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .frame(width: size, height: size)
                                    .blendMode(.destinationOut)
                            )
                    )

                // Corner brackets
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.white, lineWidth: 3)
                    .frame(width: size, height: size)
            }

            VStack {
                Spacer()
                Text("Align QR code or barcode within the frame")
                    .font(.footnote)
                    .foregroundStyle(.white)
                    .padding(.bottom, 40)
            }
            .frame(maxWidth: .infinity)
        }
        .ignoresSafeArea()
    }
}
