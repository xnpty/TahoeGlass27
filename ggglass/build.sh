#!/bin/zsh
# Build GGGlass.dylib (x86_64, ad-hoc signed). The shader is compiled at runtime from
# glass-harness/shaders/glass26_replica.metal (installed as /Library/TahoeGlass27/gg27.metal).
# Run: ggglass/build.sh
set -e
here=${0:A:h}
mkdir -p $here/build
clang -arch x86_64 -dynamiclib -fobjc-arc -O2 -Wall \
    -framework Foundation -framework Metal \
    -o $here/build/GGGlass.dylib $here/Sources/GGGlass/GGGlass.m
codesign -f -s - $here/build/GGGlass.dylib
# gg27.metallib: optional precompiled shader (requires Xcode MetalToolchain); when absent, GGGlass compiles gg27.metal at runtime.
if ! xcrun -sdk macosx metal -o $here/build/gg27.metallib ${here:h}/glass-harness/shaders/glass26_replica.metal 2>/dev/null; then
    rm -f $here/build/gg27.metallib
    echo "note: MetalToolchain not installed; skipping precompiled gg27.metallib (GGGlass compiles gg27.metal at runtime)"
fi
# ggtint: the writer side of the slider (like 27's setSystemLegibility), shares ggapp/Legibility/Legibility.m.
leg=${here:h}/ggapp/Legibility
clang -arch x86_64 -fobjc-arc -O2 -Wall -I $leg -framework Foundation -framework QuartzCore -framework CoreGraphics \
    -F/System/Library/PrivateFrameworks -framework SkyLight \
    -o $here/build/ggtint $here/tools/ggtint/ggtint.m $leg/Legibility.m $leg/Recipe27.c $leg/Recipe.m
codesign -f -s - $here/build/ggtint
echo "built $here/build/GGGlass.dylib and $here/build/ggtint"
