module murmurhash3;

version(Windows):
extern(Windows) uint  _rotl(uint value, int shift);
alias ROTL32 = _rotl;

extern(Windows) ulong  _rotl64(ulong value, int shift);
alias ROTL64 = _rotl64;


private
{
    pragma(inline, true) uint  getblock32 ( const(uint)* p,  int i ) {return p[i];}
    pragma(inline, true) ulong getblock64 ( const(ulong)* p, int i ) {return p[i];}
    //-----------------------------------------------------------------------------
    // Finalization mix - force all bits of a hash block to avalanche

    pragma(inline, true) uint fmix32 ( uint h )
    {
        h ^= h >> 16;
        h *= 0x85ebca6b;
        h ^= h >> 13;
        h *= 0xc2b2ae35;
        h ^= h >> 16;
        return h;
    }

    //----------

    pragma(inline, true) ulong fmix64 ( ulong k )
    {
        k ^= k >> 33;
        k *= 0xff51afd7ed558ccd;
        k ^= k >> 33;
        k *= 0xc4ceb9fe1a85ec53;
        k ^= k >> 33;
        return k;
    }

}

void MurmurHash3_x64_128 (const(void)* key, const int len, const uint seed, void* output )
{
  const(ubyte)* data = cast(const(ubyte)*)key;
  const int nblocks = len / 16;
  int i;

  ulong h1 = seed;
  ulong h2 = seed;

  ulong c1 = 0x87c37b91114253d5;
  ulong c2 = 0x4cf5ad432745937f;

  //----------
  // body

  const (ulong) * blocks = cast(const(ulong)*)(data);

  for(i = 0; i < nblocks; i++)
  {
    ulong k1 = getblock64(blocks,i*2+0);
    ulong k2 = getblock64(blocks,i*2+1);

    k1 *= c1; k1  = ROTL64(k1,31); k1 *= c2; h1 ^= k1;

    h1 = ROTL64(h1,27); h1 += h2; h1 = h1*5+0x52dce729;

    k2 *= c2; k2  = ROTL64(k2,33); k2 *= c1; h2 ^= k2;

    h2 = ROTL64(h2,31); h2 += h1; h2 = h2*5+0x38495ab5;
  }

  //----------
  // tail

  const (ubyte)* tail = cast(const (ubyte)*)(data + nblocks*16);

  ulong k1 = 0;
  ulong k2 = 0;

  switch(len & 15)
  {
    case 15: k2 ^= cast(ulong)(tail[14]) << 48; goto case 14;
    case 14: k2 ^= cast(ulong)(tail[13]) << 40; goto case 13;
    case 13: k2 ^= cast(ulong)(tail[12]) << 32; goto case 12;
    case 12: k2 ^= cast(ulong)(tail[11]) << 24; goto case 11;
    case 11: k2 ^= cast(ulong)(tail[10]) << 16; goto case 10;
    case 10: k2 ^= cast(ulong)(tail[ 9]) << 8; goto case 9;
    case  9: k2 ^= cast(ulong)(tail[ 8]) << 0; k2 *= c2; k2  = ROTL64(k2,33); k2 *= c1; h2 ^= k2; goto case 8;
    case  8: k1 ^= cast(ulong)(tail[ 7]) << 56; goto case 7;
    case  7: k1 ^= cast(ulong)(tail[ 6]) << 48; goto case 6;
    case  6: k1 ^= cast(ulong)(tail[ 5]) << 40; goto case 5;
    case  5: k1 ^= cast(ulong)(tail[ 4]) << 32; goto case 4;
    case  4: k1 ^= cast(ulong)(tail[ 3]) << 24; goto case 3;
    case  3: k1 ^= cast(ulong)(tail[ 2]) << 16; goto case 2;
    case  2: k1 ^= cast(ulong)(tail[ 1]) << 8; goto case 1;
    case  1: k1 ^= cast(ulong)(tail[ 0]) << 0; k1 *= c1; k1  = ROTL64(k1,31); k1 *= c2; h1 ^= k1; break;
    default:break;
  }

  //----------
  // finalization

  h1 ^= len; h2 ^= len;

  h1 += h2;
  h2 += h1;

  h1 = fmix64(h1);
  h2 = fmix64(h2);

  h1 += h2;
  h2 += h1;

  (cast(ulong*)output)[0] = h1;
  (cast(ulong*)output)[1] = h2;
}



void MurmurHash3_x86_32 ( const(void) * key, int len, uint seed, void* output )
{
  const(ubyte)* data = cast(const(ubyte)*)key;
  const int nblocks = len / 4;

  uint h1 = seed;

  const uint c1 = 0xcc9e2d51;
  const uint c2 = 0x1b873593;

  //----------
  // body

  const(uint)* blocks = cast(const(uint)*)(data + nblocks*4);

  for(int i = -nblocks; i; i++)
  {
    uint k1 = getblock32(blocks,i);

    k1 *= c1;
    k1 = ROTL32(k1,15);
    k1 *= c2;

    h1 ^= k1;
    h1 = ROTL32(h1,13);
    h1 = h1*5+0xe6546b64;
  }

  //----------
  // tail

  const(ubyte) * tail = cast(const(ubyte)*)(data + nblocks*4);

  uint k1 = 0;

  switch(len & 3)
  {
    case 3: k1 ^= tail[2] << 16; goto case 2;
    case 2: k1 ^= tail[1] << 8; goto case 1;
    case 1: k1 ^= tail[0]; k1 *= c1; k1 = ROTL32(k1,15); k1 *= c2; h1 ^= k1; break;
    default: break;
  };

  //----------
  // finalization

  h1 ^= len;

  h1 = fmix32(h1);

  *cast(uint*)output = h1;
}
