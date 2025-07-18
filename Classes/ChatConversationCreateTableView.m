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
#import "ChatConversationCreateTableView.h"
#import "UIChatCreateCell.h"
#import "LinphoneManager.h"
#import "PhoneMainView.h"
#import "UIChatCreateCollectionViewCell.h"
#import "ApiManager.h"

@interface ChatConversationCreateTableView ()

@property(nonatomic, strong) NSMutableArray *addresses;
@property(nonatomic, strong) NSMutableArray *phoneOrAddr;
@property(nonatomic, strong) NSMutableArray *addressesCached;
@property(readonly, nonatomic) NSMutableDictionary *ldapAndProvisioningContactAddressBookMap;

@end

@implementation ChatConversationCreateTableView

- (void)viewWillAppear:(BOOL)animated {
	if (!_ldapAndProvisioningContactAddressBookMap) {
		_ldapAndProvisioningContactAddressBookMap = [NSMutableDictionary dictionary];
	}
	[super viewWillAppear:animated];

	int y = _contactsGroup.count > 0
		? _collectionView.frame.origin.y + _collectionView.frame.size.height
		: _searchBar.frame.origin.y + _searchBar.frame.size.height;
	[UIView animateWithDuration:0
						  delay:0
						options:UIViewAnimationOptionCurveEaseOut
					 animations:^{
						 [self.tableView setFrame:CGRectMake(self.tableView.frame.origin.x,
															 y,
															 self.tableView.frame.size.width,
															 _waitView.frame.size.height - _waitView.frame.origin.y - y)];
						 }
					 completion:nil];

	_addresses = [[NSMutableArray alloc] initWithCapacity:LinphoneManager.instance.fastAddressBook.addressBookMap.allKeys.count];
	_phoneOrAddr = [[NSMutableArray alloc] initWithCapacity:LinphoneManager.instance.fastAddressBook.addressBookMap.allKeys.count];
	_addressesCached = [[NSMutableArray alloc] initWithCapacity:LinphoneManager.instance.fastAddressBook.addressBookMap.allKeys.count];
	
	[[NSNotificationCenter defaultCenter]
	 addObserver:self
	 selector:@selector(onChatMagicSearchStarted:)
	 name:kLinphoneMagicSearchStarted
	 object:nil];
	[[NSNotificationCenter defaultCenter]
	 addObserver:self
	 selector:@selector(onChatMagicSearchFinished:)
	 name:kLinphoneMagicSearchFinished
	 object:nil];
	
	if(_notFirstTime) {
		for(NSString *addr in _contactsGroup) {
			[_collectionView registerClass:UIChatCreateCollectionViewCell.class forCellWithReuseIdentifier:addr];
		}
		[self searchBar:_searchBar textDidChange:_searchBar.text];
		return;
	}
	_contactsGroup = [[NSMutableArray alloc] init];
	[_searchBar setText:@""];
	[self searchBar:_searchBar textDidChange:_searchBar.text];
	self.tableView.accessibilityIdentifier = @"Suggested addresses";
	
	NSDictionary* userInfo;
	[NSNotificationCenter.defaultCenter addObserver:self
										   selector: @selector(receivePresenceNotification:)
											   name: @"LinphoneFriendPresenceUpdate"
											 object: userInfo];
    
//    [self sipContactsApi];//dev adds
   
}

-(void) receivePresenceNotification:(NSNotification*)notification
{
	if ([notification.name isEqualToString:@"LinphoneFriendPresenceUpdate"])
	{
		NSDictionary* userInfo = notification.userInfo;
		NSString* friend = (NSString*)userInfo[@"friend"];
		
		for (int i = 0; i < _addresses.count; i++)
		{
			
			NSString *key = [_addresses objectAtIndex:i];
			Contact *contact = [LinphoneManager.instance.fastAddressBook.addressBookMap objectForKey:[FastAddressBook normalizeSipURI:key use_prefix:[CallManager.instance applyInternationalPrefix]]];
			if (!contact) {
				contact = [_ldapAndProvisioningContactAddressBookMap objectForKey:key];
			}
			
			if (contact.friend != nil && linphone_friend_get_address(contact.friend) != nil) {
				char *curi = linphone_address_as_string_uri_only(linphone_friend_get_address(contact.friend));
				NSString *uri = [NSString stringWithUTF8String:curi];

				if([uri isEqual:friend]){
					NSIndexPath* indexPath = [NSIndexPath indexPathForRow:i inSection:0];
					NSArray* indexArray = [NSArray arrayWithObjects:indexPath, nil];
					[self.tableView reloadRowsAtIndexPaths:indexArray withRowAnimation:UITableViewRowAnimationFade];
				}
			}
		}
	}
}

