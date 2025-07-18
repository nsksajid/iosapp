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
#import "PhoneMainView.h"
#import "ApiManager.h"

@implementation ContactSelection

static ContactSelectionMode sSelectionMode = ContactSelectionModeNone;
static NSString *sAddAddress = nil;
static BOOL bSipFilterEnabled = FALSE;
static BOOL addAddressFromOthers = FALSE;
static NSString *sNameOrEmailFilter;//dev adds

+ (void)setSelectionMode:(ContactSelectionMode)selectionMode {
	sSelectionMode = selectionMode;
}

+ (ContactSelectionMode)getSelectionMode {
	return sSelectionMode;
}

+ (void)setAddAddress:(NSString *)address {
	sAddAddress = address;
	addAddressFromOthers = true;
}

+ (NSString *)getAddAddress {
	return sAddAddress;
}

+ (void)enableSipFilter:(BOOL)enabled {
	bSipFilterEnabled = enabled;
}

+ (BOOL)getSipFilterEnabled {
	return bSipFilterEnabled;
}

//dev adds
+ (NSString *)getNameOrEmailFilter {
    return sNameOrEmailFilter;
}

+ (void)setNameOrEmailFilter:(NSString *)fuzzyName {
    sNameOrEmailFilter = fuzzyName;
}
//ends

@end

@implementation ContactsListView

@synthesize tableController;
@synthesize allButton;
@synthesize linphoneButton;
@synthesize addButton;
@synthesize deleteButton;
@synthesize topBar;

typedef enum { ContactsAll, ContactsLinphone, ContactsMAX } ContactsCategory;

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
														   fragmentWith:ContactDetailsView.class];
	}
	return compositeDescription;
}

- (UICompositeViewDescription *)compositeViewDescription {
	return self.class.compositeViewDescription;
}

#pragma mark - ViewController Functions

- (void)viewDidLoad {
	NSLog(@"Debuglog viewDidLoad");
	[super viewDidLoad];
	_searchBar.text = [MagicSearchSingleton.instance currentFilter];
	tableController.tableView.accessibilityIdentifier = @"Contacts table";
	
	if (![[PhoneMainView.instance  getPreviousViewName] isEqualToString:@"ContactDetailsView"]) {
		_searchBar.text = @"";
	}
	
	if ([LinphoneManager.instance lpConfigBoolForKey:@"only_show_sip_contacts_list"]) {
		_switchView.hidden = true;
		[self changeView:ContactsLinphone];
	} else if ([LinphoneManager.instance lpConfigBoolForKey:@"hide_sip_contacts_list"]){
		_switchView.hidden = true;
		[self changeView:ContactsAll];
	} else {
		[self changeView:ContactsAll]; //dev changes
	}
	
	UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]
								   initWithTarget:self
								   action:@selector(dismissKeyboards)];
	
	[tap setDelegate:self];
	[self.view addGestureRecognizer:tap];
}

- (void)viewWillAppear:(BOOL)animated {
	
	NSLog(@"Debuglog viewWillAppear");
	[super viewWillAppear:animated];
    [ContactSelection setNameOrEmailFilter:@""];
	_searchBar.showsCancelButton = (_searchBar.text.length > 0);

	int y = _searchBar.frame.origin.y + _searchBar.frame.size.height;
	[tableController.tableView setFrame:CGRectMake(tableController.tableView.frame.origin.x,
												   y,
												   tableController.tableView.frame.size.width,
												   tableController.tableView.frame.size.height)];
	[tableController.emptyView setFrame:CGRectMake(tableController.emptyView.frame.origin.x,
												   y,
												   tableController.emptyView.frame.size.width,
												   tableController.emptyView.frame.size.height)];

	if (tableController.isEditing) {
		tableController.editing = NO;
	}
	[self refreshButtons];
	[_toggleSelectionButton setImage:[UIImage imageNamed:@"select_all_default.png"] forState:UIControlStateSelected];
	if ([LinphoneManager.instance lpConfigBoolForKey:@"hide_linphone_contacts" inSection:@"app"]) {
		self.linphoneButton.hidden = TRUE;
		self.selectedButtonImage.hidden = TRUE;
	}
	
    //dev adds
    if(self.showAllContacts == YES){
        [self changeView:ContactsAll];
    }
    else{
        showApiData = TRUE;
        [self changeView:ContactsLinphone];
    }
    //ends
    
	[[NSNotificationCenter defaultCenter]
	 addObserver:self
	 selector:@selector(onMagicSearchStarted:)
	 name:kLinphoneMagicSearchStarted
	 object:nil];
	[[NSNotificationCenter defaultCenter]
	 addObserver:self
	 selector:@selector(onMagicSearchFinished:)
	 name:kLinphoneMagicSearchFinished
	 object:nil];
	[[NSNotificationCenter defaultCenter]
	 addObserver:self
	 selector:@selector(onMagicSearchMoreAvailable:)
	 name:kLinphoneMagicSearchMoreAvailable
	 object:nil];
	[NSNotificationCenter.defaultCenter addObserver:self
                                           selector:@selector(displayModeChanged)
                                               name:kDisplayModeChanged
                                             object:nil];
}

