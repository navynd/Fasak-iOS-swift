//
//  AdminDataModel.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 11/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import Foundation
import SwiftyJSON


class AdminDataModel {

    var result : AdminResultModel!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        func parseStatusBool(_ val: JSON) -> Bool {
            let s = val.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return val.boolValue || s == "true" || s == "1" || s == "yes" || s == "enable"
        }
        let resultJson = json["result"]
        if !resultJson.isEmpty{
            result = AdminResultModel(fromJson: resultJson)
            status = json["status"].exists() ? parseStatusBool(json["status"]) : true
        } else if json["status"].exists() {
            result = AdminResultModel(fromJson: json)
            status = parseStatusBool(json["status"])
        } else if json["site_maintenance_mode"].exists() || json["site_maintenance"].exists() || json["category"].exists() || json["google_ads_mobile"].exists() || json["buynow"].exists() || json["sitepaymentmodes"].exists() {
            // Flat admin-settings payload without wrapper or status key (matches Android AdminDataResponseDeserializer)
            result = AdminResultModel(fromJson: json)
            status = true
        } else {
            status = parseStatusBool(json["status"])
        }
    }

}
class AdminResultModel{
    
    var adminCurrencyCode : String!
    var adminPaymentType : String!
    var banner : String!
    var bannerData : [BannerDatumModel]!
    var block : String!
    var buynow : String!
    var category : [CategoryModel]!
    var chatTemplate : [ChatTemplateModel]!
    var distance : String!
    var distanceType : String!
    var emailVerification : String!
    var exchange : String!
    var facebookAppid : String!
    var facebookSecret : String!
    var givingAway : String!
    var paidBanner : String!
    var priceRange : PriceRangeModel!
    var promotion : String!
    var siteMaintenance : String!
    var siteMaintenanceText : String!
    var stripePublicKey : String!
    var socketUrl : String!
    var googleAds : String!
    var googleAdsAndroid : String!
    var mapboxToken : String!
    var googleAdsIos : String!
    var apprtcUrl : String!
    var interestitialKeyIos : String!
    var logo_imageurl : String!
    var privacyContent : PrivacyContentModel?
    var googlemap : String!  // "image", "adsense", or "enable"
    var googlemapKey : String!  // Image URL or AdSense unit ID
    var redirectUrl : String!  // Image URL or AdSense unit ID
    
    // Live Admin Panel configuration fields (2026)
    var adsenseEnable : Int = 0
    var admobBannerId : String = ""
    var admobNativeStatus : Int = 0
    var admobNativeIdIos : String = ""
    var industrialAdsEnabled : Bool = false
    var googleInterstitialAds : String = ""
    var addProductInterstitialAds : String = "disable"
    var addProductInterstitialAdsKey : String = ""
    var postingNewAdInterstitialAds : String = "disable"
    var postingNewAdInterstitialAdsKey : String = ""
    var locationApiType : Int = 1 // 1 = Own Data API only, 2 = Own Data + Google fallback (>12 chars)
    var customLocationApiUrl : String = ""
    var managedCountries : [String] = []
    var whitelistedCountries : [String] = []
    var adminFilterDistance : String = "5"
    var distanceSliderEnable : Bool = true
    var showLocationPop : String = "off"
    var locationSort : String = "0"
    var nearbymeHomepage : Bool = false
    var postedTimeEnable : Bool = true
    var chatSecurity : [String] = []
    var phoneloginoption : String = ""
    var verifykitClientKey : String = ""
    var verifykitClientSecretKey : String = ""
    var verifykitDeeplink : String = ""
    var verifykitBlockManualOtp : Bool = false
    var expiredSoldOption : String = "disable"
    var defaultState : String = ""
    
