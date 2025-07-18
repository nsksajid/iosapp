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

#import "ChatConversationCreateView.h"
#import "PhoneMainView.h"
#import "UIChatCreateCollectionViewCell.h"
#import "linphoneapp-Swift.h"
#import "ApiManager.h"
@implementation ChatConversationCreateView

#pragma mark - UICompositeViewDelegate Functions

static UICompositeViewDescription *compositeDescription = nil;

+ (UICompositeViewDescription *)compositeViewDescription {
	if (compositeDescription == nil) {
		compositeDescription = [[UICompositeViewDescription alloc] init:self.class
															  statusBar:StatusBarView.class
																 tabBar:TabBarView.class
															   sideMenu:SideMenuView.class
															 fullscreen:false
														 isLeftFragment:NO
														   fragmentWith:ChatsListView.class];
	}
	return compositeDescription;
}

- (UICompositeViewDescription *)compositeViewDescription {
	return self.class.compositeViewDescription;
}

-(void) unfragmentCompositeDescription {
	if (!IPAD)
		return;
	compositeDescription.isLeftFragment = true;
	compositeDescription.otherFragment = nil;
}

-(void) fragmentCompositeDescription {
	if (!IPAD)
		return;
	compositeDescription.otherFragment = IPAD ? NSStringFromClass(ChatsListView.class) : nil;
	compositeDescription.isLeftFragment = false;
}


- (void)viewDidLoad {
	[super viewDidLoad];
	UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]
								   initWithTarget:self
								   action:@selector(dismissKeyboards)];
	tap.delegate = self;
	[self.view addGestureRecognizer:tap];
	UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
	layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
	layout.estimatedItemSize =  UICollectionViewFlowLayoutAutomaticSize;
	_collectionController.collectionView = _collectionView;
	_collectionController = (ChatConversationCreateCollectionViewController *)[[UICollectionViewController alloc] initWithCollectionViewLayout:layout];
	_collectionView.dataSource = self;
	[_collectionView setCollectionViewLayout:layout];
	_tableController.collectionView = _collectionView;
	_tableController.controllerNextButton = _nextButton;
	_isForEditing = FALSE;
	_voipTitle.text = VoipTexts.call_action_participants_list;
    
	//_topBar.backgroundColor = [VoipTheme.voipToolbarBackgroundColor get];//developer changes
//    _topBarView.backgroundColor = LINPHONE_MAIN_COLOR;
    self.noContactLbl.hidden = true;
}

- (void)viewWillAppear:(BOOL)animated {
	[super viewWillAppear:animated];
    [self viewUpdateEvent:nil];
    
    if (IPAD)
        [NSNotificationCenter.defaultCenter addObserver:self
                                               selector:@selector(viewUpdateEvent:)
                                                   name:kLinphoneChatCreateViewChange
                                                 object:nil];
	[NSNotificationCenter.defaultCenter addObserver:self
																				 selector:@selector(displayModeChanged)
																						 name:kDisplayModeChanged
																					 object:nil];
	LinphoneAccount *defaultAccount = linphone_core_get_default_account(LC);
	_chiffreOptionView.hidden = !(defaultAccount && linphone_account_params_get_conference_factory_uri(linphone_account_get_params(defaultAccount)));
	if ([LinphoneManager.instance lpConfigBoolForKey:@"hide_linphone_contacts" inSection:@"app"]) {
		self.linphoneButton.hidden = TRUE;
		self.selectedButtonImage.hidden = TRUE;
		CGRect frame = _allButton.frame;
		frame.origin.x = _linphoneButton.frame.origin.x;
		_allButton.frame = frame;

	}
	
	if ([LinphoneManager.instance lpConfigBoolForKey:@"force_lime_chat_rooms"] || [LinphoneManager.instance lpConfigBoolForKey:@"disable_chat_feature"]) {
		_chiffreOptionView.hidden = true;
		_isEncrypted = true;
		_tableController.isEncrypted = true;
		_allButton.hidden = true;
		_linphoneButton.hidden = true;
		_selectedButtonImage.hidden = true;
	}
	
	if (_isForVoipConference) {
		_switchView.hidden = true;
		_chiffreOptionView.hidden = true;
		_voipTitle.hidden = false;
		if (_isForOngoingVoipConference) {
			[_nextButton setImage:[UIImage imageNamed:@"valid_default"] forState:UIControlStateNormal];
		} else {
			[_nextButton setImage:[UIImage imageNamed:@"next_default"] forState:UIControlStateNormal];
		}
	} else {
		_voipTitle.hidden = true;
		[_nextButton setImage:[UIImage imageNamed:@"next_default"] forState:UIControlStateNormal];
	}
	[self displayModeChanged];
    self.noContactLbl.hidden = true;
    
    AssistantView *view1 = VIEW(AssistantView);
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
   
    if([defaults valueForKey:@"loginsucess"]){
        NSDictionary *jsonObject = @{
            @"user_type": @"extension",
            @"username": [defaults valueForKey:@"username"],
            @"password": [defaults valueForKey:@"password"]
        };
        
        NSDictionary *details = jsonObject;
        [view1 loginApiSecond:details fromContact:@"chat"];
    }
    
}