- (void)onMagicSearchStarted:(NSNotification *)k {
	_loadingView.hidden = FALSE;
}
- (void)onMagicSearchFinished:(NSNotification *)k {
	_loadingView.hidden = TRUE;
}
- (void)onMagicSearchMoreAvailable:(NSNotification *)k {
	_ldapMoreResultsLabel.hidden = FALSE;
}

- (void)viewDidAppear:(BOOL)animated {
	NSLog(@"Debuglog viewDidAppear");
	[super viewDidAppear:animated];
	if (![FastAddressBook isAuthorized]) {
		UIAlertController *errView = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"Address book", nil)
																		 message:NSLocalizedString(@"You must authorize the application to have access to address book.\n"
																								   "Toggle the application in Settings > Privacy > Contacts",
																								   nil)
																  preferredStyle:UIAlertControllerStyleAlert];
		
		UIAlertAction* defaultAction = [UIAlertAction actionWithTitle:NSLocalizedString(@"Continue", nil)
																style:UIAlertActionStyleDefault
															  handler:^(UIAlertAction * action) {}];
		
		[errView addAction:defaultAction];
		[self presentViewController:errView animated:YES completion:nil];
		[PhoneMainView.instance popCurrentView];
	}
    _topBarView.backgroundColor = LINPHONE_MAIN_COLOR;
    //dev changes
	// show message toast when add contact from address
//	if ([ContactSelection getAddAddress] != nil && addAddressFromOthers) {
//		UIAlertController *infoView = [UIAlertController
//									   alertControllerWithTitle:NSLocalizedString(@"Info", nil)
//									   message:NSLocalizedString(@"Select a contact or create a new one.",nil)
//									   preferredStyle:UIAlertControllerStyleAlert];
//
//		UIAlertAction *defaultAction = [UIAlertAction actionWithTitle:@"OK"
//																style:UIAlertActionStyleDefault
//															  handler:^(UIAlertAction *action){
//															  }];
//
//		[infoView addAction:defaultAction];
//		addAddressFromOthers = FALSE;
//		[PhoneMainView.instance presentViewController:infoView animated:YES completion:nil];
//	}
    //ends
}

- (void) viewWillDisappear:(BOOL)animated {
	[[NSNotificationCenter defaultCenter] removeObserver:self];
	self.view = NULL;
	[self.tableController removeAllContacts];
}

#pragma mark -

- (void)changeView:(ContactsCategory)view {
	NSLog(@"Debuglog changeView");
	CGRect frame = _selectedButtonImage.frame;
    [ContactSelection setNameOrEmailFilter:@""];
    _searchBar.text = @"";
    _searchBar.showsCancelButton = (_searchBar.text.length > 0);
    [_searchBar resignFirstResponder];
	if (view == ContactsAll && !allButton.selected)
    {
		//REQUIRED TO RELOAD WITH FILTER
		[LinphoneManager.instance setContactsUpdated:TRUE];
		frame.origin.x = allButton.frame.origin.x;
		[ContactSelection enableSipFilter:FALSE];
		allButton.selected = TRUE;
		linphoneButton.selected = FALSE;
		[tableController setReloadMagicSearch:TRUE];
		[tableController loadDataWithFilter: _searchBar.text];
        //dev adds
        tableController.loadApiData = FALSE;
        showApiData = FALSE;
        tableController.emptyView.hidden = true;
        //ends
	} else if (view == ContactsLinphone && !linphoneButton.selected) {
		//REQUIRED TO RELOAD WITH FILTER
		[LinphoneManager.instance setContactsUpdated:TRUE];
		frame.origin.x = linphoneButton.frame.origin.x;
		[ContactSelection enableSipFilter:TRUE];
		linphoneButton.selected = TRUE;
		allButton.selected = FALSE;
		[tableController setReloadMagicSearch:TRUE];
		[tableController loadDataWithFilter: _searchBar.text];
        //dev adds
        tableController.loadApiData = TRUE;
        showApiData = TRUE;
       
        //ends
	}
	_selectedButtonImage.frame = frame;
	if ([LinphoneManager.instance lpConfigBoolForKey:@"hide_linphone_contacts" inSection:@"app"]) {
		allButton.selected = FALSE;
	}
}

