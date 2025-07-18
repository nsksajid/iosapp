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

#import "HistoryListTableView.h"
#import "UIHistoryCell.h"
#import "LinphoneManager.h"
#import "PhoneMainView.h"
#import "Utils.h"
#import "linphoneapp-Swift.h"
#import "ApiManager.h"

@implementation HistoryListTableView

@synthesize missedFilter,confFilter;

#pragma mark - Lifecycle Functions

- (void)initHistoryTableViewController {
	missedFilter = false;
	confFilter = false;
}

- (id)init {
	self = [super init];
	if (self) {
		[self initHistoryTableViewController];
	}
	return self;
}

- (id)initWithCoder:(NSCoder *)decoder {
	self = [super initWithCoder:decoder];
	if (self) {
		[self initHistoryTableViewController];
	}
	return self;
}

#pragma mark - ViewController Functions

- (void)viewWillAppear:(BOOL)animated {
	[super viewWillAppear:animated];
	[NSNotificationCenter.defaultCenter addObserver:self
										   selector:@selector(loadData)
											   name:kLinphoneAddressBookUpdate
											 object:nil];

	[NSNotificationCenter.defaultCenter addObserver:self
										   selector:@selector(loadData)
											   name:kLinphoneCallUpdate
											 object:nil];

	[NSNotificationCenter.defaultCenter addObserver:self
										   selector:@selector(coreUpdateEvent:)
											   name:kLinphoneCoreUpdate
											 object:nil];
//	[self loadData];//dev changes
	NSDictionary* userInfo;
	[NSNotificationCenter.defaultCenter addObserver:self
										   selector: @selector(receivePresenceNotification:)
											   name: @"LinphoneFriendPresenceUpdate"
											 object: userInfo];
  _pageNumber = 1;
  _historyListData = [[NSMutableArray alloc] init];

}

-(void) receivePresenceNotification:(NSNotification*)notification
{
	if ([notification.name isEqualToString:@"LinphoneFriendPresenceUpdate"])
	{
		NSDictionary* userInfo = notification.userInfo;
		NSString* friend = (NSString*)userInfo[@"friend"];
		
		const MSList *list = linphone_core_get_call_logs(LC);
		int i = 0;
		while (list != NULL) {
			LinphoneCallLog *log = (LinphoneCallLog *)list->data;
			const char *curi = linphone_address_as_string_uri_only(linphone_call_log_get_remote_address(log));
			NSString *uri = [NSString stringWithUTF8String:curi];
			
			if([uri isEqual:friend]){
				NSIndexPath* indexPath = [NSIndexPath indexPathForRow:i inSection:0];
				NSArray* indexArray = [NSArray arrayWithObjects:indexPath, nil];
				[self.tableView reloadRowsAtIndexPaths:indexArray withRowAnimation:UITableViewRowAnimationFade];
			}
			i = i + 1;
			list = list->next;
		}
	}
}

- (void)viewWillDisappear:(BOOL)animated {
	[super viewWillDisappear:animated];

	[NSNotificationCenter.defaultCenter removeObserver:self name:kLinphoneAddressBookUpdate object:nil];
	[NSNotificationCenter.defaultCenter removeObserver:self name:kLinphoneCoreUpdate object:nil];
	[NSNotificationCenter.defaultCenter removeObserver:self name:kLinphoneCallUpdate object:nil];
	[[NSNotificationCenter defaultCenter] removeObserver:self name:@"LinphoneFriendPresenceUpdate" object:nil];
    [AvatarBridge removeAllObserver];
}

#pragma mark - Event Functions

- (void)coreUpdateEvent:(NSNotification *)notif {
	@try {
		// Invalid all pointers
		[self loadData];
	}
	@catch (NSException *exception) {
		if ([exception.name isEqualToString:@"LinphoneCoreException"]) {
			LOGE(@"Core already destroyed");
			return;
		}
		LOGE(@"Uncaught exception : %@", exception.description);
		abort();
	}
}

//Developer Added

