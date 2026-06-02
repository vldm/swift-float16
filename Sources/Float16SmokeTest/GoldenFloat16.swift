/// IEEE 754 binary16 bit patterns (round-to-nearest-even), verified against Swift `Float16`.
/// Use these for cross-target runs: the same `0x....` must appear on every triple.
enum GoldenFloat16 {
    /// `Float16(1.2)` — not exactly 1.2; ≈ 1.2001953125
    static let onePointTwo: UInt16 = 0x3CCD

    /// `Float16(1.2) + Float16(1.2)` via half-precision add (≈ 2.4003906)
    static let onePointTwoPlusOnePointTwo: UInt16 = 0x40CD

    /// `Float16(Float(1.2) + Float(1.2))` — single round after float32 add (2.4f)
    static let float32SumOfOnePointTwo: UInt16 = 0x40CD
}
