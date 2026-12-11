extension Sample {

    // UNFROZEN: a witness of the operations an average needs, which gains operations as statistics grow.
    public struct Averaging<Element> {

        public var zero: Element

        public var adding: @Sendable (Element, Element) -> Element

        public var dividing: @Sendable (Element, Int) -> Element

        public var project: @Sendable (Element) -> Double

        public var embed: @Sendable (Double) -> Element

        @inlinable
        public init(
            zero: Element,
            adding: @escaping @Sendable (Element, Element) -> Element,
            dividing: @escaping @Sendable (Element, Int) -> Element,
            project: @escaping @Sendable (Element) -> Double,
            embed: @escaping @Sendable (Double) -> Element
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
            adding: { $0 + $1 },
            dividing: { $0 / $1 },
            project: {
                let parts = $0.attoseconds.quotientAndRemainder(
                    dividingBy: 1_000_000_000_000_000_000
                )
                return Double(parts.quotient) + Double(parts.remainder) / 1e18
            },
            embed: { .seconds($0) }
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
            adding: { $0 + $1 },
            dividing: { $0 / $1 },
            project: { Double($0) },
            embed: { Int($0) }
        )
    }
}

extension Sample.Averaging where Element == UInt64 {

    @inlinable
    public static var natural: Self {
        .init(
            zero: 0,
            adding: { $0 + $1 },
            dividing: { $0 / UInt64($1) },
            project: { Double($0) },
            embed: { UInt64($0) }
        )
    }
}
