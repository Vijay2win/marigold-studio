import PencilKit
import SwiftUI
import UIKit

// MARK: - PencilKit canvas wrapper

struct PaintingCanvas: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView
    let tool: any PKTool
    /// Outline/guide image placed inside the canvas content, so it
    /// zooms and pans together with the paint.
    var backgroundImage: UIImage? = nil
    var zoomable: Bool = true
    var onDrawingChanged: (() -> Void)? = nil
    var onZoomChanged: ((CGFloat) -> Void)? = nil

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var onDrawingChanged: (() -> Void)?
        var onZoomChanged: ((CGFloat) -> Void)?
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            onDrawingChanged?()
        }

        /// PencilKit zooms its own drawing layer but does not transform
        /// custom subviews, so the outline image would stay unzoomed
        /// while the paint grows. Resize it to the (scaled) content
        /// size on every zoom change to keep outline and paint aligned.
        func scrollViewDidZoom(_ scrollView: UIScrollView) {
            if let imageView = scrollView.viewWithTag(977) as? UIImageView,
               scrollView.contentSize != .zero {
                imageView.frame = CGRect(origin: .zero,
                                         size: scrollView.contentSize)
            }
            onZoomChanged?(scrollView.zoomScale)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.backgroundColor = .clear
        canvasView.isOpaque = false
        canvasView.tool = tool
        // Clip in UIKit, not with SwiftUI clipShape: masking a
        // PKCanvasView triggers PencilKit conversion errors.
        canvasView.layer.cornerRadius = 24
        canvasView.layer.masksToBounds = true
        if zoomable {
            canvasView.minimumZoomScale = 1
            canvasView.maximumZoomScale = 4
            canvasView.bouncesZoom = true
            canvasView.showsHorizontalScrollIndicator = false
            canvasView.showsVerticalScrollIndicator = false
        }
        let imageView = UIImageView()
        imageView.tag = 977
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = false
        canvasView.insertSubview(imageView, at: 0)
        context.coordinator.onDrawingChanged = onDrawingChanged
        context.coordinator.onZoomChanged = onZoomChanged
        canvasView.delegate = context.coordinator
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        uiView.tool = tool
        context.coordinator.onDrawingChanged = onDrawingChanged
        context.coordinator.onZoomChanged = onZoomChanged
        if uiView.bounds.size != .zero, uiView.zoomScale == 1 {
            uiView.contentSize = uiView.bounds.size
        }
        if let imageView = uiView.viewWithTag(977) as? UIImageView {
            if imageView.image !== backgroundImage {
                imageView.image = backgroundImage
            }
            let size = uiView.contentSize == .zero
                ? uiView.bounds.size : uiView.contentSize
            imageView.frame = CGRect(origin: .zero, size: size)
        }
    }

    /// Without this, SwiftUI can propose a zero-height frame on first
    /// layout and PencilKit logs rect conversion errors.
    func sizeThatFits(_ proposal: ProposedViewSize,
                      uiView: PKCanvasView,
                      context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? 600,
               height: proposal.height ?? 450)
    }
}

// MARK: - Template outline drawings (light guide lines under the paint)

struct TemplateOutlineView: View {
    let template: ColoringTemplate
    var lineColor: Color = Color(hex: "C9BBA8")
    /// Multiplier for every stroke; 1 keeps the small-tile default,
    /// the big canvas passes a bigger value.
    var lineWidthScale: CGFloat = 1

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cx = w / 2
            let cy = h / 2
            let r = min(w, h) / 2

