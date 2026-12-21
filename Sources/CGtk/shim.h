// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Issen Software Group
//
// The C API Clatch for Linux uses: GTK 4, libadwaita, GIO and pangocairo.
// Swift cannot call C macros or variadic functions, so the few that are
// needed have small inline wrappers here.
#pragma once
#include <adwaita.h>
#include <gtk/gtk.h>
#include <gio/gio.h>
#include <glib-unix.h>
#include <pango/pangocairo.h>
#include <sys/syscall.h>
#include <unistd.h>
#include <signal.h>
#include <spawn.h>

/// g_signal_connect is a macro.
static inline gulong clatch_connect(gpointer instance, const char *signal, GCallback handler,
                                    gpointer data, GClosureNotify destroy) {
    return g_signal_connect_data(instance, signal, handler, data, destroy, (GConnectFlags)0);
}

/// pidfd_open(2): a file descriptor that becomes readable when the process exits.
static inline int clatch_pidfd_open(pid_t pid) {
#ifdef SYS_pidfd_open
    return (int)syscall(SYS_pidfd_open, pid, 0);
#else
    return -1;
#endif
}

static inline GType clatch_string_type(void) { return G_TYPE_STRING; }

/* Flag constants, read through C. Newer GLib/GTK headers mark flag enums with
   G_GNUC_FLAG_ENUM, and Swift then imports them as option sets whose C-named
   constants no longer exist. These accessors compile the same on every version. */
static inline GApplicationFlags clatch_app_handles_command_line(void) { return G_APPLICATION_HANDLES_COMMAND_LINE; }
static inline GSpawnFlags clatch_spawn_quiet(void) { return (GSpawnFlags)(G_SPAWN_STDOUT_TO_DEV_NULL | G_SPAWN_STDERR_TO_DEV_NULL); }
static inline GFileMonitorFlags clatch_monitor_watch_moves(void) { return G_FILE_MONITOR_WATCH_MOVES; }
static inline GFileQueryInfoFlags clatch_query_info_none(void) { return G_FILE_QUERY_INFO_NONE; }
static inline GIOCondition clatch_io_in(void) { return G_IO_IN; }
static inline guint clatch_shift_mask(void) { return GDK_SHIFT_MASK; }
static inline guint clatch_control_mask(void) { return GDK_CONTROL_MASK; }
static inline guint clatch_alt_mask(void) { return GDK_ALT_MASK; }
static inline guint clatch_super_mask(void) { return GDK_SUPER_MASK; }

// ---- Diagnostics --------------------------------------------------------------------
#include <execinfo.h>
#include <pthread.h>
#include <string.h>

/// glibc has it, but declares it only under _GNU_SOURCE (which would clash with Swift's other C modules).
extern int pthread_getname_np(pthread_t thread, char *name, size_t size);

/// libcurl's version string (libcurl is linked through FoundationNetworking).
extern char *curl_version(void);

/// The GType name of a GObject instance (G_OBJECT_TYPE_NAME is a macro).
static inline const char *clatch_type_name(gpointer instance) {
    return instance ? G_OBJECT_TYPE_NAME(instance) : "none";
}

/// The calling thread's name ("main", "DispatchWorker"…).
static inline void clatch_thread_name(char *buffer, size_t size) {
    if (pthread_getname_np(pthread_self(), buffer, size) != 0 && size > 0) buffer[0] = 0;
}

/// The handler's state lives in function-local statics: Swift does not emit
/// file-scope static variables of an imported header.
static inline int *clatch_crash_fd_slot(void) { static int fd = 2; return &fd; }
static inline char *clatch_crash_header_slot(void) { static char header[512]; return header; }

static inline void clatch_write_all(int fd, const char *text, size_t length) {
    while (length > 0) {
        ssize_t n = write(fd, text, length);
        if (n <= 0) return;
        text += n;
        length -= (size_t)n;
    }
}

/// Fatal-signal handler: writes what crashed and a backtrace (frames as
/// binary(+offset), resolvable with the release's .debug file), then lets the
/// signal take its normal course (core dump, apport). Only async-signal-safe
/// calls, except backtrace(), which is preloaded at install time.
static inline void clatch_crash_handler(int signal_number) {
    char line[160];
    char thread[32] = "?";
    pthread_getname_np(pthread_self(), thread, sizeof thread);
    const char *name = signal_number == SIGABRT ? "SIGABRT" : signal_number == SIGSEGV ? "SIGSEGV"
                     : signal_number == SIGBUS ? "SIGBUS" : signal_number == SIGILL ? "SIGILL"
                     : signal_number == SIGFPE ? "SIGFPE" : signal_number == SIGTRAP ? "SIGTRAP" : "signal";
    int clatch_crash_fd = *clatch_crash_fd_slot();
    const char *clatch_crash_header = clatch_crash_header_slot();
    clatch_write_all(clatch_crash_fd, "\n", 1);
    clatch_write_all(clatch_crash_fd, clatch_crash_header, strlen(clatch_crash_header));
    int n = snprintf(line, sizeof line, " crashed: %s on thread \"%s\"%s. Backtrace:\n", name, thread,
                     getpid() == (pid_t)syscall(SYS_gettid) ? " (main)" : "");
    if (n > 0) clatch_write_all(clatch_crash_fd, line, (size_t)n);
    void *frames[64];
    int count = backtrace(frames, 64);
    backtrace_symbols_fd(frames, count, clatch_crash_fd);
    clatch_write_all(clatch_crash_fd, "End of backtrace.\n", 18);
    signal(signal_number, SIG_DFL);
    raise(signal_number);
}

/// Installs the handler for SIGABRT, SIGSEGV, SIGBUS, SIGILL, SIGFPE and SIGTRAP,
/// with its own stack (so a stack overflow can still be reported).
static inline void clatch_install_crash_handler(int fd, const char *header) {
    *clatch_crash_fd_slot() = fd;
    strncpy(clatch_crash_header_slot(), header, 511);
    void *warm[2];
    backtrace(warm, 2); // loads libgcc's unwinder now, not inside the handler
    static char alternate_stack[64 * 1024];
    stack_t stack = { .ss_sp = alternate_stack, .ss_size = sizeof alternate_stack, .ss_flags = 0 };
    sigaltstack(&stack, NULL);
    struct sigaction action;
    memset(&action, 0, sizeof action);
    action.sa_handler = clatch_crash_handler;
    action.sa_flags = SA_ONSTACK | SA_RESETHAND;
    sigemptyset(&action.sa_mask);
    int signals[] = { SIGABRT, SIGSEGV, SIGBUS, SIGILL, SIGFPE, SIGTRAP };
    for (unsigned i = 0; i < sizeof signals / sizeof signals[0]; i++) sigaction(signals[i], &action, NULL);
}
