# sample

Use this package when you have repeated measurements (benchmark timings, latencies, counters) and need order statistics, dispersion, a baseline-versus-current verdict, a linear fit or a monotonic-trend test over them.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/sample", branch: "main")`
- `.product(name: "Sample", package: "sample")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Sample` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Sample

- `Sample` (enum)
- `Sample.Accumulator` (struct)
- `Sample.Averaging` (struct)
- `Sample.Batch` (struct)
- `Sample.Comparison` (struct)
- `Sample.Deviation` (enum)
- `Sample.Metric` (enum)
- `Sample.Polarity` (enum)
- `Sample.Regression` (enum)
- `Sample.Regression.Error` (enum)
- `Sample.Regression.Fit` (struct)
- `Sample.Trend` (struct)
