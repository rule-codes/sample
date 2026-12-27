@usableFromInline
final class _SampleBatchStorage<Element: ~Copyable> {

    @usableFromInline
    let elements: UniqueArray<Element>

    @usableFromInline
    init(_ elements: consuming UniqueArray<Element>) {
        self.elements = elements
    }
}

extension _SampleBatchStorage: Sendable where Element: Sendable & ~Copyable {}
