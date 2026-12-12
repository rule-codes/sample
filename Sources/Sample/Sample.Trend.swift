extension Sample {

    public struct Trend: Sendable, Hashable {

        public let statistic: Int

        public let variance: Double

        public let standardized: Double

        public let included: Int

        public let excluded: Int

        public let ties: Int

        @usableFromInline
        init(statistic: Int, variance: Double, standardized: Double, included: Int, excluded: Int, ties: Int) {
            self.statistic = statistic
            self.variance = variance
            self.standardized = standardized
            self.included = included
            self.excluded = excluded
            self.ties = ties
        }
    }
}

extension Sample.Trend {

    @inlinable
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
        var tieCorrection = 0.0
        var ties = 0
        var first = 0
        while first < sampleCount {
            var earlier = 0
            while earlier < first, values[earlier] != values[first] { earlier += 1 }
            if earlier == first {
                var frequency = 1
                var later = first + 1
                while later < sampleCount {
                    if values[later] == values[first] { frequency += 1 }
                    later += 1
                }
                if frequency > 1 {
                    let count = Double(frequency)
                    tieCorrection += count * (count - 1) * (2 * count + 5)
                    ties += 1
                }
            }
            first += 1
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
