// What Blood's UI does not offer yet: the Mac's spell checker, its dark mode and the app's own menu items.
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

// --- The clipboard ---

static NSString *const MARKDOWN = @"com.philippdubach.writer-blood.markdown";

void writer_mac_copy(const uint8_t *md, uint64_t md_n, const uint8_t *html, uint64_t html_n, const uint8_t *plain, uint64_t plain_n) {
    @autoreleasepool {
        NSPasteboard *b = NSPasteboard.generalPasteboard;
        [b clearContents];
        [b setString:text_of(plain, plain_n) forType:NSPasteboardTypeString];
        // Without the encoding, other apps read "é" and curly quotes as two or three wrong letters.
        [b setString:[@"<meta charset=\"utf-8\">" stringByAppendingString:text_of(html, html_n)] forType:NSPasteboardTypeHTML];
        [b setString:text_of(md, md_n) forType:MARKDOWN];
    }
}

// Returns the length in bytes of the markdown on the clipboard, and writes it when it fits.
uint64_t writer_mac_copied(uint8_t *out, uint64_t room) {
    @autoreleasepool {
        NSData *d = [[NSPasteboard.generalPasteboard stringForType:MARKDOWN] dataUsingEncoding:NSUTF8StringEncoding];
        if (d.length && d.length <= room) memcpy(out, d.bytes, d.length);
        return d.length;
    }
}

// --- Menus ---

// From Blood's UI: puts an event into the window's queue, as if the user had pressed the keys.
extern uint64_t blood_ui_post_event(uint64_t host, uint64_t kind, uint64_t mods, int64_t a, int64_t b);
enum { KEY_EVENT = 7, CMD = 1, SHIFT = 2, OPT = 4, CTRL = 8 };

@interface WriterMenu : NSObject
@property uint64_t host;
@end

@implementation WriterMenu
// An item's tag holds the key in its low 16 bits and the modifiers above them.
- (void)send:(NSMenuItem *)item { blood_ui_post_event(self.host, KEY_EVENT, (uint64_t)(item.tag >> 16), item.tag & 0xffff, 0); }
@end

static WriterMenu *g_menu;

static NSMenuItem *item_of(NSString *title, NSString *shown, int mods, char key) {
    NSMenuItem *i = [[NSMenuItem alloc] initWithTitle:title action:@selector(send:) keyEquivalent:shown];
    i.target = g_menu;
    i.tag = (mods << 16) | key;
    return i;
}

static NSMenu *menu_named(NSString *title) {
    for (NSMenuItem *i in NSApp.mainMenu.itemArray) if ([i.submenu.title isEqualToString:title]) return i.submenu;
    return nil;
}

// Adds the app's own commands to the menus that Blood's UI made. Each one sends the keys that the app knows.
void writer_mac_menus(uint64_t host) {
    @autoreleasepool {
        NSMenu *bar = NSApp.mainMenu;
        if (g_menu || bar.numberOfItems == 0) return;
        g_menu = [WriterMenu new];
        g_menu.host = host;
        // The window comes back where it was, at the size it had.
        for (NSWindow *w in NSApp.windows) {
            if (!w.isVisible || !(w.styleMask & NSWindowStyleMaskTitled)) continue;
            [w setFrameUsingName:@"Writer"];
            [w setFrameAutosaveName:@"Writer"];
            break;
        }
        NSMenu *app = [bar itemAtIndex:0].submenu;
        [app insertItem:[NSMenuItem separatorItem] atIndex:0];
        [app insertItem:item_of(@"Settings…", @",", CMD, ',') atIndex:0];
        [app insertItem:[NSMenuItem separatorItem] atIndex:0];
        [app insertItemWithTitle:@"About Writer Blood" action:@selector(orderFrontStandardAboutPanel:) keyEquivalent:@"" atIndex:0].target = NSApp;

        NSMenu *file = [[NSMenu alloc] initWithTitle:@"File"];
        [file addItem:item_of(@"New Draft…", @"n", CMD, 'n')];
        [file addItem:item_of(@"Save", @"s", CMD, 's')];
        [file addItem:[NSMenuItem separatorItem]];
        [file addItem:item_of(@"Pull from Forgejo", @"", CMD | OPT | CTRL, 'p')];
        NSMenuItem *holder = [NSMenuItem new];
        holder.submenu = file;
        [bar insertItem:holder atIndex:1];

        NSMenu *edit = menu_named(@"Edit");
        [edit addItem:[NSMenuItem separatorItem]];
        [edit addItem:item_of(@"Find…", @"f", CMD, 'f')];

        NSMenu *view = menu_named(@"View");
        [view insertItem:[NSMenuItem separatorItem] atIndex:0];
        [view insertItem:item_of(@"Zoom Out", @"-", CMD, '-') atIndex:0];
        [view insertItem:item_of(@"Zoom In", @"+", CMD, '+') atIndex:0];
        // "=" is the same key without Shift on many keyboards.
        NSMenuItem *also = item_of(@"Zoom In", @"=", CMD, '+');
        also.hidden = YES;
        also.allowsKeyEquivalentWhenHidden = YES;
        [view insertItem:also atIndex:0];
        [view insertItem:item_of(@"Actual Size", @"0", CMD, '0') atIndex:0];
    }
}