-(void)reloadSuperData
{
    [_phNumbersFOrCall removeAllObjects];
    [super loadData];
}

//- (void)historyApiCalling{
//
//    if (!linphone_core_is_network_reachable(LC)) {
//        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString(@"Please check your internet", nil) delegate:nil cancelButtonTitle:@"OK" otherButtonTitles: nil];
//        [alert show];
//        return;
//    }
//    
//    HistoryListView *view = VIEW(HistoryListView);
//    view.activityIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleGray];
//    view.activityIndicator.center = self.view.center;
//        [view.view addSubview:view.activityIndicator];
//    [view.activityIndicator startAnimating];
//    
//    NSDate *currentDate = [NSDate date];
//    NSDate *yesterday = [self dateBySubtractingDays:1 fromDateAtBeginningOfDay:currentDate];
//    NSString *formattedYesterday = [self formatDateToString:yesterday];
//    NSString *formattedToday = [self formatDateToString:currentDate];
//
//    details = [[NSArray alloc] initWithObjects:formattedYesterday,formattedToday, nil];
//    [self.view endEditing:true];
//    [[ApiManager sharedManager] callHistoryWithDetails:details success:^(NSURLSessionTask *operation, id responseObject) {
//        NSLog(@"%@",responseObject);
//        [view.activityIndicator stopAnimating];
//        NSMutableDictionary *json = [[NSMutableDictionary alloc]init];
//        json = [responseObject mutableCopy];
//        NSMutableDictionary *data = (NSMutableDictionary *)responseObject;
//        _historyListData = nil;
//        if([[data valueForKey:@"status_code"] isEqualToNumber:@200])
//        {
//            _historyListData = [json valueForKey:@"data"];
//            [self loadData];
//            [self reloadSuperData];
//        }
//        else
//        {
//            [view.activityIndicator stopAnimating];
//            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString([data valueForKey:@"message"], nil) delegate:nil cancelButtonTitle:@"OK" otherButtonTitles: nil];
//            [alert show];
//            return;
//        }
//    } failure:^(NSURLSessionTask *operation, NSError *error) {
//        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)operation.response;
//        [view.activityIndicator stopAnimating];
//        NSLog(@"status code: %li", (long)httpResponse.statusCode);
//    }];
//}
//
//- (NSDate *)dateBySubtractingDays:(NSInteger)days fromDateAtBeginningOfDay:(NSDate *)inputDate {
//    NSCalendar *calendar = [NSCalendar currentCalendar];
//    NSTimeZone *timeZone = [NSTimeZone systemTimeZone];
//    [calendar setTimeZone:timeZone];
//
//    NSDateComponents *dateComps = [NSDateComponents new];
//    dateComps.day = -days; // Subtract the specified number of days
//
//    NSDate *dateBefore = [calendar dateByAddingComponents:dateComps toDate:inputDate options:0];
//
//    // Return the beginning of the day for the calculated date
//    return [self dateAtBeginningOfDayForDate:dateBefore];
//}
//
//- (NSString *)formatDateToString:(NSDate *)date {
//    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
//    dateFormatter.dateFormat = @"yyyy-MM-dd";
//    return [dateFormatter stringFromDate:date];
//}
//end

#pragma mark - Property Functions

- (void)setMissedFilter:(BOOL)amissedFilter {
	if (missedFilter == amissedFilter) {
		return;
	}
	missedFilter = amissedFilter;
	if (missedFilter) {
		confFilter = false;
	}
	[self loadData];
}

- (void)setConfFilter:(BOOL)aconfFilter {
	if (confFilter == aconfFilter) {
		return;
	}
	confFilter = aconfFilter;
	if (confFilter) {
		missedFilter = false;
	}
	[self loadData];
}

- (void)removeFIlters {
	confFilter = false;
	missedFilter = false;
	[self loadData];
}


