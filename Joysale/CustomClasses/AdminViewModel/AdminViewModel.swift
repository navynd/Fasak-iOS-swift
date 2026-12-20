//
//  AdminViewModel.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 17/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import Foundation
import UIKit
import SwiftyJSON
import Alamofire
import GoogleMobileAds

/// Shared helper to preload and present Google AdMob Interstitial ads without retry loops.
final class InterstitialAdManager: NSObject, GADFullScreenContentDelegate {
    static let shared = InterstitialAdManager()
    private var interstitialAd: GADInterstitialAd?
    private var presentingAd: GADInterstitialAd?
    private var isLoading = false
    private var lastAdUnitID: String?
    private var dismissCompletion: (() -> Void)?

    func preload(unitID: String? = nil) {
        let adUnit = (unitID?.isEmpty == false) ? unitID! : INTERESTITIAL_KEY
        guard !adUnit.isEmpty, !isLoading, interstitialAd == nil, presentingAd == nil else { return }
        lastAdUnitID = adUnit
        isLoading = true
        GADInterstitialAd.load(withAdUnitID: adUnit, request: GADRequest()) { [weak self] ad, error in
            guard let self = self else { return }
            self.isLoading = false
            if let error = error {
                print("Interstitial preload failed: \(error.localizedDescription)")
                return
            }
            self.interstitialAd = ad
            self.interstitialAd?.fullScreenContentDelegate = self
        }
    }

    func presentIfEnabled(from viewController: UIViewController?, unitID: String? = nil, featureEnabled: Bool = true, onDismiss: (() -> Void)? = nil) {
        let admin = ADMIN_VIEW_MODEL.adminModel?.result
        let globallyEnabled = (admin?.industrialAdsEnabled ?? false) ||
            ((admin?.adsenseEnable ?? 0) == 1) ||
            ((admin?.googleAds ?? "").lowercased() == "enable") ||
            !(admin?.interestitialKeyIos ?? "").isEmpty ||
            !(unitID ?? "").isEmpty
        guard featureEnabled && globallyEnabled else {
            DispatchQueue.main.async { onDismiss?() }
            return
        }

        let adUnit = (unitID?.isEmpty == false) ? unitID! : INTERESTITIAL_KEY
        guard !adUnit.isEmpty, let hostVC = viewController else {
            DispatchQueue.main.async { onDismiss?() }
            return
        }

        // Never drop a navigation callback if another interstitial is already on screen.
        guard presentingAd == nil else {
            DispatchQueue.main.async { onDismiss?() }
            return
        }

        lastAdUnitID = adUnit

        if let readyAd = interstitialAd {
            interstitialAd = nil
            presentAd(readyAd, from: hostVC, onDismiss: onDismiss)
            return
        }

        guard !isLoading else {
            DispatchQueue.main.async { onDismiss?() }
            return
        }
        isLoading = true
        GADInterstitialAd.load(withAdUnitID: adUnit, request: GADRequest()) { [weak self, weak hostVC] ad, error in
            DispatchQueue.main.async {
                guard let self = self else {
                    onDismiss?()
                    return
                }
                self.isLoading = false
                guard let ad = ad, error == nil, let presenter = hostVC, presenter.viewIfLoaded?.window != nil else {
                    onDismiss?()
                    return
                }
                self.presentAd(ad, from: presenter, onDismiss: onDismiss)
            }
        }
    }

    private func presentAd(_ ad: GADInterstitialAd, from hostVC: UIViewController, onDismiss: (() -> Void)?) {
        guard hostVC.viewIfLoaded?.window != nil, hostVC.presentedViewController == nil else {
            print("Interstitial skipped: host cannot present right now")
            DispatchQueue.main.async { onDismiss?() }
            return
        }
        do {
            try ad.canPresent(fromRootViewController: hostVC)
        } catch {
            print("Interstitial cannot present: \(error.localizedDescription)")
            DispatchQueue.main.async { onDismiss?() }
            return
        }
        presentingAd = ad
        dismissCompletion = onDismiss
        ad.fullScreenContentDelegate = self
        ad.present(fromRootViewController: hostVC)
    }

