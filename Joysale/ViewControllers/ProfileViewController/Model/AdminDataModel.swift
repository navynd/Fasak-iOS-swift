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
        let resultJson = json["result"]
        if !resultJson.isEmpty{
            result = AdminResultModel(fromJson: resultJson)
        } else if json["status"].exists() {
            result = AdminResultModel(fromJson: json)
        }
        status = json["status"].boolValue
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
     
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        adminCurrencyCode = json["admin_currency_code"].stringValue
        adminPaymentType = json["admin_payment_type"].stringValue
        banner = json["banner"].stringValue
        bannerData = [BannerDatumModel]()
        let bannerDataArray = json["bannerData"].arrayValue
        for bannerDataJson in bannerDataArray{
            let value = BannerDatumModel(fromJson: bannerDataJson)
            bannerData.append(value)
        }
        block = json["block"].stringValue
        buynow = json["buynow"].stringValue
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
        distance = json["distance"].stringValue
        distanceType = json["distance_type"].stringValue
        emailVerification = json["email_verification"].stringValue
        exchange = json["exchange"].stringValue
        facebookAppid = json["facebook_appid"].stringValue
        facebookSecret = json["facebook_secret"].stringValue
        givingAway = json["giving_away"].stringValue
        paidBanner = json["paid_banner"].stringValue
        let priceRangeJson = json["price_range"]
        if !priceRangeJson.isEmpty{
            priceRange = PriceRangeModel(fromJson: priceRangeJson)
        }
        promotion = json["promotion"].stringValue
        siteMaintenance = json["site_maintenance"].stringValue
        siteMaintenanceText = json["site_maintenance_text"].stringValue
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
            let mob = json["google_ads_mobile"].stringValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if mob == "enable" || mob == "1" || mob == "true" || json["google_ads_mobile"].intValue == 1 || json["google_ads_mobile"].boolValue {
                adsenseEnable = 1
            }
        }
        admobBannerId = !json["admob_banner_id"].stringValue.isEmpty ? json["admob_banner_id"].stringValue : json["google_ad_client_mobile"].stringValue
        if googleAdsIos.isEmpty { googleAdsIos = admobBannerId }
        if googleAds.isEmpty { googleAds = (adsenseEnable == 1) ? "enable" : "disable" }
        admobNativeStatus = json["admob_native_status"].intValue
        admobNativeIdIos = json["admob_native_id_ios"].stringValue
        industrialAdsEnabled = json["industrial_ads_enabled"].stringValue.lowercased() == "true" ||
            json["industrial_ads_enabled"].boolValue ||
            json["industrialads"].stringValue.lowercased() == "enable" ||
            json["industrialads"].stringValue == "1" ||
            json["industrialads"].boolValue
        googleInterstitialAds = json["google_interstitial_ads"].stringValue
        if interestitialKeyIos.isEmpty { interestitialKeyIos = googleInterstitialAds }
        addProductInterstitialAds = json["add_product_interstitial_ads"].stringValue
        addProductInterstitialAdsKey = json["add_product_interstitial_ads_key"].stringValue
        postingNewAdInterstitialAds = json["posting_new_ad_interstitial_ads"].stringValue
        postingNewAdInterstitialAdsKey = json["posting_new_ad_interstitial_ads_key"].stringValue
        
        // Location, Sorting & Filter defaults
        let ownFlagVal = json["own_data_api_only"]
        ownDataApiOnly = ownFlagVal.boolValue || ["true", "1", "enable", "yes", "on"].contains(ownFlagVal.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased())
        let fallbackFlagVal = json["google_api_fallback"]
        googleApiFallback = fallbackFlagVal.boolValue || ["true", "1", "enable", "yes", "on"].contains(fallbackFlagVal.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased())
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
        whitelistedCountries = json["whitelisted_countries"].arrayValue.map { $0.stringValue }
        let filterDistVal = !json["admin_filterdistance"].stringValue.isEmpty ? json["admin_filterdistance"].stringValue :
            (!json["filter_distance_value"].stringValue.isEmpty ? json["filter_distance_value"].stringValue : json["filter_distance"].stringValue)
        adminFilterDistance = filterDistVal.isEmpty ? distance : filterDistVal
        distanceSliderEnable = json["distance_slider_enable"].stringValue.lowercased() != "false"
        showLocationPop = json["show_location_pop"].stringValue
        locationSort = json["location_sort"].stringValue
        nearbymeHomepage = json["nearbyme_homepage"].stringValue.lowercased() == "true" || json["nearbyme_homepage"].boolValue
        postedTimeEnable = json["posted_time_enable"].stringValue.lowercased() != "false"
        defaultState = json["default_State"].stringValue
        
        // Payment gateway settings (Razorpay & PayUMoney)
        let razorSettings = json["razorpay_settings"]
        razorpaymentKey = !json["razorpayment_key"].stringValue.isEmpty ? json["razorpayment_key"].stringValue : razorSettings["razorpay_keyid"].stringValue
        let payuSettings = json["payumoney_settings"]
        let parsedPayuMode = !json["payu_mode"].stringValue.isEmpty ? json["payu_mode"].stringValue : payuSettings["payu_mode"].stringValue
        if !parsedPayuMode.isEmpty { payuMode = parsedPayuMode }
        payuMerchantId = !json["payu_merchant_id"].stringValue.isEmpty ? json["payu_merchant_id"].stringValue : payuSettings["payu_merchant_id"].stringValue
        payuMerchantKey = !json["payu_merchant_key"].stringValue.isEmpty ? json["payu_merchant_key"].stringValue : payuSettings["payu_merchant_key"].stringValue
        payuMerchantSalt = !json["payu_merchant_salt"].stringValue.isEmpty ? json["payu_merchant_salt"].stringValue : payuSettings["payu_merchant_salt"].stringValue
        payuMerchantSaltV2 = !json["payu_merchant_saltV2"].stringValue.isEmpty ? json["payu_merchant_saltV2"].stringValue : payuSettings["payu_merchant_saltV2"].stringValue
        if !json["ios_surl"].stringValue.isEmpty { iosSurl = json["ios_surl"].stringValue }
        if !json["ios_furl"].stringValue.isEmpty { iosFurl = json["ios_furl"].stringValue }
        defaultPhonenumber = json["default_phonenumber"].stringValue
        
        // Chat security keywords & VerifyKit
        chatSecurity = json["chat_security"].arrayValue.map { $0.stringValue }
        phoneloginoption = json["phoneloginoption"].stringValue
        verifykitClientKey = json["verifykit_client_key"].stringValue
        verifykitClientSecretKey = json["verifykit_client_secret_key"].stringValue
        verifykitDeeplink = json["verifykit_deeplink"].stringValue
        verifykitBlockManualOtp = json["verifykit_manual_block"].stringValue.lowercased() == "enable" || json["verifykit_manual_block"].boolValue
        expiredSoldOption = json["expired_sold_option"].stringValue
        
        let privacyContentJson = json["privacy_content"]
        if !privacyContentJson.isEmpty {
            privacyContent = PrivacyContentModel(fromJson: privacyContentJson)
        }
        
        // Location feature mode configuration (normalize Android "0"/"1"/"2" or string labels)
        let rawGoogleMap = json["googlemap"].stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        switch rawGoogleMap {
        case "0": googlemap = "enable"
        case "1": googlemap = "image"
        case "2": googlemap = "adsense"
        default: googlemap = rawGoogleMap
        }
        googlemapKey = json["googlemap_key"].stringValue
        redirectUrl = json["redirect_url"].stringValue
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
