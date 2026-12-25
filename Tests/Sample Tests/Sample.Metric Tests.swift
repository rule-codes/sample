import Sample
import Testing

@Suite struct `Sample.Metric Tests` {
    @Test(arguments: [(Sample.Metric.min, "min"), (.median, "median"), (.p999, "p999")])
    func `a metric is described by its name`(metric: Sample.Metric, name: Swift.String) {
        #expect(metric.description == name)
    }
}
