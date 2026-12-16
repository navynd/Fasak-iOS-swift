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
        window = UIWindow(frame: UIScreen.main.bounds)
        
        // Set window dimensions similar to Objective-C
        windowWidth = Float(window?.frame.width ?? UIScreen.main.bounds.width)
        windowHeight = Float(window?.frame.height ?? UIScreen.main.bounds.height)
        
        NetStatus.shared.startMonitoring()
        
        // Clear image cache similar to Objective-C
        SDImageCache.shared.clearMemory()
        SDImageCache.shared.clearDisk {
            print("Disk cache cleared at launch.")
        }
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
        self.setInitialViewController()
        
        if #available(iOS 15, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.titleTextAttributes = [
                .foregroundColor: UIColor.white,
                .font: UIFont(name: APP_FONT_REGULAR, size: 20)!
            ]
        
            //navigationController.navigationBar.tintColor = UIColor.red
            appearance.backgroundColor = UIColor(named: "AppThemeColor")
            appearance.shadowColor = .clear
            appearance.shadowImage = UIImage()
            UINavigationBar.appearance().standardAppearance = appearance
            UINavigationBar.appearance().scrollEdgeAppearance = appearance
            UINavigationBar.appearance().barStyle = .black
        }
        else {
            if #available(iOS 13.0, *) {
                let appearance = UINavigationBarAppearance()
                appearance.configureWithOpaqueBackground()
                appearance.titleTextAttributes = [
                    .foregroundColor: UIColor.white,
                    .font: UIFont(name: APP_FONT_REGULAR, size: 20)!
                ]
                UINavigationBar.appearance().scrollEdgeAppearance = appearance
                UINavigationBar.appearance().standardAppearance = appearance
                appearance.backgroundColor = UIColor(named: "AppThemeColor")
            } else {
                // Fallback on earlier versions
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
    func initVC(initialView: UIViewController) {
        UserDefaultModule.shared.setFilterData(FILTER_DATA)
        self.getCurrentLocation()
        if let tabBarController = self.window!.rootViewController as? UITabBarController {
            tabBarController.selectedIndex = 0
        }
        self.navigationController = AppNavigationController(rootViewController: initialView)
        window!.rootViewController = navigationController
        window!.makeKeyAndVisible()
    }
    func setInitialViewController(initialView: UIViewController)
    {
        let vc = initialView
        let window = UIWindow()
        self.window = window
        vc.modalPresentationStyle = .overFullScreen
        self.navigationController = AppNavigationController(rootViewController: initialView)
        self.window?.rootViewController = self.navigationController
        self.window?.makeKeyAndVisible()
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
    // This method handles opening universal link URLs (e.g., "https://example.com/stripe_ios_callback")
    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool  {
        if userActivity.activityType == NSUserActivityTypeBrowsingWeb {
            if let url = userActivity.webpageURL {
                let stripeHandled = StripeAPI.handleURLCallback(with: url)
                if (stripeHandled) {
                    return true
                } else {
                    // This was not a Stripe url – handle the URL normally as you would
                }
            }
        }
        return false
    }
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        
        let stripeHandled = StripeAPI.handleURLCallback(with: url)
        if (stripeHandled) {
            return true
        } else {
            // This was not a Stripe url – handle the URL normally as you would
        }
        if ApplicationDelegate.shared.application(app,open: url,sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String,annotation: options[UIApplication.OpenURLOptionsKey.annotation]) {
            return true
        }
        else if GIDSignIn.sharedInstance.handle(url) {
            return true
        }
        return false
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
        }
        print("UserInfo \(userInfo)")
        let notificationData = JSON(userInfo)
        print(" NOTIFICATION \(notificationData)")
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let jsonDict = JSON(response.notification.request.content.userInfo)
        print("Print jsonDict \(jsonDict)")
        let type = jsonDict["gcm.notification.type"].stringValue.lowercased()
        let chatTypes: Set<String> = ["normal", "message", "chat"]
        if chatTypes.contains(type) {
            let pageObj = TabbarController()
            pageObj.selectedIndex = 3
            pageObj.isFromNotification = true
            navigationController = UINavigationController(rootViewController: pageObj)
            window?.rootViewController = navigationController
            window?.makeKeyAndVisible()

            let senderID = jsonDict["sender_id"].stringValue.isEmpty ? jsonDict["user_id"].stringValue : jsonDict["sender_id"].stringValue
            let chatID = jsonDict["chat_id"].stringValue
            if !senderID.isEmpty || !chatID.isEmpty {
                let chatVC = ChatViewController()
                chatVC.receiverId = senderID
                chatVC.chatId = chatID
                navigationController.pushViewController(chatVC, animated: true)
            }
        } else if type == "exchange" {
            let tabbar = TabbarController()
            navigationController = UINavigationController(rootViewController: tabbar)
            window?.rootViewController = navigationController
            window?.makeKeyAndVisible()
            let exchangeVC = ExchangeListViewController()
            navigationController.pushViewController(exchangeVC, animated: true)
        } else {
            let pageObj = NotificationViewController()
            pageObj.isFromNotification = true
            navigationController = UINavigationController(rootViewController: pageObj)
            window?.rootViewController = navigationController
            window?.makeKeyAndVisible()
        }
        completionHandler()
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {

        let jsonDict = JSON(notification.request.content.userInfo)
        print(jsonDict)
        let type = jsonDict["gcm.notification.type"].stringValue
        print("type_a_0:\(type)")
        let alertArray = jsonDict["aps","alert"].stringValue.components(separatedBy: " : ")
        if type == "message" || type == "exchange" || type == "normal" {
            print("type_a_1:\(type)")
            if type == "message"{
                NotificationCenter.default.post(name: Notification.Name("updateMsg"), object: nil)
            }
            if CURRENT_CHAT == alertArray.first ?? ""{
                print("type_a_2:\(type)")
            }
            else {
                print("type_q_3:\(type)")
                completionHandler([.alert, .badge, .sound])
            }
        }else if type == "callstatus" {
            print("type_a_4:\(type)")
            NotificationCenter.default.post(name: Notification.Name("ReceiveData"), object: nil)
            completionHandler([.badge])
        }
        else {
            print("type_a_5:\(type)")
            completionHandler([.alert, .badge, .sound])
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
