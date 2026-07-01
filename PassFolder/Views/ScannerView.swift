import SwiftUI

#if canImport(VisionKit)
import VisionKit
#endif

struct ScannerView: View {
    var onImagesScanned: ([UIImage]) -> Void
    var onCancel: () -> Void

    var body: some View {
        if ScanService.isDocumentCameraAvailable {
            documentCameraView
        } else {
            ContentUnavailableView {
                Label("Scanner Unavailable", systemImage: "camera.viewfinder")
            } description: {
                Text("Use photo import to add a ticket image on this device.")
            } actions: {
                Button("Back") {
                    onCancel()
                }
            }
        }
    }

    @ViewBuilder
    private var documentCameraView: some View {
        #if canImport(VisionKit)
        DocumentCameraRepresentable(onImagesScanned: onImagesScanned, onCancel: onCancel)
        #else
        ContentUnavailableView("Scanner Unavailable", systemImage: "camera.viewfinder")
        #endif
    }
}

#if canImport(VisionKit)
private struct DocumentCameraRepresentable: UIViewControllerRepresentable {
    var onImagesScanned: ([UIImage]) -> Void
    var onCancel: () -> Void

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let controller = VNDocumentCameraViewController()
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onImagesScanned: onImagesScanned, onCancel: onCancel)
    }

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        private let onImagesScanned: ([UIImage]) -> Void
        private let onCancel: () -> Void

        init(onImagesScanned: @escaping ([UIImage]) -> Void, onCancel: @escaping () -> Void) {
            self.onImagesScanned = onImagesScanned
            self.onCancel = onCancel
        }

        func documentCameraViewController(
            _ controller: VNDocumentCameraViewController,
            didFinishWith scan: VNDocumentCameraScan
        ) {
            var images: [UIImage] = []
            for index in 0..<scan.pageCount {
                images.append(scan.imageOfPage(at: index))
            }
            controller.dismiss(animated: true) {
                self.onImagesScanned(images)
            }
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            controller.dismiss(animated: true) {
                self.onCancel()
            }
        }

        func documentCameraViewController(
            _ controller: VNDocumentCameraViewController,
            didFailWithError error: Error
        ) {
            _ = error
            controller.dismiss(animated: true) {
                self.onCancel()
            }
        }
    }
}
#endif
