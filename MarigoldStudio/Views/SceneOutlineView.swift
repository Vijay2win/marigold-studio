import SwiftUI

/// Draws a coloring outline for a generated scene page. Design rules,
/// learned from looking at the first version: few elements, big
/// shapes, smooth curves everywhere, thick rounded strokes, and
/// closed regions a child can actually color inside. If it looks
/// busy, it is wrong.
///
/// `lineColor` and `lineWidthScale` let the caller make the outlines
/// heavier for the big canvas (see `CanvasInk`). The thumbnail picker
/// keeps the light default so small tiles do not turn into ink.
struct SceneOutlineView: View {
    let page: ColoringPage
    var lineWidthScale: CGFloat = 1
    var lineColor: Color? = nil

    private var resolvedLineColor: Color {
        lineColor ?? CanvasInk.swiftUIColor
    }
    private var uiLineColor: UIColor {
        UIColor(resolvedLineColor)
    }

    var body: some View {
        if case .classic(let template) = page.kind {
            TemplateOutlineView(template: template,
                                lineColor: resolvedLineColor,
                                lineWidthScale: lineWidthScale)
        } else if case .downloadedImage(let imageName) = page.kind {
            // Display downloaded Crayola artwork
            if let uiImage = UIImage(named: imageName),
               let cgImage = uiImage.cgImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .accessibilityLabel(page.title)
            } else {
                // Fallback to generated scene if image not found
                Canvas { context, size in
                    var scene = Scene(context: context, size: size, seed: page.seed,
                                      variant: page.title.unicodeScalars.reduce(0) { $0 + Int($1.value) })
                    scene.lineColor = uiLineColor
                    scene.lineWidthScale = lineWidthScale
                    scene.draw(kind: page.kind)
                }
            }
        } else {
            Canvas { context, size in
                var scene = Scene(context: context, size: size, seed: page.seed,
                                  variant: page.title.unicodeScalars.reduce(0) { $0 + Int($1.value) })
                scene.lineColor = uiLineColor
                scene.lineWidthScale = lineWidthScale
                scene.draw(kind: page.kind)
            }
        }
    }
}

/// Deterministic pseudo-random generator (same seed, same picture).
struct SeededRandom {
    private var state: UInt64
    init(seed: Int) { state = UInt64(bitPattern: Int64(seed)) &+ 0x9E3779B97F4A7C15 }
    mutating func next() -> Double {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Double((state >> 33) & 0xFFFFFF) / Double(0x1000000)
    }
    mutating func range(_ low: Double, _ high: Double) -> Double {
        low + next() * (high - low)
    }
    mutating func pick<T>(_ items: [T]) -> T {
        items[min(items.count - 1, Int(next() * Double(items.count)))]
    }
}

private struct Scene {
    var context: GraphicsContext
    let size: CGSize
    var rng: SeededRandom
    let variant: Int
    /// Ink for every line, and a multiplier so the same drawing can
    /// render thin in a thumbnail and heavy on the canvas.
    var lineColor: UIColor = CanvasInk.color
    var lineWidthScale: CGFloat = 1

    init(context: GraphicsContext, size: CGSize, seed: Int, variant: Int) {
        self.context = context
        self.size = size
        self.rng = SeededRandom(seed: seed)
        self.variant = variant
    }

    private var w: CGFloat { size.width }
    private var h: CGFloat { size.height }
    private var lineWidth: CGFloat { max(2.2, min(w, h) / 210) * lineWidthScale }
    private var ink: Color { Color(lineColor) }

    mutating func draw(kind: ColoringPage.Kind) {
        switch kind {
        case .landscape: landscape()
        case .garden: garden()
        case .ocean: ocean()
        case .animals: animals()
        case .city: city()
        case .space: space()
        case .mandala: mandala()
        case .quilt: quilt()
        case .classic: break
        case .downloadedImage: break  // Raster images rendered separately
        }
    }

    // MARK: Primitives (normalized coordinates 0...1)

    private func pt(_ x: Double, _ y: Double) -> CGPoint {
        CGPoint(x: w * x, y: h * y)
    }

    private mutating func stroke(_ path: Path) {
        context.stroke(path, with: .color(ink),
                       style: StrokeStyle(lineWidth: lineWidth,
                                          lineCap: .round, lineJoin: .round))
    }

    /// Fill a closed shape white first so background lines never cut
    /// through foreground objects. This is what makes scenes read.
    private mutating func fillWhite(_ path: Path) {
        context.fill(path, with: .color(.white))
    }

    private mutating func circle(_ x: Double, _ y: Double, _ r: Double,
                                 fill: Bool = false) {
        let rect = CGRect(x: w * x - w * r, y: h * y - w * r,
                          width: w * r * 2, height: w * r * 2)
        if fill { fillWhite(Path(ellipseIn: rect)) }
        stroke(Path(ellipseIn: rect))
    }

    private mutating func curve(_ points: [(Double, Double)],
                                close: Bool = false) {
        guard let first = points.first else { return }
        var p = Path()
        p.move(to: pt(first.0, first.1))
        for i in 1..<points.count {
            let prev = points[i - 1]
            let cur = points[i]
            let mid = ((prev.0 + cur.0) / 2, (prev.1 + cur.1) / 2)
            p.addQuadCurve(to: pt(mid.0, mid.1), control: pt(prev.0, prev.1))
            if i == points.count - 1 {
                p.addQuadCurve(to: pt(cur.0, cur.1), control: pt(mid.0, mid.1))
            }
        }
        if close { p.closeSubpath() }
        stroke(p)
    }

    private mutating func sun(x: Double, y: Double, r: Double) {
        circle(x, y, r)
        for i in 0..<8 {
            let a = Double(i) * .pi / 4
            var p = Path()
            p.move(to: pt(x + cos(a) * r * 1.3,
                          y + sin(a) * r * 1.3 * Double(w / h)))
            p.addLine(to: pt(x + cos(a) * r * 1.75,
                             y + sin(a) * r * 1.75 * Double(w / h)))
            stroke(p)
        }
        // friendly face
        circle(x - r * 0.35, y - r * 0.15, r * 0.09)
        circle(x + r * 0.35, y - r * 0.15, r * 0.09)
        curve([(x - r * 0.4, y + r * 0.25), (x, y + r * 0.5),
               (x + r * 0.4, y + r * 0.25)])
    }

    private mutating func cloud(x: Double, y: Double, s: Double) {
        var p = Path()
        p.move(to: pt(x - s, y + s * 0.4))
        p.addArc(center: pt(x - s * 0.55, y + s * 0.1), radius: w * s * 0.42,
                 startAngle: .degrees(160), endAngle: .degrees(300),
                 clockwise: false)
        p.addArc(center: pt(x - s * 0.05, y - s * 0.15), radius: w * s * 0.52,
                 startAngle: .degrees(210), endAngle: .degrees(330),
                 clockwise: false)
        p.addArc(center: pt(x + s * 0.55, y + s * 0.08), radius: w * s * 0.4,
                 startAngle: .degrees(240), endAngle: .degrees(25),
                 clockwise: false)
        p.addLine(to: pt(x - s, y + s * 0.4))
        fillWhite(p)
        stroke(p)
    }

    private mutating func bird(x: Double, y: Double, s: Double) {
        curve([(x - s, y), (x - s * 0.45, y - s * 0.55), (x, y),
               (x + s * 0.45, y - s * 0.55), (x + s, y)])
    }