- (void) viewWillDisappear:(BOOL)animated {
	[[NSNotificationCenter defaultCenter] removeObserver:self];
	[[NSNotificationCenter defaultCenter] removeObserver:self name:@"LinphoneFriendPresenceUpdate" object:nil];
    [AvatarBridge removeAllObserver];
	_notFirstTime = FALSE;
}

- (void)onChatMagicSearchStarted:(NSNotification *)k {
	_loadingView.hidden = FALSE;
}
- (void)onChatMagicSearchFinished:(NSNotification *)k {
	[self buildChatContactTable];
	_loadingView.hidden = TRUE;
}

-(BOOL) isSecureChatable:(const LinphoneFriend*)friend {
	if (!friend)
		return false;
	const LinphonePresenceModel *model = linphone_friend_get_presence_model(friend);
	return model && linphone_presence_model_has_capability(model, LinphoneFriendCapabilityLimeX3dh);
}

- (void) buildChatContactTable {
	
	bctbx_list_t *result_list = [MagicSearchSingleton.instance getLastSearchResults];
	bctbx_list_t *it;
	LinphoneAccount *account = linphone_core_get_default_account(LC);
	
	for (it = result_list; it != NULL; it = it->next) {
		LinphoneSearchResult *result = it->data;
		const LinphoneAddress *addr = linphone_search_result_get_address(result);
		const LinphoneFriend* friend = linphone_search_result_get_friend(result);
		const char *phoneNumber = linphone_search_result_get_phone_number(result);
		
		if (([LinphoneManager.instance lpConfigBoolForKey:@"force_lime_chat_rooms"] && ![self isSecureChatable:friend]) || [LinphoneManager.instance lpConfigBoolForKey:@"disable_chat_feature"]) {
			continue;
		}
		
		Contact *contact = nil;
		char *uri = nil;
		NSString *address = nil;
		
		if (addr) {
			uri = linphone_address_as_string_uri_only(addr);
			address = [NSString stringWithUTF8String:uri];
			contact = [LinphoneManager.instance.fastAddressBook.addressBookMap objectForKey:[FastAddressBook normalizeSipURI:address use_prefix:[CallManager.instance applyInternationalPrefix]]];
			
			if (!contact && friend) {
				contact = [[Contact alloc] initWithFriend:friend];
				[contact setCreatedFromLdapOrProvisioning:TRUE];
				[_ldapAndProvisioningContactAddressBookMap setObject:contact forKey:address];
			}
		} else if (friend){
			if (!phoneNumber) {
				continue;
			}
			
			if (account) {
				char *normalizedPhoneNumber = linphone_account_normalize_phone_number(account, phoneNumber);
				if (!normalizedPhoneNumber) {
					// get invalid phone number, continue
					continue;
				}
				addr = linphone_account_normalize_sip_uri(account, normalizedPhoneNumber);
				bctbx_free(normalizedPhoneNumber);
				uri = linphone_address_as_string_uri_only(addr);
				address = [NSString stringWithUTF8String:uri];
				
				contact = [[Contact alloc] initWithFriend:friend];
				[contact setCreatedFromLdapOrProvisioning:TRUE];
				[_ldapAndProvisioningContactAddressBookMap setObject:contact forKey:address];
				linphone_address_unref(addr);
			}
		}
		if (uri) ms_free(uri);
		
		if (!addr) {
			continue;
		}
		[_addresses addObject:address];
		[_phoneOrAddr addObject:phoneNumber ? [NSString stringWithUTF8String:phoneNumber] : address];
		[_addressesCached addObject:[NSString stringWithFormat:@"%d",linphone_search_result_get_capabilities(result)]];
		
	}
	bctbx_list_free(result_list);
	[self.tableView reloadData];
	_reloadMagicSearch = FALSE;
}


