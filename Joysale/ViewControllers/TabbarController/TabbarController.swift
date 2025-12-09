//
//  TabbarController.swift
//  Howzu_swift
//
//  Created by Hitasoft on 13/04/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import GoogleMobileAds

class TabbarController: UITabBarController, UITabBarControllerDelegate {
    
    let homeVC                      = HomeViewController()
    let categoryVC                  = CategoryViewController()
    let addProductVC                = CameraViewController()
    let chatVC                      = ChatListViewController()
    let profileVC                   = ProfileViewController()
    var isFromNotification          = false
    var profileNavigationController = UINavigationController()
    var viewModel                   = AdminViewModel()
    var interstitial                :GADInterstitialAd?
    var INTERESTITIAL_KEYS          = ""
    var getFreePost                 = Int()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        self.profileNavigationController.setNavigationBarHidden(true, animated: false)
        setNavigationDetails()
        self.configUI()
        self.loadData()
    }

    func loadAds() {
        interstitial = nil
        let request = GADRequest()
        print("checking the inters \(INTERESTITIAL_KEY)")
        GADInterstitialAd.load(withAdUnitID:INTERESTITIAL_KEY, request: request, completionHandler: { [self] ad, error in
            if let error = error {
                print("Failed to load interstitial ad with error: \(error.localizedDescription)")
                return
            }
            interstitial = ad
            interstitial?.fullScreenContentDelegate = self
        })
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.loadAds()
        
        self.setupNavigationForCurrentTab()
        
        if self.isFromNotification {
            self.navigationController?.isNavigationBarHidden = false
            self.clearNavigationItems()
            self.navigationController?.customNavigationBarView(title: "chat", fColor: "whitecolor",fontName: UIFont(name: APP_FONT_REGULAR, size: 20),vc: self)
        }
    }
    
    // MARK: - Navigation Setup Helper Methods
    /// Clears all navigation items
    private func clearNavigationItems() {
        self.navigationItem.rightBarButtonItem = nil
        self.navigationItem.rightBarButtonItems = nil
        self.navigationItem.leftBarButtonItem = nil
        self.navigationItem.titleView = nil
    }
    /// Sets up navigation bar based on currently selected view controller
    private func setupNavigationForCurrentTab() {
        guard let selectedVC = self.selectedViewController else {
            // Fallback to index check
            if self.selectedIndex != 2 {
                self.navigationController?.isNavigationBarHidden = false
            } else {
                self.navigationController?.isNavigationBarHidden = true
            }
            return
        }
        
        // Always clear navigation items first to prevent stale items
        self.clearNavigationItems()
        
        // Setup based on view controller type
        if selectedVC.isKind(of: CameraViewController.self) {
            // Add product tab - hide navigation bar
            self.navigationController?.isNavigationBarHidden = true
            self.setStatusBarBackgroundColor(color: UIColor(named: "BlackColor") ?? .black)
            self.setNeedsStatusBarAppearanceUpdate()
        } else if selectedVC.isKind(of: ProfileViewController.self) {
            // Profile tab - show navigation bar but without home page buttons
            self.navigationController?.isNavigationBarHidden = false
            self.navigationController?.customNavigationBarView(title: "myprofile", fColor: "whitecolor",fontName: UIFont(name: APP_FONT_REGULAR, size: 20),vc: self)
        } else if selectedVC.isKind(of: HomeViewController.self) {
            // Home tab - hide navigation bar and set white status bar
            self.navigationController?.isNavigationBarHidden = true
            self.setStatusBarBackgroundColor(color: UIColor.white)
            self.setNeedsStatusBarAppearanceUpdate()
            // Don't call setNavigationDetails() or customNavigationBarView()
        } else if selectedVC.isKind(of: CategoryViewController.self) {
            // Category tab - show navigation bar
            self.navigationController?.isNavigationBarHidden = false
            self.navigationController?.customNavigationBarView(title: "category", fColor: "whitecolor",fontName: UIFont(name: APP_FONT_REGULAR, size: 20),vc: self)
        } else if selectedVC.isKind(of: ChatListViewController.self) {
            // Chat tab - show navigation bar
            self.navigationController?.isNavigationBarHidden = false
            self.navigationController?.customNavigationBarView(title: "chat", fColor: "whitecolor",fontName: UIFont(name: APP_FONT_REGULAR, size: 20),vc: self)
        } else {
            // Other tabs - show navigation bar
            self.navigationController?.isNavigationBarHidden = false
        }
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        // Delegate to child view controller's preferred status bar style
        if let selectedVC = self.selectedViewController {
            if selectedVC.isKind(of: HomeViewController.self) {
                // Home tab needs dark text on white background
                if #available(iOS 13.0, *) {
                    return .darkContent
                } else {
                    return .default
                }
            }
        }
        // Other tabs use light content (white text)
        return .lightContent
    }
    
    func configureTabBarItems() {
        // CONFIGURABLE SPACING VALUES
        let imageTopOffset: CGFloat = 0
        let imageBottomOffset: CGFloat = 0
        
        let imageInsets = UIEdgeInsets(top: imageTopOffset, left: 0, bottom: imageBottomOffset, right: 0)
        
        // Determine if we need to center titles based on language
        let isRTL = UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" ||
                    UserDefaultModule.shared.getAppLanguage().capitalized == "Urdu"
        
        // Configure tab bar appearance globally
        configureTabBarAppearance(isRTL: isRTL)
        
        // Configure Home tab
        homeVC.tabBarItem = UITabBarItem(title: getLanguage["home"] ?? "", image: #imageLiteral(resourceName: "tab_home"), selectedImage: #imageLiteral(resourceName: "tab_home_sel"))
        homeVC.tabBarItem.tag = 0
        homeVC.tabBarItem.imageInsets = imageInsets
        
        // Configure Categories tab
        categoryVC.tabBarItem = UITabBarItem(title: getLanguage["categories"] ?? "", image: #imageLiteral(resourceName: "tab_category"), selectedImage: #imageLiteral(resourceName: "tab_category_sel"))
        categoryVC.tabBarItem.tag = 1
        categoryVC.tabBarItem.imageInsets = imageInsets
        
        // Configure Add Post tab
        addProductVC.tabBarItem = UITabBarItem(title: getLanguage["postURadd"] ?? "", image: #imageLiteral(resourceName: "tab_camera"), selectedImage: #imageLiteral(resourceName: "tab_camera_sel"))
        addProductVC.tabBarItem.tag = 2
        addProductVC.tabBarItem.imageInsets = imageInsets
        
        // Configure Chat tab
        chatVC.tabBarItem = UITabBarItem(title: getLanguage["chat"] ?? "", image: #imageLiteral(resourceName: "tab_messages"), selectedImage: #imageLiteral(resourceName: "tab_messages_sel"))
        chatVC.tabBarItem.tag = 3
        chatVC.tabBarItem.imageInsets = imageInsets
        
        // Configure Profile tab
        profileVC.tabBarItem = UITabBarItem(title: getLanguage["accountTab"] ?? "", image: #imageLiteral(resourceName: "tab_profile"), selectedImage: #imageLiteral(resourceName: "tab_profile_sel"))
        profileVC.tabBarItem.tag = 4
        profileVC.tabBarItem.imageInsets = imageInsets
    }
    
    private func configureTabBarAppearance(isRTL: Bool) {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = isRTL ? .center : .natural
        
        let normalBaseFont = UIFont.systemFont(ofSize: 8, weight: .regular)
        let selectedBaseFont = UIFont.systemFont(ofSize: 8, weight: .semibold)
        let normalFont = UIFontMetrics.default.scaledFont(for: normalBaseFont)
        let selectedFont = UIFontMetrics.default.scaledFont(for: selectedBaseFont)
        
        let normalAttributes: [NSAttributedString.Key: Any] = [
            .paragraphStyle: paragraphStyle,
            .foregroundColor:UIColor(named: "AppThemeColor") ?? .white,
            .font: normalFont
        ]
        
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .paragraphStyle: paragraphStyle,
            .font: selectedFont
        ]
        
        if #available(iOS 13.0, *) {
            let appearance = UITabBarAppearance()
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = normalAttributes
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedAttributes
            appearance.inlineLayoutAppearance.normal.titleTextAttributes = normalAttributes
            appearance.inlineLayoutAppearance.selected.titleTextAttributes = selectedAttributes
            appearance.compactInlineLayoutAppearance.normal.titleTextAttributes = normalAttributes
            appearance.compactInlineLayoutAppearance.selected.titleTextAttributes = selectedAttributes
            
            self.tabBar.standardAppearance = appearance
            if #available(iOS 15.0, *) {
                self.tabBar.scrollEdgeAppearance = appearance
            }
        } else {
            // Fallback for iOS 12 and earlier
            UITabBarItem.appearance().setTitleTextAttributes(normalAttributes, for: .normal)
            UITabBarItem.appearance().setTitleTextAttributes(selectedAttributes, for: .selected)
        }
    }
    func configUI() {
        self.delegate = self
        
        categoryVC.CategoryDetails = CategoryDetailsModel(Category_id: FILTER_DATA.Category_id, subcategory_id: FILTER_DATA.subcategory_id, child_category_id: FILTER_DATA.child_category_id)
        categoryVC.delegate = self
        
        homeVC.refreshFilter = { refresh in
            // Only call setNavigationDetails if NOT on Home tab
            // Home tab should keep navigation bar hidden
            if self.selectedIndex != 0 {
                self.setNavigationDetails()
            }
        }
        configureTabBarItems()

        self.navigationController?.navigationBar.barStyle = .blackOpaque
        //        profileNavigationController = UINavigationController(rootViewController: profileVC)
        self.profileNavigationController.isNavigationBarHidden = true
        let tabBarList = [homeVC, categoryVC, addProductVC, chatVC, profileVC]
     
       
        self.tabBar.unselectedItemTintColor = UIColor.gray
        self.tabBar.tintColor = UIColor(named: "AppThemeColor") ?? .white
        //        self.tabBar.isTranslucent = false
        viewControllers = tabBarList
        
        self.extendedLayoutIncludesOpaqueBars = true
        self.setStatusBarBackgroundColor(color: UIColor(named: "AppThemeColor") ?? .black)
    }
    
    @objc func filterButtonAct(_ sender: UIButton) {
        if sender.tag == 0 {
            let pageObj = SearchViewController()
            pageObj.categoryData = FILTER_DATA
            pageObj.searchDelegate = self
            self.navigationController?.pushViewController(pageObj, animated: true)
        } else {
            let pageObj = FilterViewController()
            pageObj.filterDelegate = self
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
    }
    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        if !(viewController.isKind(of: HomeViewController.self) || viewController.isKind(of: CategoryViewController.self)){
            if (UserDefaultModule.shared.getUserData()?.user_id ?? "" == "") {
                let vc = InitialViewController()
                vc.isFromList = true
                vc.modalPresentationStyle = .overFullScreen
                self.navigationController?.present(vc, animated: true, completion: nil)
                return false
            } else if !(viewController.isKind(of: ChatListViewController.self) || viewController.isKind(of: ProfileViewController.self)){
                self.tabBar.isUserInteractionEnabled = false
                DispatchQueue.main.async{
                    self.loadSubScriptionData()
                }
                return false
            } else {
                return true
            }
        } else {
            if viewController.isKind(of: CategoryViewController.self) {
//                self.presentInterstitialAds()
            }
            return true
        }
        
    }
    func loadSubScriptionData(){
        
        self.tabBar.isUserInteractionEnabled = true
        self.selectedIndex = 2
        self.presentInterstitialAds()

     
        let group = DispatchGroup()
        group.enter()
        var value = false
        self.viewModel.getProfileDetailCount(user_id:  UserDefaultModule.shared.getUserData()?.user_id ?? "", onSuccess:{ (val) in
            print(val)
            if self.viewModel.postProductModel?.status ?? false{
                let res = self.viewModel.postProductModel?.result.first
                self.getFreePost = res!.subscriptionEnable
                if self.getFreePost != 0{
                    value = false
               }else{
                    value = true
                }
            }
            group.leave()
        }){ (failure) in
            value = true
            group.leave()
        }
        group.notify(queue: DispatchQueue.main) {
            if value {
                self.tabBar.isUserInteractionEnabled = true
                self.selectedIndex = 2
//                self.presentInterstitialAds()
            }
            else {
                print("Response:\(value)")
                let pageObj = SubscribePlanPage()
                self.tabBar.isUserInteractionEnabled = true
//                pageObj.from_page = "camera"
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
        }
      
    }
    func loadData() {
        if UserDefaultModule.shared.getUserData()?.user_id != nil {
            ADMIN_VIEW_MODEL.getCountData(onSuccess: { (success) in
                if success {
                    if (ADMIN_VIEW_MODEL.getCountModel?.notificationCount ?? 0) > 0 {
                        self.profileVC.tabBarItem.badgeValue = "\(ADMIN_VIEW_MODEL.getCountModel?.notificationCount ?? 0)"
                    }
                    else {
                        self.profileVC.tabBarItem.badgeValue = nil
                    }
                    if (ADMIN_VIEW_MODEL.getCountModel?.chatCount ?? 0) > 0 {
                        self.chatVC.tabBarItem.badgeValue = "\(ADMIN_VIEW_MODEL.getCountModel?.chatCount ?? 0)"
                    }
                    else {
                        self.chatVC.tabBarItem.badgeValue = nil
                    }
                }
            }) { (failure) in
            }
            
        }
    }
    override func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        if (item.tag == 0 || item.tag == 1) || (UserDefaultModule.shared.getUserData()?.user_id ?? "") != "" {
            self.navigationItem.rightBarButtonItem = nil
            self.navigationItem.leftBarButtonItem = nil
            self.navigationItem.titleView = nil
            
            if item.tag == 0 {
                // Home tab - hide navigation bar and set white status bar background
                self.navigationController?.isNavigationBarHidden = true
                self.setStatusBarBackgroundColor(color: UIColor.white)
                self.setNeedsStatusBarAppearanceUpdate()
            }
            else if item.tag == 2 {
                // Camera tab - hide navigation bar
                self.navigationController?.isNavigationBarHidden = true
                self.setStatusBarBackgroundColor(color: UIColor(named: "BlackColor") ?? .black)
                self.setNeedsStatusBarAppearanceUpdate()
            }
             else if item.tag == 1 {
                // Category tab
                self.navigationController?.isNavigationBarHidden = false
                self.navigationController?.customNavigationBarView(title: "category", fColor: "whitecolor",fontName: UIFont(name: APP_FONT_REGULAR, size: 20),vc: self)
                self.setStatusBarBackgroundColor(color: UIColor(named: "AppThemeColor") ?? .black)
                self.setNeedsStatusBarAppearanceUpdate()
            }
             
            else if item.tag == 3 {
                // Chat tab
                self.navigationController?.isNavigationBarHidden = false
                 self.navigationController?.customNavigationBarView(title: "chat", fColor: "whitecolor",fontName: UIFont(name: APP_FONT_REGULAR, size: 20),vc: self)
                self.setStatusBarBackgroundColor(color: UIColor(named: "AppThemeColor") ?? .black)
                self.setNeedsStatusBarAppearanceUpdate()
            }
            else {
                // Profile tab
                self.navigationController?.isNavigationBarHidden = false
                self.navigationController?.customNavigationBarView(title: "myprofile", fColor: "whitecolor",fontName: UIFont(name: APP_FONT_REGULAR, size: 20),vc: self)
                self.setStatusBarBackgroundColor(color: UIColor(named: "AppThemeColor") ?? .black)
                self.setNeedsStatusBarAppearanceUpdate()
            }
        }
        self.loadData()
    }
   
    func setNavigationDetails() {
        let navigationBarAppearace = UINavigationBar.appearance()
        self.navigationController?.isNavigationBarHidden = false
        let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 120, height: 30))
        imageView.image = #imageLiteral(resourceName: "app_headerlogo")
        imageView.contentMode = .scaleAspectFit
        self.navigationItem.titleView = imageView
        self.navigationItem.titleView?.tintColor = UIColor(named: "whitecolor")
        
        let button: UIButton = UIButton(type: UIButton.ButtonType.custom)
        let magnifyingglass = UIImage(systemName: "magnifyingglass")
        button.setImage(UIImage(named: "search_btn"), for: UIControl.State.normal)
        
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: -6)
        }  else {
            button.contentEdgeInsets = UIEdgeInsets(top: 0, left: -6, bottom: 0, right: 6)
        }
        button.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
        let barButton = UIBarButtonItem(customView: button)
