import SwiftUI
import UIKit

struct LassoOverlayView: View {

    let backgroundImage: UIImage
    let onCapture: (UIImage) -> Void

    @State private var currentPath = Path()
    @State private var pathPoints: [CGPoint] = []
    @State private var isDrawing = false
    @State private var isClosed = false
    @State private var selectionRect: CGRect = .zero
    @State private var showFlash = false
    @State private var isDismissing = false

    private let closeThreshold: CGFloat = 55

    var body: some View {
        ZStack {
            // Frozen screen background
            Image(uiImage: backgroundImage)
                .resizable()
                .ignoresSafeArea()

            // Dimming overlay — lighter so the screen is still readable
            Color.black.opacity(0.35)
                .ignoresSafeArea()

            // Capture flash feedback
            if showFlash {
                Color.white.opacity(0.6)
                    .ignoresSafeArea()
                    .transition(.opacity)
            }

            // Selection highlight rect
            if isClosed && selectionRect != .zero {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white, lineWidth: 2)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white.opacity(0.08))
                    )
                    .frame(width: selectionRect.width, height: selectionRect.height)
                    .position(x: selectionRect.midX, y: selectionRect.midY)
            }

            // Lasso path
            currentPath
                .stroke(
                    Color.white,
                    style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round, dash: isClosed ? [] : [6, 4])
                )

            // Hint text
            if !isDrawing && !isClosed {
                VStack {
                    Spacer()
                    Text("Circle an outfit to save it")
                        .font(.callout)
                        .foregroundStyle(.white.opacity(0.8))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial, in: Capsule())
                    Spacer().frame(height: 60)
                }
            }

            // Tap anywhere to cancel (outside drawing)
            if !isDrawing {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if !isClosed {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            isDismissing = true
                        }
                    }
            }
        }
        .ignoresSafeArea()
        .gesture(
            DragGesture(minimumDistance: 4, coordinateSpace: .global)
                .onChanged { value in
                    let pt = value.location

                    if !isDrawing {
                        // Start new lasso
                        isDrawing = true
                        isClosed = false
                        pathPoints = [pt]
                        currentPath = Path()
                        currentPath.move(to: pt)
                        selectionRect = .zero
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    } else {
                        pathPoints.append(pt)
                        currentPath.addLine(to: pt)

                        // Auto-close check
                        if pathPoints.count > 20 {
                            let start = pathPoints[0]
                            let dist = hypot(pt.x - start.x, pt.y - start.y)
                            if dist < closeThreshold {
                                closeLasso()
                            }
                        }
                    }
                }
                .onEnded { _ in
                    if isDrawing && !isClosed {
                        closeLasso()
                    }
                }
        )
        .onChange(of: isDismissing) { _, newValue in
            if newValue { onCapture(UIImage()) } // empty = cancelled
        }
    }

    private func closeLasso() {
        guard !isClosed else { return }
        currentPath.closeSubpath()
        isClosed = true
        isDrawing = false

        // Compute bounding rect from points
        let xs = pathPoints.map(\.x)
        let ys = pathPoints.map(\.y)
        let padding: CGFloat = 16
        selectionRect = CGRect(
            x: (xs.min() ?? 0) - padding,
            y: (ys.min() ?? 0) - padding,
            width: ((xs.max() ?? 0) - (xs.min() ?? 0)) + padding * 2,
            height: ((ys.max() ?? 0) - (ys.min() ?? 0)) + padding * 2
        )

        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()

        // Brief delay then capture
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            cropAndCapture()
        }
    }

    private func cropAndCapture() {
        withAnimation(.easeIn(duration: 0.08)) { showFlash = true }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(.easeOut(duration: 0.15)) { showFlash = false }
            let cropped = ImageCropper.crop(backgroundImage, to: selectionRect)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            onCapture(cropped)
        }
    }
}
