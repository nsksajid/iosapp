//
//  ApiDefine.h
//  CimplifiedApp
//
//  Created by Moulika Attili on 31/08/16.
//  Copyright © 2016 Krify. All rights reserved.
//

#ifndef ApiDefine_h
#define ApiDefine_h

//#define apiBaseURL @"https://vpbxucbsnl.roam1.com:3001/api-gateway/"
//#define apiBaseURL @"https://voip.connectview.in:3001/api-gateway/"
#define apiBaseURL @"https://voice.connectview.in:3001/api-gateway/"

/*
curl --location 'https://vpbxucbsnl.roam1.com:3001/api-gateway/login' \
--header 'Content-Type: application/json' \
--header 'type: crm' \
--data '{
    "user_type": "extension",
        "username":"13401",
        "password" : "124578"
}'
*/

#define authKey @"x-access-token"

#pragma mark - USER
//login Screen - file (LoginView)
#define loginURL @"login"
#define sipContactsUrl @"extension/sip"
#define callHistoryUrl @"cdr"

//params
//name, email_id, password
#define signUpApiUsername_user @"name"
#define signUpApicpf_user @"cpf"
#define signUpApiLatitude_user @"user_lat"
#define signUpApiLongitude_user @"user_long"
#define signUpApiProfilePic_user @"pic"
#define signUpApiEmail_user @"email_id"
#define signUpApiPassword_user @"password"
#define signUpApiPhone_user @"cellphone"
#define signUpApiGender @"gender"
#define signUpApiAge @"age"
//Terms And Condtions API
#define termsAndCondtionsString @"type"
#define termsAndCondtionsURL @"getterms"

//FotgotPassword Screen - file(ForgotPasswordView)
#define fotgotPasswordURL @"forgotpassword.php"
//perems
#define fotgotPasswordApiEmail @"email"
#define forgotSip @"sip"
#define balanceString @"sipusername"



#endif /* ApiDefines_h */