            ZStack {
                switch template {
                case .blank:
                    EmptyView()
                case .mandala:
                    ForEach(0..<4, id: \.self) { i in
                        Circle()
                            .stroke(lineColor, lineWidth: 2 * lineWidthScale)
                            .frame(width: r * 2 * CGFloat(1.0 - Double(i) * 0.22),
                                   height: r * 2 * CGFloat(1.0 - Double(i) * 0.22))
                            .position(x: cx, y: cy)
                    }
                    ForEach(0..<12, id: \.self) { i in
                        Ellipse()
                            .stroke(lineColor, lineWidth: 2 * lineWidthScale)
                            .frame(width: r * 0.34, height: r * 0.72)
                            .offset(y: -r * 0.58)
                            .rotationEffect(.degrees(Double(i) * 30))
                            .position(x: cx, y: cy)
                    }
                case .butterfly:
                    Ellipse().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.28, height: r * 1.5).position(x: cx, y: cy)
                    ForEach([-1.0, 1.0], id: \.self) { side in
                        Ellipse().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                            .frame(width: r * 1.05, height: r * 0.85)
                            .rotationEffect(.degrees(side * -28))
                            .position(x: cx + side * r * 0.62, y: cy - r * 0.38)
                        Ellipse().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                            .frame(width: r * 0.9, height: r * 0.72)
                            .rotationEffect(.degrees(side * 24))
                            .position(x: cx + side * r * 0.55, y: cy + r * 0.42)
                        Circle().stroke(lineColor, lineWidth: 2 * lineWidthScale)
                            .frame(width: r * 0.34, height: r * 0.34)
                            .position(x: cx + side * r * 0.62, y: cy - r * 0.38)
                    }
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.36, height: r * 0.36)
                        .position(x: cx, y: cy - r * 0.88)
                case .stainedGlass:
                    ForEach(0..<5, id: \.self) { i in
                        Path { p in
                            p.move(to: CGPoint(x: w * CGFloat(i) / 4, y: 0))
                            p.addLine(to: CGPoint(x: w * CGFloat(i) / 4, y: h))
                        }.stroke(lineColor, lineWidth: 2 * lineWidthScale)
                        Path { p in
                            p.move(to: CGPoint(x: 0, y: h * CGFloat(i) / 4))
                            p.addLine(to: CGPoint(x: w, y: h * CGFloat(i) / 4))
                        }.stroke(lineColor, lineWidth: 2 * lineWidthScale)
                    }
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 1.1, height: r * 1.1).position(x: cx, y: cy)
                    DiamondShape().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 1.5, height: r * 1.5).position(x: cx, y: cy)
                case .oceanWaves:
                    ForEach(0..<6, id: \.self) { row in
                        WavePath(amplitude: 26, wavelength: 150)
                            .stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                            .frame(height: 60)
                            .offset(y: -h / 2 + 70 + CGFloat(row) * (h - 120) / 5)
                    }
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: 110, height: 110)
                        .position(x: w - 110, y: 110)
                case .mountainSunset:
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.62, height: r * 0.62)
                        .position(x: cx, y: h * 0.34)
                    TriangleShape().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: w * 0.62, height: h * 0.52)
                        .position(x: w * 0.34, y: h * 0.72)
                    TriangleShape().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: w * 0.55, height: h * 0.42)
                        .position(x: w * 0.72, y: h * 0.78)
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: h * 0.94))
                        p.addLine(to: CGPoint(x: w, y: h * 0.94))
                    }.stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                case .cozyCat:
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 1.25, height: r * 1.25).position(x: cx, y: cy + r * 0.1)
                    ForEach([-1.0, 1.0], id: \.self) { side in
                        TriangleShape().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                            .frame(width: r * 0.5, height: r * 0.55)
                            .position(x: cx + side * r * 0.48, y: cy - r * 0.62)
                        Circle().fill(lineColor)
                            .frame(width: 14, height: 14)
                            .position(x: cx + side * r * 0.3, y: cy - r * 0.05)
                        ForEach(0..<3, id: \.self) { i in
                            Path { p in
                                let y = cy + r * 0.28 + CGFloat(i - 1) * 16
                                p.move(to: CGPoint(x: cx + side * r * 0.22, y: y))
                                p.addLine(to: CGPoint(x: cx + side * r * 0.85, y: y + CGFloat(i - 1) * 10))
                            }.stroke(lineColor, lineWidth: 2 * lineWidthScale)
                        }
                    }
                    Ellipse().stroke(lineColor, lineWidth: 2 * lineWidthScale)
                        .frame(width: r * 0.22, height: r * 0.14)
                        .position(x: cx, y: cy + r * 0.28)
                case .spacePlanets:
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.95, height: r * 0.95)
                        .position(x: cx - r * 0.25, y: cy)
                    Ellipse().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 1.7, height: r * 0.42)
                        .rotationEffect(.degrees(-16))
                        .position(x: cx - r * 0.25, y: cy + r * 0.08)
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.5, height: r * 0.5)
                        .position(x: cx + r * 0.85, y: cy - r * 0.62)
                    Circle().stroke(lineColor, lineWidth: 2 * lineWidthScale)
                        .frame(width: r * 0.34, height: r * 0.34)
                        .position(x: cx + r * 0.7, y: cy + r * 0.68)
                    ForEach(0..<14, id: \.self) { i in
                        let angle = Double(i) * 2.39996
                        let dist = r * (0.55 + 0.05 * Double(i % 7))
                        Image(systemName: "star")
                            .font(.system(size: 22))
                            .foregroundStyle(lineColor)
                            .position(x: cx + cos(angle) * dist, y: cy + sin(angle) * dist * 0.82)
                    }
                case .geometricQuilt:
                    ForEach(0..<4, id: \.self) { row in
                        ForEach(0..<5, id: \.self) { col in
                            DiamondShape().stroke(lineColor, lineWidth: 2 * lineWidthScale)
                                .frame(width: w / 5, height: h / 4)
                                .position(x: w * (CGFloat(col) + 0.5) / 5,
                                          y: h * (CGFloat(row) + 0.5) / 4)
                        }
                    }
                case .rainbow:
                    ForEach(0..<5, id: \.self) { i in
                        Path { p in
                            let radius = r * (1.35 - CGFloat(i) * 0.18)
                            p.addArc(center: CGPoint(x: cx, y: h * 0.82),
                                     radius: radius,
                                     startAngle: .degrees(180),
                                     endAngle: .degrees(0),
                                     clockwise: false)
                        }.stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                    }
                    ForEach([-1.0, 1.0], id: \.self) { side in
                        Ellipse().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                            .frame(width: r * 0.85, height: r * 0.42)
                            .position(x: cx + side * r * 1.22, y: h * 0.82)
                        Circle().stroke(lineColor, lineWidth: 2 * lineWidthScale)
                            .frame(width: r * 0.42, height: r * 0.42)
                            .position(x: cx + side * r * 1.05, y: h * 0.74)
                    }
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.5, height: r * 0.5)
                        .position(x: w * 0.88, y: h * 0.16)
                case .flowerGarden:
                    ForEach(0..<5, id: \.self) { i in
                        let fx = w * (0.14 + CGFloat(i) * 0.18)
                        let fy = h * (i % 2 == 0 ? 0.34 : 0.46)
                        ForEach(0..<8, id: \.self) { petal in
                            Ellipse().stroke(lineColor, lineWidth: 2 * lineWidthScale)
                                .frame(width: r * 0.2, height: r * 0.4)
                                .offset(y: -r * 0.24)
                                .rotationEffect(.degrees(Double(petal) * 45))
                                .position(x: fx, y: fy)
                        }
                        Circle().stroke(lineColor, lineWidth: 2 * lineWidthScale)
                            .frame(width: r * 0.26, height: r * 0.26)
                            .position(x: fx, y: fy)
                        Path { p in
                            p.move(to: CGPoint(x: fx, y: fy + r * 0.2))
                            p.addLine(to: CGPoint(x: fx, y: h * 0.92))
                        }.stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        Ellipse().stroke(lineColor, lineWidth: 2 * lineWidthScale)
                            .frame(width: r * 0.34, height: r * 0.16)
                            .rotationEffect(.degrees(-30))
                            .position(x: fx + r * 0.16, y: h * 0.72)
                    }
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: h * 0.92))
                        p.addLine(to: CGPoint(x: w, y: h * 0.92))
                    }.stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                case .tropicalFish:
                    Ellipse().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 1.7, height: r * 1.0)
                        .position(x: cx - r * 0.18, y: cy)
                    TriangleShape().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.72, height: r * 0.95)
                        .rotationEffect(.degrees(-90))
                        .position(x: cx + r * 0.92, y: cy)
                    Circle().fill(lineColor)
                        .frame(width: 16, height: 16)
                        .position(x: cx - r * 0.68, y: cy - r * 0.14)
                    ForEach(0..<4, id: \.self) { i in
                        Path { p in
                            let x = cx - r * 0.38 + CGFloat(i) * r * 0.3
                            p.move(to: CGPoint(x: x, y: cy - r * 0.46))
                            p.addQuadCurve(to: CGPoint(x: x, y: cy + r * 0.46),
                                           control: CGPoint(x: x + r * 0.16, y: cy))
                        }.stroke(lineColor, lineWidth: 2 * lineWidthScale)
                    }
                    Ellipse().stroke(lineColor, lineWidth: 2 * lineWidthScale)
                        .frame(width: r * 0.42, height: r * 0.24)
                        .rotationEffect(.degrees(28))
                        .position(x: cx - r * 0.1, y: cy + r * 0.24)
                    ForEach(0..<6, id: \.self) { i in
                        Circle().stroke(lineColor, lineWidth: 2 * lineWidthScale)
                            .frame(width: CGFloat(18 + i * 7), height: CGFloat(18 + i * 7))
                            .position(x: cx - r * 1.05 + CGFloat(i % 3) * 34,
                                      y: cy - r * 0.55 - CGFloat(i / 3) * 52)
                    }
                case .cozyHouse:
                    Rectangle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 1.45, height: r * 1.05)
                        .position(x: cx, y: cy + r * 0.34)
                    TriangleShape().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 1.85, height: r * 0.8)
                        .position(x: cx, y: cy - r * 0.58)
                    Rectangle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.42, height: r * 0.72)
                        .position(x: cx, y: cy + r * 0.52)
                    Circle().stroke(lineColor, lineWidth: 2 * lineWidthScale)
                        .frame(width: 12, height: 12)
                        .position(x: cx + r * 0.13, y: cy + r * 0.52)
                    ForEach([-1.0, 1.0], id: \.self) { side in
                        Rectangle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                            .frame(width: r * 0.42, height: r * 0.42)
                            .position(x: cx + side * r * 0.48, y: cy + r * 0.14)
                        Path { p in
                            let wx = cx + side * r * 0.48
                            p.move(to: CGPoint(x: wx, y: cy - r * 0.07))
                            p.addLine(to: CGPoint(x: wx, y: cy + r * 0.35))
                            p.move(to: CGPoint(x: wx - r * 0.21, y: cy + r * 0.14))
                            p.addLine(to: CGPoint(x: wx + r * 0.21, y: cy + r * 0.14))
                        }.stroke(lineColor, lineWidth: 1.8 * lineWidthScale)
                    }
                    Rectangle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.26, height: r * 0.5)
                        .position(x: cx + r * 0.58, y: cy - r * 0.72)
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.46, height: r * 0.46)
                        .position(x: w * 0.12, y: h * 0.16)
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: h * 0.9))
                        p.addLine(to: CGPoint(x: w, y: h * 0.9))
                    }.stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                case .rocketShip:
                    Ellipse().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.78, height: r * 1.7)
                        .position(x: cx, y: cy - r * 0.18)
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.4, height: r * 0.4)
                        .position(x: cx, y: cy - r * 0.48)
                    ForEach([-1.0, 1.0], id: \.self) { side in
                        TriangleShape().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                            .frame(width: r * 0.52, height: r * 0.78)
                            .rotationEffect(.degrees(side * 24))
                            .position(x: cx + side * r * 0.52, y: cy + r * 0.52)
                    }
                    TriangleShape().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.5, height: r * 0.72)
                        .rotationEffect(.degrees(180))
                        .position(x: cx, y: cy + r * 0.98)
                    TriangleShape().stroke(lineColor, lineWidth: 2 * lineWidthScale)
                        .frame(width: r * 0.28, height: r * 0.44)
                        .rotationEffect(.degrees(180))
                        .position(x: cx, y: cy + r * 0.92)
                    ForEach(0..<12, id: \.self) { i in
                        let angle = Double(i) * 2.39996
                        let dist = r * (0.85 + 0.06 * Double(i % 5))
                        Image(systemName: "star")
                            .font(.system(size: 22))
                            .foregroundStyle(lineColor)
                            .position(x: cx + cos(angle) * dist, y: cy + sin(angle) * dist * 0.85)
                    }
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.44, height: r * 0.44)
                        .position(x: w * 0.86, y: h * 0.18)
                case .iceCream:
                    TriangleShape().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.95, height: r * 1.25)
                        .rotationEffect(.degrees(180))
                        .position(x: cx, y: cy + r * 0.55)
                    ForEach(0..<4, id: \.self) { i in
                        Path { p in
                            let y = cy + r * 0.12 + CGFloat(i) * r * 0.24
                            let half = r * (0.42 - CGFloat(i) * 0.09)
                            p.move(to: CGPoint(x: cx - half, y: y))
                            p.addLine(to: CGPoint(x: cx + half, y: y))
                        }.stroke(lineColor, lineWidth: 1.8 * lineWidthScale)
                    }
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.92, height: r * 0.92)
                        .position(x: cx - r * 0.36, y: cy - r * 0.28)
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.92, height: r * 0.92)
                        .position(x: cx + r * 0.36, y: cy - r * 0.28)
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.85, height: r * 0.85)
                        .position(x: cx, y: cy - r * 0.78)
                    Circle().stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                        .frame(width: r * 0.24, height: r * 0.24)
                        .position(x: cx, y: cy - r * 1.32)
                    Path { p in
                        p.move(to: CGPoint(x: cx, y: cy - r * 1.44))
                        p.addQuadCurve(to: CGPoint(x: cx + r * 0.24, y: cy - r * 1.66),
                                       control: CGPoint(x: cx + r * 0.06, y: cy - r * 1.62))
                    }.stroke(lineColor, lineWidth: 2.5 * lineWidthScale)
                }
            }
        }
    }
}