- (void)historyApi{
    if (!linphone_core_is_network_reachable(LC)) {
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString(@"Please check your internet", nil) delegate:nil cancelButtonTitle:@"OK" otherButtonTitles: nil];
        [alert show];
        return;
    }
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    //    [defaults setObject:valueToSave forKey:@"token"];
    
    
    //    HistoryListView *view = VIEW(HistoryListView);
    
    /*
     
     */
    
    _isLoading = YES;
    //    _isLoading = NO;
    // Prevent multiple simultaneous requests
    //NSDate *currentDate = [NSDate date];
    //  NSDate *yesterday = [self dateBySubtractingDays:1 fromDateAtBeginningOfDay:currentDate];
    //  NSString *formattedYesterday = [self formatDateToString:yesterday];
    //  NSString *formattedToday = [self formatDateToString:currentDate];
    
    details = [[NSArray alloc] initWithObjects:@"20",
               @(_pageNumber).stringValue,
               nil];
    [self.view endEditing:true];
    
    
    BOOL hasLoggedInBefore = [[NSUserDefaults standardUserDefaults] boolForKey:@"hasLoggedInBefore"];
    
    if (!hasLoggedInBefore) {
        // First time login - perform special logic here
        NSLog(@"This is the first time the user logged in!");
        
        // Set the flag to YES so this block doesn't run again
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"hasLoggedInBefore"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        
        self.activityIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleGray];
        self.activityIndicator.center = self.view.center;
        [self.view addSubview:self.activityIndicator];
        [self.activityIndicator startAnimating];
    }
    
    
    if (self.historyListData.count == 0){
        NSString *jsonString = [[NSUserDefaults standardUserDefaults] objectForKey:@"historyListData"];
        
        if (jsonString) {
            NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
            
            NSError *error;
            NSArray *array = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
            
            if (!error && [array isKindOfClass:[NSArray class]]) {
                self.historyListData = [NSMutableArray arrayWithArray:array];
            } else {
                NSLog(@"Error parsing JSON: %@", error.localizedDescription);
            }
        }
        [self loadData];
        [self reloadSuperData];
    }
    
    
    [[ApiManager sharedManager] callHistoryWithDetails:details success:^(NSURLSessionTask *operation, id responseObject) {
        NSLog(@"%@ iiii",responseObject);
        
        [self.activityIndicator stopAnimating];
        
        NSMutableDictionary *json = [[NSMutableDictionary alloc]init];
        json = [responseObject mutableCopy];
        NSMutableDictionary *data = (NSMutableDictionary *)responseObject;
        _isLoading = NO;
        if([[data valueForKey:@"status_code"] isEqualToNumber:@200])
        {
            
            if (_pageNumber == 1){
                [self.historyListData removeAllObjects];
            }
            
            [_historyListData addObjectsFromArray:[json valueForKey:@"data"]];
            //          [defaults setObject:_historyListData forKey:@"token"];
            //          [defaults setObject:_historyListData forKey:@"callHistory"];
            
            
            NSError *error;
            NSData *jsonData = [NSJSONSerialization dataWithJSONObject:self.historyListData options:0 error:&error];
            
            if (!error) {
                // Convert NSData to NSString
                NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
                
                // Save to UserDefaults
                [[NSUserDefaults standardUserDefaults] setObject:jsonString forKey:@"historyListData"];
                [[NSUserDefaults standardUserDefaults] synchronize];
            } else {
                NSLog(@"Error converting array to JSON: %@", error.localizedDescription);
            }
            
            
            [self loadData];
            [self reloadSuperData];
        }
        else
        {
            
            [self.activityIndicator stopAnimating];
            
            //            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString([data valueForKey:@"message"], nil) delegate:nil cancelButtonTitle:@"OK" otherButtonTitles: nil];
            //            [alert show];
            return;
        }
    } failure:^(NSURLSessionTask *operation, NSError *error) {
        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)operation.response;
        
        //      [self.activityIndicator stopAnimating];
        
        if (self.historyListData.count == 0){
            NSString *jsonString = [[NSUserDefaults standardUserDefaults] objectForKey:@"historyListData"];
            
            if (jsonString) {
                NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
                
                NSError *error;
                NSArray *array = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
                
                if (!error && [array isKindOfClass:[NSArray class]]) {
                    self.historyListData = [NSMutableArray arrayWithArray:array];
                } else {
                    NSLog(@"Error parsing JSON: %@", error.localizedDescription);
                }
            }
            [self loadData];
            [self reloadSuperData];
        }
        
        _isLoading = NO;
        NSLog(@"status code: %li", (long)httpResponse.statusCode);
    }];
}

