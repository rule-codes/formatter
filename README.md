# formatter

Use this package to turn a value into another value, usually a String, with a formatter that is chosen and configured separately from the value.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/formatter", branch: "main")`
- `.product(name: "Formatter", package: "formatter")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Formatter` (library)

## Traits

- `Time`
- `Number`
- `BitPattern`
- `Tagged`
- `Binary`
- `Byte`
- `Conversions`
- `Radix`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Formatter

- `Binary.Formatter` (struct)
- `Binary.Formatter.Failure` (typealias)
- `Binary.Formatter.Input` (typealias)
- `Binary.Formatter.Output` (typealias)
- `Bit.Formatter` (struct)
- `Bit.Formatter.Failure` (typealias)
- `Bit.Formatter.Output` (typealias)
- `Byte.Formatter` (struct)
- `Byte.Formatter.Failure` (typealias)
- `Byte.Formatter.Input` (typealias)
- `Byte.Formatter.Output` (typealias)
- `Byte.Size` (enum)
- `Byte.Size.Formatter` (struct)
- `Byte.Size.Formatter.Failure` (typealias)
- `Byte.Size.Formatter.Input` (typealias)
- `Byte.Size.Formatter.Output` (typealias)
- `Byte.Size.Scale` (struct)
- `Byte.Size.Scale.Base` (enum)
- `Byte.Size.Scale.Tier` (struct)
- `Formattable` (protocol)
- `Formatter` (enum)
- `Formatter.Closure` (struct)
- `Formatter.Duration` (struct)
- `Formatter.Duration.Failure` (typealias)
- `Formatter.Duration.Input` (typealias)
- `Formatter.Duration.Notation` (enum)
- `Formatter.Duration.Output` (typealias)
- `Formatter.Duration.Unit` (enum)
- `Formatter.Error` (enum)
- `Formatter.Number` (struct)
- `Formatter.Number.Failure` (typealias)
- `Formatter.Number.Grouping` (struct)
- `Formatter.Number.Input` (typealias)
- `Formatter.Number.Output` (typealias)
- `Formatter.Number.Scale` (enum)
- `Formatter.Protocol` (protocol)
- `Pair.Failure` (typealias)
- `Pair.Input` (typealias)
- `Pair.Output` (typealias)
- `Radix.Formatter` (struct)
- `Radix.Formatter.Failure` (typealias)
- `Radix.Formatter.Input` (typealias)
- `Radix.Formatter.Output` (typealias)
- `Radix.Formatter.Sign` (enum)
- `Radix.Formatter.Sign.Display` (struct)
