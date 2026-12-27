import Cardinal
import Order
import Sample
import Testing

extension `Sample.Batch Tests` {
    @Suite
    struct `Order comparators sort a batch` {

        @Test
        func `order comparator constructs a sorted sample batch`() throws {
            let values = [4, 1, 3, 2]
            let comparator: Order.Comparator<Int> = .ascending
            let batch = try #require(
                Sample.Batch(
                    count: Cardinal(UInt(values.count)),
                    sortedBy: comparator,
                    initializingWith: { values[$0] }
                )
            )

            #expect(batch.with(percentile: 0) { $0 } == 1)
            #expect(batch.with(percentile: 0.5) { $0 } == 3)
            #expect(batch.with(percentile: 1) { $0 } == 4)
        }
    }
}