- (void)displayModeChanged{
	[self.tableController.tableView reloadData];
	if (_isForVoipConference) {
		self.view.backgroundColor = [VoipTheme.voipBackgroundBWColor get];
		_tableController.tableView.backgroundColor = [VoipTheme.voipBackgroundBWColor get];
		_tableController.searchBar.backgroundColor = [VoipTheme.voipBackgroundBWColor get];
		_tableController.collectionView.backgroundColor = [VoipTheme.voipBackgroundBWColor get];
	} else {
		self.view.backgroundColor = [VoipTheme.backgroundWhiteBlack get];
		_tableController.tableView.backgroundColor = [VoipTheme.backgroundWhiteBlack get];
		_tableController.searchBar.backgroundColor = [VoipTheme.backgroundWhiteBlack get];
		_tableController.collectionView.backgroundColor = [VoipTheme.backgroundWhiteBlack get];
	}
}

- (void)viewUpdateEvent:(NSNotification *)notif {
    CGRect frame = _chiffreOptionView.frame;
    if (_isGroupChat) {
        _nextButton.hidden = FALSE;
        _switchView.hidden = TRUE;
        frame.origin.x = (self.view.frame.size.width -  _chiffreOptionView.frame.size.width)/2;
    } else {
        _nextButton.hidden = TRUE;
        _switchView.hidden = FALSE;
        frame.origin.x = self.view.frame.size.width * 0.192;
    }
    _chiffreOptionView.frame = frame;
	_isEncrypted = [LinphoneManager.instance lpConfigBoolForKey:@"force_lime_chat_rooms"] || [LinphoneManager.instance lpConfigBoolForKey:@"disable_chat_feature"]; // false by default
    CGRect buttonFrame = _chiffreButton.frame;

	if (!_isEncrypted) {
		buttonFrame.origin.x = 2;
		[_chiffreImage setImage:[UIImage imageNamed:@"security_toogle_background_grey.png"]];
		_chiffreButton.frame = buttonFrame;
	}

	_waitView.hidden = YES;
	_backButton.hidden = IPAD && !(_isForVoipConference||_isForOngoingVoipConference);
	if(_tableController.contactsGroup.count == 0) {
		if (!_isForEditing)
			_nextButton.enabled = FALSE;

		_tableController.tableView.frame = CGRectMake(_tableController.tableView.frame.origin.x,
													  _tableController.searchBar.frame.origin.y + _tableController.searchBar.frame.size.height,
													  _tableController.tableView.frame.size.width,
													  _tableController.tableView.frame.size.height + _collectionView.frame.size.height);
	} else {
		_tableController.tableView.frame = CGRectMake(_tableController.tableView.frame.origin.x,
													  _collectionView.frame.origin.y + _collectionView.frame.size.height,
													  _tableController.tableView.frame.size.width,
													  _tableController.tableView.frame.size.height);
	}
	[_collectionView reloadData];
	_tableController.isForEditing = _isForEditing;
    _tableController.isGroupChat = _isGroupChat;
    _tableController.isEncrypted = _isEncrypted;
    [self changeView:ContactsLinphone];
}

- (void)viewWillDisappear:(BOOL)animated {
	[super viewWillDisappear:animated];
	[NSNotificationCenter.defaultCenter removeObserver:self];
}

#pragma mark - Chat room functions

- (void)createChatRoom {
	NSString *addr = _tableController.contactsGroup[0];
	LinphoneAddress *remoteAddress = linphone_address_new(addr.UTF8String);
	[PhoneMainView.instance getOrCreateOneToOneChatRoom:remoteAddress waitView:_waitView isEncrypted:_isEncrypted];
	linphone_address_unref(remoteAddress);
}


-(void) sipContactsApi{
    if (!linphone_core_is_network_reachable(LC)) {
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString(@"Please check your internet", nil) delegate:nil cancelButtonTitle:@"OK" otherButtonTitles: nil];
        [alert show];
        return;
    }
