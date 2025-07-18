//
//  UserDefaults.h
//  linphone
//
//  Created by Krify on 08/09/23.
//

//#ifndef UserDefaults_h
//#define UserDefaults_h
//
//
//#endif /* UserDefaults_h */

#import <Foundation/Foundation.h>

@interface UserDefaults : NSObject

+ (instancetype)sharedManager;

- (void)setObject:(id)value forKey:(NSString *)key;
- (id)objectForKey:(NSString *)key;
- (void)removeObjectForKey:(NSString *)key;

@end
