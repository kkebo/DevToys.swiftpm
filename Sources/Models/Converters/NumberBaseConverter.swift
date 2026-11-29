struct NumberBaseConverter {
    var isFormatOn = true

    func convert(
        _ value: Int64,
        to type: NumberType,
        uppercase: Bool = true,
    ) -> String {
        guard value != 0 else {
            guard type == .binary else {
                return "0"
            }
            return "0000"
        }

        var converted: String
        if type != .decimal && value < 0 {
            // 2's complement
            converted = .init(
                UInt64(bitPattern: value),
                radix: type.radix,
                uppercase: uppercase,
            )
        } else {
            converted = .init(
                value,
                radix: type.radix,
                uppercase: uppercase,
            )
        }

        if type == .binary {
            // Zero Padding
            converted =
                String(
                    repeating: "0",
                    count: value.leadingZeroBitCount % 4,
                ) + converted
        }

        return self.isFormatOn
            ? Self.format(converted, type: type)
            : converted
    }

    private static func format(
        _ value: String,
        type: NumberType,
    ) -> String {
        value
            .reversed()
            .enumerated()
            .reduce(into: "") { acc, cur in
                let (i, c) = cur
                if i > 0 && c != "-"
                    && i.isMultiple(of: type.digitsInGroup)
                {
                    acc = String(c) + type.separator + acc
                } else {
                    acc = String(c) + acc
                }
            }
    }

    func parse(_ s: String, as type: NumberType) -> Int64? {
        if type == .decimal {
            .init(
                String(s.filter { !$0.isWhitespace && $0 != "," }),
                radix: type.radix,
            )
        } else {
            UInt64(
                String(s.filter { !$0.isWhitespace && $0 != "," }),
                radix: type.radix,
            )
            .map(Int64.init(bitPattern:))
        }
    }
}

