import Order
import Sample
import Testing

enum `Sample.Batch+MedianAbsoluteDeviation Tests` {}

extension `Sample.Batch+MedianAbsoluteDeviation Tests` {
    @Suite
    struct `Sample median deviations measure robust dispersion and outliers` {

        @Test
        func `Empty sample batches have no median absolute deviation`() {
            let batch = Sample.Batch<Double>([], sortedBy: .ascending)
            #expect(batch.deviation(.medianAbsolute) == nil)
        }

        @Test
        func `A single sample has zero median absolute deviation`() {
            let batch = Sample.Batch([42.0])
            #expect(batch.deviation(.medianAbsolute) == 0.0)
        }

        @Test
        func `Uniform samples have zero median absolute deviation`() {
            let batch = Sample.Batch([7.0, 7.0, 7.0, 7.0, 7.0])
            #expect(batch.deviation(.medianAbsolute) == 0.0)
        }

        @Test
        func `Sample median absolute deviation matches the expected dispersion`() {

            let batch = Sample.Batch([1.0, 2.0, 3.0, 4.0, 5.0])
            #expect(batch.deviation(.medianAbsolute) == 1.0)
        }

        @Test
        func `An even number of samples averages the two middle deviations`() {
            let batch = Sample.Batch([1.0, 2.0, 3.0, 10.0])
            #expect(batch.deviation(.medianAbsolute) == 1.5)
        }

        @Test
        func `A deviation that is not a number stands after every other deviation`() {
            let values = [5.0, .nan, 1.0, 2.0, 3.0, 4.0]
            let first = Order.Comparator<Double> { lhs, rhs in
                Order.Comparison(lhs.isNaN ? -.infinity : lhs, rhs.isNaN ? -.infinity : rhs)
            }
            #expect(Sample.Batch(values).deviation(.medianAbsolute) == 1.5)
            #expect(Sample.Batch(values, sortedBy: first).deviation(.medianAbsolute) == 1.5)
        }

        @Test
        func `Median absolute deviation resists a distant outlier`() {

            let batch = Sample.Batch([1.0, 2.0, 3.0, 4.0, 100.0])
            #expect(batch.deviation(.medianAbsolute) == 1.0)
        }

        @Test
        func `Duration samples preserve the duration unit of median absolute deviation`() {
            let batch = Sample.Batch<Swift.Duration>([
                .seconds(1), .seconds(2), .seconds(3), .seconds(4), .seconds(5),
            ])
            #expect(batch.deviation(.medianAbsolute) == .seconds(1))
        }

        @Test
        func `Empty sample batches have no outlier count`() {
            let batch = Sample.Batch<Double>([], sortedBy: .ascending)
            #expect(batch.outliers() == nil)
        }

        @Test
        func `Uniform sample batches contain no outliers`() {
            let batch = Sample.Batch([5.0, 5.0, 5.0, 5.0, 5.0])
            #expect(batch.outliers() == 0)
        }

        @Test
        func `Evenly spaced samples remain within the default outlier threshold`() {

            let batch = Sample.Batch([1.0, 2.0, 3.0, 4.0, 5.0])
            #expect(batch.outliers() == 0)
        }

        @Test
        func `Sample outlier counting identifies a distant observation`() {

            let batch = Sample.Batch([1.0, 2.0, 3.0, 4.0, 100.0])
            #expect(batch.outliers() == 1)
        }

        @Test
        func `Sample outlier counting applies the requested threshold`() {

            let batch = Sample.Batch([1.0, 2.0, 3.0, 4.0, 5.0])
            #expect(batch.outliers(threshold: 1.5) == 2)
        }

        @Test
        func `Duration sample outlier counting identifies a distant duration`() {
            let batch = Sample.Batch<Swift.Duration>([
                .seconds(1), .seconds(2), .seconds(3), .seconds(4), .seconds(100),
            ])
            #expect(batch.outliers() == 1)
        }
    }
}
