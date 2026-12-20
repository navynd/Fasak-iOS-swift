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

    private var customTabBarContainer: UIView?
    private var customTabBarButtons: [UIButton] = []
    private var customTabBarImageViews: [UIImageView] = []
    private var customTabBarTitleLabels: [UILabel] = []
    private var customTabBarBadgeLabels: [Int: UILabel] = [:]
    private var tabBarHiddenObservation: NSKeyValueObservation?
    private var usesClassicCustomTabBar: Bool {
        if #available(iOS 26.0, *) {
            return true
        }
        return false
    }

    override var selectedIndex: Int {
        didSet {
            updateCustomTabBarSelection()
        }
    }

    override var selectedViewController: UIViewController? {
        didSet {
            updateCustomTabBarSelection()
        }
    }

    deinit {
        tabBarHiddenObservation?.invalidate()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        self.profileNavigationController.setNavigationBarHidden(true, animated: false)
        setNavigationDetails()
        self.configUI()
        self.setupClassicTabBarIfNeeded()
        self.loadData()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if usesClassicCustomTabBar, let container = customTabBarContainer {
            self.tabBar.alpha = 0
            self.tabBar.isUserInteractionEnabled = false
            self.view.bringSubviewToFront(container)
        }
    }

    func loadAds() {
        InterstitialAdManager.shared.preload()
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
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .white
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
        self.tabBar.isTranslucent = false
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
                self.setTabBarInteractionEnabled(false)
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
        
        self.setTabBarInteractionEnabled(true)
        self.selectedIndex = 2

     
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
                self.setTabBarInteractionEnabled(true)
                self.selectedIndex = 2
//                self.presentInterstitialAds()
            }
            else {
                print("Response:\(value)")
                let pageObj = SubscribePlanPage()
                self.setTabBarInteractionEnabled(true)
//                pageObj.from_page = "camera"
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
        }
      
    }
    func loadData() {
        if UserDefaultModule.shared.getUserData()?.user_id != nil {
            ADMIN_VIEW_MODEL.getCountData(onSuccess: { (success) in
                if success {
                    let notificationCount = ADMIN_VIEW_MODEL.getCountModel?.notificationCount ?? 0
                    if notificationCount > 0 {
                        self.profileVC.tabBarItem.badgeValue = "\(notificationCount)"
                    }
                    else {
                        self.profileVC.tabBarItem.badgeValue = nil
                    }
                    let chatCount = ADMIN_VIEW_MODEL.getCountModel?.chatCount ?? 0
                    if chatCount > 0 {
                        self.chatVC.tabBarItem.badgeValue = "\(chatCount)"
                    }
                    else {
                        self.chatVC.tabBarItem.badgeValue = nil
                    }
                    self.updateCustomTabBarBadges(chatCount: chatCount, notificationCount: notificationCount)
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
        let barButton = UIBarButtonItem(customView: button).withoutLiquidGlass()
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

        let barButton1 = UIBarButtonItem(customView: button1).withoutLiquidGlass()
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
            appearance.configureWithOpaqueBackground()
            appearance.shadowImage = nil
            appearance.shadowColor = nil
            appearance.backgroundColor = UIColor(named: "whitecolor") ?? .white
            tabBar.standardAppearance = appearance
            if #available(iOS 15.0, *) {
                tabBar.scrollEdgeAppearance = appearance
            }
            tabBar.isTranslucent = false
        } else {
            tabBar.shadowImage = UIImage()
            tabBar.backgroundImage = UIImage()
            // Fallback on earlier versions
        }
        tabBar.layer.backgroundColor = (UIColor(named: "whitecolor") ?? .white).cgColor
    }

    // MARK: - Classic Flat Tab Bar (Removes iOS 26+ Liquid Glass Pill)
    private func setTabBarInteractionEnabled(_ enabled: Bool) {
        if usesClassicCustomTabBar {
            customTabBarContainer?.isUserInteractionEnabled = enabled
            self.tabBar.isUserInteractionEnabled = false
        } else {
            self.tabBar.isUserInteractionEnabled = enabled
        }
    }

    private func setupClassicTabBarIfNeeded() {
        guard usesClassicCustomTabBar, customTabBarContainer == nil else { return }

        // Keep native tab bar present for safe-area layout, but completely invisible & non-interactive.
        self.tabBar.alpha = 0
        self.tabBar.isUserInteractionEnabled = false

        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor(named: "whitecolor") ?? .white
        container.clipsToBounds = false

        let topBorder = UIView()
        topBorder.translatesAutoresizingMaskIntoConstraints = false
        topBorder.backgroundColor = UIColor(white: 0.85, alpha: 1.0)
        container.addSubview(topBorder)

        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.alignment = .fill
        stack.semanticContentAttribute = .forceLeftToRight
        container.addSubview(stack)

        self.view.addSubview(container)
        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),

            topBorder.topAnchor.constraint(equalTo: container.topAnchor),
            topBorder.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            topBorder.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            topBorder.heightAnchor.constraint(equalToConstant: 0.5),

            stack.topAnchor.constraint(equalTo: container.topAnchor),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            stack.heightAnchor.constraint(equalToConstant: 56),
            stack.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor)
        ])

        customTabBarButtons.removeAll()
        customTabBarImageViews.removeAll()
        customTabBarTitleLabels.removeAll()
        customTabBarBadgeLabels.removeAll()

        let controllers = self.viewControllers ?? []
        for (index, vc) in controllers.enumerated() {
            let itemContainer = UIView()
            itemContainer.backgroundColor = .clear

            let imageView = UIImageView()
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.contentMode = .scaleAspectFit
            imageView.image = vc.tabBarItem.image?.withRenderingMode(.alwaysOriginal)

            let titleLabel = UILabel()
            titleLabel.translatesAutoresizingMaskIntoConstraints = false
            titleLabel.text = vc.tabBarItem.title
            titleLabel.textAlignment = .center
            titleLabel.numberOfLines = 1
            titleLabel.adjustsFontSizeToFitWidth = true
            titleLabel.minimumScaleFactor = 0.7

            let badgeLabel = UILabel()
            badgeLabel.translatesAutoresizingMaskIntoConstraints = false
            badgeLabel.backgroundColor = .systemRed
            badgeLabel.textColor = .white
            badgeLabel.font = UIFont.systemFont(ofSize: 10, weight: .bold)
            badgeLabel.textAlignment = .center
            badgeLabel.layer.cornerRadius = 8
            badgeLabel.clipsToBounds = true
            badgeLabel.isHidden = true

            let button = UIButton(type: .custom)
            button.translatesAutoresizingMaskIntoConstraints = false
            button.tag = index
            button.backgroundColor = .clear
            button.addTarget(self, action: #selector(handleCustomTabTap(_:)), for: .touchUpInside)

            itemContainer.addSubview(imageView)
            itemContainer.addSubview(titleLabel)
            itemContainer.addSubview(badgeLabel)
            itemContainer.addSubview(button)

            let isCameraTab = (index == 2)
            let iconSize: CGFloat = isCameraTab ? 42 : 24
            let iconToTitleSpacing: CGFloat = isCameraTab ? 1 : 3

            NSLayoutConstraint.activate([
                titleLabel.topAnchor.constraint(equalTo: itemContainer.topAnchor, constant: 41),
                titleLabel.leadingAnchor.constraint(equalTo: itemContainer.leadingAnchor, constant: 2),
                titleLabel.trailingAnchor.constraint(equalTo: itemContainer.trailingAnchor, constant: -2),
                titleLabel.bottomAnchor.constraint(lessThanOrEqualTo: itemContainer.bottomAnchor, constant: -2),

                imageView.bottomAnchor.constraint(equalTo: titleLabel.topAnchor, constant: -iconToTitleSpacing),
                imageView.centerXAnchor.constraint(equalTo: itemContainer.centerXAnchor),
                imageView.widthAnchor.constraint(equalToConstant: iconSize),
                imageView.heightAnchor.constraint(equalToConstant: iconSize),

                badgeLabel.topAnchor.constraint(equalTo: itemContainer.topAnchor, constant: 4),
                badgeLabel.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -6),
                badgeLabel.heightAnchor.constraint(equalToConstant: 16),
                badgeLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 16),

                button.topAnchor.constraint(equalTo: itemContainer.topAnchor),
                button.bottomAnchor.constraint(equalTo: itemContainer.bottomAnchor),
                button.leadingAnchor.constraint(equalTo: itemContainer.leadingAnchor),
                button.trailingAnchor.constraint(equalTo: itemContainer.trailingAnchor)
            ])

            stack.addArrangedSubview(itemContainer)
            customTabBarButtons.append(button)
            customTabBarImageViews.append(imageView)
            customTabBarTitleLabels.append(titleLabel)
            customTabBarBadgeLabels[index] = badgeLabel
        }

        customTabBarContainer = container
        updateCustomTabBarSelection()
        container.isHidden = self.tabBar.isHidden

        tabBarHiddenObservation = self.tabBar.observe(\.isHidden, options: [.new]) { [weak self] _, change in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.customTabBarContainer?.isHidden = change.newValue ?? self.tabBar.isHidden
            }
        }
    }

    @objc private func handleCustomTabTap(_ sender: UIButton) {
        let index = sender.tag
        guard let controllers = self.viewControllers, index >= 0, index < controllers.count else { return }
        let targetVC = controllers[index]
        guard self.tabBarController(self, shouldSelect: targetVC) else { return }
        self.selectedIndex = index
        self.tabBar(self.tabBar, didSelect: targetVC.tabBarItem)
        updateCustomTabBarSelection()
    }

    private func updateCustomTabBarSelection() {
        guard let controllers = self.viewControllers, !customTabBarImageViews.isEmpty else { return }
        let activeColor = UIColor(named: "AppThemeColor") ?? .systemBlue
        let inactiveColor = UIColor.gray
        let current = self.selectedIndex

        for (index, vc) in controllers.enumerated() {
            guard index < customTabBarImageViews.count, index < customTabBarTitleLabels.count else { continue }
            let isSelected = (index == current)
            let image = isSelected ? (vc.tabBarItem.selectedImage ?? vc.tabBarItem.image) : vc.tabBarItem.image
            customTabBarImageViews[index].image = image?.withRenderingMode(.alwaysOriginal)
            customTabBarImageViews[index].tintColor = isSelected ? activeColor : inactiveColor
            customTabBarTitleLabels[index].text = vc.tabBarItem.title
            customTabBarTitleLabels[index].textColor = isSelected ? activeColor : inactiveColor
            customTabBarTitleLabels[index].font = UIFont.systemFont(ofSize: 9.5, weight: isSelected ? .semibold : .regular)
        }
    }

    private func updateCustomTabBarBadges(chatCount: Int, notificationCount: Int) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.applyBadge(count: chatCount, toIndex: 3)
            self.applyBadge(count: notificationCount, toIndex: 4)
        }
    }

    private func applyBadge(count: Int, toIndex index: Int) {
        guard let label = customTabBarBadgeLabels[index] else { return }
        if count > 0 {
            label.text = count > 99 ? "99+" : " \(count) "
            label.isHidden = false
        } else {
            label.text = nil
            label.isHidden = true
        }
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
        InterstitialAdManager.shared.presentIfEnabled(from: self)
    }

    /// Tells the delegate that the ad failed to present full screen content.
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("Ad did fail to present full screen content.\(error.localizedDescription)")
    }

    /// Tells the delegate that the ad dismissed full screen content.
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("Ad did dismiss full screen content.")
    }

    func presentInterstitialAds() {
        InterstitialAdManager.shared.presentIfEnabled(from: self)
    }
}

