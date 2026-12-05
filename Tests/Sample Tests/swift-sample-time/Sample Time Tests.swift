import Sample
import Testing
import Time

enum `Sample Time Tests` {}

extension `Sample Time Tests` {
    @Suite
    struct `Duration sampling retains temporal units` {
        @Test func `duration averaging projects and embeds signed fractional seconds`() {
            let averaging = Sample.Averaging<Swift.Duration>.duration
            #expect(averaging.zero == .zero)
            #expect(averaging.project(.milliseconds(1250)) == 1.25)
            #expect(averaging.project(.milliseconds(-1250)) == -1.25)
            #expect(averaging.embed(1.25) == .milliseconds(1250))
            #expect(averaging.embed(-1.25) == .milliseconds(-1250))
            #expect(averaging.project(.init(attoseconds: 1)) == 1e-18)
        }

        @Test func `duration samples retain their sum mean and dispersion`() {
            let averaging = Sample.Averaging<Swift.Duration>.duration
            let batch = Sample.Batch([
                Swift.Duration.milliseconds(-500), .milliseconds(500), .milliseconds(1500),
            ])
            #expect(batch.sum(using: averaging) == .milliseconds(1500))
            #expect(batch.mean(using: averaging) == .milliseconds(500))
            #expect(batch.deviation(.standard, using: averaging) == .seconds(1))
        }

        @Test func `duration sampling adopts the lower projection and preserves the scalar conversion`() {
            let averaging = Sample.Averaging<Swift.Duration>.duration
            let duration = Swift.Duration(
                secondsComponent: 1000,
                attosecondsComponent: 250_000_000_000_000_000
            )
            #expect(averaging.project(duration) == 1000.25)
            #expect(duration.in.seconds.bitPattern == 4_652_009_507_864_444_927)
        }

        @Test func `duration projection accepts the full native storage range`() {
            let averaging = Sample.Averaging<Swift.Duration>.duration
            #expect(averaging.project(.init(attoseconds: .max)).bitPattern == 0x4422_725d_d1d2_43ac)
            #expect(averaging.project(.init(attoseconds: .min)).bitPattern == 0xc422_725d_d1d2_43ac)
        }
    }
}
