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

#import "HistoryDetailsTableView.h"
#import "LinphoneManager.h"
#import "Utils.h"

@implementation HistoryDetailsTableView

- (void)loadDataForAddress:(const LinphoneAddress *)peer {
	if (callLogs == nil) {
		callLogs = [[NSMutableArray alloc] init];
	} else {
		[callLogs removeAllObjects];
	}

	if (peer) {
		const bctbx_list_t *logs = linphone_core_get_call_logs(LC); //megha
//        const bctbx_list_t *logs =
		while (logs != NULL) {
			LinphoneCallLog *log = (LinphoneCallLog *)logs->data;
			if (linphone_address_weak_equal(linphone_call_log_get_remote_address(log), peer)) {
				[callLogs addObject:[NSValue valueWithPointer:log]];
			}
			logs = bctbx_list_next(logs);
		}
	}
	[[self tableView] reloadData];
}

-(void)loadTable:(NSMutableArray *)inputString{
    callLogs = inputString;
    [[self tableView] reloadData];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
	return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    //dev changes
//	return [callLogs count];
    return 1;
    //ends
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
	CGRect frame = CGRectMake(0, 0, tableView.frame.size.width, 44);
	UIView *tempView = [[UIView alloc] initWithFrame:frame];
	if (@available(iOS 13, *)) {
		tempView.backgroundColor = [UIColor systemBackgroundColor];
	} else {
		tempView.backgroundColor = [UIColor whiteColor];
	}

	UILabel *tempLabel = [[UILabel alloc] initWithFrame:frame];
	tempLabel.backgroundColor = [UIColor clearColor];
	tempLabel.textColor = [UIColor colorWithPatternImage:[UIImage imageNamed:@"color_E.png"]];
	tempLabel.text = NSLocalizedString(@"Calls", nil);
	tempLabel.textAlignment = NSTextAlignmentCenter;
	tempLabel.font = [UIFont boldSystemFontOfSize:17];
	tempLabel.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
	[tempView addSubview:tempLabel];

	return tempView;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
	static NSString *kCellId = @"UITableViewCell";
	UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:kCellId];
	if (cell == nil) {
		cell = [[UITableViewCell alloc] init];
	}

//    NSString *log = [NSString stringWithFormat:@"%@",[callLogs valueForKey:@"endpoint"]];
    NSString *bridgeTime = @"";
    if ([callLogs valueForKey:@"bridgetime"] != nil && ![[callLogs valueForKey:@"bridgetime"] isKindOfClass:[NSNull class]]) {
        bridgeTime = [callLogs valueForKey:@"bridgetime"];
    } else {
        NSLog(@"bridgeTime is null");
    }
    NSString *callog = [NSString stringWithFormat:@"%@ %@ secs",[callLogs valueForKey:@"date_from"],bridgeTime];
//	LinphoneCallLog *log = [[callLogs objectAtIndex:[indexPath row]] pointerValue];
//	int duration = linphone_call_log_get_duration(log);
//	time_t callTime = linphone_call_log_get_start_date(log);
    NSString *callType = [NSString stringWithFormat:@"%@",[callLogs valueForKey:@"call_type"]];
    NSString *bridgetime = [NSString stringWithFormat:@"%@",[callLogs valueForKey:@"bridgetime"]];
    NSString *endPoint = [NSString stringWithFormat:@"%@",[callLogs valueForKey:@"endpoint"]];
    NSString *dispcallerid = [NSString stringWithFormat:@"%@",[callLogs valueForKey:@"dispcallerid"]];
	cell.textLabel.textAlignment = NSTextAlignmentCenter;
    cell.textLabel.text = callog;
//	[cell.textLabel
//		setText:[NSString stringWithFormat:@"%@ - %@",
//										   [LinphoneUtils timeToString:callTime withFormat:LinphoneDateHistoryDetails],
//										   [LinphoneUtils durationToString:duration]]];
	//NSMutableDictionary *outgoing = [[callLogs objectAtIndex:[indexPath.row]] value];
    //NSString *call_type           = [outgoing objectForKey:@"call_type"];

//    if ([log  isEqual: @"inbound"]) {
//        if ([duration hasSuffix:@"00:00:00"]) {
//            cell.imageView.image = [UIImage imageNamed:@"call_missed.png"];
//        } else {
//            cell.imageView.image = [UIImage imageNamed:@"call_incoming.png"];
//        }
//	} else if ([log  isEqual: @"outbound"]) {
//        if ([duration hasSuffix:@"00:00:00"]) {
//            cell.imageView.image = [UIImage imageNamed:@"call_missed.png"];
//        } else {
//            cell.imageView.image = [UIImage imageNamed:@"call_outgoing.png"];
//        }
//	} else {
//        if ([duration hasSuffix:@"00:00:00"]) {
//            cell.imageView.image = [UIImage imageNamed:@"call_missed.png"];
//        } else {
//            cell.imageView.image = [UIImage imageNamed:@"call_incoming.png"];
//        }
////		cell.imageView.image = [UIImage imageNamed:@"call_missed.png"];
//	}
    
    NSInteger callTypee = [self getCallTypeWithType:callType caller:endPoint callee:dispcallerid];
   
    if([callType isEqualToString:@"outbound"]){
        cell.imageView.image = [UIImage imageNamed:@"call_outgoing.png"];
    }else if(callTypee == 1){
        if ([bridgetime hasSuffix:@"00:00:00"]) {
            cell.imageView.image = [UIImage imageNamed:@"call_missed.png"];
        } else {
            cell.imageView.image = [UIImage imageNamed:@"call_incoming.png"];
        }
    }else{
        cell.imageView.image = [UIImage imageNamed:@"call_outgoing.png"];
    }
    
	cell.contentView.userInteractionEnabled =  false;

	return cell;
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

- (void)loadTable {
}

@end
