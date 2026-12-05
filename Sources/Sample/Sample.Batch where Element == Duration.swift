public import Cardinal

extension Sample.Batch where Element == Swift.Duration {

    @inlinable
    public var mean: Swift.Duration? { mean(using: .duration) }

    @inlinable
    public var sum: Swift.Duration? { sum(using: .duration) }

    @inlinable
    public func deviation(_ kind: Sample.Deviation) -> Swift.Duration? {
        deviation(kind, using: .duration)
    }

    @available(*, deprecated, message: "rewrite: deviation(.standard)")
    @inlinable
    public var standardDeviation: Swift.Duration? {
        deviation(.standard)
    }

    @available(*, deprecated, message: "rewrite: deviation(.medianAbsolute)")
    @inlinable
    public var medianAbsoluteDeviation: Swift.Duration? {
        deviation(.medianAbsolute)
    }

    @inlinable
    public var variation: Double? {
        variation(using: .duration)
    }

    @available(*, deprecated, renamed: "variation")
    @inlinable
    public var coefficientOfVariation: Double? {
        variation
    }

    @inlinable
    public func outliers(threshold k: Double = 3.0) -> Cardinal? {
        outliers(using: .duration, threshold: k)
    }

    @available(*, deprecated, renamed: "outliers(threshold:)")
    @inlinable
    public func outlierCount(threshold k: Double = 3.0) -> Int? {
        outliers(threshold: k).map(Int.init(bitPattern:))
    }
}