- (void) loadData {
	[self reloadDataWithFilter:_searchBar.text];
}

- (void)reloadDataWithFilter:(NSString *)filter {
    [_addresses removeAllObjects];
    [_phoneOrAddr removeAllObjects];
    [_addressesCached removeAllObjects];
    [_ldapAndProvisioningContactAddressBookMap removeAllObjects];
//    [self.tableView reloadData];
    
    _reloadMagicSearch = _reloadMagicSearch || [filter length]==0 || ![[MagicSearchSingleton.instance currentFilter] isEqualToString:filter];
    [MagicSearchSingleton.instance setCurrentFilter:filter];

//    if (_reloadMagicSearch) {
//        [MagicSearchSingleton.instance searchForContactsWithDomain:_allFilter ?  @"" : @"*" sourceFlags:LinphoneMagicSearchSourceAll clearCache:FALSE];
//    } else {
//        [self sipContactsApi];//[self buildChatContactTable];//dev changes
//    }
    ChatConversationCreateView *view = VIEW(ChatConversationCreateView);
    [view sipContactsApi];
}


//-(void) sipContactsApi{
//    if (!linphone_core_is_network_reachable(LC)) {
//        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString(@"Please check your internet", nil) delegate:nil cancelButtonTitle:@"OK" otherButtonTitles: nil];
//        [alert show];
//        return;
//    }
//    [self.view endEditing:true];
//    
//    ChatConversationCreateView *view1 = VIEW(ChatConversationCreateView);
//    self.loadingView.hidden = false;
//    view1.noContactLbl.hidden = true;
//    NSArray *details = [[NSArray alloc] initWithObjects:@"dkjfg",@"lhdf", nil];
//    [[ApiManager sharedManager] sipContactsApi:details success:^(NSURLSessionTask *operation, id responseObject) {
//        NSMutableDictionary *json = [[NSMutableDictionary alloc]init];
//        json = [responseObject mutableCopy];
//        NSLog(@"%@",responseObject);
//        NSMutableDictionary *data = (NSMutableDictionary *)responseObject;
//        _contactListData = nil;
//        if([[data valueForKey:@"status_code"] isEqualToNumber:@200])
//        {
//            
//            view1.noContactLbl.hidden = true;
//            self.loadingView.hidden = true;
//            _contactListData = [json valueForKey:@"data"];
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
//                    if (customSort1(dict1, dict2, NULL) == NSOrderedDescending) {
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
//            [self.tableView reloadData];
//        }
//        else
//        {
//            self.loadingView.hidden = true;
//            view1.noContactLbl.hidden = false;
//            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString([data valueForKey:@"message"], nil) delegate:nil cancelButtonTitle:@"OK" otherButtonTitles: nil];
//            [alert show];
//            return;
//        }
//    } failure:^(NSURLSessionTask *operation, NSError *error) {
//        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)operation.response;
//        NSLog(@"status code: %li", (long)httpResponse.statusCode);
//        self.loadingView.hidden = true;
//        view1.noContactLbl.hidden = false;
//    }];
//}
//
////dev adds
//NSComparisonResult customSort1(NSDictionary *dict1, NSDictionary *dict2, void *context) {
//    NSString *username1 = dict1[@"username"];
//    NSString *username2 = dict2[@"username"];
//
//    return [username1 compare:username2 options:NSCaseInsensitiveSearch];
//}
////ends

#pragma mark - TableView methods

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
	return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return _contactListData.count;//dev changes