//        self.navigationItem.leftBarButtonItem = barButton
        button.tintColor = UIColor.black
        button.tag = 0
        button.addTarget(self, action: #selector(self.filterButtonAct(_:)), for: .touchUpInside)
        
        let button1: MFBadgeButton = MFBadgeButton(type: UIButton.ButtonType.custom)
        button1.setImage(UIImage(named: "search_adv_b"), for: UIControl.State.normal)
        if FILTER_DATA.toDictionary().keys.count > 0 {
             button1.badgeValue = "●"
        } else {
            button1.badgeValue = nil
        }
        button1.tag = 1
        button1.addTarget(self, action: #selector(self.filterButtonAct(_:)), for: .touchUpInside)
        button1.tintColor = UIColor.black
        button1.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
        button1.contentEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: -6)

        let barButton1 = UIBarButtonItem(customView: button1)
        self.navigationItem.rightBarButtonItems = [barButton1,barButton]
        
        navigationBarAppearace.barTintColor = UIColor.white
        navigationBarAppearace.isTranslucent = false
        let navigationBar = navigationController?.navigationBar
        navigationBar?.barTintColor = UIColor.white
        navigationBar?.isTranslucent = false
        navigationBar?.setBackgroundImage(UIImage(), for: .default)
        navigationBar?.shadowImage = UIImage()
        
        // Change Tabbar Background Color
        if #available(iOS 13.0, *) {
            let appearance = tabBar.standardAppearance
            appearance.shadowImage = nil
            appearance.shadowColor = nil
            appearance.backgroundColor = UIColor(named: "whitecolor")
            tabBar.standardAppearance = appearance;
        } else {
            tabBar.shadowImage = UIImage()
            tabBar.backgroundImage = UIImage()
            // Fallback on earlier versions
        }
        tabBar.layer.backgroundColor = (UIColor(named: "whitecolor") ?? .white).cgColor
    }
    
}
extension TabbarController: SearchDelegate, CategoryDelegate, FilterDelegate {
    func filterAct(_ filterData: FilterDataModel) {
        self.setNavigationDetails()
        FILTER_DATA = filterData
        self.homeVC.itemModel.removeAll()
        self.homeVC.collectionView.reloadData()
        self.homeVC.offset = 0
        self.homeVC.isFound = true
        self.homeVC.loadFilterData()
        self.homeVC.loadData()
    }
    func updateSearchData(_ searchData: FilterDataModel) {
        self.setNavigationDetails()
        FILTER_DATA = searchData
        if FILTER_DATA.location.lowercased() != CURRENT_LOCATION.lowercased() && FILTER_DATA.location.lowercased() != "WorldWide".lowercased(){
            FILTER_DATA.isDistanceSlider = true
        }
        UserDefaultModule.shared.setFilterData(FILTER_DATA)
        self.homeVC.itemModel.removeAll()
        self.homeVC.collectionView.reloadData()
        self.homeVC.offset = 0
        self.homeVC.isFound = true
        self.homeVC.loadFilterData()
        self.homeVC.loadData()
    }
    func updateCategoryData(_ searchData: CategoryDetailsModel) {
        self.setNavigationDetails()
        FILTER_DATA.Category_id = searchData.Category_id
        FILTER_DATA.subcategory_id = searchData.subcategory_id
        FILTER_DATA.child_category_id = searchData.child_category_id
        FILTER_DATA.filters = ""
        UserDefaultModule.shared.setFilterData(FILTER_DATA)
        self.homeVC.itemModel.removeAll()
        self.homeVC.collectionView.reloadData()
        self.homeVC.offset = 0
        self.homeVC.isFound = true
        self.homeVC.loadFilterData()
        self.homeVC.loadData()
    }
}

