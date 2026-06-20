import SwiftData
import Foundation

@Model
class OutfitCapture {
    var id: UUID
    var capturedAt: Date
    var sourceImageData: Data
    var isFavorite: Bool
    var notes: String

    init(imageData: Data) {
        self.id = UUID()
        self.capturedAt = Date()
        self.sourceImageData = imageData
        self.isFavorite = false
        self.notes = ""
    }
}