//	return _addresses.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(nonnull NSIndexPath *)indexPath {
	return 60.0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
	NSString *kCellId = NSStringFromClass(UIChatCreateCell.class);
	UIChatCreateCell *cell = [tableView dequeueReusableCellWithIdentifier:kCellId];
	if (cell == nil)
		cell = [[UIChatCreateCell alloc] initWithIdentifier:kCellId];

    NSString *key = [[_contactListData objectAtIndex:[indexPath row]] valueForKey:@"username"];//[_addresses objectAtIndex:indexPath.row];
//	NSString *phoneOrAddr = [_phoneOrAddr objectAtIndex:indexPath.row];
//	Contact *contact = [LinphoneManager.instance.fastAddressBook.addressBookMap objectForKey:[FastAddressBook normalizeSipURI:key use_prefix:[CallManager.instance applyInternationalPrefix]]];
//	if (!contact) {
//		contact = [_ldapAndProvisioningContactAddressBookMap objectForKey:key];
//	}
	
//	const LinphonePresenceModel *model = contact.friend ? linphone_friend_get_presence_model(contact.friend) : NULL;
//	Boolean linphoneContact = [FastAddressBook contactHasValidSipDomain:contact]
//		|| (model && linphone_presence_model_get_basic_status(model) == LinphonePresenceBasicStatusOpen);
	LinphoneAddress *addr = [LinphoneUtils normalizeSipOrPhoneAddress:key];
	if (!addr)
		return cell;
	
//	cell.linphoneImage.hidden = [LinphoneManager.instance lpConfigBoolForKey:@"hide_linphone_contacts" inSection:@"app"] || !linphoneContact;
//	cell.securityImage.hidden = !(model && linphone_presence_model_has_capability(model, LinphoneFriendCapabilityLimeX3dh));
//	int capabilities = [[_addressesCached objectAtIndex:indexPath.row] intValue];
//	BOOL greyCellForEncryptedChat = _isEncrypted ? capabilities > 1 : TRUE;
//	BOOL greyCellForGroupChat = _isGroupChat ? capabilities > 0 : TRUE;
//	cell.userInteractionEnabled =  cell.greyView.hidden = greyCellForEncryptedChat && greyCellForGroupChat;
    cell.displayNameLabel.text = [[_contactListData objectAtIndex:[indexPath row]] valueForKey:@"username"];//[contact createdFromLdapOrProvisioning] ? [contact displayName] : [FastAddressBook displayNameForAddress:addr];
	char *str = linphone_address_as_string(addr);
    cell.addressLabel.text =  [[_contactListData objectAtIndex:[indexPath row]] valueForKey:@"extension"]; //linphoneContact ? [NSString stringWithUTF8String:str] : phoneOrAddr;
	ms_free(str);
