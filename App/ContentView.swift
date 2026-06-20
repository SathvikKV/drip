import SwiftUI
import SwiftData

struct ContentView: View {

    @ObservedObject var islandManager: IslandActivityManager
    @Binding var capturedImage: UIImage?
    @Binding var showCaptureSheet: Bool

    @Query(sort: \OutfitCapture.capturedAt, order: .reverse)
    private var captures: [OutfitCapture]

    @Environment(\.modelContext) private var context

    var body: some View {
        NavigationStack {
            Group {
                if captures.isEmpty {
                    emptyState
                } else {
                    captureGrid
                }
            }
            .navigationTitle("Drip")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        triggerLasso()
                    } label: {
                        Image(systemName: "scissors.circle.fill")
                            .font(.title2)
                    }
                }
            }
        }
        .sheet(isPresented: $showCaptureSheet) {
            if let image = capturedImage {
                CaptureConfirmSheet(image: image) { save in
                    if save {
                        saveCapture(image)
                    }
                    capturedImage = nil
                    showCaptureSheet = false
                }
            }
        }
        .task {
            islandManager.startActivity()
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "scissors.circle")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("Circle an outfit to save it")
                .font(.title3)
                .foregroundStyle(.secondary)
            Text("Tap the scissors or use the Dynamic Island pill")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    private var captureGrid: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 12)], spacing: 12) {
                ForEach(captures) { capture in
                    if let uiImage = UIImage(data: capture.sourceImageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 220)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            .padding()
        }
    }

    private func triggerLasso() {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first else { return }

        OverlayWindowManager.shared.onCapture = { image in
            guard image.size != .zero else { return }
            capturedImage = image
            showCaptureSheet = true
        }

        OverlayWindowManager.shared.show(over: scene)
    }

    private func saveCapture(_ image: UIImage) {
        guard let data = image.jpegData(compressionQuality: 0.85) else { return }
        let capture = OutfitCapture(imageData: data)
        context.insert(capture)
    }
}

// MARK: - Capture confirmation sheet

struct CaptureConfirmSheet: View {
    let image: UIImage
    let onDismiss: (Bool) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.secondary.opacity(0.3))
                .frame(width: 36, height: 5)
                .padding(.top, 12)

            Text("Save this outfit?")
                .font(.headline)
                .padding(.top, 20)

            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 24)
                .padding(.top, 16)

            HStack(spacing: 16) {
                Button("Discard") {
                    onDismiss(false)
                }
                .buttonStyle(.bordered)
                .tint(.secondary)

                Button("Save to Drip") {
                    onDismiss(true)
                }
                .buttonStyle(.borderedProminent)
                .tint(.black)
            }
            .padding(.top, 24)
            .padding(.bottom, 40)
        }
        .presentationDetents([.medium])
        .presentationCornerRadius(24)
    }
}
