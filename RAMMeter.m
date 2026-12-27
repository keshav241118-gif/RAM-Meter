// RAM Meter: shows Activity Monitor's "Memory Used" figure in the menu bar.
// Plain AppKit, one timer, no windows, so that it uses as little memory as possible.
#import <AppKit/AppKit.h>
#import <mach/mach.h>

static const double kRefreshSeconds = 2.0;

// Memory Used = App Memory + Wired + Compressed, as Activity Monitor adds it up.
// Returns 0 if the kernel call fails.
static double usedGB(mach_port_t host) {
    vm_statistics64_data_t vm;
    mach_msg_type_number_t count = HOST_VM_INFO64_COUNT;
    if (host_statistics64(host, HOST_VM_INFO64, (host_info64_t)&vm, &count) != KERN_SUCCESS) return 0;
    int64_t app = (int64_t)vm.internal_page_count - (int64_t)vm.purgeable_count;
    int64_t pages = app + (int64_t)vm.wire_count + (int64_t)vm.compressor_page_count;
    return (double)pages * (double)vm_kernel_page_size / (1024.0 * 1024.0 * 1024.0);
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        mach_port_t host = mach_host_self();

        if (argc > 1 && strcmp(argv[1], "--print") == 0) {
            printf("%.2f GB\n", usedGB(host));
            return 0;
        }

        NSApplication *app = NSApplication.sharedApplication;
        app.activationPolicy = NSApplicationActivationPolicyAccessory;

        NSStatusItem *item = [NSStatusBar.systemStatusBar statusItemWithLength:NSVariableStatusItemLength];
        item.autosaveName = @"RAMMeter";
        // Equal-width digits, so the menu bar does not shift as the number changes.
        item.button.font = [NSFont monospacedDigitSystemFontOfSize:NSFont.systemFontSize
                                                            weight:NSFontWeightRegular];
        item.button.toolTip = @"Memory used (same figure as Activity Monitor)";

        NSMenu *menu = [NSMenu new];
        [menu addItemWithTitle:@"Quit RAM Meter" action:@selector(terminate:) keyEquivalent:@""];
        item.menu = menu;

        __block int shown = -1;  // hundredths of a GB; redraw only when this changes
        void (^refresh)(void) = ^{
            int now = (int)lround(usedGB(host) * 100);
            if (now == shown) return;
            shown = now;
            item.button.title = now > 0 ? [NSString stringWithFormat:@"%.2f GB", now / 100.0] : @"-- GB";
        };
        refresh();

        NSTimer *timer = [NSTimer timerWithTimeInterval:kRefreshSeconds repeats:YES
                                                  block:^(NSTimer *t) { refresh(); }];
        timer.tolerance = 0.5;  // lets macOS group wake-ups, which saves battery
        [NSRunLoop.mainRunLoop addTimer:timer forMode:NSRunLoopCommonModes];

        [app run];
    }
    return 0;
}
