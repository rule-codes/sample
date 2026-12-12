public import Order

extension Sample.Batch where Element: Copyable {

    @inlinable
    public func percentile(_ p: Double) -> Element? {
        guard count > 0, (0.0...1.0).contains(p) else { return nil }
        let scaled = Double(count) * p
        let index = scaled >= Double(count) ? count - 1 : Swift::min(Int(scaled), count - 1)
        return unsafe self._storage.base[index]
    }

    @inlinable
    public var min: Element? {
        guard count > 0 else { return nil }
        return unsafe self._storage.base[0]
    }

    @inlinable
    public var max: Element? {
        guard count > 0 else { return nil }

        return unsafe self._storage.base[count - 1]
    }

    @inlinable
    public var median: Element? { percentile(0.5) }

    @inlinable
    public var p50: Element? { percentile(0.50) }

    @inlinable
    public var p75: Element? { percentile(0.75) }

    @inlinable
    public var p90: Element? { percentile(0.90) }

    @inlinable
    public var p95: Element? { percentile(0.95) }

    @inlinable
    public var p99: Element? { percentile(0.99) }

    @inlinable
    public var p999: Element? { percentile(0.999) }
}

extension Sample.Batch where Element: Copyable {

    @inlinable
    public init(_ values: [Element], sortedBy comparator: Order.Comparator<Element>) {
        let count = values.count
        let pointer = UnsafeMutablePointer<Element>.allocate(capacity: Swift::max(count, 1))
        var buffer = unsafe UnsafeMutableBufferPointer(start: pointer, count: count)
        _ = unsafe buffer.initialize(from: values)
        unsafe buffer.sort { comparator($0, $1).isLess }
        self._storage = unsafe _SampleBatchStorage(base: pointer, count: count)
    }
}

extension Sample.Batch
where Element: Swift::Comparable & SendableMetatype & Copyable {

    @inlinable
    public init(_ values: [Element]) {
        self.init(values, sortedBy: Order.Comparator<Element>.ascending)
    }
}