#pragma mark - UITableViewDataSource Functions

- (NSDate *)dateAtBeginningOfDayForDate:(NSDate *)inputDate {
	NSCalendar *calendar = [NSCalendar currentCalendar];
	NSTimeZone *timeZone = [NSTimeZone systemTimeZone];
	[calendar setTimeZone:timeZone];
	NSDateComponents *dateComps =
		[calendar components:(NSYearCalendarUnit | NSMonthCalendarUnit | NSDayCalendarUnit) fromDate:inputDate];

	dateComps.hour = dateComps.minute = dateComps.second = 0;
	return [calendar dateFromComponents:dateComps];
}

- (void)loadData {
	for (id day in self.sections.allKeys) {
		for (id log in self.sections[day]) {
			linphone_call_log_unref([log pointerValue]);
		}
	}

	const bctbx_list_t *logs = linphone_core_get_call_logs(LC);
	self.sections = [NSMutableDictionary dictionary];
	while (logs != NULL) {
		LinphoneCallLog *log = (LinphoneCallLog *)logs->data;
		BOOL keepIt = (!missedFilter || linphone_call_log_get_status(log) == LinphoneCallMissed) && (!confFilter||linphone_call_log_was_conference(log)) ;
		if (keepIt) {
			NSDate *startDate = [self
				dateAtBeginningOfDayForDate:[NSDate
												dateWithTimeIntervalSince1970:linphone_call_log_get_start_date(log)]];
			NSMutableArray *eventsOnThisDay = [self.sections objectForKey:startDate];
			if (eventsOnThisDay == nil) {
				eventsOnThisDay = [NSMutableArray array];
				[self.sections setObject:eventsOnThisDay forKey:startDate];
			}

			linphone_call_log_set_user_data(log, NULL);

			// if this contact was already the previous entry, do not add it twice
			LinphoneCallLog *prev = [eventsOnThisDay lastObject] ? [[eventsOnThisDay lastObject] pointerValue] : NULL;
			if (!linphone_call_log_was_conference(log) && prev && linphone_address_weak_equal(linphone_call_log_get_remote_address(prev),
													linphone_call_log_get_remote_address(log))) {
				bctbx_list_t *list = linphone_call_log_get_user_data(prev);
				list = bctbx_list_append(list, linphone_call_log_ref(log));
				linphone_call_log_set_user_data(prev, list);
			} else {
				[eventsOnThisDay addObject:[NSValue valueWithPointer:linphone_call_log_ref(log)]];
			}
		}
		logs = bctbx_list_next(logs);
	}

	[self computeSections];

	[super loadData];
    
	if (IPAD) {
		if (![self selectFirstRow]) {
			HistoryDetailsView *view = VIEW(HistoryDetailsView);
			[view setCallLogId:nil];
		}
	}
}

- (void)computeSections {
	NSArray *unsortedDays = [self.sections allKeys];
	_sortedDays = [[NSMutableArray alloc]
		initWithArray:[unsortedDays sortedArrayUsingComparator:^NSComparisonResult(NSDate *d1, NSDate *d2) {
		  return [d2 compare:d1]; // reverse order
		}]];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;// _sortedDays.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    //dev changes
//	NSArray *logs = [_sections objectForKey:_sortedDays[section]];
//	return logs.count;
    return _historyListData.count;
    //ends
}

