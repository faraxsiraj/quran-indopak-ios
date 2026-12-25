import SwiftUI
import UIKit
import CoreText
import QuranCore

/// Colour span expressed in Unicode scalar offsets of `text`.
struct TextColourSpan: Equatable {
    var startScalar: Int
    var endScalar: Int
    var colour: UIColor
}

/// UIKit/CoreText renderer for a single Mushaf line.
///
/// CoreText on iOS performs Arabic/Nastaleeq shaping, combining-mark placement,
/// OpenType ligatures, and RTL run ordering. HarfBuzz can outperform CoreText on
/// some complex Nastaleeq fonts if a face relies on features CoreText ignores;
/// that comparison belongs on device with the licensed IndoPak Nastaleeq file.
struct CoreTextLineView: UIViewRepresentable {
    var text: String
    var spans: [TextColourSpan]
    var font: UIFont
    var alignment: MushafLineAlignment
    var isRTL: Bool = true

    func makeUIView(context: Context) -> CoreTextLineUIView {
        let view = CoreTextLineUIView()
        view.isOpaque = false
        view.backgroundColor = .clear
        view.contentMode = .redraw
        return view
    }

    func updateUIView(_ uiView: CoreTextLineUIView, context: Context) {
        uiView.text = text
        uiView.spans = spans
        uiView.font = font
        uiView.alignment = alignment
        uiView.isRTL = isRTL
        uiView.setNeedsDisplay()
        uiView.invalidateIntrinsicContentSize()
    }
}

final class CoreTextLineUIView: UIView {
    var text: String = ""
    var spans: [TextColourSpan] = []
    var font: UIFont = .systemFont(ofSize: 28)
    var alignment: MushafLineAlignment = .justified
    var isRTL: Bool = true

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: max(font.lineHeight * 1.35, 36))
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.saveGState()
        defer { context.restoreGState() }

        // CoreText's origin is bottom-left; UIKit's is top-left.
        context.textMatrix = .identity
        context.translateBy(x: 0, y: bounds.height)
        context.scaleBy(x: 1, y: -1)

        let attributed = makeAttributedString()
        let framesetter = CTFramesetterCreateWithAttributedString(attributed)
        let path = CGPath(rect: bounds.insetBy(dx: 4, dy: 2), transform: nil)
        let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: 0, length: attributed.length), path, nil)
        CTFrameDraw(frame, context)
    }

    private func makeAttributedString() -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.baseWritingDirection = isRTL ? .rightToLeft : .leftToRight
        switch alignment {
        case .centered:
            paragraph.alignment = .center
        case .justified:
            paragraph.alignment = .justified
        }

        let attributed = NSMutableAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: UIColor.label,
                .paragraphStyle: paragraph,
                kCTLanguageAttributeName as NSAttributedString.Key: "ar",
            ]
        )

        // Request common Arabic ligatures. Faces that need extra Nastaleeq features
        // should be inspected in the typography harness once the licensed font is present.
        let features: [[UIFontDescriptor.FeatureKey: Int]] = [
            [
                .type: kLigaturesType,
                .selector: kCommonLigaturesOnSelector,
            ],
        ]
        let descriptor = font.fontDescriptor.addingAttributes([
            .featureSettings: features,
        ])
        let featured = UIFont(descriptor: descriptor, size: font.pointSize)
        attributed.addAttribute(.font, value: featured, range: NSRange(location: 0, length: attributed.length))

        for span in spans {
            guard let range = utf16Range(in: text, startScalar: span.startScalar, endScalar: span.endScalar) else {
                continue
            }
            attributed.addAttribute(.foregroundColor, value: span.colour, range: range)
        }
        return attributed
    }

    /// Converts Unicode scalar offsets to UTF-16 NSRange without rewriting the string.
    private func utf16Range(in text: String, startScalar: Int, endScalar: Int) -> NSRange? {
        let scalars = Array(text.unicodeScalars)
        guard startScalar >= 0, endScalar <= scalars.count, startScalar < endScalar else {
            return nil
        }
        let start = String(String.UnicodeScalarView(scalars[..<startScalar])).utf16.count
        let end = String(String.UnicodeScalarView(scalars[..<endScalar])).utf16.count
        return NSRange(location: start, length: end - start)
    }
}

enum TajweedColour {
    static func uiColor(for rule: TajweedRule) -> UIColor {
        guard let hex = IndoPakTajweedLegend.entry(for: rule)?.hexColour,
              let value = UInt32(hex, radix: 16)
        else {
            return .label
        }
        let r = CGFloat((value >> 16) & 0xff) / 255
        let g = CGFloat((value >> 8) & 0xff) / 255
        let b = CGFloat(value & 0xff) / 255
        return UIColor(red: r, green: g, blue: b, alpha: 1)
    }
}
