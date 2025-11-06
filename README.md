## Port of [MurmurHash](https://github.com/aappleby/smhasher)

MurmurHash is one of the fastest algorithms to handle small keys or to be used together with hashtables. So, this is why this port was made.
Example usage:


```d
import mumurhash2;
import std.datetime.stopwatch;
import std.stdio;
string a = "hello world";


writeln = benchmark!(()
{
    MurmurHash64A(a.ptr, cast(int)a.length, 0);
})(10_000_000);
```


> MurmurHash3 is only supported on Windows right now, since it has intrinsics for rotating left 64