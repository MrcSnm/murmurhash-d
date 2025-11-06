//-----------------------------------------------------------------------------
// MurmurHash2 was written by Austin Appleby, and is placed in the public
// domain. The author hereby disclaims copyright to this source code.

// Note - This code makes a few assumptions about how your machine behaves -

// 1. We can read a 4-byte value from any address without crashing
// 2. sizeof(int) == 4

// And it has a few limitations -

// 1. It will not work incrementally.
// 2. It will not produce the same results on little-endian and big-endian
//    machines.

module murmurhash2;


uint MurmurHash2 ( const void * key, int len, uint seed )
{
    // 'm' and 'r' are mixing constants generated offline.
    // They're not really 'magic', they just happen to work well.

    const uint m = 0x5bd1e995;
    const int r = 24;

    // Initialize the hash to a 'random' value

    uint h = seed ^ len;

    // Mix 4 bytes at a time into the hash

    const(ubyte)* data = cast(const(ubyte)*)key;

    while(len >= 4)
    {
        uint k = *cast(uint*)data;

        k *= m;
        k ^= k >> r;
        k *= m;

        h *= m;
        h ^= k;

        data += 4;
        len -= 4;
    }

    // Handle the last few bytes of the input array

    switch(len)
    {
        case 3: h ^= data[2] << 16; goto case 2;
        case 2: h ^= data[1] << 8; goto case 1;
        case 1: h ^= data[0]; h *= m; break;
        default: break;
    }

    // Do a few final mixes of the hash to ensure the last few
    // bytes are well-incorporated.

    h ^= h >> 13;
    h *= m;
    h ^= h >> 15;

    return h;
}

ulong MurmurHash64A ( const void * key, int len, ulong seed )
{
    const ulong m = 0xc6a4a7935bd1e995;
    const int r = 47;

    ulong h = seed ^ (len * m);

    const(ulong)* data = cast(const(ulong)*)key;
    const(ulong)* end = data + (len/8);

    while(data != end)
    {
        ulong k = *data++;

        k *= m;
        k ^= k >> r;
        k *= m;

        h ^= k;
        h *= m;
    }
    const(ubyte) * data2 = cast(const(ubyte)*)data;
    switch(len & 7)
    {
        case 7: h ^= ulong(data2[6]) << 48; goto case 6;
        case 6: h ^= ulong(data2[5]) << 40; goto case 5;
        case 5: h ^= ulong(data2[4]) << 32; goto case 4;
        case 4: h ^= ulong(data2[3]) << 24; goto case 3;
        case 3: h ^= ulong(data2[2]) << 16; goto case 2;
        case 2: h ^= ulong(data2[1]) << 8;  goto case 1;
        case 1: h ^= ulong(data2[0]); h *= m;  break;
        default: break;
    }
    h ^= h >> r;
    h *= m;
    h ^= h >> r;

    return h;
} 

// 64-bit hash for 32-bit platforms

ulong MurmurHash64B ( const(void)* key, int len, ulong seed )
{
    const uint m = 0x5bd1e995;
    const int r = 24;

    uint h1 = cast(uint)(seed) ^ len;
    uint h2 = cast(uint)(seed >> 32);

    const(uint)* data = cast(const(uint)*)key;

    while(len >= 8)
    {
        uint k1 = *data++;
        k1 *= m; k1 ^= k1 >> r; k1 *= m;
        h1 *= m; h1 ^= k1;
        len -= 4;

        uint k2 = *data++;
        k2 *= m; k2 ^= k2 >> r; k2 *= m;
        h2 *= m; h2 ^= k2;
        len -= 4;
    }

    if(len >= 4)
    {
        uint k1 = *data++;
        k1 *= m; k1 ^= k1 >> r; k1 *= m;
        h1 *= m; h1 ^= k1;
        len -= 4;
    }

    switch(len)
    {
        case 3: h2 ^= (cast(ubyte*)data)[2] << 16; goto case 2;
        case 2: h2 ^= (cast(ubyte*)data)[1] << 8; goto case 1;
        case 1: h2 ^= (cast(ubyte*)data)[0]; h2 *= m; break;
        default: break;
    }

    h1 ^= h2 >> 18; h1 *= m;
    h2 ^= h1 >> 22; h2 *= m;
    h1 ^= h2 >> 17; h1 *= m;
    h2 ^= h1 >> 19; h2 *= m;

    ulong h = h1;

    h = (h << 32) | h2;

    return h;
}