//	cell.selectedImage.hidden = ![_contactsGroup containsObject:cell.addressLabel.text];
//	[cell.avatarImage setImage:[FastAddressBook imageForAddress:addr]];//Dev changes
    cell.avatarImage.image = [UIImage imageNamed:@"avatar.png"];
	cell.contentView.userInteractionEnabled = false;
	cell.contentView.backgroundColor  = UIColor.clearColor;
	cell.backgroundColor = UIColor.clearColor;
	return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
	UIChatCreateCell *cell = [tableView cellForRowAtIndexPath:indexPath];
	if (!cell.userInteractionEnabled)
		return;
	
	LinphoneAccount *defaultAccount = linphone_core_get_default_account(LC);
	if (!(defaultAccount && linphone_account_params_get_conference_factory_uri(linphone_account_get_params(defaultAccount))) || !_isGroupChat) {
//        NSString *formattedString = [NSString stringWithFormat:@"sip:%@@vpbxucbsnl.roam1.com",cell.addressLabel.text];//dev adds
        NSString *formattedString = [NSString stringWithFormat:@"sip:%@@voip.connectview.in",cell.addressLabel.text];//dev adds
        LinphoneAddress *addr = linphone_address_new(formattedString.UTF8String);//(cell.addressLabel.text.UTF8String);
		[PhoneMainView.instance getOrCreateOneToOneChatRoom:addr waitView:_waitView isEncrypted:_isEncrypted];
		if (!addr) {
			LOGE(@"Chat room could not be created on server, because null address.");
			[ChatConversationInfoView displayCreationError];
		} else {
			linphone_address_unref(addr);
		}
		return;
	}

	[tableView deselectRowAtIndexPath:indexPath animated:YES];
	NSInteger index = 0;
	if(cell.selectedImage.hidden) {
		if(![_contactsGroup containsObject:cell.addressLabel.text]) {
			[_contactsGroup addObject:cell.addressLabel.text];
			[_collectionView registerClass:UIChatCreateCollectionViewCell.class forCellWithReuseIdentifier:cell.addressLabel.text];
		}
	} else if([_contactsGroup containsObject:cell.addressLabel.text]) {
		index = (NSInteger)[_contactsGroup indexOfObject:cell.addressLabel.text];
		[_contactsGroup removeObject:cell.addressLabel.text];
		if(index == _contactsGroup.count)
			index = index-1;
	}
	cell.selectedImage.hidden = !cell.selectedImage.hidden;
	_controllerNextButton.enabled = (_contactsGroup.count > 0) || _isForEditing;
	if (_contactsGroup.count > 1 || (_contactsGroup.count == 1 && cell.selectedImage.hidden)) {
		[UIView animateWithDuration:0.2
							  delay:0
							options:UIViewAnimationOptionCurveEaseOut
						 animations:^{
							 [tableView setFrame:CGRectMake(tableView.frame.origin.x,
															_collectionView.frame.origin.y + _collectionView.frame.size.height,
															tableView.frame.size.width,
															tableView.frame.size.height)];

						 }
						 completion:nil];
	} else if (_contactsGroup.count == 1 && !cell.selectedImage.hidden) {
		[UIView animateWithDuration:0.2
							  delay:0
							options:UIViewAnimationOptionCurveEaseOut
						 animations:^{
							 [tableView setFrame:CGRectMake(tableView.frame.origin.x,
															_collectionView.frame.origin.y + _collectionView.frame.size.height,
															tableView.frame.size.width,
															tableView.frame.size.height - _collectionView.frame.size.height)];

						 }
						 completion:nil];
	} else {
		[UIView animateWithDuration:0.2
							  delay:0
							options:UIViewAnimationOptionCurveEaseOut
						 animations:^{
							 [tableView setFrame:CGRectMake(tableView.frame.origin.x,
															_searchBar.frame.origin.y + _searchBar.frame.size.height,
															tableView.frame.size.width,
															tableView.frame.size.height + _collectionView.frame.size.height)];
						 }
						 completion:nil];
	}
	[_collectionView reloadData];
	if (!cell.selectedImage.hidden) {
		index = _contactsGroup.count - 1;
	}

	dispatch_async(dispatch_get_main_queue(), ^{
		if(index > 0) {
			NSIndexPath *path = [NSIndexPath indexPathForItem:index inSection:0];
			[_collectionView scrollToItemAtIndexPath:path
									atScrollPosition:(UICollectionViewScrollPositionCenteredHorizontally | UICollectionViewScrollPositionCenteredVertically)
											animated:YES];
		}
	});
}

#pragma mark - Searchbar delegates

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
    searchBar.showsCancelButton = (searchText.length > 0);
    [ContactSelection setNameOrEmailFilter:searchText];
    [self reloadDataWithFilter:searchText];
    if ([searchText isEqualToString:@""]) {
        [_searchBar resignFirstResponder];
    }

}
- (BOOL)searchBar:(UISearchBar *)searchBar shouldChangeTextInRange:(NSRange)range replacementText:(nonnull NSString *)text {
	return TRUE;
}

- (void)searchBarTextDidEndEditing:(UISearchBar *)searchBar {
	[searchBar setShowsCancelButton:FALSE animated:TRUE];
}

- (void)searchBarTextDidBeginEditing:(UISearchBar *)searchBar {
	[searchBar setShowsCancelButton:(searchBar.text.length > 0) animated:TRUE];
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
	[searchBar resignFirstResponder];
}

- (void)searchBarCancelButtonClicked:(UISearchBar *)searchBar {
	[searchBar resignFirstResponder];
}

@end
