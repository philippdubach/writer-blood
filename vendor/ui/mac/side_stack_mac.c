// The side stack of shell_mac.m (A live resize the Blood loop draws): a stack of its own on the
// main thread, which blood_ui_poll's pump of AppKit's events runs on, so that AppKit's
// live-resize loop can hand each step's frame back to the Blood loop. ucontext's routines want
// _XOPEN_SOURCE, which the Cocoa headers do not, so they live in this file.
#define _XOPEN_SOURCE 600
#define _DARWIN_C_SOURCE
#include <stdbool.h>
#include <stddef.h>
#include <sys/mman.h>
#include <ucontext.h>
#include <unistd.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static ucontext_t g_poll;
static ucontext_t g_side;

// Makes the stack (8 MB, as the main thread's, with a guard page under it) and readies it to
// start at `entry`, which never returns.
bool ui_side_init(void (*entry)(void)) {
    size_t page = (size_t)sysconf(_SC_PAGESIZE);
    size_t size = (size_t)8 << 20;
    void *base = mmap(NULL, size, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON, -1, 0);
    if (base == MAP_FAILED) return false;
    (void)mprotect(base, page, PROT_NONE);
    if (getcontext(&g_side) != 0) return false;
    g_side.uc_stack.ss_sp = (char *)base + page;
    g_side.uc_stack.ss_size = size - page;
    g_side.uc_link = NULL;
    makecontext(&g_side, entry, 0);
    return true;
}

// From the poll's stack to the side stack, until it leaves.
void ui_side_enter(void) { (void)swapcontext(&g_poll, &g_side); }

// From the side stack back to the poll's, until it enters again.
void ui_side_leave(void) { (void)swapcontext(&g_side, &g_poll); }
