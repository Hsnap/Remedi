//
//  RemediEnterTokenPage.swift
//  AFPExperimentLabStudent
//

import SwiftUI
import AVFoundation

/// Page 2: type the token ID, scan its QR code, or open Link ASL (a "Coming soon" page for now).
/// "Where do I find my token?" opens its own help sheet from here.
/// The page scrolls, so the keyboard never pushes the content over the title.
struct RemediEnterTokenPage: View {
    @Binding var tokenText: String
    var onAddScript: () -> Void
    var onScanQR: (String) -> Void

    @State private var showTokenHelp = false
    
    @State private var showQRScanner = false
    /// Whether the person has allowed the camera. Checked again each time Scan QR code is tapped.
    @State private var cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)

    private let crimson = Color.remediCrimson

    var body: some View {
        
        ZStack {

            // Scrolls so the keyboard can't push the content over the title.
            // The minimum height keeps "Where do I find my token?" at the bottom on tall screens.
            GeometryReader { geometry in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Type the token from your SMS or email,\nor scan its QR code.")
                            .font(.body)
                            .foregroundStyle(Color("TextSupporting"))
                            .fixedSize(horizontal: false, vertical: true)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Token ID")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color("TextSupporting"))
                            HStack {
                                TextField("e.g. 2KJ8 4T9P 7XQ1", text: $tokenText)
                                    .textInputAutocapitalization(.characters)
                                    .autocorrectionDisabled()
                                    .font(.title3.weight(.semibold))
                                PasteButton(payloadType: String.self) { strings in
                                    tokenText = strings.first ?? ""
                                }
                                .font(.footnote.weight(.semibold))
                                .labelStyle(.titleOnly)
                                .buttonBorderShape(.capsule)
                                .tint(crimson)
                            }
                            .padding(12)
                            .background(Color("Surface"), in: RoundedRectangle(cornerRadius: 24))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(crimson, lineWidth: 1.5)
                            )

                        }
                        .padding(.top, 8)

                        Button {
                            onAddScript()
                        } label: {
                            Text("Add script")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.capsule)
                        .tint(crimson)
                        .disabled(tokenText.trimmingCharacters(in: .whitespaces).count < 6)

                        HStack(spacing: 12) {
                            Rectangle().fill(.gray.opacity(0.3)).frame(height: 1)
                            Text("or")
                                .font(.subheadline)
                                .foregroundStyle(Color("TextSupporting"))
                            Rectangle().fill(.gray.opacity(0.3)).frame(height: 1)
                        }
                        .padding(.vertical, 4)

                        Button {
                            Task { await openScanner() }
                        } label: {
                            Label("Scan QR code", systemImage: "qrcode.viewfinder")
                                .font(.headline)
                                .foregroundStyle(crimson)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color("Surface"), in: RoundedRectangle(cornerRadius: 16))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(crimson.opacity(0.35), lineWidth: 1.5)
                                )
                        }
                        .buttonStyle(.plain)

                        // Opens the "Coming soon" page (handled by RemediHomeView's navigation)
                        NavigationLink(value: RemediRoute.comingSoon("Link ASL")) {
                            Label("Link ASL", systemImage: "link")
                                .font(.headline)
                                .foregroundStyle(crimson)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color("Surface"), in: RoundedRectangle(cornerRadius: 16))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(crimson.opacity(0.35), lineWidth: 1.5)
                                }
                        }
                        .buttonStyle(.plain)

                        Spacer(minLength: 24)

                        Button { showTokenHelp = true } label: {
                            Text("Where do I find my token?")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(crimson)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                    .frame(minHeight: geometry.size.height, alignment: .top)
                }
                // Dragging the page down closes the keyboard
                .scrollDismissesKeyboard(.interactively)
            }
            .background(RemediBackground())
            .navigationTitle("Enter token ID")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showTokenHelp) {
                RemediTokenHelpSheet()
            }
            // Hide the form from VoiceOver while the scanner or camera message covers it
            .accessibilityHidden(showQRScanner)

            // QR Reader
            if showQRScanner {
                if cameraStatus == .authorized {
                    ZStack {
                        QRScannerView { value in
                            showQRScanner = false
                            onScanQR(value)
                        }
                        ViewfinderOverlay()
                    }
                } else {
                    // Camera access is off (the person said no, or it's blocked, e.g. by Screen Time):
                    // explain how to turn it on in Settings
                    CameraAccessDeniedView(onClose: { showQRScanner = false })
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(RemediBackground())
                }
            } else {
                EmptyView()
            }
        }
    }

    /// Asks for the camera the first time. After that iOS remembers the answer,
    /// so a "no" can only be changed in Settings (see `CameraAccessDeniedView`).
    private func openScanner() async {
        if AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined {
            _ = await AVCaptureDevice.requestAccess(for: .video)
        }
        cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)
        showQRScanner = true
    }
}

#Preview {
    NavigationStack {
        RemediEnterTokenPage(tokenText: .constant(""), onAddScript: {}, onScanQR: {_ in })
            .navigationDestination(for: RemediRoute.self) { route in
                if case .comingSoon(let title) = route {
                    ComingSoonPage(title: title)
                }
            }
    }
}
