// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI
import UIKit

struct EZNCameraPicker: UIViewControllerRepresentable {
    let eznOnImage: (UIImage) -> Void
    @Environment(\.dismiss) private var eznDismiss

    static var eznIsAvailable: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }

    func makeCoordinator() -> EZNCoordinator {
        EZNCoordinator(eznOnImage: eznOnImage, eznOnDismiss: { eznDismiss() })
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let eznPicker = UIImagePickerController()
        eznPicker.sourceType = .camera
        eznPicker.delegate = context.coordinator
        return eznPicker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class EZNCoordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let eznOnImage: (UIImage) -> Void
        let eznOnDismiss: () -> Void

        init(eznOnImage: @escaping (UIImage) -> Void, eznOnDismiss: @escaping () -> Void) {
            self.eznOnImage = eznOnImage
            self.eznOnDismiss = eznOnDismiss
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            eznOnDismiss()
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let eznImage = info[.originalImage] as? UIImage {
                eznOnImage(eznImage)
            }
            eznOnDismiss()
        }
    }
}
