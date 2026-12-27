#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Order
    import Sample
    import Testing

    extension Allocations {
        @Test
        func `Sample batch sorted by a comparator`() {
            let values = [5, 3, 9, 1, 7]
            let comparator: Order.Comparator<Int> = .ascending
            Self.record("Sample.Batch.init(_:sortedBy:)", expected: 2) {
                Benchmark.consume(Sample.Batch(values, sortedBy: comparator).count)
            }
            Self.record("Sample.Batch.init(count:sortedBy:initializingWith:)", expected: 1) {
                Benchmark.consume(
                    Sample.Batch(
                        count: Cardinal(UInt(values.count)),
                        sortedBy: comparator,
                        initializingWith: { values[$0] }
                    )?.count
                )
            }
        }

        @Test
        func `Sample batch of durations`() {
            let batch = Sample.Batch<Swift.Duration>([.seconds(1), .seconds(2), .seconds(4)])
            Self.record("Sample.Batch.mean(using:)", expected: 0) { Benchmark.consume(batch.mean(using: .duration)) }
            Self.record("Sample.Batch.sum(using:)", expected: 0) { Benchmark.consume(batch.sum(using: .duration)) }
            Self.record("Sample.Batch.deviation(_: Sample.Deviation)", expected: 0) {
                Benchmark.consume(batch.deviation(.standard))
            }
            Self.record("Sample.Batch.variation", expected: 0) { Benchmark.consume(batch.variation) }
            Self.record("Sample.Batch.outliers(threshold: Double)", expected: 0) {
                Benchmark.consume(batch.outliers(threshold: 3.0))
            }
        }

        @Test
        func `Sample comparison of durations`() {
            let comparison = Sample.Comparison(
                baseline: Sample.Batch<Swift.Duration>([.seconds(1), .seconds(2)]),
                current: Sample.Batch<Swift.Duration>([.seconds(2), .seconds(3)]),
                metric: .mean,
                polarity: .lowerIsBetter
            )
            Self.record("Sample.Comparison.change(using:)", expected: 0) {
                Benchmark.consume(comparison.change(using: .duration))
            }
            Self.record("Sample.Comparison.isRegression(using:)", expected: 0) {
                Benchmark.consume(comparison.isRegression(using: .duration))
            }
            Self.record("Sample.Comparison.isImprovement(using:)", expected: 0) {
                Benchmark.consume(comparison.isImprovement(using: .duration))
            }
            Self.record("Sample.Comparison.exceeds(tolerance:using:)", expected: 0) {
                Benchmark.consume(comparison.exceeds(tolerance: 0.1, using: .duration))
            }
        }
    }
#endif