    /// One smooth hill band closed to the bottom: a big colorable area.
    private mutating func hillBand(top: Double, lift: Double) {
        curve([(-0.02, top + lift), (0.22, top - lift), (0.48, top + lift * 0.4),
               (0.74, top - lift), (1.02, top + lift * 0.6),
               (1.02, 1.02), (-0.02, 1.02)], close: true)
    }

    private mutating func mountain(x: Double, base: Double,
                                   width: Double, height: Double) {
        curve([(x - width / 2, base), (x - width * 0.22, base - height * 0.55),
               (x, base - height), (x + width * 0.22, base - height * 0.55),
               (x + width / 2, base)])
        // gentle snow line
        curve([(x - width * 0.14, base - height * 0.72),
               (x - width * 0.05, base - height * 0.64),
               (x + width * 0.04, base - height * 0.72),
               (x + width * 0.13, base - height * 0.65)])
    }

    private mutating func tree(x: Double, base: Double, height: Double) {
        // trunk
        curve([(x - 0.02, base), (x - 0.014, base - height * 0.4),
               (x + 0.014, base - height * 0.4), (x + 0.02, base)])
        // one big round canopy, filled white over the background
        let cy = base - height * 0.68
        let r = height * 0.34
        circle(x, cy, r, fill: true)
        circle(x - r * 0.4, cy - r * 0.15, 0.012)
        circle(x + r * 0.35, cy + r * 0.12, 0.012)
        circle(x + r * 0.02, cy - r * 0.45, 0.012)
    }

    private mutating func pine(x: Double, base: Double, height: Double) {
        curve([(x - 0.014, base), (x - 0.01, base - height * 0.16),
               (x + 0.01, base - height * 0.16), (x + 0.014, base)])
        for i in 0..<3 {
            let y = base - height * (0.14 + Double(i) * 0.26)
            let half = 0.055 * (1 - Double(i) * 0.24)
            curve([(x - half, y), (x - half * 0.4, y - height * 0.16),
                   (x, y - height * 0.34), (x + half * 0.4, y - height * 0.16),
                   (x + half, y), (x, y + height * 0.05), (x - half, y)],
                  close: true)
        }
    }

    private mutating func house(x: Double, base: Double, s: Double) {
        let half = 0.085 * s
        // walls with rounded corners
        var walls = Path()
        walls.addRoundedRect(
            in: CGRect(x: w * (x - half), y: h * (base - 0.17 * s),
                       width: w * half * 2, height: h * 0.17 * s),
            cornerSize: CGSize(width: 10, height: 10))
        fillWhite(walls)
        stroke(walls)
        // chimney first, so the roof overlaps its base
        var chimney = Path()
        chimney.addRect(CGRect(x: w * (x + half * 0.42),
                               y: h * (base - 0.34 * s),
                               width: w * half * 0.34, height: h * 0.13 * s))
        fillWhite(chimney)
        stroke(chimney)
        circle(x + half * 0.59, base - 0.385 * s, 0.018 * s)
        // curved roof as a closed filled shape sitting on the walls
        var roof = Path()
        roof.move(to: pt(x - half * 1.28, base - 0.165 * s))
        roof.addQuadCurve(to: pt(x, base - 0.325 * s),
                          control: pt(x - half * 0.55, base - 0.29 * s))
        roof.addQuadCurve(to: pt(x + half * 1.28, base - 0.165 * s),
                          control: pt(x + half * 0.55, base - 0.29 * s))
        roof.closeSubpath()
        fillWhite(roof)
        stroke(roof)
        // arched door
        curve([(x - 0.026 * s, base), (x - 0.026 * s, base - 0.085 * s),
               (x, base - 0.115 * s), (x + 0.026 * s, base - 0.085 * s),
               (x + 0.026 * s, base)])
        circle(x + 0.014 * s, base - 0.05 * s, 0.005)
        // two round windows
        circle(x - half * 0.58, base - 0.105 * s, 0.021 * s)
        circle(x + half * 0.58, base - 0.105 * s, 0.021 * s)
    }

    private mutating func flower(x: Double, base: Double, s: Double) {
        curve([(x, base), (x + 0.008 * s, base - 0.05 * s),
               (x, base - 0.09 * s)])
        curve([(x, base - 0.04 * s), (x - 0.03 * s, base - 0.055 * s),
               (x - 0.012 * s, base - 0.025 * s)])
        for i in 0..<5 {
            let a = Double(i) * 2 * .pi / 5 - .pi / 2
            circle(x + cos(a) * 0.02 * s,
                   base - 0.115 * s + sin(a) * 0.02 * s, 0.017 * s)
        }
        circle(x, base - 0.115 * s, 0.012 * s)
    }

    private mutating func fewFlowers(base: Double, count: Int) {
        for _ in 0..<count {
            flower(x: rng.range(0.06, 0.94),
                   base: base + rng.range(0, 0.07),
                   s: rng.range(0.85, 1.25))
        }
    }

    private mutating func butterfly(x: Double, y: Double, s: Double) {
        curve([(x, y), (x - s, y - s * 0.7), (x - s * 1.1, y + s * 0.1),
               (x, y + s * 0.25)])
        curve([(x, y), (x + s, y - s * 0.7), (x + s * 1.1, y + s * 0.1),
               (x, y + s * 0.25)])
        curve([(x, y - s * 0.35), (x, y + s * 0.6)])
        circle(x, y - s * 0.45, s * 0.22)
    }

    // MARK: Detail layers (the rich coloring-book look: pattern
    // inside big shapes, organized, never random clutter)

    private mutating func grassTufts(base: Double, count: Int) {
        for _ in 0..<count {
            let x = rng.range(0.03, 0.97)
            let y = base + rng.range(0, 0.06)
            curve([(x, y), (x - 0.01, y - 0.035)])
            curve([(x + 0.012, y), (x + 0.012, y - 0.045)])
            curve([(x + 0.024, y), (x + 0.034, y - 0.035)])
        }
    }

    private mutating func leafCircles(x: Double, y: Double, r: Double) {
        for _ in 0..<9 {
            let a = rng.range(0, 2 * .pi)
            let d = rng.range(0.15, 0.78) * r
            circle(x + cos(a) * d, y + sin(a) * d * Double(w / h),
                   rng.range(0.014, 0.026))
        }
    }

    private mutating func stonePath(fromX: Double, fromY: Double) {
        for i in 0..<4 {
            let y = fromY + Double(i) * 0.035
            let x = fromX + Double(i) * 0.018
            var stone = Path()
            stone.addEllipse(in: CGRect(x: w * (x - 0.035), y: h * y,
                                        width: w * (0.07 + Double(i) * 0.012),
                                        height: h * 0.028))
            stroke(stone)
        }
    }

    private mutating func fence(y: Double, from: Double, to: Double) {
        curve([(from, y), (to, y)])
        curve([(from, y + 0.04), (to, y + 0.04)])
        var x = from
        while x <= to {
            curve([(x, y - 0.025), (x + 0.008, y - 0.04),
                   (x + 0.016, y - 0.025), (x + 0.016, y + 0.06),
                   (x, y + 0.06), (x, y - 0.025)], close: true)
            x += 0.05
        }
    }

