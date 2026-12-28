//
//  AppDelegate.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 05/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//
import UIKit
import FBSDKCoreKit
import GoogleSignIn
import CoreLocation
import GoogleMaps
import GooglePlaces
import Stripe
import Firebase
import SwiftyJSON
import SafariServices
import FirebaseMessaging
import UserNotifications
import AVFoundation
import AVKit
import SDWebImage


@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
    var locationManager = CLLocationManager()
    var currentLoc: CLLocation!
    var currentLocation: CLPlacemark?
    lazy var geocoder = CLGeocoder()
    var navigationController = UINavigationController()
    var deviceTokenString = ""
    var newlanguagecodevalue = String()
    var chattranslate = String()
    var chattranslateCode = String()

    var roomId = ""
    
    // Additional properties to match Objective-C implementation
    var windowWidth: Float = 0
    var windowHeight: Float = 0
    var buynowModuleFlag = false
    var exchangeModuleFlag = false
    var promotionModuleFlag = false
    var addbannerModuleFlag = false
    var siteMaintenanceModuleFlag = false
    var payuTestFlag = false
    var googlemapFlag = false
    var adsenseFlag = false
    var imageFlag = false
    var camFlag = false
    var interstitialAdFlag = false
    var sortbyFlag = false
    var searchShowString = ""
    var redirectURL = ""
    var userIDArray = [String]()
    var userMobileNumber = ""
    var delegate_profile_billing_address = ""
    var payU_billing_address = ""
    var backact = false
    var callTag = false
    var numberTag = false
    var deleted_user = false
    var languageSelected = ""
    var languageDict = [String: String]()
    var tabViewControllerObj: TabbarController?
    

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        UserDefaults.standard.set(APP_RTC_URL, forKey: "web_rtc_web")
        windowWidth = Float(UIScreen.main.bounds.width)
        windowHeight = Float(UIScreen.main.bounds.height)
        
        NetStatus.shared.startMonitoring()
        
        // Keep persistent disk cache across launches with bounded memory/disk limits.
        SDImageCache.shared.config.maxMemoryCost = 64 * 1024 * 1024 // 64 MB
        SDImageCache.shared.config.maxDiskSize = 150 * 1024 * 1024  // 150 MB
        SDImageCache.shared.config.maxDiskAge = 60 * 60 * 24 * 7    // 7 days
        // Override point for customization after application launch.
        GIDConfiguration.init(clientID: GOOGLE_CLIENT_KEY)
        // Google Maps/Places API keys are NOT initialized unconditionally at launch to prevent background billing.
        // configureGoogleMapsIfAllowed() initializes them only when Admin location_api_type != 1.
        //        Settings.appID = "1679929528949335"
        FirebaseApp.configure()
        Messaging.messaging().delegate = self
        Utility.shared.configureLanguage()
        UserDefaults.standard.set([DEFAULT_LANGUAGE_CODE], forKey: "AppleLanguages")
        self.adminchecking()
        self.registerForPushNotification(application)
        if #unavailable(iOS 13.0) {
            self.window = UIWindow(frame: UIScreen.main.bounds)
            self.setInitialViewController()
        }
        
        if #available(iOS 15, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.titleTextAttributes = [
                .foregroundColor: UIColor.white,
                .font: UIFont(name: APP_FONT_REGULAR, size: 20) ?? UIFont.systemFont(ofSize: 20)
            ]
        
            //navigationController.navigationBar.tintColor = UIColor.red
            appearance.backgroundColor = UIColor(named: "AppThemeColor")
            appearance.shadowColor = .clear
            appearance.shadowImage = UIImage()
            UINavigationBar.appearance().standardAppearance = appearance
            UINavigationBar.appearance().scrollEdgeAppearance = appearance
            UINavigationBar.appearance().compactAppearance = appearance
            UINavigationBar.appearance().compactScrollEdgeAppearance = appearance
            UINavigationBar.appearance().barStyle = .black

            let tabAppearance = UITabBarAppearance()
            tabAppearance.configureWithOpaqueBackground()
            tabAppearance.backgroundColor = .white
            tabAppearance.shadowColor = .clear
            tabAppearance.shadowImage = nil
            UITabBar.appearance().standardAppearance = tabAppearance
            UITabBar.appearance().scrollEdgeAppearance = tabAppearance
            UITabBar.appearance().isTranslucent = false

            let toolbarAppearance = UIToolbarAppearance()
            toolbarAppearance.configureWithOpaqueBackground()
            toolbarAppearance.backgroundColor = .systemBackground
            UIToolbar.appearance().standardAppearance = toolbarAppearance
            UIToolbar.appearance().compactAppearance = toolbarAppearance
            UIToolbar.appearance().scrollEdgeAppearance = toolbarAppearance
            UIToolbar.appearance().compactScrollEdgeAppearance = toolbarAppearance
        }
        else {
            if #available(iOS 13.0, *) {
                let appearance = UINavigationBarAppearance()
                appearance.configureWithOpaqueBackground()
                appearance.titleTextAttributes = [
                    .foregroundColor: UIColor.white,
                    .font: UIFont(name: APP_FONT_REGULAR, size: 20) ?? UIFont.systemFont(ofSize: 20)
                ]
                UINavigationBar.appearance().scrollEdgeAppearance = appearance
                UINavigationBar.appearance().standardAppearance = appearance
                appearance.backgroundColor = UIColor(named: "AppThemeColor")
            }
        }
        // Navigation title color
        UINavigationBar.appearance().titleTextAttributes = [NSAttributedString.Key.font: UIFont(name: APP_FONT_REGULAR, size: 20) ?? UIFont.systemFont(ofSize: 20), NSAttributedString.Key.foregroundColor: UIColor(named: "whitecolor") ?? .black]
        ApplicationDelegate.shared.application(
            application,
            didFinishLaunchingWithOptions: launchOptions
        )
        return true
    }

    // MARK: - UISceneSession Lifecycle
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
        config.delegateClass = SceneDelegate.self
        return config
    }
    
    func configureGoogleMapsIfAllowed() {
        guard !GOOGLE_PLACES_SDK_INITIALIZED,
              (ADMIN_VIEW_MODEL.adminModel?.result.locationApiType ?? 1) != 1,
              !GOOGLE_MAP_API_KEY.isEmpty else {
            return
        }
        GMSServices.provideAPIKey(GOOGLE_MAP_API_KEY)
        GMSPlacesClient.provideAPIKey(GOOGLE_MAP_API_KEY)
        GOOGLE_PLACES_SDK_INITIALIZED = true
    }

    // MARK: - Admin Checking (similar to Objective-C implementation)
    func adminchecking() {
        // This method should load admin data and set module flags
        // Similar to the Objective-C adminchecking method
        self.loadAdminData()
    }
    
    // MARK: - Network Methods (similar to Objective-C implementation)
    func connectedToNetwork() -> Bool {
        return NetStatus.shared.isConnected
    }
    
    func networkError() {
        // Show network error alert similar to Objective-C
        DispatchQueue.main.async {
            let alert = UIAlertController(title: "Network Error", message: "Please check your internet connection", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            if let topViewController = self.window?.rootViewController {
                topViewController.present(alert, animated: true, completion: nil)
            }
        }
    }
    func setInitialViewController() {
        let filterVal = UserDefaultModule.shared.getFilterData()
        if filterVal.location != "" && filterVal.location.lowercased() != "worldwide" && filterVal.location.lowercased() != CURRENT_LOCATION.lowercased() {
            FILTER_DATA.city = filterVal.city
            FILTER_DATA.state = filterVal.state
            FILTER_DATA.country = filterVal.country
            FILTER_DATA.location = filterVal.location
            FILTER_DATA.lat = filterVal.lat
            FILTER_DATA.long = filterVal.long
        }
        else {
            FILTER_DATA.city = ""
            FILTER_DATA.state = ""
            FILTER_DATA.country = CURRENT_LOCATION
            FILTER_DATA.location = CURRENT_LOCATION
            FILTER_DATA.lat = ""
            FILTER_DATA.long = ""
            self.getCurrentLocation()
        }
        if let userData = UserDefaultModule.shared.getUserData()?.user_id, (userData != "") {
            self.initVC(initialView: TabbarController())
        }
        else{
            if UserDefaultModule.shared.getAppFirst() == false {
                self.initVC(initialView: HelpViewController())
            }
            else {
                self.initVC(initialView: TabbarController())
            }
        }
    }
    //MARK: Register for push notification
    func registerForPushNotification(_ application: UIApplication)  {
        if #available(iOS 10.0, *) {
            // For iOS 10 display notification (sent via APNS)
            UNUserNotificationCenter.current().delegate = self
            
            let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
            UNUserNotificationCenter.current().requestAuthorization(
                options: authOptions,
                completionHandler: {granted, error in
                })
        } else {
            let settings: UIUserNotificationSettings =
            UIUserNotificationSettings(types: [.alert, .badge, .sound], categories: nil)
            application.registerUserNotificationSettings(settings)
        }
        UIApplication.shared.registerForRemoteNotifications()

    }
    private func resolveActiveWindow() -> UIWindow? {
        if let window = self.window {
            return window
        }
        let windowScene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first(where: { $0.activationState == .foregroundActive })
            ?? UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first
        if let windowScene = windowScene {
            if let existing = windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first {
                self.window = existing
                return existing
            }
            let created = UIWindow(windowScene: windowScene)
            self.window = created
            return created
        }
        return nil
    }

    func initVC(initialView: UIViewController) {
        UserDefaultModule.shared.setFilterData(FILTER_DATA)
        self.getCurrentLocation()
        guard let activeWindow = resolveActiveWindow() else { return }
        if let tabBarController = activeWindow.rootViewController as? UITabBarController {
            tabBarController.selectedIndex = 0
        }
        self.navigationController = AppNavigationController(rootViewController: initialView)
        activeWindow.rootViewController = navigationController
        activeWindow.makeKeyAndVisible()
    }
    func setInitialViewController(initialView: UIViewController)
    {
        let vc = initialView
        guard let activeWindow = resolveActiveWindow() else { return }
        vc.modalPresentationStyle = .overFullScreen
        self.navigationController = AppNavigationController(rootViewController: initialView)
        activeWindow.rootViewController = self.navigationController
        activeWindow.makeKeyAndVisible()
    }
    func getCurrentLocation() {
        locationManager.requestWhenInUseAuthorization()
        locationManager.delegate = self
        if(CLLocationManager.authorizationStatus() == .authorizedWhenInUse ||
           CLLocationManager.authorizationStatus() == .authorizedAlways) {
            self.locationManager.startUpdatingLocation()
            currentLoc = locationManager.location
            if currentLoc != nil {
                print(currentLoc.coordinate.latitude)
                print(currentLoc.coordinate.longitude)
                FILTER_DATA.lat = "\(currentLoc.coordinate.latitude)"
                FILTER_DATA.long = "\(currentLoc.coordinate.longitude)"
            }
            else {
                // MARK: Location based personalization
                FILTER_DATA.lat = ""
                FILTER_DATA.long = ""
            }
            
        }
    }
    
    func loadAdminData() {
        
        let group = DispatchGroup()
        group.enter()
        
        ADMIN_VIEW_MODEL.getAdminData(onSuccess: { (success) in
            StripeAPI.defaultPublishableKey = (ADMIN_VIEW_MODEL.adminModel?.result.stripePublicKey ?? "")
            //            Stripe.setDefaultPublishableKey(ADMIN_VIEW_MODEL.adminModel?.result.stripePublicKey ?? "")
            
            // Set module flags similar to Objective-C implementation
            if let adminModel = ADMIN_VIEW_MODEL.adminModel?.result {
                self.buynowModuleFlag = (adminModel.buynow == "enable")
                self.exchangeModuleFlag = (adminModel.exchange == "enable")
                self.promotionModuleFlag = (adminModel.promotion == "enable")
                self.addbannerModuleFlag = (adminModel.paidBanner == "enable")
                self.siteMaintenanceModuleFlag = (adminModel.siteMaintenance == "enable")
                self.googlemapFlag = (adminModel.mapboxToken != "")
                self.adsenseFlag = (adminModel.adsenseEnable == 1 || adminModel.googleAds.lowercased() == "enable")
                self.interstitialAdFlag = (adminModel.industrialAdsEnabled && !adminModel.googleInterstitialAds.isEmpty) || (adminModel.interestitialKeyIos != "")
            }
            
            group.leave()
        }) { (failure) in
            group.leave()
        }
        group.enter()
        ADMIN_VIEW_MODEL.productBeforeAddData(onSuccess: { (success) in
            group.leave()
        }) { (failure) in
            group.leave()
        }
        group.notify(queue: DispatchQueue.main) {
            if ADMIN_VIEW_MODEL.productBeforeModel?.result != nil && ADMIN_VIEW_MODEL.adminModel?.result != nil{
                if FILTER_DATA.location != "" && FILTER_DATA.location.lowercased() != "worldwide" && !FILTER_DATA.isDistanceSlider {
                    let rule = FilterDataModel.distanceRule(for: FILTER_DATA.location)
                    FILTER_DATA.distance = rule.defaultKm
                    FILTER_DATA.isDistanceSlider = false
                    FILTER_DATA.distance_type = (ADMIN_VIEW_MODEL.adminModel?.result.distanceType ?? "km")
                }
            }
        }
    }
    // This method handles opening universal link URLs (e.g., "https://example.com/stripe_ios_callback", "https://fasak.page.link/...")
    func handleSceneContinueUserActivity(_ userActivity: NSUserActivity) -> Bool {
        if userActivity.activityType == NSUserActivityTypeBrowsingWeb, let url = userActivity.webpageURL {
            if StripeAPI.handleURLCallback(with: url) {
                return true
            }
            if handleDeepLinkURL(url) {
                return true
            }
        }
        return false
    }

    func handleSceneOpenURL(_ url: URL, sourceApplication: String? = nil, annotation: Any? = nil) -> Bool {
        if StripeAPI.handleURLCallback(with: url) {
            return true
        }
        if ApplicationDelegate.shared.application(UIApplication.shared, open: url, sourceApplication: sourceApplication, annotation: annotation) {
            return true
        }
        if GIDSignIn.sharedInstance.handle(url) {
            return true
        }
        if handleDeepLinkURL(url) {
            return true
        }
        return false
    }

    @discardableResult
    func handleDeepLinkURL(_ url: URL) -> Bool {
        let host = (url.host ?? "").lowercased()
        let scheme = (url.scheme ?? "").lowercased()
        guard host.contains("fasak.page.link") || host.contains("fasak.com") || scheme == "fasak.com" else {
            return false
        }
        if let itemId = extractItemId(from: url), !itemId.isEmpty {
            openItemDetailsFromDeepLink(itemId: itemId)
            return true
        }
        if host.contains("fasak.page.link") {
            // Resolve Firebase Dynamic Link redirect URL natively without deprecated DynamicLinks SDK
            var request = URLRequest(url: url)
            request.httpMethod = "HEAD"
            URLSession.shared.dataTask(with: request) { [weak self] _, response, _ in
                guard let self = self, let finalURL = response?.url,
                      let itemId = self.extractItemId(from: finalURL), !itemId.isEmpty else {
                    return
                }
                DispatchQueue.main.async {
                    self.openItemDetailsFromDeepLink(itemId: itemId)
                }
            }.resume()
            return true
        }
        return false
    }

    private func extractItemId(from url: URL) -> String? {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return nil }
        if let itemId = components.queryItems?.first(where: { $0.name == "item_id" })?.value, !itemId.isEmpty {
            return itemId
        }
        if let nestedLink = components.queryItems?.first(where: { $0.name == "link" })?.value,
           let nestedURL = URL(string: nestedLink),
           let nestedComponents = URLComponents(url: nestedURL, resolvingAgainstBaseURL: false),
           let itemId = nestedComponents.queryItems?.first(where: { $0.name == "item_id" })?.value, !itemId.isEmpty {
            return itemId
        }
        return nil
    }

    func openItemDetailsFromDeepLink(itemId: String) {
        let homeVM = HomeViewModel()
        let userId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
        homeVM.getItems(
            type: "search",
            price: "",
            search_key: "",
            category_id: "",
            subcategory_id: "",
            user_id: userId,
            item_id: itemId,
            seller_id: "",
            sorting_id: "1",
            offset: "0",
            limit: "1",
            posted_within: "",
            distance: "",
            distance_type: "",
            lang_type: DEFAULT_LANGUAGE_CODE,
            filters: "",
            product_condition: "",
            child_category_id: "",
            lon: "",
            lat: "",
            search_type: "",
            onSuccess: { [weak self] success in
                guard let self = self,
                      success,
                      let item = homeVM.getItemModel?.result?.items.first else { return }
                DispatchQueue.main.async {
                    guard let activeWindow = self.resolveActiveWindow() else { return }
                    let detailVC = ItemDetailsViewController()
                    detailVC.itemDetails = item
                    if let nav = activeWindow.rootViewController as? UINavigationController {
                        nav.pushViewController(detailVC, animated: true)
                    } else {
                        let tabbar = TabbarController()
                        self.navigationController = AppNavigationController(rootViewController: tabbar)
                        activeWindow.rootViewController = self.navigationController
                        activeWindow.makeKeyAndVisible()
                        self.navigationController.pushViewController(detailVC, animated: true)
                    }
                }
            },
            onFailure: { _ in }
        )
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool  {
        return handleSceneContinueUserActivity(userActivity)
    }
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        return handleSceneOpenURL(
            url,
            sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String,
            annotation: options[UIApplication.OpenURLOptionsKey.annotation]
        )
    }
    func applicationDidEnterBackground(_ application: UIApplication) {
        
        //        SocketIOManager.sharedInstance.disconnect()
    }
    func applicationDidBecomeActive(_ application: UIApplication) {
        self.getCurrentLocation()
        self.resetBadge()
        //        SocketIOManager.sharedInstance.establishConnection()
    }
    func resetBadge() {
        DispatchQueue.main.async {
            ADMIN_VIEW_MODEL.resetBadge(deviceToken: (UserDefaultModule.shared.getFCMToken() ?? ""))
        }
    }
    func applicationWillTerminate(_ application: UIApplication) {
        if (UserDefaultModule.shared.getUserData()?.user_id ?? "") == "" {
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
    }
    func applicationWillResignActive(_ application: UIApplication) {
        if (UserDefaultModule.shared.getUserData()?.user_id ?? "") == "" {
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
    }
}
extension AppDelegate: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location: CLLocation = manager.location else { return }
        fetchCityAndCountry(from: location) { city, country, error in
            guard let city = city, let country = country, error == nil else { return }
            print(city + ", " + country)
            self.locationManager.stopUpdatingLocation()
        }
    }
    func fetchCityAndCountry(from location: CLLocation, completion: @escaping (_ city: String?, _ country:  String?, _ error: Error?) -> ()) {
        CLGeocoder().reverseGeocodeLocation(location) { placemarks, error in
            if let placeMarker = placemarks?.first {
                self.currentLocation = placeMarker
                self.currentLoc = location
                if self.currentLoc != nil {
                    print("latt: location.coordinate.latitude")
                    print(location.coordinate.longitude)
                    FILTER_DATA.lat = "\(self.currentLoc.coordinate.latitude)"
                    FILTER_DATA.long = "\(self.currentLoc.coordinate.longitude)"
                }
                else {
                    // MARK: Location based personalization
                    FILTER_DATA.lat = ""
                    FILTER_DATA.long = ""
                }
                
            }
            completion(placemarks?.first?.locality,
                       placemarks?.first?.country,
                       error)
        }
    }
    // authorization status
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
        case CLAuthorizationStatus.restricted: break
        case CLAuthorizationStatus.denied: break
        case CLAuthorizationStatus.notDetermined:break
        default:
            locationManager.startUpdatingLocation()
        }
    }
}
extension AppDelegate: UNUserNotificationCenterDelegate,MessagingDelegate {
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        let FirebaseAuth = Auth.auth()
        if (FirebaseAuth.canHandleNotification(userInfo)){
            print(userInfo)
            completionHandler(.noData)
            return
        }
        print("UserInfo \(userInfo)")
        let notificationData = JSON(userInfo)
        print(" NOTIFICATION \(notificationData)")
        completionHandler(.newData)
    }

    private func notificationType(from jsonDict: JSON) -> String {
        let candidates = [
            jsonDict["gcm.notification.type"].stringValue,
            jsonDict["type"].stringValue,
            jsonDict["data"]["type"].stringValue
        ]
        for candidate in candidates {
            let clean = candidate.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !clean.isEmpty { return clean }
        }
        return ""
    }

    private func notificationSenderTitle(from jsonDict: JSON) -> String {
        let alertNode = jsonDict["aps", "alert"]
        if let alertStr = alertNode.string, !alertStr.isEmpty {
            return alertStr.components(separatedBy: " : ").first ?? alertStr
        }
        if let title = alertNode["title"].string, !title.isEmpty {
            return title
        }
        if let fullName = jsonDict["full_name"].string, !fullName.isEmpty {
            return fullName
        }
        return jsonDict["username"].stringValue
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let jsonDict = JSON(response.notification.request.content.userInfo)
        print("Print jsonDict \(jsonDict)")
        let dataDict = jsonDict["data"].exists() ? jsonDict["data"] : jsonDict
        let type = notificationType(from: jsonDict)
        let activeWindow = resolveActiveWindow()
        let chatTypes: Set<String> = ["normal", "message", "chat", "offerchat", "like"]
        let itemTypes: Set<String> = ["block", "expire", "approve", "promotion", "comment"]

        if chatTypes.contains(type) {
            let pageObj = TabbarController()
            pageObj.selectedIndex = 3
            pageObj.isFromNotification = true
            navigationController = AppNavigationController(rootViewController: pageObj)
            activeWindow?.rootViewController = navigationController
            activeWindow?.makeKeyAndVisible()

            let senderID = !dataDict["sender_id"].stringValue.isEmpty ? dataDict["sender_id"].stringValue :
                (!dataDict["userid"].stringValue.isEmpty ? dataDict["userid"].stringValue : dataDict["user_id"].stringValue)
            let chatID = dataDict["chat_id"].stringValue
            if !senderID.isEmpty || !chatID.isEmpty {
                let chatVC = ChatViewController()
                chatVC.receiverId = senderID
                chatVC.chatId = chatID
                chatVC.item_name = dataDict["item_name"].stringValue
                chatVC.item_Img = dataDict["item_image"].stringValue
                navigationController.pushViewController(chatVC, animated: true)
            }
        } else if type == "exchange" {
            let tabbar = TabbarController()
            navigationController = AppNavigationController(rootViewController: tabbar)
            activeWindow?.rootViewController = navigationController
            activeWindow?.makeKeyAndVisible()
            let exchangeVC = ExchangeListViewController()
            let redirectKey = dataDict["redirect_key"].stringValue.lowercased()
            if redirectKey == "accept" {
                exchangeVC.selectedIndex = 1
            } else if redirectKey == "cancel" || redirectKey == "decline" {
                exchangeVC.selectedIndex = 3
            } else {
                exchangeVC.selectedIndex = 0
            }
            navigationController.pushViewController(exchangeVC, animated: true)
        } else if itemTypes.contains(type), !dataDict["item_id"].stringValue.isEmpty {
            openItemDetailsFromDeepLink(itemId: dataDict["item_id"].stringValue)
        } else if type == "follow", !dataDict["userid"].stringValue.isEmpty {
            let tabbar = TabbarController()
            navigationController = AppNavigationController(rootViewController: tabbar)
            activeWindow?.rootViewController = navigationController
            activeWindow?.makeKeyAndVisible()
            let profileVC = ViewProfileViewController()
            profileVC.userId = dataDict["userid"].stringValue
            navigationController.pushViewController(profileVC, animated: true)
        } else {
            let pageObj = NotificationViewController()
            pageObj.isFromNotification = true
            navigationController = AppNavigationController(rootViewController: pageObj)
            activeWindow?.rootViewController = navigationController
            activeWindow?.makeKeyAndVisible()
        }
        completionHandler()
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {

        let jsonDict = JSON(notification.request.content.userInfo)
        print(jsonDict)
        let type = notificationType(from: jsonDict)
        let senderTitle = notificationSenderTitle(from: jsonDict)
        let suppressibleTypes: Set<String> = ["message", "exchange", "normal", "chat", "offerchat"]

        if suppressibleTypes.contains(type) {
            if type == "message" || type == "chat" || type == "offerchat" {
                NotificationCenter.default.post(name: Notification.Name("updateMsg"), object: nil)
            }
            if !CURRENT_CHAT.isEmpty && !senderTitle.isEmpty && CURRENT_CHAT.caseInsensitiveCompare(senderTitle) == .orderedSame {
                completionHandler([])
            } else {
                completionHandler([.banner, .badge, .sound])
            }
        } else if type == "callstatus" {
            NotificationCenter.default.post(name: Notification.Name("ReceiveData"), object: nil)
            completionHandler([.badge])
        } else {
            completionHandler([.banner, .badge, .sound])
        }
    }
    func convertToString(_ userinfo: String) -> [String: AnyObject] {
        if userinfo != "" {
            let data = Data(userinfo.utf8)
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String:AnyObject] {
                    // try to read out a string array
                    return json
                }
            } catch let error as NSError {
                print("Failed to load: \(error.localizedDescription)")
            }
        }
        return [userinfo:("" as AnyObject)]
    }
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let FIRAUTH = Auth.auth()
        FIRAUTH.setAPNSToken(deviceToken, type: AuthAPNSTokenType.prod)
        Messaging.messaging().apnsToken = deviceToken
        self.deviceTokenString = deviceToken.hexString
    }
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print(error.localizedDescription)
    }
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?)
    {
        UserDefaultModule.shared.setFCMToken(fcm_token: "\(fcmToken ?? "")")
        print("Firebase Token: \(fcmToken ?? "")")
        if ( UserDefaultModule.shared.getFCMToken() != nil) {
            self.addDeviceTokenToServer()
        }
    }
    func addDeviceTokenToServer() {
        if (UserDefaultModule.shared.getUserData()?.user_id ?? "") != "" {
            ADMIN_VIEW_MODEL.loadNotification(onSuccess: { (success) in
            }) { (failure) in
            }
        }
    }
}
extension SFSafariViewController {
    override open var modalPresentationStyle: UIModalPresentationStyle {
        get { return .fullScreen}
        set { super.modalPresentationStyle = newValue }
    }
}
extension Data {
    var hexString: String {
        let hexString = map { String(format: "%02.2hhx", $0) }.joined()
        return hexString
    }
}

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        self.window = window

        if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
            appDelegate.window = window
            appDelegate.windowWidth = Float(windowScene.coordinateSpace.bounds.width)
            appDelegate.windowHeight = Float(windowScene.coordinateSpace.bounds.height)
            appDelegate.setInitialViewController()

            if let urlContext = connectionOptions.urlContexts.first {
                _ = appDelegate.handleSceneOpenURL(
                    urlContext.url,
                    sourceApplication: urlContext.options.sourceApplication,
                    annotation: urlContext.options.annotation
                )
            }
            if let userActivity = connectionOptions.userActivities.first {
                _ = appDelegate.handleSceneContinueUserActivity(userActivity)
            }
        } else {
            window.makeKeyAndVisible()
        }
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        appDelegate.getCurrentLocation()
        appDelegate.resetBadge()
    }

    func sceneWillResignActive(_ scene: UIScene) {
        if (UserDefaultModule.shared.getUserData()?.user_id ?? "") == "" {
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        if (UserDefaultModule.shared.getUserData()?.user_id ?? "") == "" {
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let urlContext = URLContexts.first,
              let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        _ = appDelegate.handleSceneOpenURL(
            urlContext.url,
            sourceApplication: urlContext.options.sourceApplication,
            annotation: urlContext.options.annotation
        )
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        _ = appDelegate.handleSceneContinueUserActivity(userActivity)
    }
}