    // Payment gateways & Android location parity fields
    var razorpaymentKey : String = ""
    var payuMode : String = "Test"
    var payuMerchantId : String = ""
    var payuMerchantKey : String = ""
    var payuMerchantSalt : String = ""
    var payuMerchantSaltV2 : String = ""
    var iosSurl : String = "https://cbjs.payu.in/sdk/success"
    var iosFurl : String = "https://cbjs.payu.in/sdk/failure"
    var defaultPhonenumber : String = ""
    var ownDataApiOnly : Bool = false
    var googleApiFallback : Bool = false
    var freePostLimit : Int = 5
    var paidPostLimit : Int = 5
    var googleLoginEnabled : Bool = true
    var facebookLoginEnabled : Bool = true
    var phoneLoginEnabled : Bool = true
    var truecallerLoginEnabled : Bool = false
     
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        let siteModes = json["sitepaymentmodes"]
        let socialLogin = json["socialLoginDetails"]
        func firstNonEmpty(_ keys: [String]) -> String {
            for k in keys {
                let v = json[k].stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
                if !v.isEmpty { return v }
            }
            return ""
        }
        func parseBoolFlag(_ val: JSON) -> Bool {
            let s = val.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return val.boolValue || s == "true" || s == "1" || s == "enable" || s == "yes" || s == "on"
        }

        func parseEnableString(_ keys: [String]) -> String {
            for k in keys {
                let raw = json[k]
                if raw.exists() && raw.type != .null {
                    let s = raw.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                    if s == "enable" || s == "1" || s == "true" || s == "yes" || s == "on" || raw.boolValue {
                        return "enable"
                    }
                    if s == "disable" || s == "0" || s == "false" || s == "no" || s == "off" {
                        return "disable"
                    }
                }
            }
            return "disable"
        }

        adminCurrencyCode = json["admin_currency_code"].stringValue
        adminPaymentType = firstNonEmpty(["admin_payment_type", "payment_settings"])
        banner = parseEnableString(["banner", "home_banner"])
        bannerData = [BannerDatumModel]()
        let rawBannerData = json["bannerData"]
        let bannerDataArray: [JSON]
        if rawBannerData.type == .array {
            bannerDataArray = rawBannerData.arrayValue
        } else if let str = rawBannerData.string,
                  let data = str.data(using: .utf8),
                  let parsed = try? JSON(data: data),
                  parsed.type == .array {
            bannerDataArray = parsed.arrayValue
        } else {
            bannerDataArray = []
        }
        for bannerDataJson in bannerDataArray {
            let value = BannerDatumModel(fromJson: bannerDataJson)
            bannerData.append(value)
        }
        block = json["block"].stringValue
        buynow = !json["buynow"].stringValue.isEmpty ? json["buynow"].stringValue : siteModes["buynowPaymentMode"].stringValue
        category = [CategoryModel]()
        let categoryArray = json["category"].arrayValue
        for categoryJson in categoryArray{
            let value = CategoryModel(fromJson: categoryJson)
            category.append(value)
        }
        chatTemplate = [ChatTemplateModel]()
        let chatTemplateArray = json["chat_template"].arrayValue
        for chatTemplateJson in chatTemplateArray{
            let value = ChatTemplateModel(fromJson: chatTemplateJson)
            chatTemplate.append(value)
        }
        distance = firstNonEmpty(["distance", "searchDistance"])
        distanceType = firstNonEmpty(["distance_type", "searchType"])
        emailVerification = json["email_verification"].stringValue
        exchange = !json["exchange"].stringValue.isEmpty ? json["exchange"].stringValue : siteModes["exchangePaymentMode"].stringValue
        facebookAppid = !json["facebook_appid"].stringValue.isEmpty ? json["facebook_appid"].stringValue : socialLogin["facebook"]["appid"].stringValue
        facebookSecret = !json["facebook_secret"].stringValue.isEmpty ? json["facebook_secret"].stringValue : socialLogin["facebook"]["secret"].stringValue
        givingAway = firstNonEmpty(["giving_away", "givingaway"])
        paidBanner = parseEnableString(["paid_banner", "paidbannerstatus"])
        let priceRangeJson = json["price_range"]
        if !priceRangeJson.isEmpty{
            priceRange = PriceRangeModel(fromJson: priceRangeJson)
        }
        promotion = firstNonEmpty(["promotion", "promotionStatus"])
        siteMaintenance = firstNonEmpty(["site_maintenance", "site_maintenance_mode"])
        siteMaintenanceText = firstNonEmpty(["site_maintenance_text", "maintenance_text"])
        stripePublicKey = json["stripePublicKey"].stringValue
        socketUrl = json["socket_url"].stringValue
        googleAds = json["google_ads"].stringValue
        googleAdsAndroid = json["google_ads_android"].stringValue
        mapboxToken = json["mapbox_token"].stringValue
        googleAdsIos = json["google_ads_ios"].stringValue
        apprtcUrl = json["apprtc_url"].stringValue
        interestitialKeyIos = json["interstitial_ad_key"].stringValue
        logo_imageurl = json["logo_imageurl"].stringValue
        
