//
//  OSETSplashBottomView.m
//  YhsADSProject
//
//  Created by Shens on 11/9/2024.
//

#import "OSETSplashBottomView.h"

@interface OSETSplashBottomView ()
/** 底部视图用途提示，由当前视图强持有。 */
@property (nonatomic, strong) UILabel *hintLabel;
@end

@implementation OSETSplashBottomView

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/
-(id)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if(self){
        self.hintLabel.frame = self.bounds;
    }
    return self;
}
/** 根据底部区域尺寸布局提示，宽度变化时自动换行。 */
- (void)layoutSubviews {
    [super layoutSubviews];
    self.hintLabel.frame = self.bounds;
}
-(void)setFrame:(CGRect)frame{
    [super setFrame:frame];
    if(frame.origin.y == 0){
        NSLog(@"OSETSplashBottomView setFrame Y = %f",frame.origin.y);
    }
}
- (void)willMoveToWindow:(nullable UIWindow *)newWindow{
    [super willMoveToWindow:newWindow];
    if(newWindow){
        NSLog(@" bottomView willMoveToWindow 1 %@,%@,%@",newWindow,self,newWindow.subviews.firstObject.subviews);
    }else{
        NSLog(@" bottomView willMoveToWindow 2 %@",newWindow);
    }
}
- (void)didMoveToWindow{
    [super didMoveToWindow];
    NSLog(@" bottomView didMoveToWindow");
    NSLog(@" bottomView didMoveToWindow  %@,%@,%@",self,self.window.subviews.firstObject,self.superview);
}
-(void)removeFromSuperview{
    NSLog(@" bottomView removeFromSuperview");
}
-(UILabel *)hintLabel{
    if (!_hintLabel) {
        _hintLabel = [[UILabel alloc] init];
        _hintLabel.text = @"Demo 自定义底部区域，可替换为应用 Logo 或品牌信息";
        _hintLabel.font = [UIFont systemFontOfSize:12];
        _hintLabel.textColor = [UIColor whiteColor];
        _hintLabel.textAlignment = NSTextAlignmentCenter;
        _hintLabel.numberOfLines = 0;
        [self addSubview:_hintLabel];
    }
    return _hintLabel;
}

@end