    private mutating func castle(x: Double, base: Double, s: Double) {
        // two towers + center keep, battlements, flags, arched gate
        for (tx, th) in [(x - 0.13 * s, 0.34 * s), (x + 0.13 * s, 0.34 * s),
                         (x, 0.44 * s)] {
            var tower = Path()
            tower.addRect(CGRect(x: w * (tx - 0.045 * s),
                                 y: h * (base - th),
                                 width: w * 0.09 * s, height: h * th))
            fillWhite(tower)
            stroke(tower)
            for i in 0..<3 {
                let bx = tx - 0.045 * s + Double(i) * 0.032 * s
                var merlon = Path()
                merlon.addRect(CGRect(x: w * bx, y: h * (base - th - 0.03 * s),
                                      width: w * 0.02 * s, height: h * 0.03 * s))
                fillWhite(merlon)
                stroke(merlon)
            }
            curve([(tx, base - th - 0.03 * s), (tx, base - th - 0.11 * s)])
            curve([(tx, base - th - 0.11 * s), (tx + 0.045 * s, base - th - 0.085 * s),
                   (tx, base - th - 0.06 * s)], close: true)
            circle(tx, base - th + 0.09 * s, 0.016 * s)
            curve([(tx - 0.016 * s, base - th + 0.16 * s),
                   (tx - 0.016 * s, base - th + 0.22 * s),
                   (tx + 0.016 * s, base - th + 0.22 * s),
                   (tx + 0.016 * s, base - th + 0.16 * s)])
        }
        var wall = Path()
        wall.addRect(CGRect(x: w * (x - 0.13 * s), y: h * (base - 0.2 * s),
                            width: w * 0.26 * s, height: h * 0.2 * s))
        fillWhite(wall)
        stroke(wall)
        curve([(x - 0.04 * s, base), (x - 0.04 * s, base - 0.11 * s),
               (x, base - 0.16 * s), (x + 0.04 * s, base - 0.11 * s),
               (x + 0.04 * s, base)])
        curve([(x, base - 0.155 * s), (x, base)])
    }

    // MARK: Scenes (big shapes, rich detail inside them)

    private mutating func landscape() {
        sun(x: rng.pick([0.15, 0.85]), y: 0.17, r: 0.055)
        cloud(x: 0.42, y: 0.14, s: 0.085)
        bird(x: 0.62, y: 0.22, s: 0.032)
        mountain(x: 0.3, base: 0.64, width: 0.55, height: 0.4)
        mountain(x: 0.72, base: 0.64, width: 0.5, height: 0.32)
        hillBand(top: 0.7, lift: 0.05)
        if variant % 3 == 0 {
            castle(x: 0.42, base: 0.95, s: 1.05)
        } else {
            house(x: 0.38, base: 0.94, s: 1.15)
        }
        tree(x: 0.72, base: 0.94, height: 0.36)
        leafCircles(x: 0.72, y: 0.94 - 0.36 * 0.68, r: 0.11)
        pine(x: 0.13, base: 0.95, height: 0.3)
        fence(y: 0.88, from: 0.8, to: 0.98)
        stonePath(fromX: 0.4, fromY: 0.95)
        grassTufts(base: 0.94, count: 10)
        fewFlowers(base: 0.93, count: 7)
        butterfly(x: 0.58, y: 0.42, s: 0.04)
    }

    private mutating func garden() {
        sun(x: 0.86, y: 0.16, r: 0.052)
        cloud(x: 0.2, y: 0.14, s: 0.08)
        hillBand(top: 0.52, lift: 0.06)
        tree(x: 0.15, base: 0.8, height: 0.46)
        tree(x: 0.87, base: 0.78, height: 0.4)
        // one big flower bed arch
        curve([(0.36, 0.92), (0.37, 0.6), (0.5, 0.46), (0.63, 0.6),
               (0.64, 0.92)])
        butterfly(x: 0.68, y: 0.36, s: 0.045)
        butterfly(x: 0.3, y: 0.3, s: 0.035)
        leafCircles(x: 0.15, y: 0.8 - 0.46 * 0.68, r: 0.13)
        leafCircles(x: 0.87, y: 0.78 - 0.4 * 0.68, r: 0.12)
        fence(y: 0.84, from: 0.02, to: 0.3)
        fence(y: 0.84, from: 0.7, to: 0.98)
        stonePath(fromX: 0.5, fromY: 0.93)
        grassTufts(base: 0.92, count: 12)
        fewFlowers(base: 0.9, count: 10)
    }

    private mutating func ocean() {
        sun(x: 0.15, y: 0.16, r: 0.052)
        cloud(x: 0.55, y: 0.13, s: 0.085)
        bird(x: 0.78, y: 0.2, s: 0.03)
        // sailboat
        curve([(0.32, 0.58), (0.54, 0.58), (0.48, 0.68), (0.38, 0.68),
               (0.32, 0.58)], close: true)
        curve([(0.43, 0.58), (0.43, 0.3)])
        curve([(0.445, 0.33), (0.445, 0.55), (0.56, 0.55), (0.445, 0.33)],
              close: true)
        curve([(0.415, 0.36), (0.415, 0.55), (0.32, 0.55), (0.415, 0.36)],
              close: true)
        // lighthouse: tapered tower, stripes, lamp room, rock base
        var tower = Path()
        tower.move(to: pt(0.805, 0.68))
        tower.addLine(to: pt(0.84, 0.4))
        tower.addLine(to: pt(0.91, 0.4))
        tower.addLine(to: pt(0.945, 0.68))
        tower.closeSubpath()
        fillWhite(tower)
        stroke(tower)
        curve([(0.828, 0.56), (0.922, 0.56)])
        curve([(0.838, 0.47), (0.912, 0.47)])
        var lamp = Path()
        lamp.addRoundedRect(in: CGRect(x: w * 0.845, y: h * 0.325,
                                       width: w * 0.06, height: h * 0.075),
                            cornerSize: CGSize(width: 8, height: 8))
        fillWhite(lamp)
        stroke(lamp)
        curve([(0.83, 0.33), (0.875, 0.27), (0.92, 0.33)])
        curve([(0.77, 0.72), (0.83, 0.66), (0.92, 0.66), (0.98, 0.72)])
        // three gentle wave bands
        bird(x: 0.66, y: 0.26, s: 0.026)
        for row in 0..<3 {
            let y = 0.74 + Double(row) * 0.09
            curve([(-0.02, y), (0.14, y - 0.045), (0.3, y), (0.46, y - 0.045),
                   (0.62, y), (0.78, y - 0.045), (0.94, y), (1.02, y - 0.03)])
        }
        // fish between the waves
        for (fx, fy) in [(0.18, 0.82), (0.55, 0.9), (0.8, 0.84)] {
            curve([(fx - 0.045, fy), (fx, fy - 0.035), (fx + 0.045, fy),
                   (fx, fy + 0.035), (fx - 0.045, fy)], close: true)
            curve([(fx + 0.045, fy), (fx + 0.075, fy - 0.03),
                   (fx + 0.075, fy + 0.03), (fx + 0.045, fy)], close: true)
            circle(fx - 0.022, fy - 0.006, 0.006)
        }
    }

