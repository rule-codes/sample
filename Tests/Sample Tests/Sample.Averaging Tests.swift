import Sample
import Testing

enum `Sample.Averaging Tests` {}

extension `Sample.Averaging Tests` {
    @Suite
    struct `Sample averaging projects values into sums means and deviations` {

        @Test
        func `Floating point sample means average every observation`() {
            let batch = Sample.Batch([1.0, 2.0, 3.0, 4.0, 5.0])
            #expect(batch.mean == 3.0)
        }

        @Test
        func `Integer sample means average every observation`() {
            let batch = Sample.Batch([10, 20, 30])
            #expect(batch.mean == 20)
        }

        @Test
        func `Empty sample batches have no mean`() {
            let batch = Sample.Batch<Double>([], sortedBy: .ascending)
            #expect(batch.mean == nil)
        }

        @Test
        func `Floating point sample sums include every observation`() {
            let batch = Sample.Batch([1.0, 2.0, 3.0])
            #expect(batch.sum == 6.0)
        }

        @Test
        func `Explicit averaging witnesses determine the sample mean`() {
            let batch = Sample.Batch([10.0, 20.0, 30.0])
            let result = batch.mean(using: .real)
            #expect(result == 20.0)
        }

        @Test
        func `Sample standard deviation uses the sample variance denominator`() {
            let batch = Sample.Batch([2.0, 4.0, 4.0, 4.0, 5.0, 5.0, 7.0, 9.0])
            let stddev = batch.deviation(.standard)
            #expect(stddev != nil)

            let expected = (32.0 / 7.0).squareRoot()
            #expect(abs(stddev! - expected) < 0.001)
        }

        @Test
        func `A single sample has no sample standard deviation`() {
            let batch = Sample.Batch([42.0])
            #expect(batch.deviation(.standard) == nil)
        }

        @Test
        func `Empty sample batches have no standard deviation`() {
            let batch = Sample.Batch<Double>([], sortedBy: .ascending)
            #expect(batch.deviation(.standard) == nil)
        }

        @Test
        func `Real averaging witnesses provide addition division and zero`() {
            let averaging = Sample.Averaging<Double>.real
            let sum = averaging.adding(3.0, 4.0)
            #expect(sum == 7.0)
            let divided = averaging.dividing(10.0, 2)
            #expect(divided == 5.0)
            #expect(averaging.zero == 0.0)
        }
    }
}

extension `Sample.Averaging Tests`.`Sample averaging projects values into sums means and deviations` {
    @Test(arguments: [-1.25, -0.25, 0.0, 0.25, 1.25])
    func `duration projection preserves fractional seconds`(_ seconds: Double) {
        let averaging = Sample.Averaging<Swift.Duration>.duration
        #expect(averaging.project(.seconds(seconds)) == seconds)
    }
}

extension `Sample.Averaging Tests`.`Sample averaging projects values into sums means and deviations` {

    @Test
    func `Integer sums beyond the largest integer have no sum and no mean`() {
        let averaging = Sample.Averaging<Int>.integer
        #expect(averaging.adding(.max - 1, 1) == .max)
        #expect(averaging.adding(.max, 1) == nil)
        #expect(averaging.adding(.min, -1) == nil)
        #expect(Sample.Batch([Int.max, 1]).sum(using: .integer) == nil)
        #expect(Sample.Batch([Int.max, 1]).mean == nil)
        #expect(Sample.Batch([Int.max, 1]).deviation(.standard, using: .integer) == nil)
    }

    @Test
    func `Integers have no quotient by zero nor beyond the largest integer`() {
        let averaging = Sample.Averaging<Int>.integer
        #expect(averaging.dividing(-7, 2) == -3)
        #expect(averaging.dividing(7, 0) == nil)
        #expect(averaging.dividing(.min, -1) == nil)
    }

    @Test
    func `Integers embed only the numbers they can hold`() {
        let averaging = Sample.Averaging<Int>.integer
        #expect(averaging.embed(2.9) == 2)
        #expect(averaging.embed(-2.9) == -2)
        #expect(averaging.embed(0x1p63.nextDown) == Int(0x1p63.nextDown))
        #expect(averaging.embed(-0x1p63) == .min)
        for number in [0x1p63, (-0x1p63).nextDown, .infinity, -.infinity, .nan] {
            #expect(averaging.embed(number) == nil)
        }
    }

    @Test
    func `Durations beyond the native extent have no sum and no mean`() {
        let averaging = Sample.Averaging<Swift.Duration>.duration
        let largest = Swift.Duration(attoseconds: .max)
        let one = Swift.Duration(attoseconds: 1)
        #expect(averaging.adding(largest - one, one) == largest)
        #expect(averaging.adding(largest, one) == nil)
        #expect(averaging.adding(.init(attoseconds: .min), .zero - one) == nil)
        #expect(Sample.Batch([largest, one]).sum(using: averaging) == nil)
        #expect(Sample.Batch([largest, one]).mean(using: averaging) == nil)
    }

    @Test
    func `Durations have no quotient by zero nor beyond the native extent`() {
        let averaging = Sample.Averaging<Swift.Duration>.duration
        #expect(averaging.dividing(.init(attoseconds: -7), 2) == .init(attoseconds: -3))
        #expect(averaging.dividing(.seconds(7), 0) == nil)
        #expect(averaging.dividing(.init(attoseconds: .min), -1) == nil)
    }

    @Test
    func `Durations embed seconds up to the native extent`() {
        let averaging = Sample.Averaging<Swift.Duration>.duration
        let beyond = 0x1p127 / 1e18
        #expect(averaging.embed(beyond.nextDown) == .seconds(beyond.nextDown))
        #expect(averaging.embed(-beyond.nextDown) == .seconds(-beyond.nextDown))
        for number in [beyond.nextUp, -beyond.nextUp, 1e30, .infinity, -.infinity, .nan] {
            #expect(averaging.embed(number) == nil)
        }
    }

    @Test
    func `A median deviation wider than any duration has no value`() {
        let batch = Sample.Batch([Swift.Duration(attoseconds: .min), .init(attoseconds: .max)])
        #expect(batch.deviation(.medianAbsolute) == nil)
        #expect(batch.outliers() == nil)
    }

    @Test
    func `Durations within the native extent follow the operators of the standard library`() {
        let averaging = Sample.Averaging<Swift.Duration>.duration
        var state: UInt64 = 0x91a3_7bc8_456d_20ef
        func next() -> Int64 {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int64(bitPattern: state)
        }
        for _ in (0..<4096) {
            let lhs = Swift.Duration(secondsComponent: next(), attosecondsComponent: next())
            let rhs = Swift.Duration(secondsComponent: next(), attosecondsComponent: next())
            let divisor = Int(next() >> 40) | 1
            let seconds = Double(next()) / Double(sign: .plus, exponent: Int(next() & 63), significand: 1)
            #expect(averaging.adding(lhs, rhs) == lhs + rhs)
            #expect(averaging.dividing(lhs, divisor) == lhs / divisor)
            #expect(averaging.embed(seconds) == .seconds(seconds))
        }
    }
}