- (void)refreshButtons {
	[addButton setHidden:![LinphoneManager.instance lpConfigBoolForKey:@"enable_native_address_book"] || [LinphoneManager.instance lpConfigBoolForKey:@"read_only_native_address_book"]];
	if ([LinphoneManager.instance lpConfigBoolForKey:@"read_only_native_address_book"]) {
		addButton.hidden = true;
		deleteButton.hidden = true;
	}
	[self changeView:[ContactSelection getSipFilterEnabled] ? ContactsLinphone : ContactsAll];
}

//dev adds
-(void) sipContactsApi{
    if (!linphone_core_is_network_reachable(LC)) {
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString(@"Please check your internet", nil) delegate:nil cancelButtonTitle:@"OK" otherButtonTitles: nil];
        [alert show];
        return;
    }
//    self.loadingView.hidden = FALSE;
    self.loadingView.hidden = TRUE;
    
    if(_contactListData.count == 0){
        NSString *jsonString = [[NSUserDefaults standardUserDefaults] objectForKey:@"contactListData"];
        
        if (jsonString) {
            NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
            
            NSError *error;
            NSArray *array = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
            
            if (!error && [array isKindOfClass:[NSArray class]]) {
                tableController.contactListData = [NSMutableArray arrayWithArray:array];
            } else {
                NSLog(@"Error parsing JSON: %@", error.localizedDescription);
            }
        }
        
        [tableController loadData];
    }
    
    NSArray *details = [[NSArray alloc] initWithObjects:@"dkjfg",@"lhdf", nil];
    [[ApiManager sharedManager] sipContactsApi:details success:^(NSURLSessionTask *operation, id responseObject) {
        NSMutableDictionary *json = [[NSMutableDictionary alloc]init];
        json = [responseObject mutableCopy];
        NSLog(@"%@",responseObject);
        NSMutableDictionary *data = (NSMutableDictionary *)responseObject;
        _contactListData = nil;
        if([[data valueForKey:@"status_code"] isEqualToNumber:@200])
        {
            self.loadingView.hidden = TRUE;
            printf("success---------");
            tableController.emptyView.hidden = true;
            _contactListData = [json valueForKey:@"data"];
            
            HistoryListView *sip = VIEW(HistoryListView);
            sip.sipContacts = _contactListData;
          
            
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

                    if (customSort(dict1, dict2, NULL) == NSOrderedDescending) {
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
            
            tableController.contactListData = _contactListData;
            
            
            NSError *error;
            NSData *jsonData = [NSJSONSerialization dataWithJSONObject:self.contactListData options:0 error:&error];

            if (!error) {
                // Convert NSData to NSString
                NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
                
                // Save to UserDefaults
                [[NSUserDefaults standardUserDefaults] setObject:jsonString forKey:@"contactListData"];
                [[NSUserDefaults standardUserDefaults] synchronize];
            } else {
                NSLog(@"Error converting array to JSON: %@", error.localizedDescription);
            }
            
            
            [tableController loadData];
//            [tableController loadData];
        }
        else
        {
            self.loadingView.hidden = TRUE;
            
            
            
//            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString([data valueForKey:@"message"], nil) delegate:nil cancelButtonTitle:@"OK" otherButtonTitles: nil];
//            [alert show];
            tableController.emptyView.hidden = false;
            return;
        }
    } failure:^(NSURLSessionTask *operation, NSError *error) {
        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)operation.response;
        NSLog(@"status code: %li", (long)httpResponse.statusCode);
        
        if(_contactListData.count == 0){
            NSString *jsonString = [[NSUserDefaults standardUserDefaults] objectForKey:@"contactListData"];
            
            if (jsonString) {
                NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
                
                NSError *error;
                NSArray *array = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
                
                if (!error && [array isKindOfClass:[NSArray class]]) {
                    tableController.contactListData = [NSMutableArray arrayWithArray:array];
                } else {
                    NSLog(@"Error parsing JSON: %@", error.localizedDescription);
                }
            }
            
            [tableController loadData];
        }
        
        tableController.emptyView.hidden = true;
        self.loadingView.hidden = TRUE;
        
//        tableController.emptyView.hidden = false;
//        self.loadingView.hidden = TRUE;
    }];
}
//ends

//dev adds
NSComparisonResult customSort(NSDictionary *dict1, NSDictionary *dict2, void *context) {
    NSString *username1 = dict1[@"username"];
    NSString *username2 = dict2[@"username"];
    
    return [username1 compare:username2 options:NSCaseInsensitiveSearch];
}
//ends

#pragma mark - Action Functions

- (IBAction)onAllClick:(id)event {
   
    showApiData = FALSE;
	[self changeView:ContactsAll];
}