extension TabbarController: GADFullScreenContentDelegate {
    func loadIntesterialAd() {
        if interstitial != nil {
            DispatchQueue.main.asyncAfter(deadline: .now()+0.01) {
                self.presentInterstitialAds()
            }
        } else {
            let request = GADRequest()
            GADInterstitialAd.load(withAdUnitID:INTERESTITIAL_KEY, request: request, completionHandler: { [self] ad, error in
                if let error = error {
                    print("Failed to load interstitial ad with error: \(error.localizedDescription)")
                    return
                }
                interstitial = ad
            })
        
            interstitial?.fullScreenContentDelegate = self
            DispatchQueue.main.asyncAfter(deadline: .now()+0.01) {
                self.presentInterstitialAds()
            }
        }
    }
    
    /// Tells the delegate that the ad failed to present full screen content.
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("Ad did fail to present full screen content.\(error.localizedDescription)")
        presentInterstitialAds()
    }

    /// Tells the delegate that the ad dismissed full screen content.
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
      print("Ad did dismiss full screen content.")
    }
    func presentInterstitialAds() {
        if interstitial != nil {
            print("Ad was ready")
            interstitial?.present(fromRootViewController: self)
          } else {
            DispatchQueue.main.asyncAfter(deadline: .now()+0.2) {
                self.loadAds()
                self.presentInterstitialAds()
            }
            print("Ad wasn't ready")
          }
    }
}

