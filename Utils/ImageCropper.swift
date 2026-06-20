import UIKit

struct ImageCropper {

    static func crop(_ image: UIImage, to rect: CGRect) -> UIImage {
        let scale = image.scale
        let screenScale = UIScreen.main.scale

        // Convert screen points to image pixels
        let imageRect = CGRect(
            x: rect.origin.x * screenScale / scale,
            y: rect.origin.y * screenScale / scale,
            width: rect.width * screenScale / scale,
            height: rect.height * screenScale / scale
        )

        let clampedRect = imageRect.intersection(
            CGRect(origin: .zero, size: image.size)
        )

        guard !clampedRect.isEmpty,
              let cgImage = image.cgImage?.cropping(to: clampedRect) else {
            return image
        }

        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
}