    private mutating func animals() {
        switch variant % 18 {
        case 1: tigerFace(); return
        case 2: owl(); return
        case 3: sheep(); return
        case 4: fox(); return
        case 5: peacock(); return
        case 6: cat(); return
        case 7: unicorn(); return
        case 8: panda(); return
        case 9: penguin(); return
        case 10: turtle(); return
        case 11: mermaid(); return
        case 12: dog(); return
        case 13: bunny(); return
        case 14: giraffe(); return
        case 15: dinosaur(); return
        case 16: lion(); return
        case 17: bear(); return
        default: break
        }
        sun(x: 0.86, y: 0.16, r: 0.05)
        cloud(x: 0.22, y: 0.13, s: 0.075)
        hillBand(top: 0.62, lift: 0.05)
        tree(x: 0.12, base: 0.88, height: 0.42)
        // elephant: one smooth body, big ear, curving trunk
        var bodyFill = Path()
        bodyFill.addEllipse(in: CGRect(x: w * 0.355, y: h * 0.38,
                                       width: w * 0.365, height: h * 0.385))
        fillWhite(bodyFill)
        curve([(0.36, 0.52), (0.42, 0.4), (0.58, 0.37), (0.68, 0.44),
               (0.72, 0.56), (0.7, 0.72), (0.62, 0.76), (0.44, 0.76),
               (0.36, 0.68), (0.36, 0.52)], close: true)
        circle(0.7, 0.52, 0.085, fill: true)
        circle(0.665, 0.54, 0.042)
        curve([(0.775, 0.56), (0.81, 0.68), (0.79, 0.8), (0.74, 0.82)])
        circle(0.715, 0.49, 0.009)
        for lx in [0.42, 0.58] {
            curve([(lx, 0.75), (lx, 0.9), (lx + 0.055, 0.9), (lx + 0.055, 0.75)])
        }
        curve([(0.36, 0.54), (0.32, 0.66), (0.33, 0.74)])
        fewFlowers(base: 0.9, count: 5)
    }

    private mutating func tigerFace() {
        sun(x: 0.88, y: 0.14, r: 0.045)
        // ears
        circle(0.3, 0.24, 0.075, fill: true)
        circle(0.7, 0.24, 0.075, fill: true)
        circle(0.3, 0.24, 0.038)
        circle(0.7, 0.24, 0.038)
        // big face
        var face = Path()
        face.addEllipse(in: CGRect(x: w * 0.24, y: h * 0.16,
                                   width: w * 0.52, height: h * 0.72))
        fillWhite(face)
        stroke(face)
        // stripes
        for (sx, sy, ex, ey) in [(0.5, 0.18, 0.5, 0.3), (0.4, 0.2, 0.43, 0.31),
                                 (0.6, 0.2, 0.57, 0.31), (0.27, 0.42, 0.38, 0.47),
                                 (0.73, 0.42, 0.62, 0.47), (0.28, 0.58, 0.39, 0.58),
                                 (0.72, 0.58, 0.61, 0.58)] {
            curve([(sx, sy), ((sx + ex) / 2, (sy + ey) / 2 + 0.015), (ex, ey)])
        }
        // eyes, nose, muzzle, whiskers
        circle(0.41, 0.44, 0.032)
        circle(0.59, 0.44, 0.032)
        circle(0.41, 0.44, 0.013)
        circle(0.59, 0.44, 0.013)
        curve([(0.465, 0.6), (0.535, 0.6), (0.5, 0.66), (0.465, 0.6)], close: true)
        curve([(0.5, 0.66), (0.5, 0.71)])
        curve([(0.5, 0.71), (0.45, 0.75), (0.41, 0.72)])
        curve([(0.5, 0.71), (0.55, 0.75), (0.59, 0.72)])
        for side in [-1.0, 1.0] {
            for i in 0..<3 {
                let y = 0.63 + Double(i) * 0.045
                curve([(0.5 + side * 0.07, y), (0.5 + side * 0.2, y - 0.02)])
            }
        }
        grassTufts(base: 0.94, count: 8)
        fewFlowers(base: 0.93, count: 5)
    }

    private mutating func owl() {
        cloud(x: 0.18, y: 0.13, s: 0.07)
        circle(0.86, 0.16, 0.055)
        circle(0.84, 0.14, 0.014)
        // branch with leaves
        curve([(0.08, 0.82), (0.5, 0.76), (0.94, 0.8)])
        curve([(0.08, 0.86), (0.5, 0.8), (0.94, 0.84)])
        leafCircles(x: 0.16, y: 0.72, r: 0.09)
        leafCircles(x: 0.86, y: 0.7, r: 0.09)
        // body
        var body = Path()
        body.addEllipse(in: CGRect(x: w * 0.34, y: h * 0.2,
                                   width: w * 0.32, height: h * 0.58))
        fillWhite(body)
        stroke(body)
        // ear tufts
        curve([(0.38, 0.26), (0.34, 0.14), (0.45, 0.21)])
        curve([(0.62, 0.26), (0.66, 0.14), (0.55, 0.21)])
        // big eyes
        circle(0.45, 0.38, 0.055)
        circle(0.55, 0.38, 0.055)
        circle(0.45, 0.38, 0.024)
        circle(0.55, 0.38, 0.024)
        curve([(0.475, 0.47), (0.525, 0.47), (0.5, 0.52), (0.475, 0.47)],
              close: true)
        // belly scallops + wings
        for row in 0..<3 {
            for col in 0..<3 {
                let x = 0.44 + Double(col) * 0.06
                let y = 0.58 + Double(row) * 0.07
                curve([(x - 0.028, y), (x, y + 0.035), (x + 0.028, y)])
            }
        }
        curve([(0.36, 0.42), (0.31, 0.62), (0.38, 0.72)])
        curve([(0.64, 0.42), (0.69, 0.62), (0.62, 0.72)])
        curve([(0.45, 0.78), (0.45, 0.83)])
        curve([(0.55, 0.78), (0.55, 0.83)])
    }

    private mutating func sheep() {
        sun(x: 0.14, y: 0.16, r: 0.05)
        cloud(x: 0.6, y: 0.13, s: 0.08)
        hillBand(top: 0.66, lift: 0.05)
        fence(y: 0.72, from: 0.02, to: 0.3)
        fence(y: 0.72, from: 0.72, to: 0.98)
        // woolly body: overlapping scallop circles
        for i in 0..<14 {
            let a = Double(i) / 14 * 2 * .pi
            circle(0.48 + cos(a) * 0.17, 0.56 + sin(a) * 0.15, 0.055,
                   fill: true)
        }
        var body = Path()
        body.addEllipse(in: CGRect(x: w * 0.32, y: h * 0.42,
                                   width: w * 0.32, height: h * 0.28))
        fillWhite(body)
        for i in 0..<8 {
            circle(rng.range(0.38, 0.58), rng.range(0.48, 0.64), 0.032)
        }
        // face + ears + topknot
        circle(0.68, 0.52, 0.07, fill: true)
        circle(0.655, 0.5, 0.011)
        circle(0.705, 0.5, 0.011)
        curve([(0.665, 0.57), (0.68, 0.59), (0.695, 0.57)])
        circle(0.615, 0.47, 0.03, fill: true)
        circle(0.745, 0.47, 0.03, fill: true)
        circle(0.68, 0.435, 0.038, fill: true)
        for lx in [0.4, 0.54] {
            curve([(lx, 0.68), (lx, 0.86), (lx + 0.04, 0.86), (lx + 0.04, 0.68)])
        }
        grassTufts(base: 0.9, count: 12)
        fewFlowers(base: 0.89, count: 7)
    }

    private mutating func fox() {
        sun(x: 0.86, y: 0.15, r: 0.048)
        hillBand(top: 0.7, lift: 0.05)
        pine(x: 0.12, base: 0.88, height: 0.42)
        pine(x: 0.9, base: 0.88, height: 0.36)
        // ears
        curve([(0.36, 0.34), (0.33, 0.14), (0.47, 0.26)], close: true)
        curve([(0.64, 0.34), (0.67, 0.14), (0.53, 0.26)], close: true)
        curve([(0.375, 0.3), (0.36, 0.19), (0.44, 0.26)])
        curve([(0.625, 0.3), (0.64, 0.19), (0.56, 0.26)])
        // face with cheek points
        curve([(0.35, 0.32), (0.32, 0.52), (0.4, 0.72), (0.5, 0.8),
               (0.6, 0.72), (0.68, 0.52), (0.65, 0.32), (0.5, 0.26),
               (0.35, 0.32)], close: true)
        curve([(0.36, 0.56), (0.44, 0.66), (0.5, 0.68), (0.56, 0.66),
               (0.64, 0.56)])
        circle(0.43, 0.46, 0.026)
        circle(0.57, 0.46, 0.026)
        circle(0.43, 0.46, 0.011)
        circle(0.57, 0.46, 0.011)
        curve([(0.47, 0.66), (0.53, 0.66), (0.5, 0.71), (0.47, 0.66)],
              close: true)
        grassTufts(base: 0.92, count: 10)
        fewFlowers(base: 0.91, count: 6)
    }

