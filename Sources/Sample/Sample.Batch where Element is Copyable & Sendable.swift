public import Cardinal

extension Sample.Batch where Element: Copyable & Sendable {

    @inlinable
    public func sum(using averaging: Sample.Averaging<Element>) -> Element? {
        guard count > 0 else { return nil }
        var result = averaging.zero
        for index in _storage.elements.indices {
            guard let next = averaging.adding(result, _storage.elements[index]) else { return nil }
            result = next
        }
        return result
    }

    @inlinable
    public func mean(using averaging: Sample.Averaging<Element>) -> Element? {
        guard let total = sum(using: averaging) else { return nil }
        return averaging.dividing(total, count)
    }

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
            for index in _storage.elements.indices {
                let diff = averaging.project(_storage.elements[index]) - meanDouble
                sumSquares += diff * diff
            }
            let variance = sumSquares / Double(count - 1)
            return averaging.embed(variance.squareRoot())

        case .medianAbsolute:
            guard let med = median else { return nil }
            let medianDouble = averaging.project(med)
            let madDouble = withTemporaryAllocation(of: Double.self, capacity: count) { deviations in
                for index in _storage.elements.indices {
                    deviations.append((averaging.project(_storage.elements[index]) - medianDouble).magnitude)
                }
                var sorted = deviations.mutableSpan
                sorted.withUnsafeMutableBufferPointer { buffer in
                    var buffer = unsafe buffer
                    unsafe buffer.sort { $0 < $1 || ($1 != $1 && $0 == $0) }
                }
                let middle = sorted.count / 2
                let upper = sorted[middle]
                return sorted.count % 2 == 1 ? upper : (sorted[middle - 1] + upper) / 2.0
            }
            return averaging.embed(madDouble)
        }
    }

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
        for index in _storage.elements.indices {
            let deviation = (averaging.project(_storage.elements[index]) - medianDouble).magnitude
            if deviation > k * madDouble {
                outliers += 1
            }
        }
        return Cardinal(outliers)
    }
}