#if TESTING_ENABLED
    private import Foundation
    import PlaygroundTester

    @objcMembers
    final class NumberBaseConverterTests: TestCase {
        func testConvertToHexadecimal() {
            var converter = NumberBaseConverter()
            AssertEqual(
                "75C 710D",
                other: converter.convert(123_498_765, to: .hexadecimal),
            )
            AssertEqual(
                "FFFF FFFF FFFF FFFF",
                other: converter.convert(-1, to: .hexadecimal),
            )
            converter.isFormatOn = false
            AssertEqual(
                "75C710D",
                other: converter.convert(123_498_765, to: .hexadecimal),
            )
        }

        func testConvertToDecimal() {
            var converter = NumberBaseConverter()
            AssertEqual(
                "123,498,765",
                other: converter.convert(123_498_765, to: .decimal),
            )
            AssertEqual(
                "-1",
                other: converter.convert(-1, to: .decimal),
            )
            converter.isFormatOn = false
            AssertEqual(
                "123498765",
                other: converter.convert(123_498_765, to: .decimal),
            )
        }

        func testConvertToOctal() {
            var converter = NumberBaseConverter()
            AssertEqual(
                "727 070 415",
                other: converter.convert(123_498_765, to: .octal),
            )
            AssertEqual(
                "1 777 777 777 777 777 777 777",
                other: converter.convert(-1, to: .octal),
            )
            converter.isFormatOn = false
            AssertEqual(
                "727070415",
                other: converter.convert(123_498_765, to: .octal),
            )
        }

        func testConvertToBinary() {
            var converter = NumberBaseConverter()
            AssertEqual(
                "0111 0101 1100 0111 0001 0000 1101",
                other: converter.convert(123_498_765, to: .binary),
            )
            AssertEqual(
                "1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111",
                other: converter.convert(-1, to: .binary),
            )
            AssertEqual(
                "0000",
                other: converter.convert(0, to: .binary),
            )
            converter.isFormatOn = false
            AssertEqual(
                "0111010111000111000100001101",
                other: converter.convert(123_498_765, to: .binary),
            )
        }

        func testParseAsHexadecimal() {
            let converter = NumberBaseConverter()
            AssertEqual(
                123_498_765,
                other: converter.parse("75C,710D", as: .hexadecimal),
            )
            AssertEqual(
                123_498_765,
                other: converter.parse("75C 710D", as: .hexadecimal),
            )
            AssertEqual(
                123_498_765,
                other: converter.parse("75C710D", as: .hexadecimal),
            )
            AssertEqual(
                -1,
                other: converter.parse(
                    "FFFF FFFF FFFF FFFF",
                    as: .hexadecimal,
                ),
            )
        }

        func testParseAsDecimal() {
            let converter = NumberBaseConverter()
            AssertEqual(
                123_498_765,
                other: converter.parse("123,498,765", as: .decimal),
            )
            AssertEqual(
                123_498_765,
                other: converter.parse("123 498 765", as: .decimal),
            )
            AssertEqual(
                123_498_765,
                other: converter.parse("123498765", as: .decimal),
            )
            AssertEqual(-1, other: converter.parse("-1", as: .decimal))
        }

        func testParseAsOctal() {
            let converter = NumberBaseConverter()
            AssertEqual(
                123_498_765,
                other: converter.parse("727,070,415", as: .octal),
            )
            AssertEqual(
                123_498_765,
                other: converter.parse("727 070 415", as: .octal),
            )
            AssertEqual(
                123_498_765,
                other: converter.parse("727070415", as: .octal),
            )
            AssertEqual(
                -1,
                other: converter.parse(
                    "1 777 777 777 777 777 777 777",
                    as: .octal,
                ),
            )
        }

        func testParseAsBinary() {
            let converter = NumberBaseConverter()
            AssertEqual(
                123_498_765,
                other: converter.parse(
                    "0111,0101,1100,0111,0001,0000,1101",
                    as: .binary,
                ),
            )
            AssertEqual(
                123_498_765,
                other: converter.parse(
                    "0111 0101 1100 0111 0001 0000 1101",
                    as: .binary,
                ),
            )
            AssertEqual(
                123_498_765,
                other: converter.parse(
                    "0111010111000111000100001101",
                    as: .binary,
                ),
            )
            AssertEqual(
                -1,
                other: converter.parse(
                    "1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111",
                    as: .binary,
                ),
            )
        }

        func testParseInvalidString() {
            let converter = NumberBaseConverter()
            AssertEqual(nil, other: converter.parse("", as: .hexadecimal))
            AssertEqual(nil, other: converter.parse("", as: .decimal))
            AssertEqual(nil, other: converter.parse("", as: .octal))
            AssertEqual(nil, other: converter.parse("", as: .binary))
            AssertEqual(nil, other: converter.parse(" ", as: .hexadecimal))
            AssertEqual(nil, other: converter.parse(" ", as: .decimal))
            AssertEqual(nil, other: converter.parse(" ", as: .octal))
            AssertEqual(nil, other: converter.parse(" ", as: .binary))
            AssertEqual(nil, other: converter.parse("-", as: .hexadecimal))
            AssertEqual(nil, other: converter.parse("-", as: .decimal))
            AssertEqual(nil, other: converter.parse("-", as: .octal))
            AssertEqual(nil, other: converter.parse("-", as: .binary))
            AssertEqual(nil, other: converter.parse(",", as: .hexadecimal))
            AssertEqual(nil, other: converter.parse(",", as: .decimal))
            AssertEqual(nil, other: converter.parse(",", as: .octal))
            AssertEqual(nil, other: converter.parse(",", as: .binary))
            AssertEqual(nil, other: converter.parse("-1", as: .hexadecimal))
            AssertEqual(nil, other: converter.parse("-1", as: .octal))
            AssertEqual(nil, other: converter.parse("-1", as: .binary))
        }

        func testParseEdgeCases() {
            let converter = NumberBaseConverter()
            AssertEqual(-1, other: converter.parse(" -1", as: .decimal))
            AssertEqual(-1, other: converter.parse("- 1", as: .decimal))
            AssertEqual(-1, other: converter.parse("-1 ", as: .decimal))
            AssertEqual(-1, other: converter.parse(",-1", as: .decimal))
            AssertEqual(-1, other: converter.parse("-,1", as: .decimal))
            AssertEqual(-1, other: converter.parse("-1,", as: .decimal))
            AssertEqual(-1, other: converter.parse(", -1", as: .decimal))
            AssertEqual(1, other: converter.parse(" 1", as: .hexadecimal))
            AssertEqual(1, other: converter.parse(" 1", as: .decimal))
            AssertEqual(1, other: converter.parse(" 1", as: .octal))
            AssertEqual(1, other: converter.parse(" 1", as: .binary))
            AssertEqual(1, other: converter.parse("1 ", as: .hexadecimal))
            AssertEqual(1, other: converter.parse("1 ", as: .decimal))
            AssertEqual(1, other: converter.parse("1 ", as: .octal))
            AssertEqual(1, other: converter.parse("1 ", as: .binary))
            AssertEqual(1, other: converter.parse(",1", as: .hexadecimal))
            AssertEqual(1, other: converter.parse(",1", as: .decimal))
            AssertEqual(1, other: converter.parse(",1", as: .octal))
            AssertEqual(1, other: converter.parse(",1", as: .binary))
            AssertEqual(1, other: converter.parse("1,", as: .hexadecimal))
            AssertEqual(1, other: converter.parse("1,", as: .decimal))
            AssertEqual(1, other: converter.parse("1,", as: .octal))
            AssertEqual(1, other: converter.parse("1,", as: .binary))
            AssertEqual(1, other: converter.parse(", 1", as: .hexadecimal))
            AssertEqual(1, other: converter.parse(", 1", as: .decimal))
            AssertEqual(1, other: converter.parse(", 1", as: .octal))
            AssertEqual(1, other: converter.parse(", 1", as: .binary))
        }
    }
#endif