//    [self.view endEditing:true];
    
    ChatConversationCreateView *view1 = VIEW(ChatConversationCreateView);
    _tableController.loadingView.hidden = false;
    view1.noContactLbl.hidden = true;
    NSArray *details = [[NSArray alloc] initWithObjects:@"dkjfg",@"lhdf", nil];
    [[ApiManager sharedManager] sipContactsApi:details success:^(NSURLSessionTask *operation, id responseObject) {
        NSMutableDictionary *json = [[NSMutableDictionary alloc]init];
        json = [responseObject mutableCopy];
        NSLog(@"%@",responseObject);
        NSMutableDictionary *data = (NSMutableDictionary *)responseObject;
        _contactListData = nil;
        if([[data valueForKey:@"status_code"] isEqualToNumber:@200])
        {
            
            view1.noContactLbl.hidden = true;
            _tableController.loadingView.hidden = true;
            
            _contactListData = [json valueForKey:@"data"];
            
            NSMutableArray *mutableContactListData = [NSMutableArray arrayWithArray:_contactListData];
            
            for (NSUInteger i = 0; i < [mutableContactListData count]; i++) {
                NSMutableDictionary *mutableDict = [mutableContactListData[i] mutableCopy];
                mutableContactListData[i] = mutableDict;
            }

            // Implement your custom sorting logic
            NSUInteger count = [mutableContactListData count];
            for (NSUInteger i = 0; i < count - 1; i++) {
                for (NSUInteger j = 0; j < count - 1 - i; j++) {
                    NSMutableDictionary *dict1 = mutableContactListData[j];
                    NSMutableDictionary *dict2 = mutableContactListData[j + 1];

                    if (customSort1(dict1, dict2, NULL) == NSOrderedDescending) {
                        // Swap the elements if they are in the wrong order
                        [mutableContactListData exchangeObjectAtIndex:j withObjectAtIndex:j + 1];
                    }
                }
            }
            
            _actualAPiData = mutableContactListData;//[json valueForKey:@"data"];//responseObject;
            
            
            
            NSString *filter2 = [ContactSelection getNameOrEmailFilter];
            NSMutableArray *searchData = [[NSMutableArray alloc] init];
            NSInteger counting = 0;
            if ([filter2 length]!=0)
            {
                for (NSDictionary *dic in _actualAPiData) {
                    NSString *name = [NSString stringWithFormat:@"%@",[dic valueForKey:@"username"]];
                    NSString *extension = [NSString stringWithFormat:@"%@",[dic valueForKey:@"extension"]];
                    NSRange nrange=[name rangeOfString:filter2 options:NSCaseInsensitiveSearch];
                    NSRange erange = [extension rangeOfString:filter2 options:NSCaseInsensitiveSearch];
                    if (nrange.location!=NSNotFound) {
                        [searchData addObject:[_actualAPiData objectAtIndex:counting]];
                    }
                    if (erange.location!=NSNotFound) {
                        [searchData addObject:[_actualAPiData objectAtIndex:counting]];
                    }
                    counting++;
                }
                _contactListData = searchData;
            }
            else
            {
                _contactListData = _actualAPiData;
            }

            _tableController.contactListData = _contactListData;
            NSLog(@"searchData -->%@",_contactListData);
            [_tableController.tableView reloadData];
        }
        else
        {
            _tableController.loadingView.hidden = true;
            view1.noContactLbl.hidden = false;
//            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString([data valueForKey:@"message"], nil) delegate:nil cancelButtonTitle:@"OK" otherButtonTitles: nil];
//            [alert show];
            return;
        }
    } failure:^(NSURLSessionTask *operation, NSError *error) {
        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)operation.response;
        NSLog(@"status code: %li", (long)httpResponse.statusCode);
        _tableController.loadingView.hidden = true;
        view1.noContactLbl.hidden = false;
    }];
}

//dev adds
NSComparisonResult customSort1(NSDictionary *dict1, NSDictionary *dict2, void *context) {
    NSString *username1 = dict1[@"username"];
    NSString *username2 = dict2[@"username"];

    return [username1 compare:username2 options:NSCaseInsensitiveSearch];
}
//ends

#pragma mark - Buttons signals

- (IBAction)onBackClick:(id)sender {
	[_tableController.contactsGroup removeAllObjects];
	if (_isForVoipConference) {
		if (_isForOngoingVoipConference) {
			[PhoneMainView.instance popToView:VIEW(ConferenceCallView).compositeViewDescription];
			[ControlsViewModelBridge showParticipants];
		} else {
			[PhoneMainView.instance popToView:ConferenceSchedulingView.compositeViewDescription];
		}
	} else {
		if (_tableController.isForEditing)
			[PhoneMainView.instance popToView:ChatConversationInfoView.compositeViewDescription];
		else
			[PhoneMainView.instance popToView:ChatsListView.compositeViewDescription];
	}
}

