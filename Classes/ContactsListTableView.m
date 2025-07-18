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

#import "linphoneapp-Swift.h"
#import "ContactsListTableView.h"
#import "UIContactCell.h"
#import "LinphoneManager.h"
#import "PhoneMainView.h"
#import "Utils.h"
#import "ApiManager.h"
#import "linphoneapp-Swift.h"

@implementation ContactsListTableView

#pragma mark - Lifecycle Functions

- (void)initContactsTableViewController {
	addressBookMap = [[OrderedDictionary alloc] init];
	[[NSNotificationCenter defaultCenter]
	 addObserver:self
	 selector:@selector(onAddressBookUpdate:)
	 name:CNContactStoreDidChangeNotification
	 object:nil];
	[[NSNotificationCenter defaultCenter]
	 addObserver:self
	 selector:@selector(onMagicSearchFinished:)
	 name:kLinphoneMagicSearchFinished
	 object:nil];
}

- (void)onAddressBookUpdate:(NSNotification *)k {
	if ((![MagicSearchSingleton.instance isSearchOngoing] && (PhoneMainView.instance.currentView == ContactsListView.compositeViewDescription)) || (IPAD && PhoneMainView.instance.currentView == ContactDetailsView.compositeViewDescription)) {
		[self loadData];
	}
}

- (void)onMagicSearchFinished:(NSNotification *)k {
	[self buildContactTable];
}

- (void)viewWillAppear:(BOOL)animated {
	[super viewWillAppear:animated];
	if (IPAD) {
		if (![self selectFirstRow]) {
			ContactDetailsView *view = VIEW(ContactDetailsView);
			[view setContact:nil];
		}
	}
	NSDictionary* userInfo;
	[NSNotificationCenter.defaultCenter addObserver:self
										   selector: @selector(receivePresenceNotification:)
											   name: @"LinphoneFriendPresenceUpdate"
											 object: userInfo];
//    [self sipContactsApi];
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
	[[NSNotificationCenter defaultCenter] removeObserver:self name:@"LinphoneFriendPresenceUpdate" object:nil];
    [AvatarBridge removeAllObserver];
}

-(void)viewDidDisappear:(BOOL)animated{
	[super viewDidDisappear:animated];
}

