extension Sample.Batch where Element == Int {

    @inlinable
    public var mean: Int? { mean(using: .integer) }

    @inlinable
    public var sum: Int? { sum(using: .integer) }
}