//Dev changes
/*- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
	CGRect frame = CGRectMake(0, 0, tableView.frame.size.width, 44);
	UIView *tempView = [[UIView alloc] initWithFrame:frame];
	if (@available(iOS 13, *)) {
		tempView.backgroundColor = [UIColor systemBackgroundColor];
	} else {
		tempView.backgroundColor = [UIColor whiteColor];
	}

   
	UILabel *tempLabel = [[UILabel alloc] initWithFrame:frame];
	tempLabel.backgroundColor = [UIColor clearColor];
	tempLabel.textColor = [UIColor colorWithPatternImage:[UIImage imageNamed:@"color_A.png"]];
	NSDate *eventDate = _sortedDays[section];
	NSDate *currentDate = [self dateAtBeginningOfDayForDate:[NSDate date]];
	if ([eventDate isEqualToDate:currentDate]) {
		tempLabel.text = NSLocalizedString(@"TODAY", nil);
	} else if ([eventDate isEqualToDate:[currentDate dateByAddingTimeInterval:-3600 * 24]]) {
		tempLabel.text = NSLocalizedString(@"YESTERDAY", nil);
	} else {
		tempLabel.text = [LinphoneUtils timeToString:eventDate.timeIntervalSince1970 withFormat:LinphoneDateHistoryList]
							 .uppercaseString;
	}
    
	tempLabel.textAlignment = NSTextAlignmentCenter;
	tempLabel.font = [UIFont boldSystemFontOfSize:17];
	tempLabel.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
	[tempView addSubview:tempLabel];
	return tempView;
}*/
//ends

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *kCellId = @"UIHistoryCell";
    UIHistoryCell *cell = [tableView dequeueReusableCellWithIdentifier:kCellId];
    if (cell == nil) {
        cell = [[UIHistoryCell alloc] initWithIdentifier:kCellId];
    }
    // Dev Changes
    //	id logId = [_sections objectForKey:_sortedDays[indexPath.section]][indexPath.row];
    //	LinphoneCallLog *log = [logId pointerValue];
    //	[cell setCallLog:log];
    //	[super accessoryForCell:cell atPath:indexPath];
    
    
    cell.sipContactsData = _sipContactsData;
    cell.historyListData = _historyListData;
    cell.detailsButton.tag = indexPath.row;
    
    
    NSDictionary *rowData = [_historyListData objectAtIndex:[indexPath row]];// self.historyListData[indexPath.row];
//    cell.displayNameLabel.text = [NSString stringWithFormat:@"%@",[rowData valueForKey:@"endpoint"]];
    UIImage *image;
    NSString *callType = [NSString stringWithFormat:@"%@",[rowData valueForKey:@"call_type"]];
    NSString *bridgeTime = [NSString stringWithFormat:@"%@",[rowData valueForKey:@"bridgetime"]];
    NSString *endPoint = [NSString stringWithFormat:@"%@",[rowData valueForKey:@"endpoint"]];
    NSString *dispcallerid = [NSString stringWithFormat:@"%@",[rowData valueForKey:@"dispcallerid"]];
 
    NSString *name = @"";
    
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSString *username = [ud valueForKey:@"username"];
//    if(username == endPoint){
    if([username containsString:endPoint]){
        name = dispcallerid;
    }else{
        name = endPoint;
    }
    
    Contact *contact = nil;
    NSString *normalizedSipAddress = [FastAddressBook normalizeSipURI:[NSString stringWithUTF8String:name.UTF8String] use_prefix:TRUE];
    contact = [FastAddressBook getContact:normalizedSipAddress];
    
    if(_sipContactsData != nil){
        for (NSString *item in _sipContactsData) {
            NSLog(@"Item: %@", item);
            NSString *sipExtension = [NSString stringWithFormat:@"%@",[item valueForKey:@"extension"]];
            NSString *sipUsername = [NSString stringWithFormat:@"%@",[item valueForKey:@"username"]];
            if(sipExtension == name){
                cell.displayNameLabel.text = sipUsername;
                break;
            }else if (contact && ![contact.displayName isEqualToString:NSLocalizedString(@"Unknown", nil)]){
                cell.displayNameLabel.text = contact.displayName;
            }else{
                cell.displayNameLabel.text = name;
            }
        }
    }
    
    
    
    _username = cell.displayNameLabel.text;
    
    //    NSString *currentExt = linphoneAppDel.getPhoneNumber;
    //    NSString *ShortName = @"";
    //    if (currentExt.length>3)
    //    {
    //        ShortName = [currentExt substringFromIndex:3];
    //    }
    //
    //    NSLog(@"currentExt %@",currentExt);
    //
    //    currentExt = ShortName;
    //    NSString *callStatusTitle = @"";
    //
    
    NSInteger callTypee = [self getCallTypeWithType:callType caller:endPoint callee:dispcallerid];
   
    if([callType isEqualToString:@"outbound"]){
        image = [UIImage imageNamed:@"call_status_outgoing@2x.png"];
    }else if(callTypee == 1){
        if ([bridgeTime hasSuffix:@"00:00:00"]) {
            image = [UIImage imageNamed:@"call_status_missed@2x.png"];
        } else {
            image = [UIImage imageNamed:@"call_status_incoming@2x.png"];
        }
    }else{
        image = [UIImage imageNamed:@"call_status_outgoing@2x.png"];
    }
