// What Blood's UI does not offer yet: the Mac's spell checker, and whether the Mac is in dark mode.
#import <AppKit/AppKit.h>
#include <stdint.h>

static NSString *text_of(const uint8_t *p, uint64_t n) {
    return n ? [[NSString alloc] initWithBytes:p length:n encoding:NSUTF8StringEncoding] : @"";
}

uint32_t writer_mac_dark(void) {
    return [[NSUserDefaults.standardUserDefaults stringForKey:@"AppleInterfaceStyle"] isEqualToString:@"Dark"];
}

// Writes the byte ranges of misspelled words as pairs and returns how many numbers it wrote.
uint64_t writer_mac_spell(const uint8_t *p, uint64_t n, uint64_t *out, uint64_t room) {
    @autoreleasepool {
        NSString *s = text_of(p, n);
        if (s.length == 0) return 0;
        NSArray<NSTextCheckingResult *> *found = [NSSpellChecker.sharedSpellChecker
            checkString:s range:NSMakeRange(0, s.length) types:NSTextCheckingTypeSpelling options:nil
            inSpellDocumentWithTag:0 orthography:NULL wordCount:NULL];
        uint64_t k = 0, bytes = 0;
        NSUInteger seen = 0;
        for (NSTextCheckingResult *r in found) {
            if (k + 2 > room) break;
            if (r.range.location < seen) continue;
            // The posts mix American and British spelling, so either is fine.
            NSString *word = [s substringWithRange:r.range];
            BOOL known = NO;
            for (NSString *l in @[@"en_US", @"en_GB", @"en"]) {
                if (![NSSpellChecker.sharedSpellChecker.availableLanguages containsObject:l]) continue;
                NSInteger n = 0;
                if ([NSSpellChecker.sharedSpellChecker checkSpellingOfString:word startingAt:0 language:l wrap:NO inSpellDocumentWithTag:0 wordCount:&n].length == 0) { known = YES; break; }
            }
            if (known) continue;
            bytes += [[s substringWithRange:NSMakeRange(seen, r.range.location - seen)] lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
            out[k++] = bytes;
            bytes += [[s substringWithRange:r.range] lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
            out[k++] = bytes;
            seen = NSMaxRange(r.range);
        }
        return k;
    }
}

// Writes up to six suggestions, one a line, and returns their length in bytes.
uint64_t writer_mac_guesses(const uint8_t *p, uint64_t n, uint8_t *out, uint64_t room) {
    @autoreleasepool {
        NSString *s = text_of(p, n);
        NSSpellChecker *c = NSSpellChecker.sharedSpellChecker;
        NSArray<NSString *> *all = [c guessesForWordRange:NSMakeRange(0, s.length) inString:s language:nil inSpellDocumentWithTag:0];
        NSString *joined = [[all subarrayWithRange:NSMakeRange(0, MIN(all.count, 6))] componentsJoinedByString:@"\n"];
        NSData *d = [joined dataUsingEncoding:NSUTF8StringEncoding];
        if (d.length > room) return 0;
        memcpy(out, d.bytes, d.length);
        return d.length;
    }
}

// Adds a word to the user's own Mac dictionary, as "Learn Spelling" does in every Mac app.
void writer_mac_learn(const uint8_t *p, uint64_t n) {
    @autoreleasepool { NSString *s = text_of(p, n); if (s.length) [NSSpellChecker.sharedSpellChecker learnWord:s]; }
}
