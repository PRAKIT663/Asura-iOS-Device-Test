#include "ppu_recomp.h"
#include <cstdint>

extern "C" int probe_ppu() {
    const struct { uint64_t input, expected; } cases[] = {{0, 57}, {42, 7}, {255, 314}};
    int passed = 0;
    for (auto test : cases) {
        ppu_context ctx{};
        ctx.gpr[3] = test.input;
        func_00010000(&ctx);
        if (ctx.gpr[3] == test.expected) ++passed;
    }
    return passed;
}

#ifdef PROBE_CLI
#include <cstdio>
int main() {
    int passed = probe_ppu();
    std::printf("PPU arithmetic: %d/3\n", passed);
    return passed == 3 ? 0 : 1;
}
#endif
