typedef unsigned int u32;

__asm__(".pushsection .boot,\"ax\",@progbits\n"
        ".globl _start\n"
        "_start:\n"
        "addi sp, zero, 1024\n"
        "jal ra, sort_demo\n"
        "1: jal zero, 1b\n"
        ".popsection\n");

__attribute__((noinline)) static void insertion_sort(volatile u32 *a) {
    for (unsigned i = 1; i < 16; ++i) {

        u32 key = a[i]; // 当前选择的元素

        unsigned j = i;
        while (j != 0) {
            u32 prev = a[j - 1];
            if (prev <= key) // 如果前一个元素小于key
                break;
            a[j] = prev;
            --j;
        }
        a[j] = key;
    }
}

void sort_demo(void) {
    volatile u32 *a = (volatile u32 *)0x100u;
    volatile u32 *out = (volatile u32 *)0x180u;

    u32 x = 41; // 初始值
    out[0] = 0;

    for (unsigned i = 0; i < 16; ++i) {
        a[i] = x;
        x = (x + 73u) & 0xFFu; // 步长73，FF可以理解为对256取模
    }
    insertion_sort(a);

    u32 sum = 0, hash = 0, ordered = 1, prev = 0;
    for (unsigned i = 0; i < 16; ++i) {
        u32 v = a[i];
        if (v < prev)
            ordered = 0;
        prev = v;
        sum += v;
        hash = (hash << 5) + hash + v;
    }
    out[1] = sum;
    out[2] = hash;
    out[0] = (ordered && sum == 1736u && hash == 0xb2908588u)
                 ? 0x600d600du
                 : 0xbad0bad0u;
}
