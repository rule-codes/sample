extension Sample {

    // UNFROZEN: a witness of the operations an average needs, which gains operations as statistics grow.
    public struct Averaging<Element> {

        public var zero: Element

        public var adding: @Sendable (Element, Element) -> Element?

        public var dividing: @Sendable (Element, Int) -> Element?

        public var project: @Sendable (Element) -> Double

        public var embed: @Sendable (Double) -> Element?

        @inlinable
        public init(
            zero: Element,
            adding: @escaping @Sendable (Element, Element) -> Element?,
            dividing: @escaping @Sendable (Element, Int) -> Element?,
            project: @escaping @Sendable (Element) -> Double,
            embed: @escaping @Sendable (Double) -> Element?
        ) {
            self.zero = zero
            self.adding = adding
            self.dividing = dividing
            self.project = project
            self.embed = embed
        }
    }
}

extension Sample.Averaging: Swift::Sendable where Element: Swift::Sendable {}

extension Sample.Averaging where Element == Swift.Duration {

    @inlinable
    public static var duration: Self {
        .init(
            zero: .zero,
            adding: {
                let sum = $0.attoseconds.addingReportingOverflow($1.attoseconds)
                return sum.overflow ? nil : Swift.Duration(attoseconds: sum.partialValue)
            },
            dividing: {
                let quotient = $0.attoseconds.dividedReportingOverflow(by: Int128($1))
                return quotient.overflow ? nil : Swift.Duration(attoseconds: quotient.partialValue)
            },
            project: {
                let parts = $0.attoseconds.quotientAndRemainder(
                    dividingBy: 1_000_000_000_000_000_000
                )
                return Double(parts.quotient) + Double(parts.remainder) / 1e18
            },
            embed: {
                let whole = $0.rounded(.towardZero)
                guard let seconds = Int128(exactly: whole),
                    let fraction = Int128(exactly: (($0 - whole) * 1e18).rounded())
                else { return nil }
                let scaled = seconds.multipliedReportingOverflow(by: 1_000_000_000_000_000_000)
                let sum = scaled.partialValue.addingReportingOverflow(fraction)
                return scaled.overflow || sum.overflow ? nil : Swift.Duration(attoseconds: sum.partialValue)
            }
        )
    }
}

extension Sample.Averaging where Element == Double {

    @inlinable
    public static var real: Self {
        .init(
            zero: 0,
            adding: { $0 + $1 },
            dividing: { $0 / Double($1) },
            project: { $0 },
            embed: { $0 }
        )
    }
}

extension Sample.Averaging where Element == Int {

    @inlinable
    public static var integer: Self {
        .init(
            zero: 0,
            adding: {
                let sum = $0.addingReportingOverflow($1)
                return sum.overflow ? nil : sum.partialValue
            },
            dividing: {
                let quotient = $0.dividedReportingOverflow(by: $1)
                return quotient.overflow ? nil : quotient.partialValue
            },
            project: { Double($0) },
            embed: { Int(exactly: $0.rounded(.towardZero)) }
        )
    }
}
