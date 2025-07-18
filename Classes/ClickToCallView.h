//
//  ClickToCallView.h
//  linphone
//
//  Created by Krify on 12/09/23.
//

//#define ClickToCallView_h
//#define ClickToCallView_h
#import <UIKit/UIKit.h>
#import "UICompositeView.h"
#import <WebKit/WebKit.h>

@interface ClickToCallView: UIViewController <UICompositeViewDelegate, WKNavigationDelegate> {
}

@property (nonatomic, strong) WKWebView *webView;
@property (nonatomic, strong) UIActivityIndicatorView *activityIndicator;

@end
//#endif /* ClickToCallView_h */
