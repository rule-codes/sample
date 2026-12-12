extension Sample {

    public struct Trend: Sendable, Hashable {

        public let statistic: Int

        public let variance: Double

        public let standardized: Double

        public let included: Int

        public let excluded: Int

        public let ties: Int
    }
}

extension Sample.Trend {

    public init<Observations: Swift::Sequence>(
        _ observations: Observations,
        value: (Observations.Element) -> Double
    ) {
        var values: [Double] = []
        values.reserveCapacity(observations.underestimatedCount)
        var excludedCount = 0

        for observation in observations {
            let projected = value(observation)
            if projected.isFinite {
                values.append(projected)
            } else {
                excludedCount += 1
            }
        }

        var statistic = 0
        if values.count > 1 {
            for earlierIndex in values.indices.dropLast() {
                for later in values[values.index(after: earlierIndex)...] {
                    if later > values[earlierIndex] {
                        statistic += 1
                    } else if later < values[earlierIndex] {
                        statistic -= 1
                    }
                }
            }
        }

        let sampleCount = values.count
        let count = Double(sampleCount)
        let uncorrected = count * (count - 1) * (2 * count + 5)
        values.sort()
        var tieCorrection = 0.0
        var ties = 0
        var start = values.startIndex
        while start < values.endIndex {
            var end = values.index(after: start)
            while end < values.endIndex, values[end] == values[start] { end = values.index(after: end) }
            let frequency = values.distance(from: start, to: end)
            if frequency > 1 {
                let count = Double(frequency)
                tieCorrection += count * (count - 1) * (2 * count + 5)
                ties += 1
            }
            start = end
        }
        let variance = sampleCount > 1 ? (uncorrected - tieCorrection) / 18 : 0

        let standardized: Double
        if variance > 0, statistic > 0 {
            standardized = Double(statistic - 1) / variance.squareRoot()
        } else if variance > 0, statistic < 0 {
            standardized = Double(statistic + 1) / variance.squareRoot()
        } else {
            standardized = 0
        }

        self.init(
            statistic: statistic,
            variance: variance,
            standardized: standardized,
            included: sampleCount,
            excluded: excludedCount,
            ties: ties
        )
    }

    @available(*, deprecated, message: "rewrite: init($0, value: $1)")
    public static func mannKendall<Observations: Swift::Sequence>(
        _ observations: Observations,
        value: (Observations.Element) -> Double
    ) -> Self {
        Self(observations, value: value)
    }
}
