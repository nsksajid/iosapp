
#import "ApiManager.h"


@implementation ApiManager

+ (ApiManager*)sharedManager {
    
    static ApiManager* _sharedManager = nil;
    static dispatch_once_t oncePredicate;
    dispatch_once(&oncePredicate, ^{
        _sharedManager = [[self alloc] init];
    });
    
    return _sharedManager;
}

+(AFHTTPSessionManager*)operationManager{
    NSURL *baseURL = [NSURL URLWithString:apiBaseURL];
    AFHTTPSessionManager* operationManager = [[AFHTTPSessionManager alloc] initWithBaseURL:baseURL];
    operationManager.responseSerializer = [AFJSONResponseSerializer serializerWithReadingOptions:NSJSONReadingAllowFragments];
   // [operationManager.responseSerializer setAcceptableContentTypes:[NSSet setWithObjects:@"application/json", @"text/plain", @"text/html",@"application/x-www-form-urlencoded", nil]];
    /*
    AFSecurityPolicy *securityPolicy = [AFSecurityPolicy policyWithPinningMode:AFSSLPinningModeNone];
    securityPolicy.allowInvalidCertificates = YES;
    [securityPolicy setValidatesDomainName:NO];
    operationManager.securityPolicy = securityPolicy;
     */
    return operationManager;
}

- (instancetype)init {
    
    self = [super init];
    if (self) {
      NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
      //var push = ""
      if([ud valueForKey:@"push_device_id"] != nil)
      {
        deviceToken = [ud valueForKey:@"push_device_id"];
      }
      else
      {
        deviceToken = @"123456";
      }
      version = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
      platformType = @"1";
    }
    return self;
}

- (NSString*)jsonStringWithJsonDict:(NSDictionary*)jsonDict {
    NSString* jsonString = @"";
    NSData* jsonData = [NSJSONSerialization dataWithJSONObject:jsonDict options:kNilOptions error:nil];
    if (jsonData)
        jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    return jsonString;
}

#pragma mark - USER APIS
//For Login Api
- (void)loginWithDetails:(NSDictionary*)details
                  success:(void (^)(NSURLSessionTask *, id))success failure:(void (^)(NSURLSessionTask *, NSError *))failure{
//    NSDictionary* dataDict =[[NSDictionary alloc] initWithObjectsAndKeys:
//                             [details objectAtIndex:0],@"username",
//                             [details objectAtIndex:1],@"password",
//                             [details objectAtIndex:2],@"user_type",
////                             @"sdkjjjrporoobmcjjxsdgadgeroijnad",@"key",
//                             nil];
    AFHTTPSessionManager* operationManager = [[self class] operationManager];
    operationManager.requestSerializer = [AFJSONRequestSerializer serializer];
    operationManager.responseSerializer = [AFJSONResponseSerializer serializer];
    [operationManager.requestSerializer setValue:@"sp" forHTTPHeaderField:@"type"];
    [operationManager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    
    
    
    [operationManager POST:loginURL parameters:details progress:nil success:success failure:failure];
}

//For sipContacts Api
- (void)sipContactsApi:(NSArray*)details
                  success:(void (^)(NSURLSessionTask *peration, id responseObject))success
                  failure:(void (^)(NSURLSessionTask *operation, NSError *error))failure
{
    AFHTTPSessionManager* operationManager = [[self class] operationManager];
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [operationManager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [operationManager.requestSerializer setValue:[ud valueForKey:@"token"] forHTTPHeaderField:@"x-access-token"];
    [operationManager GET:sipContactsUrl parameters:nil progress:nil success:success failure:failure];
}

//For callHistoryWithDetails Api
- (void)callHistoryWithDetails:(NSArray*)details
                 success:(void (^)(NSURLSessionTask *, id))success failure:(void (^)(NSURLSessionTask *, NSError *))failure{
    NSDictionary* dataDict =[[NSDictionary alloc] initWithObjectsAndKeys:
                           [details objectAtIndex:0],@"page_per_size",
                           [details objectAtIndex:1],@"page_number",
                             nil];
    
    AFHTTPSessionManager* operationManager = [[self class] operationManager];
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [operationManager.requestSerializer setValue:[ud valueForKey:@"token"] forHTTPHeaderField:@"x-access-token"];
//    [operationManager PATCH:callHistoryUrl parameters:dataDict progress:nil success:success failure:failure];
    [operationManager PATCH:callHistoryUrl parameters:dataDict success:success failure:failure];
}


@end
