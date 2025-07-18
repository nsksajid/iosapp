

#import <Foundation/Foundation.h>
#import "ApiDefine.h"
#import "AFHTTPSessionManager.h"

@interface ApiManager : NSObject{
  NSString *deviceToken,*version,*platformType,*token;
}

+ (ApiManager*)sharedManager;
+ (AFHTTPSessionManager*)operationManager;
- (instancetype)init;
-(NSString*)jsonStringWithJsonDict:(NSDictionary*)jsonDict;

#pragma mark - USER APIS
//For Login Api
- (void)loginWithDetails:(NSArray *)details
                 success:(void (^)(NSURLSessionTask *peration, id responseObject))success
                 failure:(void (^)(NSURLSessionTask *operation, NSError *error))failure;

//For sipContacts Api
- (void)sipContactsApi:(NSArray*)details
                          success:(void (^)(NSURLSessionTask *peration, id responseObject))success
                          failure:(void (^)(NSURLSessionTask *operation, NSError *error))failure;

//For callHistoryWithDetails Api
- (void)callHistoryWithDetails:(NSArray*)details
                   success:(void (^)(NSURLSessionTask *, id))success failure:(void (^)(NSURLSessionTask *, NSError *))failure;

@end
