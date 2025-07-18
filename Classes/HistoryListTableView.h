/*
 * Copyright (c) 2010-2020 Belledonne Communications SARL.
 *
 * This file is part of linphone-iphone 
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <http://www.gnu.org/licenses/>.
 */

#import <UIKit/UIKit.h>

#import "UICheckBoxTableView.h"
#import "LinphoneAppDelegate.h"


@interface HistoryListTableView : UICheckBoxTableView {
    //Developer added
  NSArray *details;
    UIImage *image;
    LinphoneAppDelegate *linphoneAppDel;
    //ends
}

@property(strong, nonatomic) NSMutableArray *sipContactsData;//dev adds
@property(nonatomic, assign) BOOL missedFilter;
@property(nonatomic, assign) BOOL confFilter;


@property(strong, nonatomic) NSMutableDictionary *sections;
@property(strong, nonatomic) NSMutableArray *sortedDays;

//Dev adds
@property(strong, nonatomic) NSMutableArray *historyListData;
@property(strong, nonatomic) NSArray *historyArr;
@property(strong, nonatomic) NSMutableDictionary *endpointCountDictionary;


@property(strong, nonatomic) NSMutableArray *phNumbersFOrCall;
@property(nonatomic, assign) NSInteger callType;
@property(nonatomic, assign) NSString *username;
@property (nonatomic, strong) UIActivityIndicatorView *activityIndicator;
@property(nonatomic) NSInteger pageNumber;
@property(nonatomic) Boolean isLoading;
//- (void)historyApiCalling;
-(void)reloadSuperData;
- (void)historyApi;
- (NSDate *)dateAtBeginningOfDayForDate:(NSDate *)inputDate;
//ends

- (void)removeFIlters;
@end
