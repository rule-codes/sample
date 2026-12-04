extension Sample {

    /// How far the values of a batch spread from its centre.
    public enum Deviation: Swift::Sendable, Swift::Hashable {

        /// The sample standard deviation: the square root of the mean squared distance from the mean, with the
        /// denominator count − 1.
        case standard

        /// The median absolute deviation: the median of the distances from the median, unscaled.
        case medianAbsolute
    }
}
