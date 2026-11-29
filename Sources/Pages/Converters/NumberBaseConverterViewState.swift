import Observation

@Observable
final class NumberBaseConverterViewState {
    var converter = NumberBaseConverter() {
        didSet { self.formatAllText() }
    }
    var inputType = NumberType.decimal
    private(set) var inputValue: Int64? {
        didSet { self.updateOutputValues() }
    }
    var hexadecimal = "" {
        didSet { self.updateInputValueFromHexadecimal() }
    }
    var decimal = "" {
        didSet { self.updateInputValueFromDecimal() }
    }
    var octal = "" {
        didSet { self.updateInputValueFromOctal() }
    }
    var binary = "" {
        didSet { self.updateInputValueFromBinary() }
    }

    var input: String {
        switch self.inputType {
        case .hexadecimal: self.hexadecimal
        case .decimal: self.decimal
        case .octal: self.octal
        case .binary: self.binary
        }
    }

    private func updateInputValueFromHexadecimal() {
        guard self.inputType == .hexadecimal else { return }
        self.inputValue = self.converter.parse(self.hexadecimal, as: .hexadecimal)
    }

    private func updateInputValueFromDecimal() {
        guard self.inputType == .decimal else { return }
        self.inputValue = self.converter.parse(self.decimal, as: .decimal)
    }

    private func updateInputValueFromOctal() {
        guard self.inputType == .octal else { return }
        self.inputValue = self.converter.parse(self.octal, as: .octal)
    }

    private func updateInputValueFromBinary() {
        guard self.inputType == .binary else { return }
        self.inputValue = self.converter.parse(self.binary, as: .binary)
    }

    private func updateOutputValues() {
        if let value = self.inputValue {
            if self.inputType != .hexadecimal {
                self.hexadecimal = self.converter.convert(
                    value,
                    to: .hexadecimal,
                )
            }
            if self.inputType != .decimal {
                self.decimal = self.converter.convert(value, to: .decimal)
            }
            if self.inputType != .octal {
                self.octal = self.converter.convert(value, to: .octal)
            }
            if self.inputType != .binary {
                self.binary = self.converter.convert(value, to: .binary)
            }
        } else {
            if self.inputType != .hexadecimal {
                self.hexadecimal.removeAll()
            }
            if self.inputType != .decimal {
                self.decimal.removeAll()
            }
            if self.inputType != .octal {
                self.octal.removeAll()
            }
            if self.inputType != .binary {
                self.binary.removeAll()
            }
        }
    }

    func formatText(of type: NumberType) {
        guard let inputValue else { return }
        switch type {
        case .hexadecimal:
            self.hexadecimal = self.converter.convert(
                inputValue,
                to: .hexadecimal,
            )
        case .decimal:
            self.decimal = self.converter.convert(inputValue, to: .decimal)
        case .octal:
            self.octal = self.converter.convert(inputValue, to: .octal)
        case .binary:
            self.binary = self.converter.convert(inputValue, to: .binary)
        }
    }

    private func formatAllText() {
        guard let inputValue else { return }
        self.hexadecimal = self.converter.convert(inputValue, to: .hexadecimal)
        self.decimal = self.converter.convert(inputValue, to: .decimal)
        self.octal = self.converter.convert(inputValue, to: .octal)
        self.binary = self.converter.convert(inputValue, to: .binary)
    }
}
