#import "OSETDemoRemoteImageView.h"

@interface OSETDemoRemoteImageView ()

/** 当前图片下载任务，由视图持有；完成、取消或销毁时释放。 */
@property (nonatomic, strong, nullable) NSURLSessionDataTask *imageTask;
/** 当前请求标识，由视图持有，用于丢弃取消后仍然到达的回调。 */
@property (nonatomic, strong) NSUUID *requestIdentifier;

@end

@implementation OSETDemoRemoteImageView

- (void)loadImageWithURL:(NSURL *)URL {
    [self.imageTask cancel];
    self.imageTask = nil;
    self.image = nil;
    NSUUID *identifier = NSUUID.UUID;
    self.requestIdentifier = identifier;
    if (!URL) return;

    __weak typeof(self) weakSelf = self;
    self.imageTask = [NSURLSession.sharedSession dataTaskWithURL:URL completionHandler:
        ^(NSData *data, NSURLResponse *response, NSError *error) {
        NSHTTPURLResponse *httpResponse = [response isKindOfClass:NSHTTPURLResponse.class]
            ? (NSHTTPURLResponse *)response : nil;
        BOOL success = !error && data.length > 0 && httpResponse.statusCode >= 200 && httpResponse.statusCode < 300;
        UIImage *image = success ? [UIImage imageWithData:data] : nil;
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) imageView = weakSelf;
            if (!imageView || ![imageView.requestIdentifier isEqual:identifier]) return;
            imageView.imageTask = nil;
            imageView.image = image;
        });
    }];
    [self.imageTask resume];
}

- (void)dealloc {
    [_imageTask cancel];
}

@end
