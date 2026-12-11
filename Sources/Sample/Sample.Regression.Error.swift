extension Sample.Regression {

    public enum Error: Swift.Error, Sendable, Hashable {

        case insufficientPoints

        case constantX
    }
}
