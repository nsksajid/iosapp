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

#import "TabBarView.h"
#import "PhoneMainView.h"
#import "linphoneapp-Swift.h"

@implementation TabBarView

#pragma mark - ViewController Functions

- (void)viewDidLoad{
    
    UIImage *normalImage = [UIImage imageNamed:@"footer_contacts_default.png"];
    UIImage *normalImage1 = [UIImage imageNamed:@"footer_history_default.png"];
    UIImage *normalImage2 = [UIImage imageNamed:@"footer_chat_default.png"];
    UIImage *normalImage3 = [UIImage imageNamed:@"footer_dialer_disabled.png"];
    UIImage *normalImage4 = [UIImage imageNamed:@"footer_click_to_call_default.png"];
    [_contactsButton setImage:normalImage forState:UIControlStateNormal];
    [_historyButton setImage:normalImage1 forState:UIControlStateNormal];
    [_chatButton setImage:normalImage2 forState:UIControlStateNormal];
    [_dialerButton setImage:normalImage3 forState:UIControlStateNormal];
    [_clickToCallButton setImage:normalImage4 forState:UIControlStateNormal];
    [PhoneMainView.instance changeCurrentView:DialerView.compositeViewDescription];
}

- (void)viewWillAppear:(BOOL)animated {
	[super viewWillAppear:animated];

	[NSNotificationCenter.defaultCenter addObserver:self
										   selector:@selector(changeViewEvent:)
											   name:kLinphoneMainViewChange
											 object:nil];
	[NSNotificationCenter.defaultCenter addObserver:self
										   selector:@selector(callUpdate:)
											   name:kLinphoneCallUpdate
											 object:nil];
	[NSNotificationCenter.defaultCenter addObserver:self
										   selector:@selector(messageReceived:)
											   name:kLinphoneMessageReceived
											 object:nil];
	[self update:FALSE];
}

