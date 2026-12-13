#import "UpdateChecker.h"
#import <sys/sysctl.h>
#import <unistd.h>

static NSString *gAppKey = @"";
static NSString *gProductURL = @"";
static NSString *gRepo = @"";
static NSString *(^gDiagnostics)(void) = nil;
static NSString *gManifestURL = @"https://alaska14.github.io/monolab/updates.json";
static NSString *gLatestVersion = nil;
static NSString *gLatestNotes = nil;
static const NSTimeInterval kCheckInterval = 24 * 60 * 60;

#pragma mark - Helpers

static NSString *CurrentVersion(void) {
    return [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"0";
}

// Numeric per-component comparison, so 1.10.0 is newer than 1.9.0.
static NSComparisonResult CompareVersions(NSString *a, NSString *b) {
    NSArray<NSString *> *pa = [a componentsSeparatedByString:@"."];
    NSArray<NSString *> *pb = [b componentsSeparatedByString:@"."];
    NSUInteger n = MAX(pa.count, pb.count);
    for (NSUInteger i = 0; i < n; i++) {
        NSInteger va = i < pa.count ? pa[i].integerValue : 0;
        NSInteger vb = i < pb.count ? pb[i].integerValue : 0;
        if (va < vb) return NSOrderedAscending;
        if (va > vb) return NSOrderedDescending;
    }
    return NSOrderedSame;
}

static NSString *EscapeForURL(NSString *s) {
    static NSCharacterSet *allowed;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        allowed = [NSCharacterSet characterSetWithCharactersInString:@"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"];
    });
    return [s stringByAddingPercentEncodingWithAllowedCharacters:allowed] ?: @"";
}

static NSString *EscapeForAppleScript(NSString *s) {
    return [[s stringByReplacingOccurrencesOfString:@"\\" withString:@"\\\\"]
               stringByReplacingOccurrencesOfString:@"\"" withString:@"\\\""];
}

// AppleScript, like the rest of these apps: it needs no notification entitlement and no signature.
static void PostNotification(NSString *title, NSString *message) {
    NSString *src = [NSString stringWithFormat:@"display notification \"%@\" with title \"%@\"",
                                               EscapeForAppleScript(message), EscapeForAppleScript(title)];
    NSAppleScript *as = [[NSAppleScript alloc] initWithSource:src];
    dispatch_async(dispatch_get_main_queue(), ^{ [as executeAndReturnError:nil]; });
}

static NSString *SysctlString(const char *name) {
    size_t size = 0;
    if (sysctlbyname(name, NULL, &size, NULL, 0) != 0 || size == 0) return @"";
    char *buf = calloc(1, size);
    NSString *out = @"";
    if (sysctlbyname(name, buf, &size, NULL, 0) == 0) out = [NSString stringWithUTF8String:buf] ?: @"";
    free(buf);
    return out;
}

@implementation MonoLabUpdates

+ (void)configureWithAppKey:(NSString *)appKey
                 productURL:(NSString *)productURL
                       repo:(NSString *)repo
                diagnostics:(NSString *(^)(void))diagnostics {
    gAppKey = [appKey copy];
    gProductURL = [productURL copy];
    gRepo = [repo copy];
    gDiagnostics = [diagnostics copy];
}

+ (NSString *)baseDiagnostics {
    NSString *os = [NSProcessInfo processInfo].operatingSystemVersionString ?: @"";
    NSString *model = SysctlString("hw.model");
    NSString *chip = SysctlString("machdep.cpu.brand_string");
    return [NSString stringWithFormat:@"App: %@ %@\nmacOS: %@\nMac: %@ · %@",
                                      gAppKey, CurrentVersion(), os, model, chip];
}

#pragma mark - Manifest

+ (void)fetchManifest:(void (^)(NSDictionary *manifest))completion {
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:gManifestURL]];
    req.timeoutInterval = 10;
    req.cachePolicy = NSURLRequestReloadIgnoringLocalCacheData;
    [[[NSURLSession sharedSession] dataTaskWithRequest:req
                                    completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSDictionary *manifest = nil;
        if (data.length) {
            id parsed = [NSJSONSerialization JSONObjectWithData:data options:0 error:NULL];
            if ([parsed isKindOfClass:[NSDictionary class]]) manifest = parsed;
        }
        completion(manifest);
    }] resume];
}

+ (NSDictionary *)entryInManifest:(NSDictionary *)manifest {
    id apps = manifest[@"apps"];
    if (![apps isKindOfClass:[NSDictionary class]]) return nil;
    id entry = apps[gAppKey];
    return [entry isKindOfClass:[NSDictionary class]] ? entry : nil;
}

#pragma mark - Checks

+ (void)silentCheck {
    NSUserDefaults *defs = [NSUserDefaults standardUserDefaults];
    NSTimeInterval last = [defs doubleForKey:@"MonoLabLastUpdateCheck"];
    NSTimeInterval now = [NSDate date].timeIntervalSince1970;
    if (last > 0 && now - last < kCheckInterval) return;
    [defs setDouble:now forKey:@"MonoLabLastUpdateCheck"];

    [self fetchManifest:^(NSDictionary *manifest) {
        if (!manifest) return; // offline or server having a bad day: stay quiet
        NSDictionary *entry = [MonoLabUpdates entryInManifest:manifest];
        NSString *latest = entry[@"version"];
        if (![latest isKindOfClass:[NSString class]] || latest.length == 0) return;
        gLatestVersion = latest;
        gLatestNotes = entry[@"notes"];
        [defs setObject:latest forKey:@"MonoLabLatestVersion"]; // shared with the next launch, so its dialog can show it
        if (CompareVersions(CurrentVersion(), latest) != NSOrderedAscending) return;

        // One notification per version, never per launch.
        if ([[defs stringForKey:@"MonoLabNotifiedVersion"] isEqualToString:latest]) return;
        [defs setObject:latest forKey:@"MonoLabNotifiedVersion"];
        PostNotification([NSString stringWithFormat:@"%@ %@ is available", gAppKey, latest],
                         @"Open the app for the download link. Your purchase stays in your Gumroad library.");
    }];
}