    private func finishPresentationAndContinue() {
        let cb = dismissCompletion
        let unitToPreload = lastAdUnitID
        dismissCompletion = nil
        presentingAd = nil
        DispatchQueue.main.async {
            cb?()
            self.preload(unitID: unitToPreload)
        }
    }

    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("Interstitial dismissed -> running completion")
        finishPresentationAndContinue()
    }

    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("Interstitial failed to present: \(error.localizedDescription)")
        finishPresentationAndContinue()
    }
}

class AdminViewModel {
    
    let delegate = UIApplication.shared.delegate as! AppDelegate
    var adminModel: AdminDataModel?
    var productBeforeModel: ProductBeforeAddDataModel?
    var profileModel: ProfileModel?
    var getCountModel: GetCountModel?
    var postProductModel: FreePostModel?
    var subcribeDetailModel: SubscribeModel?
    var foraccesstoken: LoginModel?
    var signupModel: SignupModel?
    var addressListModel: AddressListModel?
    var ratingModel: RatingModel?

    public func getAdminData(onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        var parameter: [String: Any] = ["lang_type": DEFAULT_LANGUAGE_CODE]
        if let uid = UserDefaultModule.shared.getUserData()?.user_id, !uid.isEmpty {
            parameter["user_id"] = uid
        }
    
        CallParsingFunction().postDataCall(subURl: ADMIN_DATAS_URL, params: parameter, onSuccess: { (response) in
            print("12>>\(response)")
            let rootClass = AdminDataModel.init(fromJson: response)
            self.adminModel = rootClass
            if rootClass.status == true, let result = self.adminModel?.result {
                BUYNOW_MODEL_FLAG = (result.buynow ?? "").lowercased() == "enable"
                PROMOTION_FLAG = (result.promotion ?? "").lowercased() == "enable"
                EXCHANGE_MODEL_FLAG = (result.exchange ?? "").lowercased() == "enable"
                PAID_BANNER_FLAG = (result.paidBanner ?? "").lowercased() == "enable"
                let bannerUnit = !result.admobBannerId.isEmpty ? result.admobBannerId : (result.googleAdsIos ?? "")
                let interstitialUnit = !result.googleInterstitialAds.isEmpty ? result.googleInterstitialAds : (result.interestitialKeyIos ?? "")
                BANNNER_ID = bannerUnit
                INTERESTITIAL_KEY = interstitialUnit
                InterstitialAdManager.shared.preload(unitID: interstitialUnit)
                MAPBOXACCESSTOKEN = (result.mapboxToken ?? "")
                APP_RTC_URL = (result.apprtcUrl ?? "")
                if !result.customLocationApiUrl.isEmpty {
                    CUSTOM_LOCATION_API_URL = result.customLocationApiUrl
                }
                // Only hydrate Google Maps keys when Option 2 (or non-1) is enabled
                if result.locationApiType != 1 {
                    let adminMapKey = result.googlemapKey ?? ""
                    if adminMapKey.hasPrefix("AIza") {
                        GOOGLE_API_KEY = adminMapKey
                        GOOGLE_MAP_API_KEY = adminMapKey
                        GOOGLE_MANUAL_API_KEY = adminMapKey
                    }
                    self.delegate.configureGoogleMapsIfAllowed()
                } else {
                    GOOGLE_API_KEY = ""
                    GOOGLE_MAP_API_KEY = ""
                    GOOGLE_MANUAL_API_KEY = ""
                }
                if result.siteMaintenance == "enable" {
                    self.delegate.window?.rootViewController?.dismiss(animated: false, completion: nil)
                    self.delegate.initVC(initialView: SiteMaintananceViewController())
                } else {
                    success(true)
                }
            } else {
                success(false)
            }
            
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    public func getBannerdata(onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        
    }
    public func getCategoryData(onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        
        let parameter: [String: Any] = ["lang_type":DEFAULT_LANGUAGE_CODE]
    
        CallParsingFunction().postDataCall(subURl: GET_CATEGORY_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = AdminDataModel.init(fromJson: response)
            success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    public func productBeforeAddData(lang_code: String = "", onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        
        let parameter: [String: Any] = ["lang_type":DEFAULT_LANGUAGE_CODE]
    
        CallParsingFunction().postDataCall(subURl: PRODUCT_BEFORE_ADD_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = ProductBeforeAddDataModel.init(fromJson: response)
            self.productBeforeModel = rootClass
            success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }

    public func getShippingAddressAct(user_id: String, item_id: String,  onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = ["user_id":user_id, "item_id": item_id]
        CallParsingFunction().postDataCall(subURl: GET_SHIPPING_ADDRESS_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = AddressListModel.init(fromJson: response)
            self.addressListModel = rootClass
            success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    public func reviewDetails(user_id: String, item_id: String, onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = ["user_id":user_id, "item_id": item_id]
        CallParsingFunction().postDataCall(subURl: REVIEW_DETAILS, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = RatingModel.init(fromJson: response)
            self.ratingModel = rootClass
            success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
  
    public func getProfileData(user_id: String,user_name: String,profile_id: String,type: String, onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        
        var parameter: [String: Any] = ["user_id":user_id, "user_name":user_name,"profile_id":profile_id]
        
        if type == "chat"{
             parameter["type"] = type
        }else{

        }

        CallParsingFunction().postDataCall(subURl: GET_PROFILE_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = ProfileModel.init(fromJson: response)
            self.profileModel = rootClass
            //UserDefaultModule.shared.setAccessToken(token1: self.foraccesstoken?.token ?? "")
            success(self.profileModel?.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    public func getSubscriData(user_id: String, onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
       
       let parameter: [String: Any] = ["user_id":user_id]
        CallParsingFunction().postDataCall(subURl: subscribe_URL, params: parameter, onSuccess: { (response) in
           print(response)
           let rootClass = SubscribeModel.init(fromJson: response)
            self.subcribeDetailModel = rootClass
           success(self.subcribeDetailModel?.status ?? false)
            print(rootClass)
          }) { (error) in
           failure(error?.localizedDescription ?? "")
       }
   }
     public func getProfileDetailCount(user_id: String, onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        
        let parameter: [String: Any] = ["user_id":user_id]
    
        CallParsingFunction().postDataCall(subURl: POST_DETAILS_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = FreePostModel.init(fromJson: response)
            self.postProductModel = rootClass
            success(self.postProductModel?.status ?? false)
         }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
   
    public func loadLocationData(address: String, onSuccess success: @escaping (JSON) -> Void, onFailure failure: @escaping (String) -> Void) {
        guard (self.adminModel?.result.locationApiType ?? 1) != 1, !GOOGLE_MANUAL_API_KEY.isEmpty else {
            failure("Google Geocoding disabled in Option 1 (Own Data API)")
            return
        }
        let parameter: [String: Any] = ["address": address, "key": GOOGLE_MANUAL_API_KEY]
        CallParsingFunction().getDataCall(subURl: GOOGLE_URL, params: parameter, onSuccess: { (response) in
            print(response)
            success(response)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    public func loadNotification(onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        UDID = (UIDevice.current.identifierForVendor?.uuidString ?? "")
        let parameter: [String: Any] = ["deviceId": UDID, "userid": UserDefaultModule.shared.getUserData()?.user_id ?? "", "devicetype": "0", "deviceToken": (UserDefaultModule.shared.getFCMToken() ?? ""), "devicemode": DEVICE_MODE, "lang_type": DEFAULT_LANGUAGE_CODE, "device_name": "iPhone", "device_model": UIDevice.current.localizedModel, "device_os": UIDevice.current.systemVersion, "voip_token": (UserDefaultModule.shared.getPushToken() ?? "")]
        CallParsingFunction().postDataCall(subURl: ADD_DEVICE_ID_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = ProfileModel.init(fromJson: response)
            success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    public func getCountData(onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = ["user_id": UserDefaultModule.shared.getUserData()?.user_id ?? ""]
        CallParsingFunction().postDataCall(subURl: GET_COUNT_DETAILS_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = GetCountModel.init(fromJson: response)
            self.getCountModel = rootClass
            success(rootClass.status)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    public func resetBadge(deviceToken: String) {
        let parameter: [String: Any] = ["deviceToken": deviceToken]
        CallParsingFunction().postDataCall(subURl: RESET_BADGE_URL, params: parameter, onSuccess: { (response) in
            print(response)
        }) { (error) in
        }
    }
    public func pushSignout() {
        let parameter: [String: Any] = ["deviceId": UDID]
        CallParsingFunction().postDataCall(subURl: PUSH_SIGNOUT_URL, params: parameter, onSuccess: { (response) in
            print(response)
        }) { (error) in
        }
    }
//    public func deleteAccount(user_id: String) {
//        let parameter: [String: Any] = ["user_id": user_id]
//        let loginType = UserDefaultModule.shared.getType()
//        print("loginType check \(loginType)")
//        if loginType == "Apple" {
//            let urlString = "https://appleid.apple.com/auth/revoke"
//                    let url = NSURL(string: urlString)!
//
//                    let paramString: [String : Any] = [
//                        "client_id": UserDefaultModule.shared.getClientId()!,
//                        "client_secret": UserDefaultModule.shared.getClientSecret()!,
//                        "token": UserDefaultModule.shared.getAccesssToken()!,
//                        "token_type_hint": UserDefaultModule.shared.getTokenType()!
//                    ]
//
//            print("BASE URL : \(url)")
//            print("PARAMS : \(paramString)")
//
//                    let request = NSMutableURLRequest(url: url as URL)
//                    request.httpMethod = "POST"
//                    request.httpBody = try? JSONSerialization.data(withJSONObject:paramString, options: [.prettyPrinted])
//                    request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
//            //                request.setValue("application/json", forHTTPHeaderField: "Accept")
//
//
//                    let task =  URLSession.shared.dataTask(with: request as URLRequest)  { (data, response, error) in
//                        print("checking the apple response \(response)")
//                            guard
//                                let response = response as? HTTPURLResponse,
//                                error == nil
//                            else {                                                               // check for fundamental networking error
//                                print("error", error ?? URLError(.badServerResponse))
//                                return
//                            }
//
//                            guard (200 ... 299) ~= response.statusCode else {                    // check for http errors
//                                print("statusCode should be 2xx, but is \(response.statusCode)")
//                                print("response = \(response)")
//                                return
//                            }
//
//
//                        if let error = error {
//                            print(error)
//                        }else{
//                            print("deleted accont")
//                            UserDefaultModule.shared.setType(key: "")
//                        }
//                    }
//                    task.resume()
//
//        } else {
//            CallParsingFunction().postDataCall(subURl: DELETE_ACCOUNT, params: parameter, onSuccess: { (response) in
//                print("printing the delete response \(response)")
//                let profilePage = ProfileViewController()
//                let rootClass = SignupModel.init(fromJson: response)
//                self.signupModel = rootClass
//                if rootClass.status == true {
//                    let fcmToken = UserDefaultModule.shared.getFCMToken()
//                    let voipToken = UserDefaultModule.shared.getPushToken()
//                    let appFirst = UserDefaultModule.shared.getAppFirst()
//                    let appLanguage = UserDefaultModule.shared.getAppLanguage()
//                    let domain = Bundle.main.bundleIdentifier
//                    UserDefaults.standard.removePersistentDomain(forName: domain ?? "")
//                    UserDefaults.standard.synchronize()
//                    UserDefaultModule.shared.setAppFirst(appFirst)
//                    UserDefaultModule.shared.setFCMToken(fcm_token: fcmToken ?? "")
//                    UserDefaultModule().setAppLanguage(language: appLanguage)
//                    UserDefaults.standard.set(APP_RTC_URL, forKey: "web_rtc_web")
//                    UserDefaultModule().setPushToken(fcm_token: voipToken ?? "")
//                    self.delegate.initVC(initialView: InitialViewController())
//                    let messageAlert = UIAlertController(title: getLanguage["alert"], message: rootClass.message, preferredStyle: .alert)
//                    messageAlert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
//                    profilePage.present(messageAlert, animated: true, completion: nil)
//                } else {
//                    let messageAlert = UIAlertController(title: getLanguage["alert"], message: rootClass.message, preferredStyle: .alert)
//                    messageAlert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
//                    profilePage.present(messageAlert, animated: true, completion: nil)
//                }
//            }) { (error) in
//            }
//            print("No acccount deleted .........")
//        }
//
//    }
}
