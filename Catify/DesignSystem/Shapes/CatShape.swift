import SwiftUI

// MARK: - Cat Shape

/// A kawaii-style cat face shape - "loaf of bread" with ears.
struct CatShape: Shape {
    
    var earSpread: CGFloat = 0.90
    var earTipY: CGFloat = 0.10
    var foreheadDipY: CGFloat = 0.35
    var cheekWidthY: CGFloat = 0.68
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let w = rect.width
        let h = rect.height
        
        let leftEarInnerBase = CGPoint(x: w * 0.25, y: h * 0.25)
        let rightEarInnerBase = CGPoint(x: w * 0.75, y: h * 0.25)
        let leftEarTip = CGPoint(x: w * (1.0 - earSpread), y: h * earTipY)
        let rightEarTip = CGPoint(x: w * earSpread, y: h * earTipY)
        let leftEarOuterBase = CGPoint(x: w * 0.05, y: h * 0.35)
        let rightEarOuterBase = CGPoint(x: w * 0.95, y: h * 0.35)
        let foreheadDip = CGPoint(x: w * 0.5, y: h * foreheadDipY)
        let bottomLeft = CGPoint(x: w * 0.15, y: h * 0.95)
        let bottomRight = CGPoint(x: w * 0.85, y: h * 0.95)
        let bottomCenter = CGPoint(x: w * 0.5, y: h * 1.0)
        
        path.move(to: leftEarInnerBase)
        
        path.addQuadCurve(to: rightEarInnerBase, control: foreheadDip)
        
        path.addQuadCurve(to: rightEarTip, control: CGPoint(x: w * 0.78, y: h * 0.15))
        path.addQuadCurve(to: rightEarOuterBase, control: CGPoint(x: w * 0.97, y: h * 0.18))
        
        path.addQuadCurve(to: CGPoint(x: w * 0.98, y: h * cheekWidthY), control: CGPoint(x: w * 1.02, y: h * 0.52))
        path.addQuadCurve(to: bottomRight, control: CGPoint(x: w * 0.98, y: h * 0.85))
        
        path.addQuadCurve(to: bottomLeft, control: bottomCenter)
        
        path.addQuadCurve(to: CGPoint(x: w * 0.02, y: h * cheekWidthY), control: CGPoint(x: w * 0.02, y: h * 0.85))
        path.addQuadCurve(to: leftEarOuterBase, control: CGPoint(x: w * -0.02, y: h * 0.52))
        
        path.addQuadCurve(to: leftEarTip, control: CGPoint(x: w * 0.03, y: h * 0.18))
        path.addQuadCurve(to: leftEarInnerBase, control: CGPoint(x: w * 0.22, y: h * 0.15))
        
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Cat Shape Variants

extension CatShape {
    static var kawaii: CatShape {
        CatShape(earSpread: 0.90, earTipY: 0.10, foreheadDipY: 0.35, cheekWidthY: 0.68)
    }
    
    static var alert: CatShape {
        CatShape(earSpread: 0.88, earTipY: 0.06, foreheadDipY: 0.32, cheekWidthY: 0.62)
    }
    
    static var chubby: CatShape {
        CatShape(earSpread: 0.92, earTipY: 0.14, foreheadDipY: 0.38, cheekWidthY: 0.72)
    }
    
    static var subtle: CatShape {
        CatShape(earSpread: 0.86, earTipY: 0.12, foreheadDipY: 0.30, cheekWidthY: 0.65)
    }
}
