#import <AppKit/AppKit.h>
@interface NightLabel : NSTextField
@end
@implementation NightLabel
- (NSView *)hitTest:(NSPoint)p { return nil; }
@end
static void label(NSView *v,NSString *text, CGFloat top, CGFloat h, CGFloat size, CGFloat weight, int rgb, CGFloat offset) {
    NightLabel *l = [[NightLabel alloc] initWithFrame:NSMakeRect(offset,v.isFlipped?top:v.bounds.size.height-top-h,408,h)];
    l.stringValue=text;
    l.font = [NSFont systemFontOfSize:size weight:weight];
    l.alignment=NSTextAlignmentCenter;
    l.textColor=[NSColor colorWithSRGBRed:((rgb>>16)&255)/255.0 green:((rgb>>8)&255)/255.0 blue:(rgb&255)/255.0 alpha:1];
    l.editable=NO; l.selectable=NO; l.bordered=NO; l.drawsBackground=NO;
    [v addSubview:l];
}
void add_labels(void *view) {
    NSView *v=(__bridge NSView*)view;
    label(v,@"OLED Night",126,36,26,NSFontWeightSemibold,0xf5f7ff,0);
    label(v,@"화면을 검게 유지하고 Mac의 잠자기를 방지합니다.",172,24,14,NSFontWeightRegular,0xbec7df,0);
    label(v,@"실행하기",228,23,16,NSFontWeightSemibold,0x101831,0);
    label(v,@"검은 화면에서 Esc를 누르면 종료됩니다.",282,24,13,NSFontWeightRegular,0xa7b4d1,0);
}
void show_error(void) {
    NSAlert *a=[NSAlert new]; a.messageText=@"검은 화면을 시작할 수 없습니다."; [a runModal];
}
