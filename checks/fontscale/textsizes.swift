// Prints the size iOS gives each text style at every text size setting, one JSON object per setting.
import UIKit

let settings: [(String, UIContentSizeCategory)] = [
    ("XS", .extraSmall), ("S", .small), ("M", .medium), ("L (default)", .large), ("XL", .extraLarge), ("XXL", .extraExtraLarge),
    ("XXXL (largest without Larger Accessibility Sizes)", .extraExtraExtraLarge),
    ("AX1", .accessibilityMedium), ("AX2", .accessibilityLarge), ("AX3", .accessibilityExtraLarge),
    ("AX4", .accessibilityExtraExtraLarge), ("AX5 (largest)", .accessibilityExtraExtraExtraLarge)]
let styles: [(String, UIFont.TextStyle)] = [
    ("caption2", .caption2), ("caption1", .caption1), ("footnote", .footnote), ("subheadline", .subheadline), ("callout", .callout),
    ("body", .body), ("headline", .headline), ("title3", .title3), ("title2", .title2), ("title1", .title1), ("largeTitle", .largeTitle)]
for (name, category) in settings {
    let trait = UITraitCollection(preferredContentSizeCategory: category)
    let sizes = styles.map { "\"\($0.0)\":\(UIFont.preferredFont(forTextStyle: $0.1, compatibleWith: trait).pointSize)" }
    print("{\"setting\":\"\(name)\",\"pt\":{\(sizes.joined(separator: ","))}}")
}
