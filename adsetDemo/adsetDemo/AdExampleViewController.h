#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/** 六个示例共用广告位输入框、操作按钮和展示区域。 */
@interface AdExampleViewController : UIViewController
/// 示例账号对应的广告位，可在页面中修改。
@property (nonatomic, copy, nullable) NSString *defaultSlotID;
@property (nonatomic, strong, readonly) UIView *adContainer;
@property (nonatomic, strong, readonly) UILabel *statusLabel;
@property (nonatomic, strong, readonly, nullable) UITextField *userIDField;
+ (NSString *)formatName;
- (BOOL)needsUserID;
- (void)loadAdWithSlotID:(NSString *)slotID;
- (void)finishWithMessage:(NSString *)message;
- (void)displayView:(UIView *)adView;
- (void)removeAdView;
@end

@interface SplashViewController : AdExampleViewController
@end

@interface BannerViewController : AdExampleViewController
@end

@interface InterstitialViewController : AdExampleViewController
@end

@interface RewardViewController : AdExampleViewController
@end

@interface TemplateViewController : AdExampleViewController
@end

@interface NativeViewController : AdExampleViewController
@end

NS_ASSUME_NONNULL_END