    private mutating func peacock() {
        sun(x: 0.12, y: 0.14, r: 0.045)
        hillBand(top: 0.82, lift: 0.03)
        // fan of tail feathers with eye spots
        for i in 0..<9 {
            let a = Double(i) / 8 * .pi
            let ex = 0.5 + cos(a) * 0.36
            let ey = 0.78 - sin(a) * 0.52
            curve([(0.5, 0.78), ((0.5 + ex) / 2, (0.78 + ey) / 2), (ex, ey)])
            circle(ex, ey, 0.045, fill: true)
            circle(ex, ey, 0.024)
            circle(ex, ey, 0.01)
        }
        // body, neck, head, crest
        var body = Path()
        body.addEllipse(in: CGRect(x: w * 0.44, y: h * 0.62,
                                   width: w * 0.12, height: h * 0.2))
        fillWhite(body)
        stroke(body)
        curve([(0.485, 0.64), (0.485, 0.5)])
        curve([(0.515, 0.64), (0.515, 0.5)])
        circle(0.5, 0.46, 0.038, fill: true)
        circle(0.512, 0.45, 0.008)
        curve([(0.535, 0.46), (0.57, 0.48), (0.535, 0.5)])
        for dx in [-0.03, 0.0, 0.03] {
            curve([(0.5, 0.43), (0.5 + dx, 0.36)])
            circle(0.5 + dx, 0.345, 0.014)
        }
        curve([(0.48, 0.82), (0.48, 0.9)])
        curve([(0.52, 0.82), (0.52, 0.9)])
        grassTufts(base: 0.92, count: 10)
        fewFlowers(base: 0.91, count: 6)
    }

    private mutating func cat() {
        sun(x: 0.88, y: 0.14, r: 0.045)
        // tail curling up
        curve([(0.66, 0.78), (0.82, 0.72), (0.84, 0.5), (0.76, 0.42)])
        curve([(0.62, 0.82), (0.76, 0.76), (0.78, 0.56)])
        // body + head
        var body = Path()
        body.addEllipse(in: CGRect(x: w * 0.34, y: h * 0.52,
                                   width: w * 0.32, height: h * 0.36))
        fillWhite(body); stroke(body)
        curve([(0.37, 0.36), (0.35, 0.18), (0.46, 0.27)], close: true)
        curve([(0.63, 0.36), (0.65, 0.18), (0.54, 0.27)], close: true)
        circle(0.5, 0.4, 0.115, fill: true)
        circle(0.46, 0.39, 0.02); circle(0.54, 0.39, 0.02)
        circle(0.46, 0.39, 0.008); circle(0.54, 0.39, 0.008)
        curve([(0.485, 0.45), (0.515, 0.45), (0.5, 0.475), (0.485, 0.45)],
              close: true)
        curve([(0.5, 0.475), (0.5, 0.5)])
        curve([(0.5, 0.5), (0.47, 0.525), (0.445, 0.51)])
        curve([(0.5, 0.5), (0.53, 0.525), (0.555, 0.51)])
        for side in [-1.0, 1.0] {
            for i in 0..<3 {
                let y = 0.45 + Double(i) * 0.035
                curve([(0.5 + side * 0.06, y), (0.5 + side * 0.16, y - 0.015)])
            }
        }
        // stripes + paws + collar bell
        for sx in [0.42, 0.5, 0.58] {
            curve([(sx, 0.56), (sx, 0.63)])
        }
        circle(0.5, 0.545, 0.02)
        curve([(0.4, 0.88), (0.4, 0.8), (0.47, 0.8), (0.47, 0.88)])
        curve([(0.53, 0.88), (0.53, 0.8), (0.6, 0.8), (0.6, 0.88)])
        grassTufts(base: 0.92, count: 8)
        fewFlowers(base: 0.91, count: 5)
    }

    private mutating func unicorn() {
        cloud(x: 0.2, y: 0.14, s: 0.07)
        // rainbow arcs behind
        for i in 0..<4 {
            let r = 0.3 + Double(i) * 0.055
            var arc = Path()
            arc.addArc(center: pt(0.5, 0.88), radius: w * r,
                       startAngle: .degrees(180), endAngle: .degrees(0),
                       clockwise: false)
            stroke(arc)
        }
        // head profile-ish front, horn, mane waves
        curve([(0.44, 0.3), (0.5, 0.08), (0.56, 0.3)], close: true)
        curve([(0.47, 0.22), (0.53, 0.22)])
        curve([(0.485, 0.15), (0.515, 0.15)])
        var head = Path()
        head.addEllipse(in: CGRect(x: w * 0.37, y: h * 0.28,
                                   width: w * 0.26, height: h * 0.42))
        fillWhite(head); stroke(head)
        curve([(0.39, 0.34), (0.34, 0.18), (0.44, 0.27)], close: true)
        curve([(0.61, 0.34), (0.66, 0.18), (0.56, 0.27)], close: true)
        // flowing mane both sides
        for side in [-1.0, 1.0] {
            curve([(0.5 + side * 0.11, 0.32), (0.5 + side * 0.2, 0.45),
                   (0.5 + side * 0.14, 0.58), (0.5 + side * 0.21, 0.72),
                   (0.5 + side * 0.13, 0.84)])
            curve([(0.5 + side * 0.08, 0.36), (0.5 + side * 0.15, 0.5),
                   (0.5 + side * 0.1, 0.64), (0.5 + side * 0.16, 0.78)])
        }
        circle(0.455, 0.46, 0.022); circle(0.545, 0.46, 0.022)
        circle(0.455, 0.46, 0.009); circle(0.545, 0.46, 0.009)
        circle(0.47, 0.62, 0.011); circle(0.53, 0.62, 0.011)
        curve([(0.46, 0.68), (0.5, 0.71), (0.54, 0.68)])
        // stars
        for (sx, sy) in [(0.18, 0.4), (0.82, 0.38), (0.24, 0.66), (0.78, 0.64)] {
            curve([(sx, sy - 0.035), (sx + 0.012, sy - 0.012),
                   (sx + 0.035, sy), (sx + 0.012, sy + 0.012),
                   (sx, sy + 0.035), (sx - 0.012, sy + 0.012),
                   (sx - 0.035, sy), (sx - 0.012, sy - 0.012),
                   (sx, sy - 0.035)], close: true)
        }
    }

