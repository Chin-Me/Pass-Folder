import Foundation
import ImageIO
import UIKit

#if canImport(VisionKit)
import VisionKit
#endif

enum ScanService {
    static var isDocumentCameraAvailable: Bool {
        #if targetEnvironment(simulator)
        return false
        #else
        #if canImport(VisionKit)
        if #available(iOS 13.0, *) {
            return VNDocumentCameraViewController.isSupported
        }
        #endif
        return false
        #endif
    }
}

extension CGImagePropertyOrientation {
    init(_ imageOrientation: UIImage.Orientation) {
        switch imageOrientation {
        case .up:
            self = .up
        case .down:
            self = .down
        case .left:
            self = .left
        case .right:
            self = .right
        case .upMirrored:
            self = .upMirrored
        case .downMirrored:
            self = .downMirrored
        case .leftMirrored:
            self = .leftMirrored
        case .rightMirrored:
            self = .rightMirrored
        @unknown default:
            self = .up
        }
    }
}
