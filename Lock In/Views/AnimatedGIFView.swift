import SwiftUI
import UIKit

/// Displays an animated GIF using UIKit's native support
///
/// FUTURE FEATURE: This view will be used for animated garden backgrounds
/// when pixel-art garden features are added back.
struct AnimatedGIFView: UIViewRepresentable {
    let gifName: String

    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleToFill // Stretch to fill without cropping
        imageView.clipsToBounds = true
        imageView.isUserInteractionEnabled = false // Allow touches to pass through to buttons

        // Try loading GIF from bundle first
        if let gifURL = Bundle.main.url(forResource: gifName, withExtension: "gif") {
            print("✓ Found GIF file at: \(gifURL.path)")
            if let gifData = try? Data(contentsOf: gifURL) {
                print("✓ Loaded GIF data: \(gifData.count) bytes")
                if let image = UIImage.gifImage(data: gifData) {
                    print("✓ Created animated image")
                    imageView.image = image
                } else {
                    print("✗ Failed to create animated image from GIF data")
                }
            } else {
                print("✗ Failed to load GIF data from URL")
            }
        } else {
            print("✗ GIF file '\(gifName).gif' not found in bundle")

            // Try without extension (in case it's in asset catalog)
            if let image = UIImage(named: gifName) {
                print("✓ Found image in asset catalog: \(gifName)")
                imageView.image = image
            } else {
                print("✗ Image '\(gifName)' not found in asset catalog either")
            }
        }

        return imageView
    }

    func updateUIView(_ uiView: UIImageView, context: Context) {
        // No update needed
    }
}

// MARK: - UIImage GIF Extension

extension UIImage {
    /// Creates an animated UIImage from GIF data
    static func gifImage(data: Data) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return nil
        }

        let count = CGImageSourceGetCount(source)
        var images: [UIImage] = []
        var totalDuration: TimeInterval = 0

        for i in 0..<count {
            if let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) {
                let image = UIImage(cgImage: cgImage)
                images.append(image)

                // Get frame duration
                if let properties = CGImageSourceCopyPropertiesAtIndex(source, i, nil) as? [String: Any],
                   let gifInfo = properties[kCGImagePropertyGIFDictionary as String] as? [String: Any],
                   let frameDuration = gifInfo[kCGImagePropertyGIFDelayTime as String] as? Double {
                    totalDuration += frameDuration
                } else {
                    totalDuration += 0.1 // Default frame duration
                }
            }
        }

        return UIImage.animatedImage(with: images, duration: totalDuration)
    }
}