        // Live AdSense & Interstitial mappings
        adsenseEnable = json["adsenseEnable"].intValue
        if adsenseEnable == 0 && json["google_ads_mobile"].exists() {
            if parseBoolFlag(json["google_ads_mobile"]) {
                adsenseEnable = 1
            }
        }
        admobBannerId = firstNonEmpty(["admob_banner_id", "google_ad_client_mobile"])
        if googleAdsIos.isEmpty { googleAdsIos = admobBannerId }
        if googleAds.isEmpty { googleAds = (adsenseEnable == 1) ? "enable" : "disable" }
        admobNativeStatus = json["admob_native_status"].exists() ? json["admob_native_status"].intValue : (parseBoolFlag(json["native_ad"]) ? 1 : 0)
        admobNativeIdIos = firstNonEmpty(["admob_native_id_ios", "native_ad_ios"])
        industrialAdsEnabled = parseBoolFlag(json["industrial_ads_enabled"]) || parseBoolFlag(json["industrialads"])
        googleInterstitialAds = json["google_interstitial_ads"].stringValue
        if interestitialKeyIos.isEmpty { interestitialKeyIos = googleInterstitialAds }
        addProductInterstitialAds = json["add_product_interstitial_ads"].stringValue
        addProductInterstitialAdsKey = json["add_product_interstitial_ads_key"].stringValue
        postingNewAdInterstitialAds = json["posting_new_ad_interstitial_ads"].stringValue
        postingNewAdInterstitialAdsKey = json["posting_new_ad_interstitial_ads_key"].stringValue
        
        // Location, Sorting & Filter defaults
        ownDataApiOnly = parseBoolFlag(json["own_data_api_only"])
        googleApiFallback = parseBoolFlag(json["google_api_fallback"])
        let rawLocApiType = json["location_api_type"].exists() ? json["location_api_type"].intValue : 1
        if ownDataApiOnly {
            // Android LocationHandlerUtils: Own-data-only wins when both flags are true
            locationApiType = 1
        } else if googleApiFallback {
            locationApiType = 2
        } else {
            locationApiType = rawLocApiType
        }
        customLocationApiUrl = json["custom_location_api_url"].stringValue
        managedCountries = json["managed_countries"].arrayValue.map { $0.stringValue }
        whitelistedCountries = !json["whitelisted_countries"].arrayValue.isEmpty
            ? json["whitelisted_countries"].arrayValue.map { $0.stringValue }
            : json["mobile_login_whitelisted_countries"].arrayValue.map { $0.stringValue }
        let filterDistVal = firstNonEmpty(["admin_filterdistance", "filter_distance_value", "filter_distance", "distance_filter"])
        adminFilterDistance = filterDistVal.isEmpty ? distance : filterDistVal
        distanceSliderEnable = json["distance_slider_enable"].stringValue.lowercased() != "false"
        showLocationPop = json["show_location_pop"].stringValue
        let rawLocSort = json["location_sort"].stringValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        locationSort = (rawLocSort == "1" || rawLocSort == "enable" || rawLocSort == "true") ? "enable" : rawLocSort
        nearbymeHomepage = parseBoolFlag(json["nearbyme_homepage"])
        let postedShow = json["posted_time_enable"].exists() ? json["posted_time_enable"] : json["posted_time_show"]
        postedTimeEnable = postedShow.stringValue.lowercased() != "false" && postedShow.stringValue.lowercased() != "disable"
        defaultState = json["default_State"].stringValue
        
