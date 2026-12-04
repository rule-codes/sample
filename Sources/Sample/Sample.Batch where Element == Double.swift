public import Cardinal

extension Sample.Batch where Element == Double {

    @inlinable
    public var mean: Double? { mean(using: .real) }

    @inlinable
    public var sum: Double? { sum(using: .real) }

    @inlinable
    public func deviation(_ kind: Sample.Deviation) -> Double? {
        deviation(kind, using: .real)
    }

    @available(*, deprecated, message: "rewrite: deviation(.standard)")
    @inlinable
    public var standardDeviation: Double? {
        deviation(.standard)
    }

    @available(*, deprecated, message: "rewrite: deviation(.medianAbsolute)")
    @inlinable
    public var medianAbsoluteDeviation: Double? {
        deviation(.medianAbsolute)
    }

    @inlinable
    public var variation: Double? {
        variation(using: .real)
    }

    @available(*, deprecated, renamed: "variation")
    @inlinable
    public var coefficientOfVariation: Double? {
        variation
    }

    @inlinable
    public func outliers(threshold k: Double = 3.0) -> Cardinal? {
        outliers(using: .real, threshold: k)
    }

    @available(*, deprecated, renamed: "outliers(threshold:)")
    @inlinable
    public func outlierCount(threshold k: Double = 3.0) -> Int? {
        outliers(threshold: k).map(Int.init(bitPattern:))
    }
}