//-(void) sipContactsApi{
//    if (!linphone_core_is_network_reachable(LC)) {
//        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString(@"Please check your internet", nil) delegate:nil cancelButtonTitle:@"OK" otherButtonTitles: nil];
//        [alert show];
//        return;
//    }
//    self.emptyView.hidden = false;
//    [self.view endEditing:true];
//    NSArray *details = [[NSArray alloc] initWithObjects:@"dkjfg",@"lhdf", nil];
//    [[ApiManager sharedManager] sipContactsApi:details success:^(NSURLSessionTask *operation, id responseObject) {
//        NSMutableDictionary *json = [[NSMutableDictionary alloc]init];
//        json = [responseObject mutableCopy];
//        NSLog(@"%@",responseObject);
//        NSMutableDictionary *data = (NSMutableDictionary *)responseObject;
//        _contactListData = nil;
//        if([[data valueForKey:@"status_code"] isEqualToNumber:@200])
//        {
//            printf("success---------");
//            self.emptyView.hidden = true;
//            _contactListData = [json valueForKey:@"data"];
//            
//            HistoryListView *sip = VIEW(HistoryListView);
//            sip.sipContacts = _contactListData;
//          
//            
//            NSMutableArray *mutableContactListData = [NSMutableArray arrayWithArray:_contactListData];
//            
//            for (NSUInteger i = 0; i < [mutableContactListData count]; i++) {
//                NSMutableDictionary *mutableDict = [mutableContactListData[i] mutableCopy];
//                mutableContactListData[i] = mutableDict;
//            }
//
//            // Implement your custom sorting logic
//            NSUInteger count = [mutableContactListData count];
//            for (NSUInteger i = 0; i < count - 1; i++) {
//                for (NSUInteger j = 0; j < count - 1 - i; j++) {
//                    NSMutableDictionary *dict1 = mutableContactListData[j];
//                    NSMutableDictionary *dict2 = mutableContactListData[j + 1];
//
//                    if (customSort(dict1, dict2, NULL) == NSOrderedDescending) {
//                        // Swap the elements if they are in the wrong order
//                        [mutableContactListData exchangeObjectAtIndex:j withObjectAtIndex:j + 1];
//                    }
//                }
//            }
//            
//            _actualAPiData = mutableContactListData;//[json valueForKey:@"data"];//responseObject;
//
//            NSString *filter2 = [ContactSelection getNameOrEmailFilter];
//            NSMutableArray *searchData = [[NSMutableArray alloc] init];
//            NSInteger counting = 0;
//            if ([filter2 length]!=0)
//            {
//                for (NSDictionary *dic in _actualAPiData) {
//                    NSString *name = [NSString stringWithFormat:@"%@",[dic valueForKey:@"username"]];
//                    NSRange nrange=[name rangeOfString:filter2 options:NSCaseInsensitiveSearch];
//                    if (nrange.location!=NSNotFound) {
//                        [searchData addObject:[_actualAPiData objectAtIndex:counting]];
//                    }
//                    counting++;
//                }
//                _contactListData = searchData;
//            }
//            else
//            {
//                _contactListData = _actualAPiData;
//            }
//            
//            [self loadData];
//            [super loadData];
//        }
//        else
//        {
//            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString([data valueForKey:@"message"], nil) delegate:nil cancelButtonTitle:@"OK" otherButtonTitles: nil];
//            [alert show];
//            self.emptyView.hidden = false;
//            return;
//        }
//    } failure:^(NSURLSessionTask *operation, NSError *error) {
//        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)operation.response;
//        NSLog(@"status code: %li", (long)httpResponse.statusCode);
//        self.emptyView.hidden = false;
//    }];
//}



-(void) receivePresenceNotification:(NSNotification*)notification
{
	if ([notification.name isEqualToString:@"LinphoneFriendPresenceUpdate"])
	{
		NSDictionary* userInfo = notification.userInfo;
		NSString* friend = (NSString*)userInfo[@"friend"];
		
        NSArray<NSIndexPath *> *indexPathsVisible = self.tableView.indexPathsForVisibleRows;
		
		for (int i = 0; i < indexPathsVisible.count; i++)
		{
			NSMutableArray *subAr = [addressBookMap objectForKey:[addressBookMap keyAtIndex:indexPathsVisible[i].section]];
			Contact *contact = subAr[indexPathsVisible[i].row];

            if (contact.sipAddresses.count > 0){
                for (NSString *sip in contact.sipAddresses) {
                    NSString *uri = [@"sip:" stringByAppendingString:sip];

                    if([uri isEqual:friend]){
                        NSIndexPath* indexPath = indexPathsVisible[i];
                        NSArray* indexArray = [NSArray arrayWithObjects:indexPath, nil];
                        [self.tableView reloadRowsAtIndexPaths:indexArray withRowAnimation:UITableViewRowAnimationFade];
                    }
                }
            }else if (contact.phones.count > 0){
                for (NSString *phone in contact.phones) {
                    NSString *uri = phone;

                    if([uri isEqual:friend]){
                        NSIndexPath* indexPath = indexPathsVisible[i];
                        NSArray* indexArray = [NSArray arrayWithObjects:indexPath, nil];
                        [self.tableView reloadRowsAtIndexPaths:indexArray withRowAnimation:UITableViewRowAnimationFade];
                    }
                }
            }
		}
	}
}

- (id)init {
	self = [super init];
	if (self) {
		[self initContactsTableViewController];
	}
	_reloadMagicSearch = TRUE;
	return self;
}

- (id)initWithCoder:(NSCoder *)decoder {
	self = [super initWithCoder:decoder];
	if (self) {
		[self initContactsTableViewController];
	}
	return self;
}

- (void)dealloc {
	[[NSNotificationCenter defaultCenter] removeObserver:self];
	[self removeAllContacts];
}