struct DiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

struct TriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct WavePath: Shape {
    var amplitude: CGFloat
    var wavelength: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let steps = max(2, Int(rect.width / 8))
        for i in 0...steps {
            let x = rect.minX + rect.width * CGFloat(i) / CGFloat(steps)
            let y = rect.midY + sin((x / wavelength) * .pi * 2) * amplitude
            if i == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) }
        }
        return p
    }
}

// MARK: - Art Studio

/// Chrome around the canvas is kept to two slim bars so painting
/// gets nearly the whole screen. Tested in MarigoldStudioTests.
enum ArtLayout {
    static let topBarHeight: CGFloat = 48
    static let toolbarHeight: CGFloat = 60
    static let iconButtonSize: CGFloat = 46
    static let pagePadding: CGFloat = 12
    static let spacing: CGFloat = 8

    /// Fraction of screen height left for the canvas, given the
    /// navigation bar height the system adds above the content.
    static func canvasHeightFraction(screenHeight: CGFloat,
                                     navigationBarHeight: CGFloat = 56) -> CGFloat {
        let chrome = navigationBarHeight + topBarHeight + toolbarHeight
            + spacing * 2 + 16
        return max(0, (screenHeight - chrome) / screenHeight)
    }
}

struct ArtStudioView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    @State private var canvasView = PKCanvasView()
    @State private var page: ColoringPage = ColoringCatalog.pages[0]
    @State private var pendingPage: ColoringPage? = nil
    @State private var showPicker = false
    @State private var saveThenSwitch = false
    @State private var outlineImage: UIImage? = nil
    @State private var zoomScale: CGFloat = 1
    @State private var selectedColor: Color = Color(hex: "E86A5E")
    @State private var brushWidth: CGFloat = 14
    @State private var toolKind: ToolKind = .marker
    @State private var ideaIndex: Int = 0
    @State private var showSaveSheet = false
    @State private var showClearConfirm = false
    @State private var celebration: String? = nil
    @State private var canvasSize: CGSize = .zero
    @State private var showBrushSize = false

    enum ToolKind: String, CaseIterable, Identifiable {
        case marker, pencil, crayon, eraser
        var id: String { rawValue }
        var label: String {
            switch self {
            case .marker: return "Marker"
            case .pencil: return "Pencil"
            case .crayon: return "Crayon"
            case .eraser: return "Eraser"
            }
        }
        var icon: String {
            switch self {
            case .marker: return "paintbrush.pointed.fill"
            case .pencil: return "pencil.tip"
            case .crayon: return "paintbrush.fill"
            case .eraser: return "eraser.fill"
            }
        }
    }

    private let palette: [Color] = [
        Color(hex: "E86A5E"), Color(hex: "F08A43"), Color(hex: "F5C842"),
        Color(hex: "3B9E78"), Color(hex: "2A9D8F"), Color(hex: "4A8AD4"),
        Color(hex: "7C5CBF"), Color(hex: "D45E8A"), Color(hex: "EC74A8"),
        Color(hex: "8C6148"), Color(hex: "2D2638"), Color(hex: "FFFFFF")
    ]

    private var currentTool: any PKTool {
        switch toolKind {
        case .marker:
            return PKInkingTool(.marker, color: UIColor(selectedColor), width: brushWidth)
        case .pencil:
            return PKInkingTool(.pencil, color: UIColor(selectedColor), width: max(3, brushWidth * 0.55))
        case .crayon:
            return PKInkingTool(.crayon, color: UIColor(selectedColor), width: brushWidth * 1.25)
        case .eraser:
            return PKEraserTool(.bitmap, width: brushWidth * 2.2)
        }
    }

    var body: some View {
        VStack(spacing: ArtLayout.spacing) {
            topBar
            canvasArea
            toolbar
        }
        .padding(.horizontal, ArtLayout.pagePadding)
        .padding(.vertical, 8)
        .studioPage()
        .navigationTitle("Paint")
        .navigationBarTitleDisplayMode(.inline)
        .studioHomeButton()
        .onAppear {
            if let pending = appState.pendingArtIdeaIndex {
                ideaIndex = pending
                appState.pendingArtIdeaIndex = nil
            }
        }
        .sheet(isPresented: $showSaveSheet) {
            SaveArtworkSheet(pageTitle: page.title, pageEmoji: page.emoji) { title, caption in
                saveArtwork(title: title, caption: caption)
            }
            .environmentObject(speech)
        }
        .sheet(isPresented: $showPicker) {
            ColoringPickerView(current: page) { chosen in
                requestSwitch(to: chosen)
            }
        }
        .confirmationDialog(
            "Start a new picture?",
            isPresented: Binding(get: { pendingPage != nil },
                                 set: { if !$0 { pendingPage = nil } }),
            titleVisibility: .visible
        ) {
            Button("Save this painting first") {
                saveThenSwitch = true
                showSaveSheet = true
            }
            Button("Clear and start new", role: .destructive) {
                switchToPending(clear: true)
            }
            Button("Keep coloring", role: .cancel) {
                pendingPage = nil
            }
        } message: {
            Text("You have coloring on this page. Save it to your gallery, or clear it and start the new picture.")
        }
        .confirmationDialog("Start a fresh canvas?", isPresented: $showClearConfirm, titleVisibility: .visible) {
            Button("Yes, clear my painting", role: .destructive) {
                canvasView.drawing = PKDrawing()
            }
            Button("Keep painting", role: .cancel) {}
        } message: {
            Text("Your saved paintings in the gallery will stay safe.")
        }
        .overlay {
            if let celebration {
                CelebrationOverlay(
                    title: "Beautiful work, Shanvi! 🎨",
                    message: celebration,
                    starsEarned: 3
                ) { self.celebration = nil }
            }
        }
    }

    /// One slim line: picture menu, today's idea, hear it, new idea.
    /// Everything else on screen belongs to the canvas.
    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                showPicker = true
            } label: {
                Label(page.title, systemImage: "photo.on.rectangle.angled")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.artCoral)
                    .padding(.horizontal, 14)
                    .frame(height: ArtLayout.topBarHeight)
                    .background(Capsule().fill(StudioTheme.artCoralSoft))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Choose a picture to color. Current: \(page.title)")

            Text("💡 \(ArtIdeaLibrary.prompt(at: ideaIndex))")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(StudioTheme.inkPrimary)
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer(minLength: 4)

            iconButton("minus.magnifyingglass", label: "Zoom out",
                       tint: StudioTheme.artCoral) {
                setZoom(zoomScale - 0.5)
            }
            Button {
                setZoom(1)
            } label: {
                Text("\(Int(zoomScale * 100))%")
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.artCoral)
                    .frame(minWidth: 52)
                    .frame(height: ArtLayout.iconButtonSize)
                    .background(Capsule().fill(StudioTheme.artCoral.opacity(0.13)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Zoom level. Tap to reset zoom")
            iconButton("plus.magnifyingglass", label: "Zoom in",
                       tint: StudioTheme.artCoral) {
                setZoom(zoomScale + 0.5)
            }
            iconButton("speaker.wave.2.fill", label: "Hear the idea",
                       tint: StudioTheme.hintGold) {
                speech.speak(ArtIdeaLibrary.prompt(at: ideaIndex))
            }
            iconButton("arrow.triangle.2.circlepath", label: "New idea",
                       tint: StudioTheme.artCoral) {
                ideaIndex += 1
            }
        }
        .frame(height: ArtLayout.topBarHeight)
    }

    private func iconButton(_ systemImage: String, label: String,
                            tint: Color, isSelected: Bool = false,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(isSelected ? .white : tint)
                .frame(width: ArtLayout.iconButtonSize,
                       height: ArtLayout.iconButtonSize)
                .background(Circle().fill(isSelected ? tint : tint.opacity(0.13)))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private var canvasArea: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white)
            PaintingCanvas(canvasView: $canvasView, tool: currentTool,
                           backgroundImage: outlineImage,
                           onZoomChanged: { zoomScale = $0 })
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(StudioTheme.artCoral.opacity(0.3), lineWidth: 2)
        )
        .shadow(color: StudioTheme.inkPrimary.opacity(0.07), radius: 14, x: 0, y: 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            GeometryReader { geo in
                Color.clear
                    .onAppear {
                        canvasSize = geo.size
                        renderOutline()
                    }
                    .onChange(of: geo.size) { _, newValue in
                        canvasSize = newValue
                        renderOutline()
                    }
                    .onChange(of: page.id) { _, _ in
                        renderOutline()
                        setZoom(1)
                    }
            }
        )
    }

    /// Single icon line: colors, color picker, tools, brush size,
    /// undo/redo/clear/save. Scrolls sideways only on narrow screens.
    private var toolbar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(palette, id: \.self) { color in
                    Button {
                        selectedColor = color
                        if toolKind == .eraser { toolKind = .marker }
                    } label: {
                        Circle()
                            .fill(color)
                            .frame(width: 38, height: 38)
                            .overlay(
                                Circle().strokeBorder(
                                    selectedColor == color && toolKind != .eraser
                                        ? StudioTheme.inkPrimary : StudioTheme.borderSoft,
                                    lineWidth: selectedColor == color && toolKind != .eraser ? 3.5 : 1.5
                                )
                            )
                            .frame(width: ArtLayout.iconButtonSize,
                                   height: ArtLayout.iconButtonSize)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Paint color")
                    .accessibilityAddTraits(
                        selectedColor == color && toolKind != .eraser ? [.isSelected] : [])
                }

                ColorPicker("", selection: $selectedColor, supportsOpacity: false)
                    .labelsHidden()
                    .frame(width: ArtLayout.iconButtonSize,
                           height: ArtLayout.iconButtonSize)
                    .accessibilityLabel("Pick any color")

                divider

                ForEach(ToolKind.allCases) { kind in
                    iconButton(kind.icon, label: kind.label,
                               tint: StudioTheme.artCoral,
                               isSelected: toolKind == kind) {
                        toolKind = kind
                        speech.speak(kind.label)
                    }
                }

                Button {
                    showBrushSize.toggle()
                } label: {
                    Circle()
                        .fill(toolKind == .eraser ? StudioTheme.inkSecondary : selectedColor)
                        .frame(width: min(max(brushWidth, 8), 34),
                               height: min(max(brushWidth, 8), 34))
                        .frame(width: ArtLayout.iconButtonSize,
                               height: ArtLayout.iconButtonSize)
                        .background(Circle().fill(StudioTheme.artCoral.opacity(0.13)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Brush size")
                .popover(isPresented: $showBrushSize) {
                    VStack(spacing: 12) {
                        Text("Brush size")
                            .font(.system(.headline, design: .rounded).weight(.bold))
                        HStack(spacing: 12) {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 8))
                                .foregroundStyle(StudioTheme.inkSecondary)
                            Slider(value: $brushWidth, in: 4...40)
                                .tint(StudioTheme.artCoral)
                                .frame(width: 240)
                            Image(systemName: "circle.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(StudioTheme.inkSecondary)
                        }
                    }
                    .padding(20)
                    .presentationCompactAdaptation(.popover)
                }

                divider

                iconButton("arrow.uturn.backward", label: "Undo",
                           tint: StudioTheme.bookBlue) {
                    canvasView.undoManager?.undo()
                }
                iconButton("arrow.uturn.forward", label: "Redo",
                           tint: StudioTheme.bookBlue) {
                    canvasView.undoManager?.redo()
                }
                iconButton("trash", label: "Clear painting",
                           tint: StudioTheme.artCoral) {
                    showClearConfirm = true
                }

                Button {
                    showSaveSheet = true
                } label: {
                    Label("Save", systemImage: "heart.fill")
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .frame(height: ArtLayout.iconButtonSize)
                        .background(Capsule().fill(StudioTheme.artCoral))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Save to gallery")
            }
            .padding(.horizontal, 4)
        }
        .frame(height: ArtLayout.toolbarHeight)
    }

    private var divider: some View {
        Rectangle()
            .fill(StudioTheme.borderSoft)
            .frame(width: 1.5, height: 34)
    }

    private func saveArtwork(title: String, caption: String) {
        let size = canvasSize == .zero ? CGSize(width: 900, height: 650) : canvasSize
        let drawingImage = canvasView.drawing.image(
            from: CGRect(origin: .zero, size: size), scale: 2
        )
        // Composite: white paper + heavy template lines + her paint.
        let renderer = UIGraphicsImageRenderer(size: size)
        let templateImage = ImageRenderer(
            content: SceneOutlineView(page: page,
                                      lineWidthScale: CanvasInk.lineWidthScale,
                                      lineColor: CanvasInk.swiftUIColor)
                .frame(width: size.width, height: size.height)
        ).uiImage
        let finalImage = renderer.image { _ in
            UIColor.white.setFill()
            UIRectFill(CGRect(origin: .zero, size: size))
            templateImage?.draw(in: CGRect(origin: .zero, size: size))
            drawingImage.draw(in: CGRect(origin: .zero, size: size))
        }
        if appState.addArtwork(title: title, sentence: caption,
                               templateName: page.title, image: finalImage) != nil {
            appState.addStars(3)
            celebration = caption.isEmpty
                ? "Your painting is saved in My Gallery & Book."
                : "“\(caption)” — saved in My Gallery & Book."
            speech.speak("Beautiful work, Shanvi! Your painting is saved.")
        }
        if saveThenSwitch {
            saveThenSwitch = false
            switchToPending(clear: true)
        }
    }

    private func setZoom(_ scale: CGFloat) {
        let clamped = min(4, max(1, scale))
        zoomScale = clamped
        canvasView.setZoomScale(clamped, animated: true)
        if clamped == 1 {
            canvasView.setContentOffset(.zero, animated: true)
        }
    }

    /// Render the outline into the canvas so pinch zoom and pan move
    /// outline and paint together, perfectly aligned. Uses the heavier
    /// canvas ink so lines stay readable under colorful paint.
    private func renderOutline() {
        guard canvasSize.width > 10, canvasSize.height > 10 else { return }
        let renderer = ImageRenderer(
            content: SceneOutlineView(page: page,
                                      lineWidthScale: CanvasInk.lineWidthScale,
                                      lineColor: CanvasInk.swiftUIColor)
                .frame(width: canvasSize.width, height: canvasSize.height))
        renderer.scale = 2
        outlineImage = renderer.uiImage
    }

    /// Switching pictures never silently destroys work: if the canvas
    /// has paint on it, ask save / clear / keep coloring first.
    private func requestSwitch(to chosen: ColoringPage) {
        guard chosen.id != page.id else { return }
        if canvasView.drawing.strokes.isEmpty {
            page = chosen
        } else {
            pendingPage = chosen
        }
    }

    private func switchToPending(clear: Bool) {
        if let pendingPage {
            page = pendingPage
        }
        pendingPage = nil
        if clear {
            canvasView.drawing = PKDrawing()
        }
    }
}