//
//    NSString *status = [NSString stringWithFormat:@"%@",[rowData valueForKey:@"calldate"]];
////    NSString * formattedTimeNDate = [self formattedTime:status];
////    cell.durationLabel.text = [NSString stringWithFormat:@"%@\n%@",callStatusTitle,formattedTimeNDate];
    cell.stateImage.image = image;
//    cell.contentView.userInteractionEnabled = false;
//
//    NSString *phNumber = cell.displayNameLabel.text;
////    [rowData setValue:phNumber forKey:@"finalNumber"];
////    [_historyListData replaceObjectAtIndex:indexPath.row withObject:rowData];
// //   [_phNumbersFOrCall addObject:phNumber];
//    [_phNumbersFOrCall insertObject:phNumber atIndex:indexPath.row];

	cell.contentView.userInteractionEnabled = false;
    //ends
	return cell;
}

#pragma mark - UIScrollView Delegate

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    CGFloat offsetY = scrollView.contentOffset.y;
    CGFloat contentHeight = scrollView.contentSize.height;
    CGFloat frameHeight = scrollView.frame.size.height;

  if (!_isLoading && offsetY > contentHeight - frameHeight - 100) { // Near the bottom
    _pageNumber += 1;
    [self historyApi];
    }
}

- (NSInteger)getCallTypeWithType:(NSString *)type caller:(NSString *)caller callee:(NSString *)callee {
    if ([type isEqualToString:@"outbound"]) {
        return 1;
    } else {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        NSString *username = [ud valueForKey:@"username"]; // Assuming sm is an instance of some class that provides getStringData method.
        if ([username containsString:caller]) {
            return 1;
        } else {
            return 0;
        }
    }
}