- (void)removeAllContacts {
	for (NSInteger j = 0; j < [self.tableView numberOfSections]; ++j) {
		for (NSInteger i = 0; i < [self.tableView numberOfRowsInSection:j]; ++i) {
			[[self.tableView cellForRowAtIndexPath:[NSIndexPath indexPathForRow:i inSection:j]] setContact:nil];
		}
	}
}

#pragma mark -

static int ms_strcmpfuz(const char *fuzzy_word, const char *sentence) {
	if (!fuzzy_word || !sentence) {
		return fuzzy_word == sentence;
	}
	const char *c = fuzzy_word;
	const char *within_sentence = sentence;
	for (; c != NULL && *c != '\0' && within_sentence != NULL; ++c) {
		within_sentence = strchr(within_sentence, *c);
		// Could not find c character in sentence. Abort.
		if (within_sentence == NULL) {
			break;
		}
		// since strchr returns the index of the matched char, move forward
		within_sentence++;
	}

	// If the whole fuzzy was found, returns 0. Otherwise returns number of characters left.
	return (int)(within_sentence != NULL ? 0 : fuzzy_word + strlen(fuzzy_word) - c);
}

- (NSString *)displayNameForContact:(Contact *)person {
	NSString *name = person.displayName;
	if (name != nil && [name length] > 0 && ![name isEqualToString:NSLocalizedString(@"Unknown", nil)]) {
		
		// Sort contacts by first letter. We need to translate the name to ASCII first, because of UTF-8
		// issues. For instance expected order would be:  Alberta(A tilde) before ASylvano.
		NSData *name2ASCIIdata = [name dataUsingEncoding:NSASCIIStringEncoding allowLossyConversion:YES];
		NSString *name2ASCII = [[NSString alloc] initWithData:name2ASCIIdata encoding:NSASCIIStringEncoding];
		return name2ASCII;
	}
	return NSLocalizedString(@"Unknown", nil);
}

- (void)buildContactTable {
	@synchronized(addressBookMap) {
		//Set all contacts from ContactCell to nil
		for (NSInteger j = 0; j < [self.tableView numberOfSections]; ++j)
		{
			for (NSInteger i = 0; i < [self.tableView numberOfRowsInSection:j]; ++i)
			{
				[[self.tableView cellForRowAtIndexPath:[NSIndexPath indexPathForRow:i inSection:j]] setContact:nil];
			}
		}
		// Reset Address book
		[addressBookMap removeAllObjects];
		
		NSMutableArray *subAr = [NSMutableArray new];
		[addressBookMap insertObject:subAr forKey:@"" selector:@selector(caseInsensitiveCompare:)];
		//
		
		NSArray *searchResults = [MagicSearchSingleton.instance getLastSearchContacts];
		
		for (Contact *contact in searchResults) {
			NSMutableString *name = [[NSMutableString alloc] initWithString: [self displayNameForContact:contact]];
			if (name != nil) {
				NSString *firstChar = [[name substringToIndex:1] uppercaseString];
				// Put in correct subAr
				if ([firstChar characterAtIndex:0] < 'A' || [firstChar characterAtIndex:0] > 'Z') {
					firstChar = @"#";
				}
				NSMutableArray *subAr = [addressBookMap objectForKey:firstChar];
				if (subAr == nil) {
					subAr = [[NSMutableArray alloc] init];
					[addressBookMap insertObject:subAr forKey:firstChar selector:@selector(caseInsensitiveCompare:)];
				}
				NSUInteger idx = [subAr indexOfObject:contact inSortedRange:(NSRange){0, subAr.count} options:NSBinarySearchingInsertionIndex usingComparator:^NSComparisonResult( Contact *_Nonnull obj1, Contact *_Nonnull obj2) {
					return [[self displayNameForContact:obj1] compare:[self displayNameForContact:obj2] options:NSCaseInsensitiveSearch];
				}];
				if (![subAr containsObject:contact]) {
					[subAr insertObject:contact atIndex:idx];
				}
			}
		}
		[super loadData];
	}
	// since we refresh the tableview, we must perform this on main
	// thread
	dispatch_async(dispatch_get_main_queue(), ^(void) {
		if (IPAD) {
			if (!([self totalNumberOfItems] > 0)) {
				ContactDetailsView *view = VIEW(ContactDetailsView);
				[view setContact:nil];
			}
		}
	});
	_reloadMagicSearch = FALSE;
}