- (IBAction)onNextClick:(id)sender {
	if (_isForVoipConference) {
		if (_isForOngoingVoipConference) {
			[PhoneMainView.instance popToView:VIEW(ConferenceCallView).compositeViewDescription];
			[ConferenceViewModelBridge updateParticipantsListWithAddresses:_tableController.contactsGroup];
		} else {
			[PhoneMainView.instance changeCurrentView:VIEW(ConferenceSchedulingSummaryView).compositeViewDescription];
			[VIEW(ConferenceSchedulingSummaryView) setParticipantsWithAddresses:_tableController.contactsGroup];
		}
	} else {
		ChatConversationInfoView *view = VIEW(ChatConversationInfoView);
		view.contacts = _tableController.contactsGroup;
		view.create = !_isForEditing;
    	view.encrypted = _isEncrypted;
		[PhoneMainView.instance changeCurrentView:view.compositeViewDescription];
	}
}

- (IBAction)onChiffreClick:(id)sender {
    CGRect frame = _chiffreButton.frame;
    _isEncrypted = !_isEncrypted;
    _tableController.isEncrypted = _isEncrypted;
    if (_isEncrypted) {
        // encrypted
        frame.origin.x = 20;
        [_chiffreImage setImage:[UIImage imageNamed:@"security_toogle_background_green.png"]];
    } else {
        // no encrypted
        frame.origin.x = 2;
        [_chiffreImage setImage:[UIImage imageNamed:@"security_toogle_background_grey.png"]];
    }
    _chiffreButton.frame = frame;
    [_tableController.tableView reloadData];
}

- (void)dismissKeyboards {
	if ([self.tableController.searchBar isFirstResponder])
		[self.tableController.searchBar resignFirstResponder];
}

#pragma mark - Contacts filter

typedef enum { ContactsAll, ContactsLinphone, ContactsMAX } ContactsCategory;

- (void)changeView:(ContactsCategory)view {
	CGRect frame = _selectedButtonImage.frame;
	
	if (view == ContactsAll && !_allButton.selected) {
		frame.origin.x = _allButton.frame.origin.x;
		_allButton.selected = TRUE;
		_linphoneButton.selected = FALSE;
		_tableController.allFilter = TRUE;
		_tableController.reloadMagicSearch = TRUE;
		[_tableController loadData];
	} else if (view == ContactsLinphone && !_linphoneButton.selected) {
		frame.origin.x = _linphoneButton.frame.origin.x;
		_linphoneButton.selected = TRUE;
		_allButton.selected = FALSE;
		_tableController.allFilter = FALSE;
		_tableController.reloadMagicSearch = TRUE;
		[_tableController loadData];
	}
	_selectedButtonImage.frame = frame;
	if ([LinphoneManager.instance lpConfigBoolForKey:@"hide_linphone_contacts" inSection:@"app"]) {
		_allButton.selected = FALSE;
	}
}

- (IBAction)onAllClick:(id)event {
	[self changeView:ContactsAll];
}

- (IBAction)onLinphoneClick:(id)event {
	[self changeView:ContactsLinphone];
}

#pragma mark - GestureRecognizerDelegate

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch
{
	return NO;
}

#pragma mark - UICollectionViewDataSource & Delegate
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
	return _tableController.contactsGroup.count;
}

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
	return 1;
}

- (UIChatCreateCollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
	NSString *uri = _tableController.contactsGroup[indexPath.item];
	UIChatCreateCollectionViewCell *cell = (UIChatCreateCollectionViewCell *)[_collectionView dequeueReusableCellWithReuseIdentifier:uri forIndexPath:indexPath];
	cell.controller = self;
	cell.uri = uri;
	LinphoneAddress *addr = NULL;
	LinphoneAccount *account = linphone_core_get_default_account(LC);
	if (account && linphone_account_is_phone_number(account, uri.UTF8String)) {
		char *phone = linphone_account_normalize_phone_number(account, uri.UTF8String);
		addr = linphone_account_normalize_sip_uri(account, phone);
		ms_free(phone);
	} else
		addr = linphone_address_new(uri.UTF8String);
	[cell.nameLabel setText:[FastAddressBook displayNameForAddress:addr]];
	linphone_address_unref(addr);
	return cell;
}


@end
