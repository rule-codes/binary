#if Serializer
    public import Binary
    public import CPU
    extension CPU.Integrity.Cyclic.Checksum: Binary.Serializable {}
#endif