//dev changes
- (void)loadData {
	if (_reloadMagicSearch) {
		NSString *domain = @"";
		if ([ContactSelection getSipFilterEnabled]) {
			LinphoneAccount *defaultAccount = linphone_core_get_default_account(LC);
			if (defaultAccount) {
				domain = [NSString stringWithUTF8String:linphone_account_params_get_domain(linphone_account_get_params(defaultAccount))];
			}
		}
		int sourceFlags = LinphoneMagicSearchSourceFriends | LinphoneMagicSearchSourceLdapServers;
		[MagicSearchSingleton.instance searchForContactsWithDomain:domain sourceFlags:sourceFlags clearCache:[LinphoneManager.instance getContactsUpdated]];
		[LinphoneManager.instance setContactsUpdated:FALSE];
	} else {
		[self buildContactTable];
	}
}
//ends

- (void)loadDataWithFilter: (NSString *)filter {
	LOGI(@"Load search contact list");
//	_reloadMagicSearch = _reloadMagicSearch || [filter length]==0 || ![[MagicSearchSingleton.instance currentFilter] isEqualToString:filter];
//	[MagicSearchSingleton.instance setCurrentFilter:filter];
//	[self loadData];
    if (![ContactSelection getSipFilterEnabled]) {
    _reloadMagicSearch = _reloadMagicSearch || [filter length]==0 || ![[MagicSearchSingleton.instance currentFilter] isEqualToString:filter];
    [MagicSearchSingleton.instance setCurrentFilter:filter];
        [self loadData];
    }
    else
    {
        ContactsListView *view1 = VIEW(ContactsListView);
        [view1 sipContactsApi];
    }
    
}

#pragma mark - UITableViewDataSource Functions

