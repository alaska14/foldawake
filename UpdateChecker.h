// MonoLabUpdates — one shared update checker + bug reporter for the four MonoLab apps.
// Compiled into each app next to its own <App>.m; the app only supplies its name, store page,
// repo and an optional diagnostics block.
#import <Cocoa/Cocoa.h>

@interface MonoLabUpdates : NSObject

+ (void)configureWithAppKey:(NSString *)appKey
                 productURL:(NSString *)productURL
                       repo:(NSString *)repo
                diagnostics:(NSString *(^)(void))diagnostics;

+ (void)silentCheck;                 // at most once a day; one notification per new version
+ (void)manualCheck;                 // NSAlert: newer version, or "up to date"
+ (void)reportProblem;               // prefilled GitHub issue with diagnostics
+ (BOOL)updateAvailable;             // true when the last check found something newer
+ (NSString *)latestKnownVersion;    // nil until a check has completed
+ (NSString *)baseDiagnostics;       // app + macOS + Mac model, for the bug report
+ (BOOL)handleArguments:(NSArray<NSString *> *)args; // --check-updates [--manifest URL]

@end