- (void)viewWillDisappear:(BOOL)animated {
	[super viewWillDisappear:animated];
	[NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation {
	[self update:FALSE];
}

#pragma mark - Event Functions

- (void)callUpdate:(NSNotification *)notif {
	// LinphoneCall *call = [[notif.userInfo objectForKey: @"call"] pointerValue];
	// LinphoneCallState state = [[notif.userInfo objectForKey: @"state"] intValue];
	[self updateMissedCall:linphone_core_get_missed_calls_count(LC) appear:TRUE];
}

- (void)changeViewEvent:(NSNotification *)notif {
	UICompositeViewDescription *view = [notif.userInfo objectForKey:@"view"];
	if (view != nil) {
		[self updateSelectedButton:view];
        
	}
}

- (void)messageReceived:(NSNotification *)notif {
	[self updateUnreadMessage:TRUE];
}

- (void)tabBarUpdate{
    UIImage *normalImage = [UIImage imageNamed:@"footer_contacts_default.png"];
    UIImage *normalImage1 = [UIImage imageNamed:@"footer_history_default.png"];
    UIImage *normalImage2 = [UIImage imageNamed:@"footer_chat_default.png"];
    UIImage *normalImage3 = [UIImage imageNamed:@"footer_dialer_disabled.png"];
    UIImage *normalImage4 = [UIImage imageNamed:@"footer_click_to_call_default.png"];
    [_contactsButton setImage:normalImage forState:UIControlStateNormal];
    [_historyButton setImage:normalImage1 forState:UIControlStateNormal];
    [_chatButton setImage:normalImage2 forState:UIControlStateNormal];
    [_dialerButton setImage:normalImage3 forState:UIControlStateNormal];
    [_clickToCallButton setImage:normalImage4 forState:UIControlStateNormal];
    [PhoneMainView.instance changeCurrentView:DialerView.compositeViewDescription];
}

- (void)tabBarDialerUpdate{
    UIImage *normalImage = [UIImage imageNamed:@"footer_contacts_default.png"];
    UIImage *normalImage1 = [UIImage imageNamed:@"footer_history_default.png"];
    UIImage *normalImage2 = [UIImage imageNamed:@"footer_chat_default.png"];
    UIImage *normalImage3 = [UIImage imageNamed:@"footer_dialer_disabled.png"];
    UIImage *normalImage4 = [UIImage imageNamed:@"footer_click_to_call_default.png"];
    [_contactsButton setImage:normalImage forState:UIControlStateNormal];
    [_historyButton setImage:normalImage1 forState:UIControlStateNormal];
    [_chatButton setImage:normalImage2 forState:UIControlStateNormal];
    [_dialerButton setImage:normalImage3 forState:UIControlStateNormal];
    [_clickToCallButton setImage:normalImage4 forState:UIControlStateNormal];
}

#pragma mark - UI Update

- (void)update:(BOOL)appear {
	[self updateSelectedButton:[PhoneMainView.instance currentView]];
	[self updateMissedCall:linphone_core_get_missed_calls_count(LC) appear:appear];
	if (![LinphoneManager.instance lpConfigBoolForKey:@"disable_chat_feature"]) {
		[self updateUnreadMessage:appear];
	}
}

- (void)updateUnreadMessage:(BOOL)appear {
	int unreadMessage = [LinphoneManager unreadMessageCount];
	if (![LinphoneManager.instance lpConfigBoolForKey:@"disable_chat_feature"]) {
		if (unreadMessage > 0) {
			_chatNotificationLabel.text = [NSString stringWithFormat:@"%i", unreadMessage];
			[_chatNotificationView startAnimating:appear];
		} else {
			[_chatNotificationView stopAnimating:appear];
		}
	}
}

- (void)updateMissedCall:(int)missedCall appear:(BOOL)appear {
	if (missedCall > 0) {
		_historyNotificationLabel.text = [NSString stringWithFormat:@"%i", missedCall];
		[_historyNotificationView startAnimating:appear];
	} else {
		[_historyNotificationView stopAnimating:appear];
	}
}

- (void)updateSelectedButton:(UICompositeViewDescription *)view {
//	_historyButton.selected = [view equal:HistoryListView.compositeViewDescription] ||
//							  [view equal:HistoryDetailsView.compositeViewDescription] ||
//							  [view equal:ConferenceHistoryDetailsView.compositeViewDescription];
//	_contactsButton.selected = [view equal:ContactsListView.compositeViewDescription] ||
//							   [view equal:ContactDetailsView.compositeViewDescription];
//	_dialerButton.selected = [view equal:DialerView.compositeViewDescription];
//	_chatButton.selected = [view equal:ChatsListView.compositeViewDescription] ||
//						   [view equal:ChatConversationCreateView.compositeViewDescription] ||
//						   [view equal:ChatConversationInfoView.compositeViewDescription] ||
//						   [view equal:ChatConversationImdnView.compositeViewDescription] ||
	[view equal:ChatConversationViewSwift.compositeViewDescription];
	if ([LinphoneManager.instance lpConfigBoolForKey:@"disable_chat_feature"] && [self viewIsCurrentlyPortrait]) {
		CGFloat itemWidth = [UIScreen mainScreen].bounds.size.width/3;
		[_chatButton setEnabled:false];
		[_chatButton setHidden:true];
		[_chatNotificationView setHidden:true];
		_historyButton.frame = CGRectMake(0, 0, itemWidth, 66);
		_contactsButton.frame = CGRectMake(itemWidth, 0, itemWidth, 66);
		_dialerButton.frame = CGRectMake(itemWidth*2, 0, itemWidth, 66);
		_selectedButtonImage.frame = CGRectMake(_selectedButtonImage.frame.origin.x, _selectedButtonImage.frame.origin.y, itemWidth, 3);
	} else if ([LinphoneManager.instance lpConfigBoolForKey:@"disable_chat_feature"] && ![self viewIsCurrentlyPortrait]) {
		[_chatButton setEnabled:false];
		[_chatButton setHidden:true];
		[_chatNotificationView setHidden:true];
		_historyButton.frame = CGRectMake(0, 20, 90, 90);
		_contactsButton.frame = CGRectMake(0, 120, 90, 90);
		_dialerButton.frame = CGRectMake(0, 220, 90, 90);
		_selectedButtonImage.frame = CGRectMake(_selectedButtonImage.frame.origin.x, _selectedButtonImage.frame.origin.y, 3, 90);
	}
	CGRect selectedNewFrame = _selectedButtonImage.frame;
	if ([self viewIsCurrentlyPortrait]) {
		selectedNewFrame.origin.x =
			(_historyButton.selected
				 ? _historyButton.frame.origin.x
				 : (_contactsButton.selected
						? _contactsButton.frame.origin.x
						: (_dialerButton.selected
							   ? _dialerButton.frame.origin.x
							   : (_chatButton.selected
									  ? _chatButton.frame.origin.x
									  : -selectedNewFrame.size.width /*hide it if none is selected*/))));
	} else {
		selectedNewFrame.origin.y =
			(_historyButton.selected
				 ? _historyButton.frame.origin.y
				 : (_contactsButton.selected
						? _contactsButton.frame.origin.y
						: (_dialerButton.selected
							   ? _dialerButton.frame.origin.y
							   : (_chatButton.selected
									  ? _chatButton.frame.origin.y
									  : -selectedNewFrame.size.height /*hide it if none is selected*/))));
	}

	CGFloat delay = ANIMATED ? 0.3 : 0;
	[UIView animateWithDuration:delay
					 animations:^{
					   _selectedButtonImage.frame = selectedNewFrame;

					 }];
}

#pragma mark - Action Functions

//Developer changes

- (IBAction)onHistoryClick:(id)event {
    linphone_core_reset_missed_calls_count(LC);
    [self update:FALSE];
    [PhoneMainView.instance updateApplicationBadgeNumber];
    [PhoneMainView.instance changeCurrentView:HistoryListView.compositeViewDescription];
    UIImage *normalImage = [UIImage imageNamed:@"footer_contacts_default.png"];
    UIImage *normalImage1 = [UIImage imageNamed:@"footer_history_disabled.png"];
    UIImage *normalImage2 = [UIImage imageNamed:@"footer_chat_default.png"];
    UIImage *normalImage3 = [UIImage imageNamed:@"footer_dialer_default.png"];
    UIImage *normalImage4 = [UIImage imageNamed:@"footer_click_to_call_default.png"];
    [_contactsButton setImage:normalImage forState:UIControlStateNormal];
    [_historyButton setImage:normalImage1 forState:UIControlStateNormal];
    [_chatButton setImage:normalImage2 forState:UIControlStateNormal];
    [_dialerButton setImage:normalImage3 forState:UIControlStateNormal];
    [_clickToCallButton setImage:normalImage4 forState:UIControlStateNormal];
}

- (IBAction)onContactsClick:(id)event {
    [ContactSelection setAddAddress:nil];
    ContactsListView *view = VIEW(ContactsListView);
    view.showAllContacts = YES;//dev adds
    [PhoneMainView.instance changeCurrentView:ContactsListView.compositeViewDescription];
    UIImage *normalImage = [UIImage imageNamed:@"footer_contacts_disabled.png"];
    UIImage *normalImage1 = [UIImage imageNamed:@"footer_history_default.png"];
    UIImage *normalImage2 = [UIImage imageNamed:@"footer_chat_default.png"];
    UIImage *normalImage3 = [UIImage imageNamed:@"footer_dialer_default.png"];
    UIImage *normalImage4 = [UIImage imageNamed:@"footer_click_to_call_default.png"];
    [_contactsButton setImage:normalImage forState:UIControlStateNormal];
    [_historyButton setImage:normalImage1 forState:UIControlStateNormal];
    [_chatButton setImage:normalImage2 forState:UIControlStateNormal];
    [_dialerButton setImage:normalImage3 forState:UIControlStateNormal];
    [_clickToCallButton setImage:normalImage4 forState:UIControlStateNormal];
}

- (IBAction)onDialerClick:(id)event {
    [PhoneMainView.instance changeCurrentView:DialerView.compositeViewDescription];
    UIImage *normalImage = [UIImage imageNamed:@"footer_contacts_default.png"];
    UIImage *normalImage1 = [UIImage imageNamed:@"footer_history_default.png"];
    UIImage *normalImage2 = [UIImage imageNamed:@"footer_chat_default.png"];
    UIImage *normalImage3 = [UIImage imageNamed:@"footer_dialer_disabled.png"];
    UIImage *normalImage4 = [UIImage imageNamed:@"footer_click_to_call_default.png"];
    [_contactsButton setImage:normalImage forState:UIControlStateNormal];
    [_historyButton setImage:normalImage1 forState:UIControlStateNormal];
    [_chatButton setImage:normalImage2 forState:UIControlStateNormal];
    [_dialerButton setImage:normalImage3 forState:UIControlStateNormal];
    [_clickToCallButton setImage:normalImage4 forState:UIControlStateNormal];
}

- (IBAction)onSettingsClick:(id)event {
    [PhoneMainView.instance changeCurrentView:SettingsView.compositeViewDescription];
}

- (IBAction)onChatClick:(id)event {
    [PhoneMainView.instance changeCurrentView:ChatsListView.compositeViewDescription];
    UIImage *normalImage = [UIImage imageNamed:@"footer_contacts_default.png"];
    UIImage *normalImage1 = [UIImage imageNamed:@"footer_history_default.png"];
    UIImage *normalImage2 = [UIImage imageNamed:@"footer_chat_disabled.png"];
    UIImage *normalImage3 = [UIImage imageNamed:@"footer_dialer_default.png"];
    UIImage *normalImage4 = [UIImage imageNamed:@"footer_click_to_call_default.png"];
    [_contactsButton setImage:normalImage forState:UIControlStateNormal];
    [_historyButton setImage:normalImage1 forState:UIControlStateNormal];
    [_chatButton setImage:normalImage2 forState:UIControlStateNormal];
    [_dialerButton setImage:normalImage3 forState:UIControlStateNormal];
    [_clickToCallButton setImage:normalImage4 forState:UIControlStateNormal];
}
- (IBAction)onClickToCallClick:(id)sender {
    [PhoneMainView.instance changeCurrentView:ClickToCallView.compositeViewDescription];
    UIImage *normalImage = [UIImage imageNamed:@"footer_contacts_default.png"];
    UIImage *normalImage1 = [UIImage imageNamed:@"footer_history_default.png"];
    UIImage *normalImage2 = [UIImage imageNamed:@"footer_chat_default.png"];
    UIImage *normalImage3 = [UIImage imageNamed:@"footer_dialer_default.png"];
    UIImage *normalImage4 = [UIImage imageNamed:@"footer_click_to_call_disabled.png"];
    [_contactsButton setImage:normalImage forState:UIControlStateNormal];
    [_historyButton setImage:normalImage1 forState:UIControlStateNormal];
    [_chatButton setImage:normalImage2 forState:UIControlStateNormal];
    [_dialerButton setImage:normalImage3 forState:UIControlStateNormal];
    [_clickToCallButton setImage:normalImage4 forState:UIControlStateNormal];
}

//ends

@end
