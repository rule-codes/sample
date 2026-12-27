public import Cardinal
public import Order

extension Sample {

    public struct Batch<Element: ~Copyable>: ~Copyable {

        @usableFromInline
        let _storage: _SampleBatchStorage<Element>
    }
}

extension Sample.Batch where Element: ~Copyable {
    @inlinable
    public var count: Int { _storage.elements.count }

    @inlinable
    public var isEmpty: Bool { count == 0 }
}

extension Sample.Batch: Swift::Copyable where Element: Swift::Copyable {}

extension Sample.Batch: Swift::Sendable where Element: Swift::Sendable {}

extension Sample.Batch where Element: ~Copyable {

    @inlinable
    @inline(__always)
    public init?(
        count: Cardinal,
        sortedBy comparator: Order.Comparator<Element>,
        initializingWith body: (Int) -> Element
    ) {
        guard let count = Int(exactly: count),
            !count.multipliedReportingOverflow(by: MemoryLayout<Element>.stride).overflow
        else { return nil }
        var elements = UniqueArray<Element>(capacity: count)
        for index in (0..<count) {
            elements.append(body(index))
        }
        Self._insertionSort(&elements, comparator: comparator)
        self._storage = _SampleBatchStorage(elements)
    }

    @inlinable
    public borrowing func with<R: ~Copyable>(
        percentile p: Double,
        _ body: (borrowing Element) -> R
    ) -> R? {
        guard count > 0, p >= 0, p <= 1, let index = Int(exactly: (Double(count) * p).rounded(.towardZero))
        else { return nil }
        return body(_storage.elements[Swift::min(index, count - 1)])
    }
}

extension Sample.Batch where Element: ~Copyable {

    @inlinable
    static func _insertionSort(
        _ elements: inout UniqueArray<Element>,
        comparator: Order.Comparator<Element>
    ) {
        for end in elements.indices {
            var index = end
            while index > 0, comparator(elements[index - 1], elements[index]).isGreater {
                elements.swapAt(index - 1, index)
                index -= 1
            }
        }
    }
}
