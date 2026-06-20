import UIKit

class LassoGestureHandler {

    private(set) var path = UIBezierPath()
    private var points: [CGPoint] = []
    private let closeThreshold: CGFloat = 55

    var isClosed: Bool = false

    func begin(at point: CGPoint) {
        path = UIBezierPath()
        path.move(to: point)
        points = [point]
        isClosed = false
    }

    func addPoint(_ point: CGPoint) {
        path.addLine(to: point)
        points.append(point)

        // Check if user has looped back near the start
        if points.count > 20 {
            let start = points[0]
            let distance = hypot(point.x - start.x, point.y - start.y)
            if distance < closeThreshold {
                path.close()
                isClosed = true
            }
        }
    }

    func finish() -> CGRect {
        if !isClosed {
            path.close()
            isClosed = true
        }
        // Return the bounding rect of the lasso path with some padding
        let bounds = path.bounds
        let padding: CGFloat = 12
        return bounds.insetBy(dx: -padding, dy: -padding)
    }

    func convexHullBounds() -> CGRect {
        guard !points.isEmpty else { return .zero }
        let xs = points.map(\.x)
        let ys = points.map(\.y)
        let minX = xs.min()!, maxX = xs.max()!
        let minY = ys.min()!, maxY = ys.max()!
        let padding: CGFloat = 16
        return CGRect(
            x: minX - padding,
            y: minY - padding,
            width: (maxX - minX) + padding * 2,
            height: (maxY - minY) + padding * 2
        )
    }
}