        // Post image limits & social login visibility toggles
        let freeLimit = json["free_post_limit"].exists() ? json["free_post_limit"].intValue : json["ad_limit"].intValue
        if freeLimit > 0 { freePostLimit = freeLimit }
        let paidLimit = json["paid_post_limit"].exists() ? json["paid_post_limit"].intValue : json["upload_paid_image_count"].intValue
        paidPostLimit = paidLimit > 0 ? paidLimit : freePostLimit

        if !socialLogin.isEmpty {
            if socialLogin["google"].exists() { googleLoginEnabled = parseBoolFlag(socialLogin["google"]) }
            if socialLogin["facebook"].exists() { facebookLoginEnabled = parseBoolFlag(socialLogin["facebook"]) }
            if socialLogin["phoneLogin"].exists() { phoneLoginEnabled = !socialLogin["phoneLogin"].stringValue.isEmpty && socialLogin["phoneLogin"].stringValue.lowercased() != "disable" }
            if socialLogin["truecaller"].exists() { truecallerLoginEnabled = parseBoolFlag(socialLogin["truecaller"]) }
        }
        // Flat live admindatas keys (e.g. "googlelogin": "enable", "facebooklogin": "disable", "phoneLogin": "enable", "truecallerlogin": "disable")
        if json["googlelogin"].exists() { googleLoginEnabled = parseBoolFlag(json["googlelogin"]) }
        if json["facebooklogin"].exists() { facebookLoginEnabled = parseBoolFlag(json["facebooklogin"]) }
        if json["phoneLogin"].exists() { phoneLoginEnabled = parseBoolFlag(json["phoneLogin"]) }
        if json["truecallerlogin"].exists() { truecallerLoginEnabled = parseBoolFlag(json["truecallerlogin"]) }
        
        // Payment gateway settings (Razorpay & PayUMoney, including camelCase flat aliases)
        let razorSettings = json["razorpay_settings"]
        razorpaymentKey = !json["razorpayment_key"].stringValue.isEmpty ? json["razorpayment_key"].stringValue : razorSettings["razorpay_keyid"].stringValue
        let payuSettings = json["payumoney_settings"]
        let parsedPayuMode = !json["payu_mode"].stringValue.isEmpty ? json["payu_mode"].stringValue :
            (!payuSettings["payu_mode"].stringValue.isEmpty ? payuSettings["payu_mode"].stringValue : payuSettings["payumoneyType"].stringValue)
        if !parsedPayuMode.isEmpty { payuMode = parsedPayuMode }
        payuMerchantId = !json["payu_merchant_id"].stringValue.isEmpty ? json["payu_merchant_id"].stringValue :
            (!payuSettings["payu_merchant_id"].stringValue.isEmpty ? payuSettings["payu_merchant_id"].stringValue : payuSettings["payumoneyMerchantId"].stringValue)
        payuMerchantKey = !json["payu_merchant_key"].stringValue.isEmpty ? json["payu_merchant_key"].stringValue :
            (!payuSettings["payu_merchant_key"].stringValue.isEmpty ? payuSettings["payu_merchant_key"].stringValue : payuSettings["payumoneyMerchantKey"].stringValue)
        payuMerchantSalt = !json["payu_merchant_salt"].stringValue.isEmpty ? json["payu_merchant_salt"].stringValue :
            (!payuSettings["payu_merchant_salt"].stringValue.isEmpty ? payuSettings["payu_merchant_salt"].stringValue : payuSettings["payumoneyMerchantSalt"].stringValue)
        payuMerchantSaltV2 = !json["payu_merchant_saltV2"].stringValue.isEmpty ? json["payu_merchant_saltV2"].stringValue :
            (!payuSettings["payu_merchant_saltV2"].stringValue.isEmpty ? payuSettings["payu_merchant_saltV2"].stringValue : payuSettings["payumoneyMerchantSaltv2"].stringValue)
        if !json["ios_surl"].stringValue.isEmpty { iosSurl = json["ios_surl"].stringValue }
        if !json["ios_furl"].stringValue.isEmpty { iosFurl = json["ios_furl"].stringValue }
        defaultPhonenumber = json["default_phonenumber"].stringValue
        