// MARK: - Save sheet: name it + write one sentence about it

struct SaveArtworkSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var speech: SpeechService
    let pageTitle: String
    let pageEmoji: String
    let onSave: (String, String) -> Void

    @State private var title: String = ""
    @State private var caption: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("\(pageEmoji) Name your painting")
                        .font(.system(.title, design: .rounded).weight(.bold))
                        .foregroundStyle(StudioTheme.inkPrimary)

                    TextField("My Painting", text: $title)
                        .font(.system(.title3, design: .rounded))
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 16).fill(StudioTheme.surfaceMuted))

                    Text("Write one sentence about your picture:")
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                        .foregroundStyle(StudioTheme.inkPrimary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(ArtIdeaLibrary.captionStarters, id: \.self) { starter in
                                ChoiceChip(text: starter.trimmingCharacters(in: .whitespaces) + "…",
                                           accent: StudioTheme.wordLavender,
                                           isSelected: caption.hasPrefix(starter)) {
                                    caption = starter
                                }
                            }
                        }
                    }

                    TextField("I painted a…", text: $caption, axis: .vertical)
                        .font(.system(.title3, design: .rounded))
                        .lineLimit(2...4)
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 16).fill(StudioTheme.surfaceMuted))

                    HStack(spacing: 14) {
                        if !caption.trimmingCharacters(in: .whitespaces).isEmpty {
                            SpeakButton(text: caption)
                        }
                        Spacer()
                        Button("Keep Painting") { dismiss() }
                            .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.inkSecondary))
                        Button {
                            onSave(title, caption)
                            dismiss()
                        } label: {
                            Label("Save Painting", systemImage: "heart.fill")
                        }
                        .buttonStyle(StudioPillButtonStyle(background: StudioTheme.artCoral))
                    }
                }
                .padding(32)
            }
            .studioPage()
            .navigationTitle("Save to Gallery")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.large])
    }
}


