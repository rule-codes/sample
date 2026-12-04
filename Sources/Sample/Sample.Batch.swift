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
    public var count: Int { _storage.count }

    @inlinable
    public var isEmpty: Bool { count == 0 }
}

extension Sample.Batch: Swift::Copyable where Element: Swift::Copyable {}

extension Sample.Batch: Swift::Sendable where Element: Swift::Sendable {}

extension Sample.Batch where Element: ~Copyable {

    @inlinable
    public init(
        count: Cardinal,
        sortedBy comparator: Order.Comparator<Element>,
        initializingWith body: (Int) -> Element
    ) {
        let count = Int(bitPattern: count)
        let pointer = UnsafeMutablePointer<Element>.allocate(capacity: Swift::max(count, 1))
        (0..<count).forEach { i in
            unsafe (pointer + i).initialize(to: body(i))
        }
        unsafe Self._insertionSort(pointer, count: count, comparator: comparator)
        self._storage = unsafe _SampleBatchStorage(base: pointer, count: count)
    }

    @available(*, deprecated, message: "rewrite: init(count: Cardinal(UInt($0)), sortedBy: $1, initializingWith: $2)")
    @inlinable
    public init(
        count: Int,
        sortedBy comparator: Order.Comparator<Element>,
        initializingWith body: (Int) -> Element
    ) {
        self.init(count: Cardinal(UInt(count)), sortedBy: comparator, initializingWith: body)
    }

    /// Lends `body` the element at fraction `p` of the sorted batch: 0 is the smallest, 1 the largest and 0.5 the
    /// median. Nil when the batch is empty or `p` is outside 0...1.
    @inlinable
    public borrowing func with<R: ~Copyable>(
        percentile p: Double,
        _ body: (borrowing Element) -> R
    ) -> R? {
        guard count > 0, (0.0...1.0).contains(p) else { return nil }
        let index = Int(Double(count) * p)

        let clamped = Swift::min(index, count - 1)
        return unsafe body((self._storage.base + clamped).pointee)
    }

    @available(*, deprecated, renamed: "with(percentile:_:)")
    @inlinable
    public borrowing func withPercentile<R: ~Copyable>(
        _ p: Double,
        _ body: (borrowing Element) -> R
    ) -> R? {
        with(percentile: p, body)
    }

    @available(*, deprecated, message: "rewrite: with(percentile: 0, $0)")
    @inlinable
    public borrowing func withMin<R: ~Copyable>(_ body: (borrowing Element) -> R) -> R? {
        with(percentile: 0, body)
    }

    @available(*, deprecated, message: "rewrite: with(percentile: 1, $0)")
    @inlinable
    public borrowing func withMax<R: ~Copyable>(_ body: (borrowing Element) -> R) -> R? {
        with(percentile: 1, body)
    }

    @available(*, deprecated, message: "rewrite: with(percentile: 0.5, $0)")
    @inlinable
    public borrowing func withMedian<R: ~Copyable>(_ body: (borrowing Element) -> R) -> R? {
        with(percentile: 0.5, body)
    }
}

extension Sample.Batch where Element: ~Copyable {

    @usableFromInline
    static func _insertionSort(
        _ base: UnsafeMutablePointer<Element>,
        count: Int,
        comparator: Order.Comparator<Element>
    ) {
        guard count > 1 else { return }
        (1..<count).forEach { i in
            var j = i
            while j > 0 {
                let shouldSwap = unsafe comparator(
                    (base + j - 1).pointee,
                    (base + j).pointee
                ).isGreater
                guard shouldSwap else { break }
                let temp = unsafe (base + j).move()
                unsafe (base + j).initialize(to: (base + j - 1).move())
                unsafe (base + j - 1).initialize(to: temp)
                j -= 1
            }
        }
    }
}