        // Chat security keywords & VerifyKit
        chatSecurity = json["chat_security"].arrayValue.map { $0.stringValue }
        phoneloginoption = !json["phoneloginoption"].stringValue.isEmpty ? json["phoneloginoption"].stringValue : socialLogin["phoneLogin"].stringValue
        verifykitClientKey = json["verifykit_client_key"].stringValue
        verifykitClientSecretKey = json["verifykit_client_secret_key"].stringValue
        verifykitDeeplink = json["verifykit_deeplink"].stringValue
        verifykitBlockManualOtp = parseBoolFlag(json["verifykit_manual_block"])
        expiredSoldOption = firstNonEmpty(["expired_sold_option", "expire_sold_view"])
        
        let privacyContentJson = json["privacy_content"]
        if !privacyContentJson.isEmpty {
            privacyContent = PrivacyContentModel(fromJson: privacyContentJson)
        } else if !json["popup_title"].stringValue.isEmpty || !json["popup_content"].stringValue.isEmpty {
            privacyContent = PrivacyContentModel(fromJson: json)
        }
        
        // Location feature mode configuration (normalize Android "0"/"1"/"2" or string labels including "ad"/"ads"/"adsense")
        let rawGoogleMap = firstNonEmpty(["googlemap", "googleMap"]).trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch rawGoogleMap {
        case "0", "map", "enable": googlemap = "enable"
        case "1", "image": googlemap = "image"
        case "2", "ad", "ads", "adsense", "video": googlemap = "adsense"
        default: googlemap = rawGoogleMap
        }
        googlemapKey = firstNonEmpty(["googlemap_key", "googleapikey"])
        redirectUrl = firstNonEmpty(["redirect_url", "map_image_redirect_url"])
    }
      
}
 

class PriceRangeModel{

    var afterDecimalNotation : String!
    var beforeDecimalNotation : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        afterDecimalNotation = json["after_decimal_notation"].stringValue
        beforeDecimalNotation = json["before_decimal_notation"].stringValue
    }

}
class ChatTemplateModel {

    var name : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        name = json["name"].stringValue
    }

}
class CategoryModel {

    var categoryId : Int!
    var categoryImg : String!
    var categoryName : String!
    var subcategory : [SubcategoryModel]!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        categoryId = json["category_id"].intValue
        categoryImg = json["category_img"].stringValue
        categoryName = json["category_name"].stringValue
        subcategory = [SubcategoryModel]()
        let subcategoryArray = json["subcategory"].arrayValue
        for subcategoryJson in subcategoryArray{
            let value = SubcategoryModel(fromJson: subcategoryJson)
            subcategory.append(value)
        }
    }

}
class SubcategoryModel: Equatable{

    var subId : Int!
    var subName : String!
    var childCategory : [ChildCategoryModel]!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        subId = json["sub_id"].intValue
        subName = json["sub_name"].stringValue
        childCategory = [ChildCategoryModel]()
        let childCategoryArray = json["child_category"].arrayValue
        for childCategoryJson in childCategoryArray{
            let value = ChildCategoryModel(fromJson: childCategoryJson)
            childCategory.append(value)
        }
    }
    static func ==(lhs: SubcategoryModel, rhs: SubcategoryModel) -> Bool {
        return lhs.subId == rhs.subId && lhs.subName == rhs.subName
    }
}
class ChildCategoryModel{

    var childId : Int!
    var childName : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        childId = json["child_id"].intValue
        childName = json["child_name"].stringValue
    }
}

class BannerDatumModel{

    var bannerImage : String!
    var bannerURL : String!
    var bannerTittle : String!
    var bannerContent : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        bannerImage = json["bannerImage"].stringValue
        bannerURL = json["bannerURL"].stringValue
        bannerTittle = json["bannerTitle"].stringValue
        bannerContent = json["bannerContent"].stringValue
    }

}

class PrivacyContentModel {
    
    var content : String!
    var title : String!
    
    init(fromJson json: JSON!) {
        if json.isEmpty {
            return
        }
        content = json["content"].stringValue
        title = json["title"].stringValue
    }
}

class GetCountModel{

    var chatCount : Int!
    var notificationCount : Int!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        chatCount = json["result"]["chatCount"].intValue
        notificationCount = json["result"]["notificationCount"].intValue
        status = json["status"].boolValue
    }
}
