extension Float16 {
    var ieeeBits: UInt16 { unsafeBitCast(self, to: UInt16.self) }

    init(ieeeBits: UInt16) { self = unsafeBitCast(ieeeBits, to: Float16.self) }
}

extension Float {
    var ieeeBits: UInt32 { bitPattern }

    init(ieeeBits: UInt32) { self = Float(bitPattern: ieeeBits) }
}
