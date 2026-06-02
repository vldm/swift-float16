/// Arithmetic forced out-of-line so the smoke test exercises real runtime ops,
/// not constant-folded compile-time results.
enum UninlinableOps {
    @inline(never)
    static func addFloat16(_ a: Float16, _ b: Float16) -> Float16 {
        a + b
    }

    @inline(never)
    static func addFloat(_ a: Float, _ b: Float) -> Float {
        a + b
    }

    @inline(never)
    static func addDouble(_ a: Double, _ b: Double) -> Double {
        a + b
    }
}