- (IBAction)onLinphoneClick:(id)event {
    
    AssistantView *view = VIEW(AssistantView);
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSDictionary *jsonObject = @{
        @"user_type": @"extension",
        @"username": [defaults valueForKey:@"username"],
        @"password": [defaults valueForKey:@"password"]
    };
    
    NSDictionary *details = jsonObject;
    if([defaults valueForKey:@"loginsucess"]){
       
        [view loginApiSecond:details fromContact:@"contact"];
    }
    NSLog(@"login details %@",details);
//    [self sipContactsApi];
    showApiData = TRUE;
	[self changeView:ContactsLinphone];
}

- (IBAction)onAddContactClick:(id)event {
    
	ContactDetailsView *view = VIEW(ContactDetailsView);
	[PhoneMainView.instance changeCurrentView:view.compositeViewDescription];
	view.isAdding = TRUE;
	if ([ContactSelection getAddAddress] == nil) {
		[view newContact];
	} else {
		[view newContact:[ContactSelection getAddAddress]];
	}
}

- (void)displayModeChanged{
	[self.tableController.tableView reloadData];
}

- (IBAction)onDeleteClick:(id)sender {
	NSString *msg = [NSString stringWithFormat:NSLocalizedString(@"Do you want to delete selected contacts?\nThey will also be deleted from your phone's address book.", nil)];
	[LinphoneManager.instance setContactsUpdated:TRUE];
	[UIConfirmationDialog ShowWithMessage:msg
		cancelMessage:nil
		confirmMessage:nil
		onCancelClick:^() {
		  [self onEditionChangeClick:nil];
		}
		onConfirmationClick:^() {
		  [tableController removeSelectionUsing:nil];
        //dev adds
        if (showApiData == TRUE){
//            tableController.loadApiData = TRUE;
            [ContactSelection enableSipFilter:TRUE];
        }
        else
        {
//            tableController.loadApiData = FALSE;
            [ContactSelection enableSipFilter:FALSE];
        }
        //ends
		  [tableController loadData];
		  [self onEditionChangeClick:nil];
		}];
}

- (IBAction)onEditionChangeClick:(id)sender {
	allButton.hidden = linphoneButton.hidden = _selectedButtonImage.hidden = addButton.hidden =	self.tableController.isEditing;
	if ([LinphoneManager.instance lpConfigBoolForKey:@"enable_native_address_book"]) {
		addButton.hidden = self.tableController.isEditing;
	}
	if ([LinphoneManager.instance lpConfigBoolForKey:@"read_only_native_address_book"]) {
		addButton.hidden = true;
		deleteButton.hidden = true;
	}
}

- (void)searchBarCancelButtonClicked:(UISearchBar *)searchBar {
	searchBar.text = @"";
	[LinphoneManager.instance setContactsUpdated:TRUE];
	[self searchBar:searchBar textDidChange:@""];
	
    //dev adds
    if (showApiData == TRUE){
//        tableController.loadApiData = TRUE;
        [ContactSelection enableSipFilter:TRUE];
    }
    else{
//        tableController.loadApiData = FALSE;
        [ContactSelection enableSipFilter:FALSE];
    }
    //ends
    
	[searchBar resignFirstResponder];
}

- (void)dismissKeyboards {
	if ([self.searchBar isFirstResponder]){
		[self.searchBar resignFirstResponder];
	}
}

#pragma mark - searchBar delegate

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
	NSLog(@"Debuglog textdidchange");
//	if (![searchText isEqualToString:[MagicSearchSingleton.instance currentFilter]]) {
//		if (searchText.length == 0) {
//			[LinphoneManager.instance setContactsUpdated:TRUE];
//            //dev adds
//            if (showApiData == TRUE){
//                tableController.loadApiData = TRUE;
//            }
//            else
//            {
//                tableController.loadApiData = FALSE;
//            }
//            //ends
//		}
//		_ldapMoreResultsLabel.hidden = TRUE;
//		[tableController loadDataWithFilter:searchText];
//	}
    if ([ContactSelection getSipFilterEnabled])
    {
        [ContactSelection setNameOrEmailFilter:searchText];
        [tableController loadDataWithFilter:searchText];
    }
    else
    {
        [ContactSelection setNameOrEmailFilter:@""];
    }
    if (![searchText isEqualToString:[MagicSearchSingleton.instance currentFilter]]) {
        if (searchText.length == 0) {
            [LinphoneManager.instance setContactsUpdated:TRUE];
        }
        _ldapMoreResultsLabel.hidden = TRUE;
        [tableController loadDataWithFilter:searchText];
    }
}

- (void)searchBarTextDidEndEditing:(UISearchBar *)searchBar {
	[searchBar setShowsCancelButton:FALSE animated:TRUE];
}

- (void)searchBarTextDidBeginEditing:(UISearchBar *)searchBar {
	[searchBar setShowsCancelButton:TRUE animated:TRUE];
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
	[searchBar resignFirstResponder];
}

#pragma mark - GestureRecognizerDelegate

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch
{
	return NO;
}

@end
