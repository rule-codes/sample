extension Sample.Batch where Element: Copyable & Sendable {

    @inlinable
    public func sum(using averaging: Sample.Averaging<Element>) -> Element? {
        guard count > 0 else { return nil }
        var result = averaging.zero
        (0..<count).forEach { i in
            result = averaging.adding(result, unsafe self._storage.base[i])
        }
        return result
    }

    @inlinable
    public func mean(using averaging: Sample.Averaging<Element>) -> Element? {
        guard let total = sum(using: averaging) else { return nil }
        return averaging.dividing(total, count)
    }
}

extension Sample.Batch where Element == Swift.Duration {

    @inlinable
    public var mean: Swift.Duration? { mean(using: .duration) }

    @inlinable
    public var sum: Swift.Duration? { sum(using: .duration) }
}

extension Sample.Batch where Element == Double {

    @inlinable
    public var mean: Double? { mean(using: .real) }

    @inlinable
    public var sum: Double? { sum(using: .real) }
}

extension Sample.Batch where Element == Int {

    @inlinable
    public var mean: Int? { mean(using: .integer) }

    @inlinable
    public var sum: Int? { sum(using: .integer) }
}