    private mutating func panda() {
        cloud(x: 0.82, y: 0.13, s: 0.07)
        // bamboo stalks
        for bx in [0.12, 0.2, 0.82, 0.9] {
            curve([(bx, 0.95), (bx, 0.2)])
            curve([(bx + 0.035, 0.95), (bx + 0.035, 0.2)])
            for by in [0.35, 0.55, 0.75] {
                curve([(bx, by), (bx + 0.035, by)])
            }
            curve([(bx + 0.017, 0.24), (bx - 0.05, 0.16)])
            curve([(bx + 0.017, 0.3), (bx + 0.08, 0.22)])
        }
        circle(0.36, 0.26, 0.07, fill: true)
        circle(0.64, 0.26, 0.07, fill: true)
        circle(0.5, 0.44, 0.17, fill: true)
        // eye patches
        var patchL = Path()
        patchL.addEllipse(in: CGRect(x: w * 0.405, y: h * 0.37,
                                     width: w * 0.07, height: h * 0.11))
        stroke(patchL)
        var patchR = Path()
        patchR.addEllipse(in: CGRect(x: w * 0.525, y: h * 0.37,
                                     width: w * 0.07, height: h * 0.11))
        stroke(patchR)
        circle(0.44, 0.425, 0.014); circle(0.56, 0.425, 0.014)
        curve([(0.475, 0.52), (0.525, 0.52), (0.5, 0.56), (0.475, 0.52)],
              close: true)
        curve([(0.5, 0.56), (0.5, 0.59)])
        curve([(0.5, 0.59), (0.465, 0.62), (0.44, 0.6)])
        curve([(0.5, 0.59), (0.535, 0.62), (0.56, 0.6)])
        // body + arms holding bamboo
        var body = Path()
        body.addEllipse(in: CGRect(x: w * 0.36, y: h * 0.6,
                                   width: w * 0.28, height: h * 0.32))
        fillWhite(body); stroke(body)
        circle(0.5, 0.76, 0.085)
        curve([(0.38, 0.66), (0.3, 0.78), (0.36, 0.84)])
        curve([(0.62, 0.66), (0.7, 0.78), (0.64, 0.84)])
        grassTufts(base: 0.94, count: 8)
    }

    private mutating func penguin() {
        circle(0.86, 0.15, 0.05)
        // snow hills + flakes
        hillBand(top: 0.8, lift: 0.04)
        for _ in 0..<12 {
            let x = rng.range(0.05, 0.95), y = rng.range(0.06, 0.6)
            curve([(x - 0.018, y), (x + 0.018, y)])
            curve([(x, y - 0.018), (x, y + 0.018)])
        }
        // body, belly, flippers, feet, scarf
        var body = Path()
        body.addEllipse(in: CGRect(x: w * 0.36, y: h * 0.18,
                                   width: w * 0.28, height: h * 0.66))
        fillWhite(body); stroke(body)
        var belly = Path()
        belly.addEllipse(in: CGRect(x: w * 0.415, y: h * 0.4,
                                    width: w * 0.17, height: h * 0.42))
        stroke(belly)
        curve([(0.37, 0.42), (0.28, 0.6), (0.35, 0.68)])
        curve([(0.63, 0.42), (0.72, 0.6), (0.65, 0.68)])
        circle(0.46, 0.32, 0.02); circle(0.54, 0.32, 0.02)
        circle(0.46, 0.32, 0.008); circle(0.54, 0.32, 0.008)
        curve([(0.47, 0.37), (0.53, 0.37), (0.5, 0.41), (0.47, 0.37)],
              close: true)
        curve([(0.4, 0.44), (0.5, 0.47), (0.6, 0.44)])
        curve([(0.4, 0.48), (0.5, 0.51), (0.6, 0.48)])
        curve([(0.56, 0.47), (0.58, 0.6), (0.63, 0.6), (0.61, 0.46)])
        curve([(0.42, 0.86), (0.38, 0.9), (0.47, 0.9), (0.46, 0.86)])
        curve([(0.54, 0.86), (0.53, 0.9), (0.62, 0.9), (0.58, 0.86)])
    }

    private mutating func turtle() {
        sun(x: 0.13, y: 0.15, r: 0.048)
        // underwater plants + bubbles
        for px in [0.1, 0.18, 0.86, 0.93] {
            curve([(px, 0.95), (px - 0.03, 0.78), (px + 0.02, 0.62)])
            curve([(px + 0.03, 0.95), (px, 0.8), (px + 0.05, 0.66)])
        }
        for (bx, by, br) in [(0.78, 0.3, 0.025), (0.84, 0.2, 0.018),
                             (0.2, 0.32, 0.02), (0.26, 0.22, 0.014)] {
            circle(bx, by, br)
        }
        // shell with pattern
        var shell = Path()
        shell.addEllipse(in: CGRect(x: w * 0.28, y: h * 0.34,
                                    width: w * 0.44, height: h * 0.4))
        fillWhite(shell); stroke(shell)
        circle(0.5, 0.54, 0.085)
        for (cx, cy) in [(0.38, 0.46), (0.62, 0.46), (0.38, 0.63),
                         (0.62, 0.63), (0.5, 0.4), (0.5, 0.68)] {
            circle(cx, cy, 0.045)
        }
        // head + flippers
        circle(0.78, 0.48, 0.065, fill: true)
        circle(0.8, 0.46, 0.011)
        curve([(0.79, 0.52), (0.82, 0.54), (0.845, 0.51)])
        curve([(0.36, 0.72), (0.28, 0.84), (0.4, 0.86)])
        curve([(0.64, 0.72), (0.6, 0.86), (0.72, 0.84)])
        curve([(0.3, 0.44), (0.2, 0.38), (0.24, 0.52)])
        // little fish
        for (fx, fy) in [(0.16, 0.55), (0.86, 0.68)] {
            curve([(fx - 0.04, fy), (fx, fy - 0.03), (fx + 0.04, fy),
                   (fx, fy + 0.03), (fx - 0.04, fy)], close: true)
            circle(fx - 0.018, fy - 0.005, 0.005)
        }
    }

    private mutating func mermaid() {
        // bubbles + seaweed + shells
        for (bx, by, br) in [(0.2, 0.25, 0.028), (0.27, 0.15, 0.018),
                             (0.8, 0.3, 0.024), (0.86, 0.18, 0.016)] {
            circle(bx, by, br)
        }
        for px in [0.1, 0.88] {
            curve([(px, 0.95), (px - 0.03, 0.76), (px + 0.02, 0.58)])
            curve([(px + 0.035, 0.95), (px, 0.78), (px + 0.05, 0.62)])
        }
        // hair waves
        curve([(0.42, 0.3), (0.34, 0.42), (0.4, 0.54), (0.35, 0.66)])
        curve([(0.58, 0.3), (0.66, 0.42), (0.6, 0.54), (0.65, 0.66)])
        circle(0.5, 0.32, 0.085, fill: true)
        circle(0.472, 0.31, 0.013); circle(0.528, 0.31, 0.013)
        curve([(0.475, 0.37), (0.5, 0.395), (0.525, 0.37)])
        // starfish hair clip
        curve([(0.565, 0.22), (0.577, 0.245), (0.6, 0.245), (0.583, 0.26),
               (0.59, 0.285), (0.565, 0.27), (0.54, 0.285), (0.547, 0.26),
               (0.53, 0.245), (0.553, 0.245), (0.565, 0.22)], close: true)
        // body + arms
        curve([(0.46, 0.42), (0.45, 0.58), (0.55, 0.58), (0.54, 0.42)])
        curve([(0.46, 0.46), (0.36, 0.56), (0.33, 0.5)])
        curve([(0.54, 0.46), (0.64, 0.56), (0.67, 0.5)])
        // tail with scale scallops + fin
        curve([(0.45, 0.58), (0.44, 0.74), (0.52, 0.84), (0.62, 0.8)])
        curve([(0.55, 0.58), (0.58, 0.72), (0.66, 0.78)])
        for row in 0..<3 {
            for col in 0..<2 {
                let x = 0.485 + Double(col) * 0.055 + Double(row) * 0.02
                let y = 0.63 + Double(row) * 0.07
                curve([(x - 0.026, y), (x, y + 0.032), (x + 0.026, y)])
            }
        }
        curve([(0.62, 0.8), (0.74, 0.72), (0.72, 0.86), (0.8, 0.9),
               (0.66, 0.9), (0.62, 0.8)], close: true)
        fewFlowers(base: 0.94, count: 4)
    }

