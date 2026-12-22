extension Sample.Batch where Element == Int {

    @inlinable
    public var mean: Int? { mean(using: .integer) }
}
