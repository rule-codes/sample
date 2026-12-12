#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Sample
    import Testing

    extension Allocations {
        @Test
        func `Sample batch and trend`() {
            let values = [5, 3, 9, 1, 7]
            let observations = [1.0, 2.0, 2.0, 4.0, 3.0]
            Self.record("Sample.Batch.init(_:)", expected: 2) { Benchmark.consume(Sample.Batch(values).count) }
            Self.record("Sample.Trend.init(_:value:)", expected: 1) {
                Benchmark.consume(Sample.Trend(observations) { $0 })
            }
        }
    }
#endif
