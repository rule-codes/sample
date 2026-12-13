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

    @inlinable
    public var variation: Double? {
        variation(using: .duration)
    }

    @inlinable
    public func outliers(threshold k: Double = 3.0) -> Cardinal? {
        outliers(using: .duration, threshold: k)
    }
}
