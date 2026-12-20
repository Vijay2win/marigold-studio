import SwiftUI

/// Draws a detailed coloring outline for a generated scene page:
/// mountains, house, trees, river, sun, flowers and friends composed
/// deterministically from the page seed, so thumbnails and the full
/// canvas always match. Stroke-only, like a coloring book page.
struct SceneOutlineView: View {
    let page: ColoringPage

    var body: some View {
        if case .classic(let template) = page.kind {
            TemplateOutlineView(template: template)
        } else {
            Canvas { context, size in
                var scene = Scene(context: context, size: size, seed: page.seed)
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

    init(context: GraphicsContext, size: CGSize, seed: Int) {
        self.context = context
        self.size = size
        self.rng = SeededRandom(seed: seed)
    }

    private var w: CGFloat { size.width }
    private var h: CGFloat { size.height }
    private var line: CGFloat { max(1.6, min(w, h) / 320) }
    private var ink: Color { StudioTheme.inkSecondary.opacity(0.75) }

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
        }
    }

    // MARK: Primitives (normalized coordinates 0...1)

    private func pt(_ x: Double, _ y: Double) -> CGPoint {
        CGPoint(x: w * x, y: h * y)
    }

    private mutating func stroke(_ path: Path, width: CGFloat? = nil) {
        context.stroke(path, with: .color(ink),
                       lineWidth: width ?? line)
    }

    private mutating func circle(_ x: Double, _ y: Double, _ r: Double) {
        let rect = CGRect(x: w * x - w * r, y: h * y - w * r,
                          width: w * r * 2, height: w * r * 2)
        stroke(Path(ellipseIn: rect))
    }

    private mutating func line(_ x1: Double, _ y1: Double,
                               _ x2: Double, _ y2: Double) {
        var p = Path(); p.move(to: pt(x1, y1)); p.addLine(to: pt(x2, y2))
        stroke(p)
    }

    private mutating func sun(x: Double, y: Double, r: Double) {
        circle(x, y, r)
        circle(x, y, r * 0.72)
        for i in 0..<12 {
            let a = Double(i) * .pi / 6
            line(x + cos(a) * r * 1.25, y + sin(a) * r * 1.25 * Double(w / h),
                 x + cos(a) * r * 1.7, y + sin(a) * r * 1.7 * Double(w / h))
        }
    }

    private mutating func cloud(x: Double, y: Double, s: Double) {
        var p = Path()
        p.move(to: pt(x - s, y))
        p.addArc(center: pt(x - s * 0.55, y), radius: w * s * 0.45,
                 startAngle: .degrees(180), endAngle: .degrees(300),
                 clockwise: false)
        p.addArc(center: pt(x, y - s * 0.25), radius: w * s * 0.55,
                 startAngle: .degrees(200), endAngle: .degrees(340),
                 clockwise: false)
        p.addArc(center: pt(x + s * 0.6, y), radius: w * s * 0.42,
                 startAngle: .degrees(240), endAngle: .degrees(0),
                 clockwise: false)
        p.closeSubpath()
        stroke(p)
    }

    private mutating func bird(x: Double, y: Double, s: Double) {
        var p = Path()
        p.move(to: pt(x - s, y))
        p.addQuadCurve(to: pt(x, y), control: pt(x - s * 0.5, y - s * 0.7))
        p.addQuadCurve(to: pt(x + s, y), control: pt(x + s * 0.5, y - s * 0.7))
        stroke(p)
    }

    private mutating func mountain(x: Double, base: Double,
                                   width: Double, height: Double) {
        var p = Path()
        p.move(to: pt(x - width / 2, base))
        p.addLine(to: pt(x, base - height))
        p.addLine(to: pt(x + width / 2, base))
        stroke(p)
        // snow cap
        var cap = Path()
        cap.move(to: pt(x - width * 0.13, base - height * 0.78))
        cap.addLine(to: pt(x - width * 0.05, base - height * 0.68))
        cap.addLine(to: pt(x + width * 0.02, base - height * 0.76))
        cap.addLine(to: pt(x + width * 0.08, base - height * 0.67))
        cap.addLine(to: pt(x + width * 0.14, base - height * 0.78))
        stroke(cap)
    }

    private mutating func pineTree(x: Double, base: Double, height: Double) {
        line(x, base, x, base - height * 0.18)
        for i in 0..<3 {
            let y = base - height * (0.15 + Double(i) * 0.28)
            let half = 0.045 * (1 - Double(i) * 0.22)
            var p = Path()
            p.move(to: pt(x - half, y))
            p.addLine(to: pt(x, y - height * 0.34))
            p.addLine(to: pt(x + half, y))
            p.closeSubpath()
            stroke(p)
        }
    }

    private mutating func roundTree(x: Double, base: Double, height: Double) {
        line(x, base, x, base - height * 0.45)
        line(x, base - height * 0.3, x - 0.03, base - height * 0.5)
        line(x, base - height * 0.35, x + 0.03, base - height * 0.55)
        circle(x, base - height * 0.72, 0.055)
        circle(x - 0.04, base - height * 0.6, 0.04)
        circle(x + 0.04, base - height * 0.62, 0.042)
        for _ in 0..<5 {
            circle(x + rng.range(-0.05, 0.05),
                   base - height * rng.range(0.55, 0.85), 0.008)
        }
    }

    private mutating func house(x: Double, base: Double, s: Double) {
        let half = 0.09 * s
        var walls = Path()
        walls.addRect(CGRect(x: w * (x - half), y: h * (base - 0.16 * s),
                             width: w * half * 2, height: h * 0.16 * s))
        stroke(walls)
        var roof = Path()
        roof.move(to: pt(x - half * 1.25, base - 0.16 * s))
        roof.addLine(to: pt(x, base - 0.30 * s))
        roof.addLine(to: pt(x + half * 1.25, base - 0.16 * s))
        stroke(roof)
        // chimney + smoke
        line(x + half * 0.55, base - 0.24 * s, x + half * 0.55, base - 0.32 * s)
        line(x + half * 0.8, base - 0.32 * s, x + half * 0.55, base - 0.32 * s)
        circle(x + half * 0.75, base - 0.37 * s, 0.016 * s)
        circle(x + half * 0.9, base - 0.43 * s, 0.022 * s)
        // door + windows
        var door = Path()
        door.addRect(CGRect(x: w * (x - 0.022 * s), y: h * (base - 0.10 * s),
                            width: w * 0.044 * s, height: h * 0.10 * s))
        stroke(door)
        circle(x + 0.013 * s, base - 0.05 * s, 0.005)
        for wx in [x - half * 0.62, x + half * 0.62] {
            var win = Path()
            win.addRect(CGRect(x: w * (wx - 0.02 * s),
                               y: h * (base - 0.13 * s),
                               width: w * 0.04 * s, height: h * 0.055 * s))
            stroke(win)
            line(wx, base - 0.13 * s, wx, base - 0.075 * s)
            line(wx - 0.02 * s, base - 0.102 * s, wx + 0.02 * s, base - 0.102 * s)
        }
    }

    private mutating func flower(x: Double, base: Double, s: Double) {
        line(x, base, x, base - 0.07 * s)
        line(x, base - 0.035 * s, x - 0.018 * s, base - 0.05 * s)
        for i in 0..<6 {
            let a = Double(i) * .pi / 3
            circle(x + cos(a) * 0.016 * s,
                   base - 0.085 * s + sin(a) * 0.016 * s, 0.013 * s)
        }
        circle(x, base - 0.085 * s, 0.01 * s)
    }

    private mutating func grassAndFlowers(base: Double, count: Int) {
        for _ in 0..<count {
            let x = rng.range(0.03, 0.97)
            if rng.next() < 0.45 {
                flower(x: x, base: base + rng.range(0, 0.1),
                       s: rng.range(0.7, 1.3))
            } else {
                let y = base + rng.range(0, 0.12)
                line(x, y, x - 0.008, y - 0.03)
                line(x, y, x, y - 0.04)
                line(x, y, x + 0.008, y - 0.03)
            }
        }
    }

    private mutating func hills(base: Double) {
        var p = Path()
        p.move(to: pt(0, base))
        p.addQuadCurve(to: pt(0.35, base + 0.02), control: pt(0.17, base - 0.09))
        p.addQuadCurve(to: pt(0.7, base), control: pt(0.52, base - 0.07))
        p.addQuadCurve(to: pt(1, base + 0.03), control: pt(0.86, base - 0.08))
        stroke(p)
    }

    private mutating func fence(y: Double, from: Double, to: Double) {
        line(from, y, to, y)
        line(from, y + 0.035, to, y + 0.035)
        var x = from
        while x <= to {
            line(x, y - 0.02, x, y + 0.055)
            x += 0.045
        }
    }

    private mutating func river(fromX: Double) {
        var left = Path()
        left.move(to: pt(fromX, 0.72))
        left.addCurve(to: pt(fromX - 0.12, 1.0),
                      control1: pt(fromX + 0.05, 0.84),
                      control2: pt(fromX - 0.16, 0.9))
        stroke(left)
        var right = Path()
        right.move(to: pt(fromX + 0.14, 0.72))
        right.addCurve(to: pt(fromX + 0.06, 1.0),
                       control1: pt(fromX + 0.2, 0.84),
                       control2: pt(fromX + 0.02, 0.9))
        stroke(right)
        for i in 0..<4 {
            let y = 0.78 + Double(i) * 0.06
            line(fromX - 0.02 + Double(i) * 0.01, y,
                 fromX + 0.06 + Double(i) * 0.01, y)
        }
    }

    // MARK: Scenes

    private mutating func landscape() {
        sun(x: rng.pick([0.14, 0.86]), y: 0.16, r: 0.055)
        cloud(x: 0.32, y: 0.13, s: 0.09)
        cloud(x: 0.68, y: 0.1, s: 0.07)
        bird(x: 0.45, y: 0.2, s: 0.03)
        bird(x: 0.56, y: 0.16, s: 0.024)
        mountain(x: 0.22, base: 0.62, width: 0.52, height: 0.42)
        mountain(x: 0.62, base: 0.62, width: 0.62, height: 0.5)
        mountain(x: 0.9, base: 0.62, width: 0.42, height: 0.34)
        hills(base: 0.66)
        house(x: rng.range(0.3, 0.42), base: 0.86, s: 1.15)
        pineTree(x: 0.12, base: 0.88, height: 0.3)
        pineTree(x: 0.2, base: 0.9, height: 0.24)
        roundTree(x: 0.58, base: 0.88, height: 0.34)
        pineTree(x: 0.88, base: 0.9, height: 0.28)
        fence(y: 0.9, from: 0.62, to: 0.97)
        river(fromX: 0.42)
        grassAndFlowers(base: 0.88, count: 16)
    }

    private mutating func garden() {
        sun(x: 0.88, y: 0.14, r: 0.05)
        cloud(x: 0.2, y: 0.12, s: 0.08)
        hills(base: 0.42)
        roundTree(x: 0.16, base: 0.62, height: 0.44)
        roundTree(x: 0.86, base: 0.6, height: 0.4)
        // garden arch
        var arch = Path()
        arch.move(to: pt(0.4, 0.78))
        arch.addQuadCurve(to: pt(0.62, 0.78), control: pt(0.51, 0.34))
        stroke(arch)
        var arch2 = Path()
        arch2.move(to: pt(0.44, 0.78))
        arch2.addQuadCurve(to: pt(0.58, 0.78), control: pt(0.51, 0.42))
        stroke(arch2)
        for i in 0..<7 {
            let t = Double(i) / 6
            let x = 0.4 + 0.22 * t
            let y = 0.78 - 0.34 * sin(t * .pi)
            flower(x: x, base: y + 0.05, s: 0.8)
        }
        // path
        line(0.46, 0.78, 0.38, 1.0)
        line(0.56, 0.78, 0.66, 1.0)
        for i in 0..<3 {
            let y = 0.84 + Double(i) * 0.06
            line(0.44 - Double(i) * 0.02, y, 0.58 + Double(i) * 0.02, y)
        }
        // butterfly
        circle(0.3, 0.34, 0.028)
        circle(0.36, 0.34, 0.028)
        line(0.33, 0.3, 0.33, 0.4)
        fence(y: 0.8, from: 0.03, to: 0.34)
        fence(y: 0.8, from: 0.68, to: 0.97)
        grassAndFlowers(base: 0.82, count: 26)
    }

    private mutating func ocean() {
        sun(x: 0.14, y: 0.15, r: 0.052)
        cloud(x: 0.55, y: 0.12, s: 0.09)
        bird(x: 0.72, y: 0.18, s: 0.03)
        bird(x: 0.82, y: 0.13, s: 0.024)
        // lighthouse on rocks
        var tower = Path()
        tower.move(to: pt(0.84, 0.58)); tower.addLine(to: pt(0.865, 0.3))
        tower.addLine(to: pt(0.915, 0.3)); tower.addLine(to: pt(0.94, 0.58))
        tower.closeSubpath(); stroke(tower)
        line(0.852, 0.47, 0.928, 0.47)
        line(0.86, 0.38, 0.92, 0.38)
        circle(0.89, 0.26, 0.028)
        line(0.862, 0.26, 0.76, 0.2)
        line(0.862, 0.28, 0.76, 0.34)
        var rocks = Path()
        rocks.move(to: pt(0.78, 0.62)); rocks.addLine(to: pt(0.85, 0.55))
        rocks.addLine(to: pt(0.93, 0.55)); rocks.addLine(to: pt(1.0, 0.62))
        stroke(rocks)
        // sailboat
        var hull = Path()
        hull.move(to: pt(0.3, 0.56)); hull.addLine(to: pt(0.52, 0.56))
        hull.addLine(to: pt(0.47, 0.64)); hull.addLine(to: pt(0.35, 0.64))
        hull.closeSubpath(); stroke(hull)
        line(0.41, 0.56, 0.41, 0.3)
        var sail = Path()
        sail.move(to: pt(0.42, 0.32)); sail.addLine(to: pt(0.42, 0.54))
        sail.addLine(to: pt(0.53, 0.54)); sail.closeSubpath(); stroke(sail)
        var sail2 = Path()
        sail2.move(to: pt(0.4, 0.34)); sail2.addLine(to: pt(0.4, 0.54))
        sail2.addLine(to: pt(0.3, 0.54)); sail2.closeSubpath(); stroke(sail2)
        // waves
        for row in 0..<5 {
            let y = 0.66 + Double(row) * 0.07
            var wave = Path()
            wave.move(to: pt(0, y))
            for i in 0..<8 {
                let x = Double(i) / 8
                wave.addQuadCurve(to: pt(x + 0.125, y),
                                  control: pt(x + 0.0625, y - 0.035))
            }
            stroke(wave)
        }
        // fish + shells
        for _ in 0..<4 {
            let x = rng.range(0.1, 0.8), y = rng.range(0.78, 0.94)
            var fish = Path()
            fish.move(to: pt(x - 0.04, y))
            fish.addQuadCurve(to: pt(x + 0.04, y), control: pt(x, y - 0.035))
            fish.addQuadCurve(to: pt(x - 0.04, y), control: pt(x, y + 0.035))
            stroke(fish)
            line(x + 0.04, y, x + 0.065, y - 0.025)
            line(x + 0.04, y, x + 0.065, y + 0.025)
            circle(x - 0.02, y - 0.005, 0.005)
        }
    }

    private mutating func animals() {
        sun(x: 0.86, y: 0.14, r: 0.05)
        cloud(x: 0.25, y: 0.12, s: 0.08)
        hills(base: 0.5)
        roundTree(x: 0.14, base: 0.78, height: 0.5)
        roundTree(x: 0.9, base: 0.76, height: 0.44)
        // elephant (body, head, ear, trunk, legs, tail)
        var body = Path()
        body.addEllipse(in: CGRect(x: w * 0.34, y: h * 0.44,
                                   width: w * 0.34, height: h * 0.3))
        stroke(body)
        circle(0.68, 0.52, 0.085)
        circle(0.645, 0.52, 0.05)
        var trunk = Path()
        trunk.move(to: pt(0.745, 0.56))
        trunk.addQuadCurve(to: pt(0.79, 0.78), control: pt(0.8, 0.66))
        trunk.addQuadCurve(to: pt(0.74, 0.8), control: pt(0.76, 0.82))
        stroke(trunk)
        circle(0.7, 0.49, 0.009)
        for lx in [0.4, 0.48, 0.58, 0.65] {
            line(lx, 0.72, lx, 0.88)
            line(lx, 0.88, lx + 0.035, 0.88)
            line(lx + 0.035, 0.88, lx + 0.035, 0.72)
        }
        var tail = Path()
        tail.move(to: pt(0.345, 0.52))
        tail.addQuadCurve(to: pt(0.31, 0.72), control: pt(0.3, 0.62))
        stroke(tail)
        // baby elephant
        var baby = Path()
        baby.addEllipse(in: CGRect(x: w * 0.16, y: h * 0.66,
                                   width: w * 0.15, height: h * 0.14))
        stroke(baby)
        circle(0.315, 0.7, 0.04)
        line(0.2, 0.79, 0.2, 0.88)
        line(0.27, 0.79, 0.27, 0.88)
        grassAndFlowers(base: 0.86, count: 18)
    }

    private mutating func city() {
        sun(x: 0.1, y: 0.13, r: 0.045)
        cloud(x: 0.7, y: 0.1, s: 0.07)
        // row of houses/buildings
        let specs: [(Double, Double, Double)] = [
            (0.06, 0.34, 0.16), (0.24, 0.46, 0.17), (0.43, 0.3, 0.16),
            (0.61, 0.52, 0.18), (0.81, 0.38, 0.17)
        ]
        for (x, height, width) in specs {
            var rect = Path()
            rect.addRect(CGRect(x: w * x, y: h * (0.82 - height),
                                width: w * width, height: h * height))
            stroke(rect)
            var roof = Path()
            roof.move(to: pt(x - 0.012, 0.82 - height))
            roof.addLine(to: pt(x + width / 2, 0.82 - height - 0.09))
            roof.addLine(to: pt(x + width + 0.012, 0.82 - height))
            stroke(roof)
            for row in 0..<3 {
                for col in 0..<2 {
                    let wx = x + 0.025 + Double(col) * (width - 0.07)
                    let wy = 0.82 - height + 0.05 + Double(row) * 0.11
                    if wy < 0.72 {
                        var win = Path()
                        win.addRect(CGRect(x: w * wx, y: h * wy,
                                           width: w * 0.04, height: h * 0.06))
                        stroke(win)
                    }
                }
            }
            var door = Path()
            door.addRect(CGRect(x: w * (x + width / 2 - 0.025), y: h * 0.7,
                                width: w * 0.05, height: h * 0.12))
            stroke(door)
        }
        line(0, 0.82, 1, 0.82)
        line(0, 0.9, 1, 0.9)
        for i in 0..<10 {
            line(Double(i) * 0.1 + 0.02, 0.86, Double(i) * 0.1 + 0.07, 0.86)
        }
        roundTree(x: 0.5, base: 0.9, height: 0.26)
        grassAndFlowers(base: 0.9, count: 8)
    }

    private mutating func space() {
        // stars
        for _ in 0..<36 {
            let x = rng.range(0.02, 0.98), y = rng.range(0.03, 0.8)
            let s = rng.range(0.006, 0.016)
            line(x - s, y, x + s, y)
            line(x, y - s, x, y + s)
        }
        // ringed planet
        circle(0.78, 0.24, 0.085)
        var ring = Path()
        ring.addEllipse(in: CGRect(x: w * 0.62, y: h * 0.2,
                                   width: w * 0.32, height: h * 0.09))
        stroke(ring)
        circle(0.75, 0.21, 0.02)
        circle(0.82, 0.28, 0.014)
        // moon with craters
        circle(0.16, 0.2, 0.07)
        circle(0.14, 0.18, 0.018)
        circle(0.19, 0.24, 0.013)
        // rocket
        var rocket = Path()
        rocket.move(to: pt(0.42, 0.16))
        rocket.addQuadCurve(to: pt(0.5, 0.52), control: pt(0.52, 0.3))
        rocket.addLine(to: pt(0.34, 0.52))
        rocket.addQuadCurve(to: pt(0.42, 0.16), control: pt(0.32, 0.3))
        stroke(rocket)
        circle(0.42, 0.34, 0.035)
        var finL = Path()
        finL.move(to: pt(0.35, 0.44)); finL.addLine(to: pt(0.27, 0.6))
        finL.addLine(to: pt(0.35, 0.56)); finL.closeSubpath(); stroke(finL)
        var finR = Path()
        finR.move(to: pt(0.49, 0.44)); finR.addLine(to: pt(0.57, 0.6))
        finR.addLine(to: pt(0.49, 0.56)); finR.closeSubpath(); stroke(finR)
        var flame = Path()
        flame.move(to: pt(0.37, 0.56))
        flame.addQuadCurve(to: pt(0.42, 0.76), control: pt(0.4, 0.66))
        flame.addQuadCurve(to: pt(0.47, 0.56), control: pt(0.44, 0.66))
        stroke(flame)
        // ground hills + small house
        hills(base: 0.84)
        house(x: 0.82, base: 0.96, s: 0.8)
        pineTree(x: 0.12, base: 0.96, height: 0.22)
    }

    private mutating func mandala() {
        let cx = 0.5, cy = 0.5
        for ring in 0..<5 {
            let r = 0.06 + Double(ring) * 0.055
            circle(cx, cy, r)
            let petals = 8 + ring * 4
            for i in 0..<petals {
                let a = Double(i) * 2 * .pi / Double(petals)
                    + Double(ring) * 0.2
                circle(cx + cos(a) * (r + 0.028),
                       cy + sin(a) * (r + 0.028) * Double(w / h), 0.026)
            }
        }
        circle(cx, cy, 0.035)
        for i in 0..<12 {
            let a = Double(i) * .pi / 6
            line(cx + cos(a) * 0.36, cy + sin(a) * 0.36 * Double(w / h),
                 cx + cos(a) * 0.42, cy + sin(a) * 0.42 * Double(w / h))
        }
    }

    private mutating func quilt() {
        let cols = 6, rows = 5
        for row in 0..<rows {
            for col in 0..<cols {
                let x = 0.04 + Double(col) * 0.92 / Double(cols)
                let y = 0.05 + Double(row) * 0.9 / Double(rows)
                let cw = 0.92 / Double(cols), ch = 0.9 / Double(rows)
                var rect = Path()
                rect.addRect(CGRect(x: w * x, y: h * y,
                                    width: w * cw, height: h * ch))
                stroke(rect)
                switch (row + col) % 4 {
                case 0:
                    circle(x + cw / 2, y + ch / 2, cw * 0.3)
                case 1:
                    var diamond = Path()
                    diamond.move(to: pt(x + cw / 2, y + 0.015))
                    diamond.addLine(to: pt(x + cw - 0.015, y + ch / 2))
                    diamond.addLine(to: pt(x + cw / 2, y + ch - 0.015))
                    diamond.addLine(to: pt(x + 0.015, y + ch / 2))
                    diamond.closeSubpath(); stroke(diamond)
                case 2:
                    line(x, y, x + cw, y + ch)
                    line(x + cw, y, x, y + ch)
                default:
                    flower(x: x + cw / 2, base: y + ch - 0.02, s: 1.1)
                }
            }
        }
    }
}