/// Full-page picture chooser: category chips and a thumbnail grid so
/// she can see and pick what inspires her.
struct ColoringPickerView: View {
    @Environment(\.dismiss) private var dismiss
    let current: ColoringPage
    let onPick: (ColoringPage) -> Void
    @State private var category = "All"

    private var shownPages: [ColoringPage] {
        ColoringCatalog.pages(in: category)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                categoryChips
                gridScroll
            }
            .padding(.top, 14)
            .studioPage()
            .navigationTitle("Pick a Picture 🎨")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .font(.system(.headline, design: .rounded).weight(.bold))
                }
            }
        }
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ColoringCatalog.categories, id: \.self) { item in
                    ChoiceChip(text: item, accent: StudioTheme.artCoral,
                               isSelected: category == item) {
                        category = item
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var gridScroll: some View {
        ScrollView {
            LazyVGrid(columns: Self.gridColumns, spacing: 16) {
                ForEach(shownPages) { page in
                    ColoringThumb(page: page,
                                  isSelected: page.id == current.id,
                                  onPick: onPick,
                                  onDismiss: { dismiss() })
                }
            }
            .padding(20)
        }
    }

    private static let gridColumns = [
        GridItem(.adaptive(minimum: 240), spacing: 16)
    ]
}

/// One thumbnail tile, pulled out of the grid so the compiler
/// type-checks a small expression instead of the whole sheet.
private struct ColoringThumb: View {
    let page: ColoringPage
    let isSelected: Bool
    let onPick: (ColoringPage) -> Void
    let onDismiss: () -> Void

    private var borderColor: Color {
        isSelected ? StudioTheme.artCoral : StudioTheme.borderSoft
    }

    private var borderWidth: CGFloat {
        isSelected ? 3.5 : 1.5
    }

    var body: some View {
        Button {
            onPick(page)
            onDismiss()
        } label: {
            VStack(spacing: 8) {
                SceneOutlineView(page: page)
                    .frame(height: 170)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 18)
                        .fill(Color.white))
                    .overlay(RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(borderColor, lineWidth: borderWidth))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                Text("\(page.emoji) \(page.title)")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(page.title)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}
