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

    @inlinable
    public var variation: Double? {
        variation(using: .real)
    }

    @inlinable
    public func outliers(threshold k: Double = 3.0) -> Cardinal? {
        outliers(using: .real, threshold: k)
    }
}
