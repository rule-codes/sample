@safe
@usableFromInline

final class _SampleBatchStorage<Element: ~Copyable> {

    @usableFromInline
    let base: UnsafeMutablePointer<Element>

    @usableFromInline
    let count: Int

    @usableFromInline
    init(base: UnsafeMutablePointer<Element>, count: Int) {
        unsafe self.base = base
        self.count = count
    }

    deinit {
        unsafe base.deinitialize(count: count)
        unsafe base.deallocate()
    }
}

// swift-linter:disable:next unchecked sendable without reason
// REASON: The storage is immutable after its initializer: the pointer and the count are written once and no member
// writes through the pointer, so a Sendable element is all that crosses threads.
extension _SampleBatchStorage: @unchecked Sendable where Element: Sendable & ~Copyable {}
