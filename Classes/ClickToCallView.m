//
//  ClickToCallView.m
//  linphone
//
//  Created by Krify on 12/09/23.
//

#import <Foundation/Foundation.h>
#import "ClickToCallView.h"
#import <WebKit/WebKit.h>
#import "LinphoneManager.h"
#import "PhoneMainView.h"
#import "linphoneapp-Swift.h"

@implementation ClickToCallView

@synthesize webView;

#pragma mark - UICompositeViewDelegate Functions

static UICompositeViewDescription *compositeDescription = nil;

+ (UICompositeViewDescription *)compositeViewDescription {
    if (compositeDescription == nil) {
        compositeDescription = [[UICompositeViewDescription alloc] init:self.class
                                                              statusBar:StatusBarView.class
                                                                 tabBar:TabBarView.class
                                                               sideMenu:SideMenuView.class
                                                             fullscreen:false
                                                         isLeftFragment:YES
                                                           fragmentWith:nil];
        compositeDescription.darkBackground = true;
    }
    return compositeDescription;
}

- (UICompositeViewDescription *)compositeViewDescription {
    return self.class.compositeViewDescription;
}

#pragma mark - ViewController Functions

-(void) viewDidLoad {
    [super viewDidLoad];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    self.webView = [[WKWebView alloc] initWithFrame:self.view.bounds];
    self.webView.navigationDelegate = self;
    
    self.activityIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleGray];
       self.activityIndicator.center = self.view.center;
    self.activityIndicator.color = [UIColor blackColor];
    [self.view addSubview:self.activityIndicator];

    [self.view addSubview:self.webView];

    NSString *urlString = @"https://c2c.ectl.in/";
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    [self.webView loadRequest:request];
    
    // Fake event
//    [NSNotificationCenter.defaultCenter postNotificationName:kLinphoneCallUpdate object:self];
//    [_toggleSelectionButton setImage:[UIImage imageNamed:@"select_all_default.png"] forState:UIControlStateSelected];
//    [NSNotificationCenter.defaultCenter addObserver:self
//                                           selector:@selector(displayModeChanged)
//                                               name:kDisplayModeChanged
//                                             object:nil];
}

- (void) viewWillDisappear:(BOOL)animated {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)webView:(WKWebView *)webView didStartProvisionalNavigation:(WKNavigation *)navigation {
    // Show loading indicator here (e.g., start animating the progress view).
    [self.activityIndicator startAnimating];
}

- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    // Hide loading indicator here (e.g., stop animating the progress view).
    [self.activityIndicator stopAnimating];
}

- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    // Handle navigation failure, e.g., show an error message.
    [self.activityIndicator stopAnimating];
}


@end