+ (void)manualCheck {
    [self fetchManifest:^(NSDictionary *manifest) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSAlert *alert = [[NSAlert alloc] init];
            if (!manifest) {
                alert.messageText = @"Could not check for updates";
                alert.informativeText = @"No connection to the update server. Try again in a moment.";
                [alert addButtonWithTitle:@"OK"];
                [NSApp activateIgnoringOtherApps:YES];
                [alert runModal];
                return;
            }
            NSDictionary *entry = [MonoLabUpdates entryInManifest:manifest];
            NSString *latest = [entry[@"version"] isKindOfClass:[NSString class]] ? entry[@"version"] : CurrentVersion();
            gLatestVersion = latest;
            gLatestNotes = entry[@"notes"];

            alert.alertStyle = NSAlertStyleInformational;
            if (CompareVersions(CurrentVersion(), latest) == NSOrderedAscending) {
                alert.messageText = [NSString stringWithFormat:@"%@ %@ is available", gAppKey, latest];
                NSString *notes = [entry[@"notes"] isKindOfClass:[NSString class]] ? entry[@"notes"] : @"";
                alert.informativeText = [NSString stringWithFormat:@"%@\n\nYou are on %@. Download the new version from Gumroad — your purchase stays in your library.", notes, CurrentVersion()];
                [alert addButtonWithTitle:@"Open Download Page"];
                [alert addButtonWithTitle:@"Later"];
                [NSApp activateIgnoringOtherApps:YES];
                if ([alert runModal] == NSAlertFirstButtonReturn && gProductURL.length) {
                    [[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:gProductURL]];
                }
            } else {
                alert.messageText = [NSString stringWithFormat:@"%@ is up to date", gAppKey];
                alert.informativeText = [NSString stringWithFormat:@"You are running %@, the latest version.", CurrentVersion()];
                [alert addButtonWithTitle:@"OK"];
                [NSApp activateIgnoringOtherApps:YES];
                [alert runModal];
            }
        });
    }];
}

+ (BOOL)updateAvailable {
    return gLatestVersion != nil && CompareVersions(CurrentVersion(), gLatestVersion) == NSOrderedAscending;
}

+ (NSString *)latestKnownVersion {
    if (gLatestVersion) return gLatestVersion;
    return [[NSUserDefaults standardUserDefaults] stringForKey:@"MonoLabLatestVersion"]; // learned by a previous launch
}

#pragma mark - Bug report

+ (void)reportProblem {
    NSString *extra = gDiagnostics ? gDiagnostics() : @"";
    NSString *body = [NSString stringWithFormat:
        @"**What happened?**\n\n\n**What did you expect instead?**\n\n\n---\n%@\n%@",
        [self baseDiagnostics], extra.length ? [@"\n" stringByAppendingString:extra] : @""];
    NSString *title = [NSString stringWithFormat:@"%@ %@ — ", gAppKey, CurrentVersion()];
    NSString *url = [NSString stringWithFormat:@"https://github.com/alaska14/%@/issues/new?title=%@&body=%@",
                                               gRepo, EscapeForURL(title), EscapeForURL(body)];
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:url]];
    });
}

#pragma mark - Command line

+ (BOOL)handleArguments:(NSArray<NSString *> *)args {
    NSUInteger idx = [args indexOfObject:@"--check-updates"];
    if (idx == NSNotFound) return NO;

    NSUInteger mIdx = [args indexOfObject:@"--manifest"];
    if (mIdx != NSNotFound && mIdx + 1 < args.count) gManifestURL = args[mIdx + 1];

    dispatch_semaphore_t done = dispatch_semaphore_create(0);
    __block NSDictionary *result = nil;
    [self fetchManifest:^(NSDictionary *manifest) {
        result = manifest;
        dispatch_semaphore_signal(done);
    }];
    dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, (int64_t)(15 * NSEC_PER_SEC)));

    if (!result) {
        printf("%s: update manifest unreachable at %s\n", gAppKey.UTF8String, gManifestURL.UTF8String);
        return YES;
    }
    NSDictionary *entry = [self entryInManifest:result];
    NSString *latest = [entry[@"version"] isKindOfClass:[NSString class]] ? entry[@"version"] : @"";
    if (!latest.length) {
        printf("%s %s: no entry for this app in the manifest\n", gAppKey.UTF8String, CurrentVersion().UTF8String);
        return YES;
    }
    BOOL newer = CompareVersions(CurrentVersion(), latest) == NSOrderedAscending;
    printf("%s %s — latest %s — %s\n", gAppKey.UTF8String, CurrentVersion().UTF8String, latest.UTF8String,
           newer ? "update available" : "up to date");
    return YES;
}

@end
