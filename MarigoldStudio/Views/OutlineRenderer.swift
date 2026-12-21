import SwiftUI
import UIKit

/// Turns a coloring page into an outline image that sits **on top of**
/// the paint, like a sheet of tracing paper laid over the picture.
///
/// Two things this file is responsible for:
///
/// 1. **Line order.** `ArtStudioView` keeps one `PKCanvasView` (paint
///    and its undo history live there) and overlays a `UIImageView`
///    holding this image. The outline is drawn at the same size as
///    the canvas and scales with it, so the lines always sit above
///    the paint. Strokes that stray past a region are still visible
///    — the picture stays honest — but the lines a child is aiming
///    for are always readable.
/// 2. **Line weight.** A `lineWidth` multiplier thickens the lines at
///    render time. The picker uses 1 (small tiles need thin lines);
///    the canvas uses `CanvasInk.lineWidthScale`, which is bigger so
///    the outlines are easy to follow on a large page.
enum CanvasInk {
    /// Default ink colour for outlines, as a hex so it stays
    /// comparable and swappable. Dark enough to read over any colour
    /// she picks, warm enough that a stray swipe does not look like
    /// damage.
    static let hex = "524540"

    static let color = UIColor(red: 0.32, green: 0.27, blue: 0.24, alpha: 0.92)
    static let swiftUIColor = Color(hex: hex)

    /// Thickness multiplier used for the live canvas.
    static let lineWidthScale: CGFloat = 1.6

    /// Thickness multiplier used for picker thumbnails.
    static let thumbnailLineScale: CGFloat = 1.0

    @MainActor
    static func outlineImage(for page: ColoringPage,
                             size: CGSize,
                             lineWidthScale: CGFloat = lineWidthScale,
                             ink: UIColor = color) -> UIImage? {
        guard size.width > 10, size.height > 10 else { return nil }
        let renderer = ImageRenderer(
            content: SceneOutlineView(page: page,
                                      lineWidthScale: lineWidthScale,
                                      lineColor: Color(ink))
                .frame(width: size.width, height: size.height))
        renderer.scale = 2
        return renderer.uiImage
    }
}