#pragma mark - UITableViewDelegate Functions

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [super tableView:tableView didSelectRowAtIndexPath:indexPath];
    if (![self isEditing]) {
        //dev changes
        NSDictionary *Log = _historyListData[indexPath.row];
        NSString *endpoint = [NSString stringWithFormat:@"%@",[Log valueForKey:@"endpoint"]];
        NSMutableArray *callLog = [[NSMutableArray alloc]init];
        callLog = Log;//[_sections objectForKey:_sortedDays[indexPath.section]][indexPath.row];
        //LinphoneCallLog *callLog = [log pointerValue];
        //        id log = [_sections objectForKey:_historyListData[indexPath.section]][indexPath.row];
        //        LinphoneCallLog *callLog = [log pointerValue];
        //ends
        if (callLog != NULL) {
//            if (IPAD) {
            UIHistoryCell *cell = (UIHistoryCell *)[self tableView:tableView cellForRowAtIndexPath:indexPath];
//            [cell setHistoryListData:callLog];
//            cell.sipContactsData = _sipContactsData;
//            cell.detailsButton.tag = indexPath.row;
            [cell onDetails:self];
//            } else {
//                //Developer adds
//                HistoryDetailsView *view = VIEW(HistoryDetailsView);
//                //                if (linphone_call_log_get_call_id(callLog) != NULL) {
//                //                    if (linphone_call_log_was_conference(callLog)) {
//                //                        ConferenceHistoryDetailsView *view = VIEW(ConferenceHistoryDetailsView);
//                //                        [PhoneMainView.instance changeCurrentView:view.compositeViewDescription];
//                //                        //[view setCallLogWithCallLog:callLog];
//                //                    } else {
//                // Go to History details view
//
//                for (NSString *item in _sipContactsData) {
//                    NSLog(@"Item: %@", item);
//                    NSString *sipExtension = [NSString stringWithFormat:@"%@",[item valueForKey:@"extension"]];
//                    NSString *sipUsername = [NSString stringWithFormat:@"%@",[item valueForKey:@"username"]];
//                    if(sipExtension == endpoint){
//                        view.contactLabel.text = sipUsername;
//                        break;
//                    }else{
//                        view.contactLabel.text =  endpoint;
//                    }
//                }
//
//                view.addressLabel.text = [NSString stringWithFormat:@"%@",[Log valueForKey:@"endpoint"]];
//                [view setCallLogId1:callLog];
//                [PhoneMainView.instance changeCurrentView:view.compositeViewDescription];
//            }
        }
    }
}
	
//Dev changes
//- (void)tableView:(UITableView *)tableView
//	commitEditingStyle:(UITableViewCellEditingStyle)editingStyle
//	 forRowAtIndexPath:(NSIndexPath *)indexPath {
//	if (editingStyle == UITableViewCellEditingStyleDelete) {
//		[tableView beginUpdates];
//		id log = [_sections objectForKey:_sortedDays[indexPath.section]][indexPath.row];
//		LinphoneCallLog *callLog = [log pointerValue];
//		MSList *count = linphone_call_log_get_user_data(callLog);
//		while (count) {
//			linphone_core_remove_call_log(LC, count->data);
//			count = count->next;
//		}
//		linphone_core_remove_call_log(LC, callLog);
//		linphone_call_log_unref(callLog);
//		[[_sections objectForKey:_sortedDays[indexPath.section]] removeObject:log];
//		if (((NSArray *)[_sections objectForKey:_sortedDays[indexPath.section]]).count == 0) {
//			[_sections removeObjectForKey:_sortedDays[indexPath.section]];
//			[_sortedDays removeObjectAtIndex:indexPath.section];
//			[tableView deleteSections:[NSIndexSet indexSetWithIndex:indexPath.section]
//					 withRowAnimation:UITableViewRowAnimationFade];
//		}
//
//		[tableView deleteRowsAtIndexPaths:[NSArray arrayWithObject:indexPath]
//						 withRowAnimation:UITableViewRowAnimationFade];
//		[tableView endUpdates];
//	}
//}

//Dev changes
//- (void)removeSelectionUsing:(void (^)(NSIndexPath *))remover {
//	[super removeSelectionUsing:^(NSIndexPath *indexPath) {
//	  id log = [_sections objectForKey:_sortedDays[indexPath.section]][indexPath.row];
//	  LinphoneCallLog *callLog = [log pointerValue];
//	  MSList *count = linphone_call_log_get_user_data(callLog);
//	  while (count) {
//		  linphone_core_remove_call_log(LC, count->data);
//		  count = count->next;
//	  }
//	  linphone_core_remove_call_log(LC, callLog);
//	  linphone_call_log_unref(callLog);
//	  [[_sections objectForKey:_sortedDays[indexPath.section]] removeObject:log];
//	  if (((NSArray *)[_sections objectForKey:_sortedDays[indexPath.section]]).count == 0) {
//		  [_sections removeObjectForKey:_sortedDays[indexPath.section]];
//		  [_sortedDays removeObjectAtIndex:indexPath.section];
//	  }
//	}];
//}
//ends

@end