    private mutating func dog() {
        sun(x: 0.88, y: 0.14, r: 0.045)
        // floppy ears
        curve([(0.38, 0.32), (0.3, 0.52), (0.38, 0.6), (0.42, 0.42)])
        curve([(0.62, 0.32), (0.7, 0.52), (0.62, 0.6), (0.58, 0.42)])
        circle(0.5, 0.42, 0.13, fill: true)
        circle(0.455, 0.4, 0.02); circle(0.545, 0.4, 0.02)
        circle(0.455, 0.4, 0.008); circle(0.545, 0.4, 0.008)
        var muzzle = Path()
        muzzle.addEllipse(in: CGRect(x: w * 0.45, y: h * 0.46,
                                     width: w * 0.1, height: h * 0.09))
        stroke(muzzle)
        curve([(0.48, 0.485), (0.52, 0.485), (0.5, 0.51), (0.48, 0.485)],
              close: true)
        curve([(0.5, 0.51), (0.5, 0.535)])
        // spot over one eye
        circle(0.565, 0.38, 0.045)
        // body, paws, tail, flower in paw
        var body = Path()
        body.addEllipse(in: CGRect(x: w * 0.35, y: h * 0.55,
                                   width: w * 0.3, height: h * 0.34))
        fillWhite(body); stroke(body)
        curve([(0.64, 0.78), (0.78, 0.72), (0.8, 0.58)])
        curve([(0.41, 0.89), (0.41, 0.8), (0.48, 0.8), (0.48, 0.89)])
        curve([(0.52, 0.89), (0.52, 0.8), (0.59, 0.8), (0.59, 0.89)])
        flower(x: 0.72, base: 0.82, s: 1.3)
        grassTufts(base: 0.92, count: 8)
    }

    private mutating func bunny() {
        cloud(x: 0.18, y: 0.13, s: 0.07)
        // long ears with inner lines
        for side in [-1.0, 1.0] {
            var ear = Path()
            ear.addEllipse(in: CGRect(x: w * (0.5 + side * 0.075 - 0.038),
                                      y: h * 0.06, width: w * 0.076,
                                      height: h * 0.3))
            fillWhite(ear); stroke(ear)
            var inner = Path()
            inner.addEllipse(in: CGRect(x: w * (0.5 + side * 0.075 - 0.018),
                                        y: h * 0.11, width: w * 0.036,
                                        height: h * 0.2))
            stroke(inner)
        }
        circle(0.5, 0.46, 0.125, fill: true)
        circle(0.455, 0.44, 0.019); circle(0.545, 0.44, 0.019)
        circle(0.455, 0.44, 0.008); circle(0.545, 0.44, 0.008)
        curve([(0.485, 0.5), (0.515, 0.5), (0.5, 0.525), (0.485, 0.5)],
              close: true)
        curve([(0.5, 0.525), (0.5, 0.55)])
        curve([(0.475, 0.55), (0.525, 0.55), (0.525, 0.6), (0.475, 0.6),
               (0.475, 0.55)], close: true)
        curve([(0.5, 0.55), (0.5, 0.6)])
        var body = Path()
        body.addEllipse(in: CGRect(x: w * 0.37, y: h * 0.58,
                                   width: w * 0.26, height: h * 0.3))
        fillWhite(body); stroke(body)
        circle(0.5, 0.74, 0.07)
        // carrot beside
        curve([(0.74, 0.72), (0.8, 0.72), (0.77, 0.92), (0.74, 0.72)],
              close: true)
        curve([(0.77, 0.72), (0.73, 0.62)])
        curve([(0.77, 0.72), (0.77, 0.6)])
        curve([(0.77, 0.72), (0.81, 0.62)])
        grassTufts(base: 0.92, count: 10)
        fewFlowers(base: 0.91, count: 6)
    }

    private mutating func giraffe() {
        sun(x: 0.14, y: 0.15, r: 0.048)
        cloud(x: 0.78, y: 0.12, s: 0.07)
        // long neck with spots
        curve([(0.44, 0.9), (0.47, 0.42)])
        curve([(0.6, 0.9), (0.57, 0.42)])
        for (sx, sy) in [(0.5, 0.55), (0.54, 0.68), (0.49, 0.8), (0.55, 0.47)] {
            circle(sx, sy, 0.032)
        }
        // head, ossicones, ears, muzzle
        var head = Path()
        head.addEllipse(in: CGRect(x: w * 0.4, y: h * 0.2,
                                   width: w * 0.24, height: h * 0.24))
        fillWhite(head); stroke(head)
        for side in [-1.0, 1.0] {
            curve([(0.52 + side * 0.05, 0.21), (0.52 + side * 0.055, 0.13)])
            circle(0.52 + side * 0.055, 0.115, 0.02, fill: true)
            curve([(0.52 + side * 0.1, 0.26), (0.52 + side * 0.17, 0.22),
                   (0.52 + side * 0.13, 0.32)])
        }
        circle(0.475, 0.3, 0.018); circle(0.565, 0.3, 0.018)
        var muzzle = Path()
        muzzle.addEllipse(in: CGRect(x: w * 0.465, y: h * 0.35,
                                     width: w * 0.11, height: h * 0.08))
        stroke(muzzle)
        circle(0.495, 0.385, 0.008); circle(0.545, 0.385, 0.008)
        // body hint + tree with leaves to nibble
        tree(x: 0.84, base: 0.92, height: 0.52)
        leafCircles(x: 0.84, y: 0.92 - 0.52 * 0.68, r: 0.15)
        grassTufts(base: 0.93, count: 9)
        fewFlowers(base: 0.92, count: 5)
    }

    private mutating func dinosaur() {
        sun(x: 0.88, y: 0.14, r: 0.045)
        hillBand(top: 0.82, lift: 0.03)
        // tail, body, belly
        curve([(0.34, 0.62), (0.14, 0.74), (0.1, 0.84), (0.34, 0.78)])
        var body = Path()
        body.addEllipse(in: CGRect(x: w * 0.32, y: h * 0.42,
                                   width: w * 0.36, height: h * 0.42))
        fillWhite(body); stroke(body)
        var belly = Path()
        belly.addEllipse(in: CGRect(x: w * 0.42, y: h * 0.56,
                                    width: w * 0.18, height: h * 0.27))
        stroke(belly)
        // head + snout + smile + nostril
        circle(0.68, 0.36, 0.105, fill: true)
        circle(0.66, 0.33, 0.02); circle(0.66, 0.33, 0.008)
        curve([(0.68, 0.42), (0.74, 0.45), (0.78, 0.41)])
        circle(0.745, 0.37, 0.008)
        // back plates
        for (px, py) in [(0.38, 0.44), (0.47, 0.4), (0.56, 0.42)] {
            curve([(px - 0.035, py + 0.03), (px, py - 0.045),
                   (px + 0.035, py + 0.03)], close: true)
        }
        // little arms, legs, spots
        curve([(0.62, 0.58), (0.7, 0.64), (0.66, 0.68)])
        curve([(0.4, 0.84), (0.4, 0.92), (0.47, 0.92), (0.47, 0.84)])
        curve([(0.55, 0.84), (0.55, 0.92), (0.62, 0.92), (0.62, 0.84)])
        for (sx, sy) in [(0.4, 0.54), (0.6, 0.52), (0.37, 0.68)] {
            circle(sx, sy, 0.028)
        }
        grassTufts(base: 0.93, count: 9)
    }

