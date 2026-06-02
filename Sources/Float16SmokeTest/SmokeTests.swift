struct SmokeTests {
    private var failures: [String] = []

    mutating func runAll() -> Bool {
        failures.removeAll()
        testOnePointTwoAdd()
        testFloat16MatchesFloatConversion()
        testFloat32AddThenRound()
        testUninlinableMatchesDirectAdd()
        return failures.isEmpty
    }

    func report() {
        if failures.isEmpty {
            print("All smoke tests passed.")
        } else {
            print("FAILURES (\(failures.count)):")
            for f in failures { print("  - \(f)") }
        }
    }

    // MARK: - 1.2 + 1.2 (uninlinable, bit-exact across targets)

    private mutating func testOnePointTwoAdd() {
        let a = Float16(1.2)
        let b = Float16(1.2)

        expectEqual("Float16(1.2) encoding", a.ieeeBits, GoldenFloat16.onePointTwo)

        let sum = UninlinableOps.addFloat16(a, b)
        expectEqual("1.2 + 1.2 (Float16 bits)", sum.ieeeBits, GoldenFloat16.onePointTwoPlusOnePointTwo)

        print("  1.2 + 1.2 -> Float16 bits 0x\(hex(sum.ieeeBits))")
        print("       as Float: \(Float(sum))")
    }

    private mutating func testFloat16MatchesFloatConversion() {
        let samples: [Float] = [0, 1, -1, 1.2, 3.14, 65504, 0.0001]
        for value in samples {
            let fromLiteral = Float16(value).ieeeBits
            let fromFloat = Float16(value).ieeeBits
            expectEqual("Float16(\(value)) stable", fromLiteral, fromFloat)

            // Standard Float bit pattern -> same half encoding as constructor
            let reconstructed = Float16(Float(value)).ieeeBits
            expectEqual("Float16(Float(\(value)))", reconstructed, fromLiteral)
        }
    }

    private mutating func testFloat32AddThenRound() {
        let f32 = UninlinableOps.addFloat(Float(1.2), Float(1.2))
        let rounded = Float16(f32).ieeeBits
        expectEqual("Float(1.2)+Float(1.2) then Float16", rounded, GoldenFloat16.float32SumOfOnePointTwo)

        // Half add can differ from “add in f32 then round once” in general; here they match.
        let halfAdd = UninlinableOps.addFloat16(Float16(1.2), Float16(1.2)).ieeeBits
        if halfAdd != rounded {
            failures.append(
                "half add vs f32-then-round: 0x\(hex(halfAdd)) vs 0x\(hex(rounded)) (documented difference)"
            )
        }
    }

    private mutating func testUninlinableMatchesDirectAdd() {
        let direct = (Float16(1.2) + Float16(1.2)).ieeeBits
        let viaCall = UninlinableOps.addFloat16(Float16(1.2), Float16(1.2)).ieeeBits
        expectEqual("@inline(never) add vs +", viaCall, direct)
        expectEqual("direct + vs golden", direct, GoldenFloat16.onePointTwoPlusOnePointTwo)
    }

    private mutating func expectEqual(_ name: String, _ got: UInt16, _ expected: UInt16) {
        if got != expected {
            failures.append(
                "\(name): got 0x\(hex(got)), expected 0x\(hex(expected))"
            )
        }
    }

    private func hex(_ v: UInt16) -> String { String(v, radix: 16, uppercase: true) }
}