- (NSArray *)sectionIndexTitlesForTableView:(UITableView *)tableView {
//	return [addressBookMap allKeys];//dev changes
    if ([ContactSelection getSipFilterEnabled])
    {
        return nil;
//        return [addressBookMap allKeys];
    }
    else
    {
        return [addressBookMap allKeys];
    }
    //ends
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    
//	return [addressBookMap count];//Dev changes
    if ([ContactSelection getSipFilterEnabled])
    {
        return 1;
    }
    else
    {
        return [addressBookMap count];
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    
//	return [(OrderedDictionary *)[addressBookMap objectForKey:[addressBookMap keyAtIndex:section]] count];//dev changes
    if ([ContactSelection getSipFilterEnabled])
    {
        return _contactListData.count;
    }
    else
    {
        return [(OrderedDictionary *)[addressBookMap objectForKey:[addressBookMap keyAtIndex:section]] count];
    }
    //ends
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
	NSString *kCellId = NSStringFromClass(UIContactCell.class);
	UIContactCell *cell = [tableView dequeueReusableCellWithIdentifier:kCellId];
	if (cell == nil) {
		cell = [[UIContactCell alloc] initWithIdentifier:kCellId];
	}
    //dev adds
    if ([ContactSelection getSipFilterEnabled])
    {
        NSString *name = [[_contactListData objectAtIndex:[indexPath row]] valueForKey:@"username"];
        NSString *firstChar = @"";
        cell.nameLabel.text = name;
        cell.contentView.userInteractionEnabled = false;
        if ([name characterAtIndex:0] < 'A' || [name characterAtIndex:0] > 'Z') {
            firstChar = @"#";
        }
        else{
            if ([name substringToIndex:1].length > 0)
            {
                firstChar = [name substringToIndex:1];
            }
            else{
                firstChar = @"#";
            }
        }
//        cell.nameLabel.text = firstChar;
    }else{
        NSMutableArray *subAr = [addressBookMap objectForKey:[addressBookMap keyAtIndex:[indexPath section]]];
        Contact *contact = subAr[indexPath.row];

        // Cached avatar
      //  UIImage *image = [FastAddressBook imageForContact:contact];
        //Dev changes
    //    [cell.avatarImage setImage:image];
        cell.avatarImage.image = [UIImage imageNamed:@"avatar.png"];
        //
        [cell setContact:contact];
        [super accessoryForCell:cell atPath:indexPath];
        cell.contentView.userInteractionEnabled = false;
    }
    //ends
	return cell;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
	CGRect frame = CGRectMake(0, 0, tableView.frame.size.width, tableView.sectionHeaderHeight);
	UIView *tempView = [[UIView alloc] initWithFrame:frame];
	if (@available(iOS 13, *)) {
		tempView.backgroundColor = [UIColor systemBackgroundColor];
	} else {
		tempView.backgroundColor = [UIColor whiteColor];
	}

	UILabel *tempLabel = [[UILabel alloc] initWithFrame:frame];
	tempLabel.backgroundColor = [UIColor clearColor];
    tempLabel.textColor = [UIColor colorWithPatternImage:[UIImage imageNamed:@"color_A.png"]];
    //dev changes
    if ([ContactSelection getSipFilterEnabled])
    {
    }
    else{
    tempLabel.text = [addressBookMap keyAtIndex:section];
    }
//	tempLabel.text = [addressBookMap keyAtIndex:section];
    //ends
	tempLabel.textAlignment = NSTextAlignmentCenter;
	tempLabel.font = [UIFont boldSystemFontOfSize:17];
	tempLabel.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
	[tempView addSubview:tempLabel];

	return tempView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
	[super tableView:tableView didSelectRowAtIndexPath:indexPath];
    //dev changes
    if (!([ContactSelection getSipFilterEnabled])){
        if (![self isEditing]) {
            NSMutableArray *subAr = [addressBookMap objectForKey:[addressBookMap keyAtIndex:[indexPath section]]];
            Contact *contact = subAr[indexPath.row];
            NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
            [defaults setBool:false forKey:@"addToContact"];
            [defaults setBool:true forKey:@"contacts"];
            [defaults synchronize];
            // Go to Contact details view
            ContactDetailsView *view = VIEW(ContactDetailsView);
            [view setShowAPIData:FALSE];//dev adds
            view.editButton.hidden = true;
            [PhoneMainView.instance changeCurrentView:view.compositeViewDescription];
            if (([ContactSelection getSelectionMode] != ContactSelectionModeEdit) || !([ContactSelection getAddAddress])) {
                [view setContact:contact];
            } else {
                if (IPAD) {
                    [view resetContact];
                    view.isAdding = FALSE;
                }
                [view editContact:contact address:[ContactSelection getAddAddress]];
            }
        }
    }
    else
    {
        if (![self isEditing]) {
            NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
            [defaults setBool:false forKey:@"addToContact"];
            [defaults setBool:false forKey:@"contacts"];
            [defaults synchronize];
            // Go to Contact details view
            ContactDetailsView *view = VIEW(ContactDetailsView);
            view.nameInAPI = nil;
            [view setShowAPIData:true];
            view.isAdding = FALSE;\
            view.editButton.hidden = true;
            
            NSString *extension = [[_contactListData objectAtIndex:[indexPath row]] valueForKey:@"extension"];
            NSString *mobile = [[_contactListData objectAtIndex:[indexPath row]] valueForKey:@"mobile"];
            
            if (mobile != nil && ![mobile isKindOfClass:[NSNull class]]) {
                // It's not null, safe to use bridgeTime
                NSLog(@"bridgeTime = %@", mobile);
            } else {
                // It's null
                mobile = @"";
                NSLog(@"bridgeTime is null");
            }
            
            NSString *email = [[_contactListData objectAtIndex:[indexPath row]] valueForKey:@"email"];
            view.extensionNoInApi = [[_contactListData objectAtIndex:[indexPath row]] valueForKey:@"extension"];
            view.mobileNoInApi = [[_contactListData objectAtIndex:[indexPath row]] valueForKey:@"username"];
            view.emailInApi = [[_contactListData objectAtIndex:[indexPath row]] valueForKey:@"email"];
//            view.nameInAPI = [[_contactListData objectAtIndex:[indexPath row]] valueForKey:@"username"];
            
            if (![mobile isKindOfClass:[NSNull class]] && [extension length] != 0 ) {
//                [view.nameInAPI addObject:extension];
                view.nameInAPI = [NSMutableArray arrayWithObjects:extension,nil];
//                view.nameInAPI = [view.nameInAPI arrayByAddingObject:extension];
            }
            if (![mobile isKindOfClass:[NSNull class]] && [mobile length] != 0 ) {
                [view.nameInAPI addObject:mobile];
//                view.nameInAPI = [view.nameInAPI arrayByAddingObject:mobile];
            }
            if (![email isKindOfClass:[NSNull class]] && [email length] != 0) {
                [view.nameInAPI addObject:email];
//                view.nameInAPI = [view.nameInAPI arrayByAddingObject:email];
            }
            view.showAPIData = true;
            
            [PhoneMainView.instance changeCurrentView:view.compositeViewDescription];
        }
    }//ends
}

- (void)tableView:(UITableView *)tableView
	commitEditingStyle:(UITableViewCellEditingStyle)editingStyle
	 forRowAtIndexPath:(NSIndexPath *)indexPath {
	if (editingStyle == UITableViewCellEditingStyleDelete) {
		[NSNotificationCenter.defaultCenter removeObserver:self];
		
		NSString *msg = NSLocalizedString(@"Do you want to delete selected contact?\nIt will also be deleted from your phone's address book.", nil);
		[UIConfirmationDialog ShowWithMessage:msg
					cancelMessage:nil
					confirmMessage:nil
					onCancelClick:nil
					onConfirmationClick:^() {
						[tableView beginUpdates];

						NSString *firstChar = [addressBookMap keyAtIndex:[indexPath section]];
						NSMutableArray *subAr = [addressBookMap objectForKey:firstChar];
						Contact *contact = subAr[indexPath.row];
						[subAr removeObjectAtIndex:indexPath.row];
						if (subAr.count == 0) {
							[addressBookMap removeObjectForKey:firstChar];
							[tableView deleteSections:[NSIndexSet indexSetWithIndex:indexPath.section]
							withRowAnimation:UITableViewRowAnimationFade];
						}
						UIContactCell* cell = [self.tableView cellForRowAtIndexPath:indexPath];
						[cell setContact:NULL];
						[[LinphoneManager.instance fastAddressBook] deleteContact:contact];
						[tableView deleteRowsAtIndexPaths:[NSArray arrayWithObject:indexPath] withRowAnimation:UITableViewRowAnimationFade];
						[tableView endUpdates];

						[NSNotificationCenter.defaultCenter	addObserver:self selector:@selector(onAddressBookUpdate:)
											name:kLinphoneAddressBookUpdate
											object:nil];
						[self loadData];
					}];
	}
}

- (void)removeSelectionUsing:(void (^)(NSIndexPath *))remover {
	[super removeSelectionUsing:^(NSIndexPath *indexPath) {
	  [NSNotificationCenter.defaultCenter removeObserver:self];

	  NSString *firstChar = [addressBookMap keyAtIndex:[indexPath section]];
	  NSMutableArray *subAr = [addressBookMap objectForKey:firstChar];
	  Contact *contact = subAr[indexPath.row];
	  [subAr removeObjectAtIndex:indexPath.row];
	  if (subAr.count == 0) {
		  [addressBookMap removeObjectForKey:firstChar];
	  }
	  UIContactCell* cell = [self.tableView cellForRowAtIndexPath:indexPath];
	  [cell setContact:NULL];
	  [[LinphoneManager.instance fastAddressBook] deleteContact:contact];

	  [NSNotificationCenter.defaultCenter addObserver:self
                 selector:@selector(onAddressBookUpdate:)
                     name:kLinphoneAddressBookUpdate
                   object:nil];
	}];
}

@end