    private mutating func lion() {
        sun(x: 0.12, y: 0.14, r: 0.045)
        // big scalloped mane
        for i in 0..<16 {
            let a = Double(i) / 16 * 2 * .pi
            circle(0.5 + cos(a) * 0.21, 0.5 + sin(a) * 0.3, 0.062, fill: true)
        }
        circle(0.5, 0.5, 0.165, fill: true)
        circle(0.44, 0.46, 0.022); circle(0.56, 0.46, 0.022)
        circle(0.44, 0.46, 0.009); circle(0.56, 0.46, 0.009)
        curve([(0.465, 0.55), (0.535, 0.55), (0.5, 0.6), (0.465, 0.55)],
              close: true)
        curve([(0.5, 0.6), (0.5, 0.64)])
        curve([(0.5, 0.64), (0.46, 0.68), (0.43, 0.65)])
        curve([(0.5, 0.64), (0.54, 0.68), (0.57, 0.65)])
        for side in [-1.0, 1.0] {
            for i in 0..<3 {
                let y = 0.57 + Double(i) * 0.04
                curve([(0.5 + side * 0.07, y), (0.5 + side * 0.15, y - 0.012)])
            }
        }
        grassTufts(base: 0.94, count: 9)
        fewFlowers(base: 0.93, count: 5)
    }

    private mutating func bear() {
        cloud(x: 0.2, y: 0.13, s: 0.07)
        circle(0.37, 0.27, 0.065, fill: true)
        circle(0.63, 0.27, 0.065, fill: true)
        circle(0.37, 0.27, 0.032); circle(0.63, 0.27, 0.032)
        circle(0.5, 0.44, 0.155, fill: true)
        circle(0.45, 0.41, 0.02); circle(0.55, 0.41, 0.02)
        circle(0.45, 0.41, 0.008); circle(0.55, 0.41, 0.008)
        var muzzle = Path()
        muzzle.addEllipse(in: CGRect(x: w * 0.445, y: h * 0.47,
                                     width: w * 0.11, height: h * 0.1))
        stroke(muzzle)
        curve([(0.475, 0.5), (0.525, 0.5), (0.5, 0.54), (0.475, 0.5)],
              close: true)
        curve([(0.5, 0.54), (0.5, 0.565)])
        // body holding a watermelon slice
        var body = Path()
        body.addEllipse(in: CGRect(x: w * 0.35, y: h * 0.58,
                                   width: w * 0.3, height: h * 0.34))
        fillWhite(body); stroke(body)
        curve([(0.4, 0.74), (0.5, 0.86), (0.6, 0.74)])
        curve([(0.43, 0.74), (0.5, 0.82), (0.57, 0.74)])
        for (sx, sy) in [(0.48, 0.77), (0.52, 0.77), (0.5, 0.8)] {
            circle(sx, sy, 0.007)
        }
        curve([(0.37, 0.66), (0.32, 0.78), (0.4, 0.8)])
        curve([(0.63, 0.66), (0.68, 0.78), (0.6, 0.8)])
        grassTufts(base: 0.93, count: 8)
        fewFlowers(base: 0.92, count: 5)
    }

    private mutating func city() {
        sun(x: 0.12, y: 0.15, r: 0.048)
        cloud(x: 0.72, y: 0.12, s: 0.075)
        // three friendly houses, not a skyline
        house(x: 0.24, base: 0.84, s: 1.35)
        house(x: 0.55, base: 0.84, s: 1.05)
        house(x: 0.82, base: 0.84, s: 1.25)
        tree(x: 0.4, base: 0.86, height: 0.3)
        curve([(-0.02, 0.88), (0.3, 0.85), (0.65, 0.88), (1.02, 0.85)])
        fewFlowers(base: 0.92, count: 5)
    }

    private mutating func space() {
        for _ in 0..<14 {
            let x = rng.range(0.04, 0.96), y = rng.range(0.05, 0.7)
            let s = rng.range(0.012, 0.022)
            curve([(x, y - s), (x + s * 0.35, y - s * 0.35), (x + s, y),
                   (x + s * 0.35, y + s * 0.35), (x, y + s),
                   (x - s * 0.35, y + s * 0.35), (x - s, y),
                   (x - s * 0.35, y - s * 0.35), (x, y - s)], close: true)
        }
        // ringed planet
        circle(0.79, 0.26, 0.085)
        var ring = Path()
        ring.addEllipse(in: CGRect(x: w * 0.63, y: h * 0.215,
                                   width: w * 0.32, height: h * 0.095))
        stroke(ring)
        // moon
        circle(0.17, 0.22, 0.065)
        circle(0.15, 0.2, 0.016)
        circle(0.2, 0.26, 0.012)
        // rocket, smooth and simple
        var rocketBody = Path()
        rocketBody.move(to: pt(0.44, 0.14))
        rocketBody.addQuadCurve(to: pt(0.52, 0.54), control: pt(0.53, 0.32))
        rocketBody.addLine(to: pt(0.36, 0.54))
        rocketBody.addQuadCurve(to: pt(0.44, 0.14), control: pt(0.35, 0.32))
        rocketBody.closeSubpath()
        fillWhite(rocketBody)
        stroke(rocketBody)
        circle(0.44, 0.36, 0.038)
        curve([(0.37, 0.46), (0.29, 0.62), (0.37, 0.58)])
        curve([(0.51, 0.46), (0.59, 0.62), (0.51, 0.58)])
        curve([(0.39, 0.58), (0.44, 0.78), (0.49, 0.58)])
        hillBand(top: 0.88, lift: 0.04)
    }

    private mutating func mandala() {
        let cx = 0.5, cy = 0.5
        circle(cx, cy, 0.045)
        for ring in 0..<3 {
            let r = 0.085 + Double(ring) * 0.075
            circle(cx, cy, r)
            let petals = 8
            for i in 0..<petals {
                let a = Double(i) * 2 * .pi / Double(petals)
                    + Double(ring) * .pi / 8
                circle(cx + cos(a) * (r + 0.038),
                       cy + sin(a) * (r + 0.038) * Double(w / h), 0.033)
            }
        }
    }

    private mutating func quilt() {
        let cols = 4, rows = 3
        for row in 0..<rows {
            for col in 0..<cols {
                let x = 0.05 + Double(col) * 0.9 / Double(cols)
                let y = 0.06 + Double(row) * 0.88 / Double(rows)
                let cw = 0.9 / Double(cols), ch = 0.88 / Double(rows)
                var rect = Path()
                rect.addRoundedRect(
                    in: CGRect(x: w * x, y: h * y,
                               width: w * cw, height: h * ch),
                    cornerSize: CGSize(width: 14, height: 14))
                stroke(rect)
                switch (row + col) % 3 {
                case 0:
                    circle(x + cw / 2, y + ch / 2, cw * 0.28)
                case 1:
                    flower(x: x + cw / 2, base: y + ch - 0.04, s: 1.5)
                default:
                    curve([(x + cw / 2, y + 0.04), (x + cw - 0.04, y + ch / 2),
                           (x + cw / 2, y + ch - 0.04), (x + 0.04, y + ch / 2),
                           (x + cw / 2, y + 0.04)], close: true)
                }
            }
        }
    }
}
