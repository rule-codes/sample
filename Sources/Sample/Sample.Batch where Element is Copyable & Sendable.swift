public import Cardinal

extension Sample.Batch where Element: Copyable & Sendable {

    @inlinable
    public func sum(using averaging: Sample.Averaging<Element>) -> Element? {
        guard count > 0 else { return nil }
        var result = averaging.zero
        (0..<count).forEach { i in
            result = averaging.adding(result, unsafe self._storage.base[i])
        }
        return result
    }

    @inlinable
    public func mean(using averaging: Sample.Averaging<Element>) -> Element? {
        guard let total = sum(using: averaging) else { return nil }
        return averaging.dividing(total, count)
    }

    /// The deviation `kind` of the batch. Nil below two observations for `.standard`, and for an empty batch.
    @inlinable
    public func deviation(
        _ kind: Sample.Deviation,
        using averaging: Sample.Averaging<Element>
    ) -> Element? {
        switch kind {
        case .standard:
            guard count > 1, let m = mean(using: averaging) else { return nil }
            let meanDouble = averaging.project(m)
            var sumSquares: Double = 0
            (0..<count).forEach { i in
                let diff = averaging.project(unsafe self._storage.base[i]) - meanDouble
                sumSquares += diff * diff
            }
            let variance = sumSquares / Double(count - 1)
            return averaging.embed(variance.squareRoot())

        case .medianAbsolute:
            guard count > 0, let med = median else { return nil }
            let medianDouble = averaging.project(med)
            var deviations: [Double] = []
            deviations.reserveCapacity(count)
            (0..<count).forEach { i in
                deviations.append(Swift::abs(averaging.project(unsafe self._storage.base[i]) - medianDouble))
            }
            deviations.sort()
            let middle = deviations.count / 2
            let madDouble =
                deviations.count % 2 == 1
                ? deviations[middle]
                : (deviations[middle - 1] + deviations[middle]) / 2.0
            return averaging.embed(madDouble)
        }
    }

    @available(*, deprecated, message: "rewrite: deviation(.standard, using: $0)")
    @inlinable
    public func standardDeviation(
        using averaging: Sample.Averaging<Element>
    ) -> Element? {
        deviation(.standard, using: averaging)
    }

    @available(*, deprecated, message: "rewrite: deviation(.medianAbsolute, using: $0)")
    @inlinable
    public func medianAbsoluteDeviation(
        using averaging: Sample.Averaging<Element>
    ) -> Element? {
        deviation(.medianAbsolute, using: averaging)
    }

    /// The coefficient of variation: the standard deviation over the mean, as a percentage. Nil below two
    /// observations and when the projected mean is zero.
    @inlinable
    public func variation(
        using averaging: Sample.Averaging<Element>
    ) -> Double? {
        guard let sd = deviation(.standard, using: averaging),
            let m = mean(using: averaging)
        else { return nil }
        let meanDouble = averaging.project(m)
        guard meanDouble != 0 else { return nil }
        return (averaging.project(sd) / meanDouble) * 100.0
    }

    @available(*, deprecated, renamed: "variation(using:)")
    @inlinable
    public func coefficientOfVariation(
        using averaging: Sample.Averaging<Element>
    ) -> Double? {
        variation(using: averaging)
    }

    /// The number of observations farther from the median than `k` median absolute deviations.
    @inlinable
    public func outliers(
        using averaging: Sample.Averaging<Element>,
        threshold k: Double = 3.0
    ) -> Cardinal? {
        guard let med = median,
            let mad = deviation(.medianAbsolute, using: averaging)
        else { return nil }
        let medianDouble = averaging.project(med)
        let madDouble = averaging.project(mad)
        guard madDouble > 0 else { return 0 }

        var outliers: UInt = 0
        (0..<self.count).forEach { i in
            let deviation = Swift::abs(averaging.project(unsafe self._storage.base[i]) - medianDouble)
            if deviation > k * madDouble {
                outliers += 1
            }
        }
        return Cardinal(outliers)
    }

    @available(*, deprecated, renamed: "outliers(using:threshold:)")
    @inlinable
    public func outlierCount(
        using averaging: Sample.Averaging<Element>,
        threshold k: Double = 3.0
    ) -> Int? {
        outliers(using: averaging, threshold: k).map(Int.init(bitPattern:))
    }
}
