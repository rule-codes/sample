public import Order

extension Sample.Batch where Element: Copyable {

    @inlinable
    public func percentile(_ p: Double) -> Element? {
        with(percentile: p) { $0 }
    }

    @inlinable
    public var min: Element? { with(percentile: 0) { $0 } }

    @inlinable
    public var max: Element? { with(percentile: 1) { $0 } }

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
        var elements = UniqueArray<Element>()
        elements.append(copying: values)
        var span = elements.mutableSpan
        span.withUnsafeMutableBufferPointer { buffer in
            var buffer = unsafe buffer
            unsafe buffer.sort { comparator($0, $1).isLess }
        }
        self._storage = _SampleBatchStorage(elements)
    }
}

extension Sample.Batch
where Element: Swift::Comparable & SendableMetatype & Copyable {

    @inlinable
    public init(_ values: [Element]) {
        var elements = UniqueArray<Element>()
        elements.append(copying: values)
        var span = elements.mutableSpan
        span.withUnsafeMutableBufferPointer { buffer in
            var buffer = unsafe buffer
            unsafe buffer.sort { $0 < $1 || ($1 != $1 && $0 == $0) }
        }
        self._storage = _SampleBatchStorage(elements)
    }
}
