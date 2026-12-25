//
//  HomeViewController.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 11/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import CoreLocation
import Stripe
import GoogleMobileAds
class HomeViewController: UIViewController, customLocationDelegate, FilterDelegate {
    func filterAct(_ filterData: FilterDataModel) {
        // Update filter data
        FILTER_DATA = filterData
        UserDefaultModule.shared.setFilterData(FILTER_DATA)
        
        // Reset and reload data
        self.itemModel.removeAll()
        self.collectionView.reloadData()
        self.offset = 0
        self.isFound = true
        self.loadFilterData()
        self.loadData()
    }
    
    @IBOutlet weak var bannerView: UIView!
    @IBOutlet weak var noItemDesLabel: UILabel!
    @IBOutlet weak var noItemTitleLabel: UILabel!
    @IBOutlet weak var noItemStackView: UIStackView!
    @IBOutlet weak var bottomLoader: UIActivityIndicatorView!
    @IBOutlet weak var filterCollectionView: UICollectionView!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var locationView: UIView!
    @IBOutlet weak var collectionView: UICollectionView!
    
    //
    @IBOutlet weak var worldwideView: UIView!
    @IBOutlet weak var searchbtn: UIButton!
    @IBOutlet weak var FilterButton: UIButton!
    @IBOutlet weak var SortByLabel: UILabel!
    
    var viewModel = HomeViewModel()
    var isviewVisible = true
    var filterArray = [String]()
    var updateFilterDict: UpdateFilterModel?
    var categoryFilterArray = [ProductFilterModel]()
    private let refreshControl = UIRefreshControl()
    var lastContentOffset: CGFloat = 0
    var isLoadingMore = false // flag
    var bannerView1: GADBannerView!
    
    var itemModel = [ItemModel]()
    var offset = 0
    var isFound = true
    var search_type = ""
    var promotionTags = ""
    var passLikes = ""
    var getItemId = Int()
    // Timer for Banner
    var timer: Timer?
    
    var ADviewType = String()
    var refreshFilter: ((_ refresh: Bool) -> Void)?
    
    var localBannerData = [BannerDatumModel]()
    var isBannerEnabled = false
    private var bannerRequestSequence = 0
    private var nativeAdsByRow = [Int: GADNativeAd]()
    private static var hasShownLocationPopupThisSession = false
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.addSubview(indicatorView)
        Utility.shared.startAnimation(viewController: self)
        self.configUI()
        self.loadAdminData()
        self.getCurrentLocation()
        configaNavigationBarUI()
        // Do any additional setup after loading the view.
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        if #available(iOS 13.0, *) {
            return .darkContent  // Dark text for white background
        } else {
            return .default  // Dark text for older iOS versions
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.setStatusBarBackgroundColor(color: UIColor.white)
        
        // Ensure status bar style is updated
        self.setNeedsStatusBarAppearanceUpdate()
        
        // Hide navigation bar for Home tab only
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
        
        self.loadFilterData()
        self.loadBannerAddOns()
        self.startTimer()
    }
    func getCurrentLocation() {
        if(CLLocationManager.authorizationStatus() == .authorizedWhenInUse ||
           CLLocationManager.authorizationStatus() == .authorizedAlways) {
            self.loadData()
        }
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        // Only show navigation bar when pushing to a new view controller, not when switching tabs
        if let navController = self.navigationController,
           navController.viewControllers.count > 1,
           navController.viewControllers.last != self {
            // We're pushing to a new view controller
            self.navigationController?.setNavigationBarHidden(false, animated: animated)
        }
        
        self.stopTimer()
    }
    
    func loadFilterData() {
        FILTER_DATA = UserDefaultModule.shared.getFilterData()
        self.locationView.isHidden = false
        self.locationLabel.text = FILTER_DATA.location == "" ? CURRENT_LOCATION : FILTER_DATA.location
        
        let keys = Array(FILTER_DATA.toDictionary().keys)
        self.filterArray = keys.sorted()
        
        self.updateFilterDict = Utility.shared.filterStringToDict(FILTER_DATA.filters)
        self.getFilterArray()
        if self.filterArray.count > 0 {
            self.search_type = ""
            self.promotionTags = ""
            self.filterCollectionView.isHidden = false
        }
        else {
            self.search_type = "all"
            if (self.viewModel.getItemModel?.ads.count ?? 0) > 0 {
                self.promotionTags = self.convertIntoJSONString(arrayObject: (self.viewModel.getItemModel?.ads ?? [String]())) ?? ""
            }
            else {
                self.promotionTags = ""
            }
            if (FILTER_DATA.distance != "" && FILTER_DATA.isDistanceSlider && FILTER_DATA.location.lowercased() != CURRENT_LOCATION.lowercased()) {
            }
            else {
                self.filterCollectionView.isHidden = true
            }
        }
        DispatchQueue.main.async {
            self.filterCollectionView.reloadData()
            self.collectionView.reloadData()
        }
    }
    
    func configUI() {
        
        self.noItemStackView.isHidden = true
        self.noItemTitleLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 15), align: .center, text: "sorry")
        self.noItemDesLabel.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 14), align: .center, text: "noItem")
        
        self.collectionView.register(UINib(nibName: "HomeCatogoryCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "HomeCatogoryCollectionViewCell")
        self.filterCollectionView.register(UINib(nibName: "HomeFilterCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "HomeFilterCollectionViewCell")
        if let flowLayout = self.filterCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            flowLayout.estimatedItemSize = CGSize(width: 1, height: 1)
        }
        self.collectionView.register(UINib(nibName: "ImageCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ImageCollectionViewCell")
        self.collectionView.register(UINib(nibName: "HomeHeaderCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "HomeHeaderCollectionViewCell")
        self.collectionView.register(FeedBannerCollectionViewCell.self, forCellWithReuseIdentifier: "FeedBannerCollectionViewCell")
        self.locationView.cornerViewRadius()
        
        // Add shadow to locationView
        self.locationView.layer.shadowColor = UIColor.black.cgColor
        self.locationView.layer.shadowOpacity = 0.25
        self.locationView.layer.shadowOffset = CGSize(width: 0, height: 3)
        self.locationView.layer.shadowRadius = 6
        self.locationView.layer.masksToBounds = false
        self.locationView.clipsToBounds = false
        
        self.locationLabel.config(color: UIColor(named: "ThemeTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 13), align: .left, text: "WorldWide")
        self.SortByLabel.config(color: UIColor(named: "ThemeTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .center, text: "Sort_by")
        self.locationView.isUserInteractionEnabled = true
        if #available(iOS 10.0, *) {
            self.collectionView.refreshControl = refreshControl
        } else {
            self.collectionView.addSubview(refreshControl)
        }
        self.refreshControl.addTarget(self, action: #selector(self.refreshAct), for: .valueChanged)
        self.collectionView.alwaysBounceVertical = true
        self.locationView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.locationViewAct)))
        
        
        /**** Addons******/
        
        self.loadBannerAddOns()
    }
    
    private var isAdSenseEnabled: Bool {
        let admin = ADMIN_VIEW_MODEL.adminModel?.result
        return ((admin?.adsenseEnable ?? 0) == 1 || (admin?.googleAds ?? "").lowercased() == "enable") && !BANNNER_ID.isEmpty
    }

    private var activeNativeAdUnitID: String {
        let adminNativeID = (ADMIN_VIEW_MODEL.adminModel?.result.admobNativeIdIos ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return !adminNativeID.isEmpty ? adminNativeID : "ca-app-pub-3940256099942544/3986624511"
    }

    private var shouldShowInlineFeedAds: Bool {
        let admin = ADMIN_VIEW_MODEL.adminModel?.result
        return (admin?.adsenseEnable ?? 0) == 1 ||
            (admin?.googleAds ?? "").lowercased() == "enable" ||
            (admin?.admobNativeStatus ?? 0) == 1
    }

    private var isNativeAdEnabled: Bool {
        return (ADMIN_VIEW_MODEL.adminModel?.result.admobNativeStatus ?? 0) == 1
    }

    private var shouldShowTopNativeAd: Bool {
        // Match old Fasak iOS (1st pic): when admob_native_status == 1, show the Native Ad card at the top of Home;
        // otherwise show Admin/Location banner carousel first, falling back to Google Ad if no banner exists.
        return isNativeAdEnabled || (activeTopBanners.isEmpty && shouldShowInlineFeedAds)
    }

    private var shouldShowTopBannerCarousel: Bool {
        return !isNativeAdEnabled && !activeTopBanners.isEmpty
    }

    /// Top Banner priority matching Android's `rebuildDisplayBanners()`:
    /// - General banners when Admin `home_banner` / `banner` is enabled
    /// - Paid location banners when Admin `paid_banner` / `paidbannerstatus` is enabled
    /// Deduplicated by trimmed bannerImage (fallback bannerURL).
    private var activeTopBanners: [BannerDatumModel] {
        var combined = [BannerDatumModel]()
        var seen = Set<String>()
        let admin = ADMIN_VIEW_MODEL.adminModel?.result

        func appendUnique(_ source: [BannerDatumModel]) {
            for b in source {
                let img = (b.bannerImage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let url = (b.bannerURL ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let key = !img.isEmpty ? img : url
                guard !key.isEmpty, !seen.contains(key) else { continue }
                seen.insert(key)
                combined.append(b)
            }
        }

        if (admin?.banner ?? "").lowercased() == "enable", let adminBanners = admin?.bannerData {
            appendUnique(adminBanners)
        }
        if (admin?.paidBanner ?? "").lowercased() == "enable" {
            appendUnique(self.localBannerData)
        }
        return combined
    }

    private func isFeedAdRow(_ row: Int) -> Bool {
        return shouldShowInlineFeedAds && ((row + 1) % 9 == 0)
    }

    private func productIndex(forDisplayRow row: Int) -> Int {
        return shouldShowInlineFeedAds ? (row - (row / 9)) : row
    }

    private func displayRow(forProductIndex index: Int) -> Int {
        return shouldShowInlineFeedAds ? (index + (index / 8)) : index
    }

    func loadBannerAddOns() {
        // Top banner & Google Ad fallback are rendered in Section 0 (matching Android FragmentMainActivity)
        // so the legacy bottom 320x50 bar stays hidden to avoid duplicate/misplaced test banners.
        self.bannerView.isHidden = true
    }
    private func configaNavigationBarUI(){
        worldwideView.backgroundColor = UIColor(named: "lineviewColor")
        worldwideView.updateborder(color: UIColor(named: "textfieldBorderColor") ?? .gray, borderWidth: 1, radius: Int(worldwideView.frame.height)/2)
        
        // Set navigation bar background to white for Home tab
        self.navigationController?.navigationBar.barTintColor = .white
        self.navigationController?.navigationBar.backgroundColor = .white
        if #available(iOS 13.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .white
            self.navigationController?.navigationBar.standardAppearance = appearance
            self.navigationController?.navigationBar.scrollEdgeAppearance = appearance
        }
    }
    @objc func locationViewAct() {
        // MARK: Mabbox Addon
        /*
         let pageObj = MapViewController()
         pageObj.delegate = self
         pageObj.isFromHome = true
         pageObj.locationString = FILTER_DATA.location
         self.navigationController?.pushViewController(pageObj, animated: true)
         */
        /*
         let pageObj = LocationViewController()
         pageObj.delegate = self
         pageObj.locationString = FILTER_DATA.location
         self.navigationController?.pushViewController(pageObj, animated: true)
         */
        
        let pageObj = FilterViewController()
        pageObj.IsFromHome = true
        pageObj.filterDelegate = self
        self.navigationController?.pushViewController(pageObj, animated: true)
        
    }
    @objc func refreshAct() {
        self.offset = 0
        self.isFound = true
        self.nativeAdsByRow.removeAll()
        if self.filterArray.count > 0 {
            self.search_type = ""
        }
        else {
            self.search_type = "all"
            self.promotionTags = ""
        }
        self.loadAdminData()
    }
    func convertIntoJSONString(arrayObject: [String]) -> String? {
        do {
            let jsonData: Data = try JSONSerialization.data(withJSONObject: arrayObject, options: [])
            if  let jsonString = NSString(data: jsonData, encoding: String.Encoding.utf8.rawValue) {
                return jsonString as String
            }
            
        } catch let error as NSError {
            print("Array convertIntoJSON - \(error.description)")
        }
        return nil
    }
    func loadAdminData() {
        ADMIN_VIEW_MODEL.getAdminData(onSuccess: { (success) in
            StripeAPI.defaultPublishableKey = (ADMIN_VIEW_MODEL.adminModel?.result.stripePublicKey ?? "")
            self.fetchBanners()
            self.collectionView.reloadData()
            self.collectionView.bringSubviewToFront(self.refreshControl)
            self.loadBannerAddOns()
            self.presentLocationPopupIfNeeded()
        }) { (failure) in
            self.collectionView.reloadData()
        }
        self.loadData()
    }

    /// Respect Admin Panel `show_location_pop` flag (`enable`, `disable`, `both`).
    private func presentLocationPopupIfNeeded() {
        guard !HomeViewController.hasShownLocationPopupThisSession else { return }
        let popMode = (ADMIN_VIEW_MODEL.adminModel?.result.showLocationPop ?? "off").lowercased()
        let hasActiveLocation = !FILTER_DATA.location.isEmpty &&
            FILTER_DATA.location.lowercased() != "worldwide" &&
            FILTER_DATA.location.lowercased() != CURRENT_LOCATION.lowercased()
        let shouldShow = (popMode == "both") || ((popMode == "enable" || popMode == "on") && !hasActiveLocation)
        guard shouldShow else { return }
        HomeViewController.hasShownLocationPopupThisSession = true
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.isViewLoaded, self.view.window != nil else { return }
            let alert = UIAlertController(
                title: getLanguage["location"] ?? "Location",
                message: getLanguage["select_location_msg"] ?? "Choose how you want to set your location.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: getLanguage["current_location"] ?? "Current Location", style: .default, handler: { [weak self] _ in
                (UIApplication.shared.delegate as? AppDelegate)?.getCurrentLocation()
                self?.offset = 0
                self?.loadData()
            }))
            alert.addAction(UIAlertAction(title: getLanguage["enter_manually"] ?? "Enter Manually", style: .default, handler: { [weak self] _ in
                guard let self = self else { return }
                let pageObj = LocationViewController()
                pageObj.delegate = self
                pageObj.locationString = FILTER_DATA.location
                self.navigationController?.pushViewController(pageObj, animated: true)
            }))
            alert.addAction(UIAlertAction(title: getLanguage["cancel"] ?? "Cancel", style: .cancel, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }
    }
    
    func fetchBanners() {
        let lat = (FILTER_DATA.lat ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let lon = (FILTER_DATA.long ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let location = (FILTER_DATA.location ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let city = (FILTER_DATA.city ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let userId = UserDefaultModule.shared.getUserData()?.user_id ?? ""

        bannerRequestSequence += 1
        let requestId = bannerRequestSequence

        self.viewModel.getBanners(
            lat: lat.isEmpty ? "0" : lat,
            lon: lon.isEmpty ? "0" : lon,
            user_id: userId,
            location: location,
            city: city.isEmpty ? location : city,
            onSuccess: { [weak self] (banners, status) in
                guard let self = self, requestId == self.bannerRequestSequence else { return }
                self.localBannerData = banners
                self.isBannerEnabled = ((ADMIN_VIEW_MODEL.adminModel?.result.paidBanner ?? "").lowercased() == "enable") || (status.lowercased() == "enable")
                DispatchQueue.main.async {
                    self.collectionView.reloadSections(IndexSet(integer: 0))
                    self.loadBannerAddOns()
                }
            },
            onFailure: { (error) in
                print("Banner fetch error: \(error)")
            }
        )
    }
    func loadData() {
        if !indicatorView.isAnimating {
            self.refreshControl.layoutIfNeeded()
            self.refreshControl.beginRefreshing()
            self.locationView.isHidden = true
        }
        else {
            self.refreshControl.endRefreshing()
        }
        if self.filterArray.count == 0 && (FILTER_DATA.location == "" || FILTER_DATA.location.lowercased() == "worldwide" || FILTER_DATA.location.lowercased() == CURRENT_LOCATION.lowercased()) {
            self.search_type = "all"
            FILTER_DATA.lat = ""
            FILTER_DATA.long = ""
            if self.offset == 0 {
                self.promotionTags = ""
            }
        }
        else if (FILTER_DATA.location == "" || FILTER_DATA.location.lowercased() == "worldwide" || FILTER_DATA.location.lowercased() == CURRENT_LOCATION.lowercased()) {
            FILTER_DATA.lat = ""
            FILTER_DATA.long = ""
        }
        else if FILTER_DATA.location.lowercased() != "worldwide" &&  FILTER_DATA.getSortID() == "1" && FILTER_DATA.Category_id == "" && FILTER_DATA.Price == "0" && FILTER_DATA.posted_within == "" && FILTER_DATA.Search_key == ""{
            self.search_type = "all"
            if self.offset == 0 {
                self.promotionTags = ""
            }
        }
        else {
            self.search_type = ""
            self.promotionTags = ""
        }
        self.updateFilterDict = Utility.shared.filterStringToDict(FILTER_DATA.filters)
        let multiString = (self.updateFilterDict?.multilevel.map({$0.id ?? ""}) ?? [String]())
        let dropDownString = (self.updateFilterDict?.dropdown.map({$0.id ?? ""}) ?? [String]())
        
        var rangeString: [Dictionary<String, String>] = []
        if let rangeModel = self.updateFilterDict?.range {
            for range in rangeModel {
                rangeString.append(range.toDictionary())
            }
        }
        let filterDict = ["dropdown": dropDownString, "multilevel": multiString, "range": rangeString] as [String : Any]
        let filterString = Utility.shared.filterRangeString(filterDict)
        let product_id = ADMIN_VIEW_MODEL.productBeforeModel?.result.productCondition.filter({$0.id == Int(FILTER_DATA.product_condition)}).first?.id ?? 0
        
        
        if FILTER_DATA.distance == "" || !FILTER_DATA.isDistanceSlider {
            let rule = FilterDataModel.distanceRule(for: FILTER_DATA.location)
            FILTER_DATA.distance = rule.defaultKm
        }
        if (FILTER_DATA.distance_type ?? "").isEmpty {
            FILTER_DATA.distance_type = "\(ADMIN_VIEW_MODEL.adminModel?.result.distanceType ?? "km")"
        }
        
        var Finalprice = ""
        switch FILTER_DATA.Price {
        case "0-99999999":
            Finalprice = "0"
        default:
            Finalprice = FILTER_DATA.Price
        }
        
        if self.offset > 0 && self.isLoadingMore {
            return
        }
        self.isLoadingMore = true
        
        self.viewModel.getItems(type: "search", price: Finalprice, search_key: FILTER_DATA.Search_key, category_id: FILTER_DATA.Category_id, subcategory_id: FILTER_DATA.subcategory_id, user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "", item_id: FILTER_DATA.item_id, seller_id: FILTER_DATA.seller_id, sorting_id: FILTER_DATA.getSortID(), offset: "\(self.offset)", limit: "20", posted_within: FILTER_DATA.posted_within, distance: FILTER_DATA.distance, distance_type: FILTER_DATA.distance_type, lang_type: DEFAULT_LANGUAGE_CODE, filters: filterString, product_condition: "\(product_id)", child_category_id: FILTER_DATA.child_category_id, lon: FILTER_DATA.long, lat: FILTER_DATA.lat,search_type: search_type,promotionTags: self.promotionTags, search_location: FILTER_DATA.location ?? "", city_name: FILTER_DATA.city ?? "", product_type: "Active", onSuccess: { (success) in
            self.isLoadingMore = false
            if self.offset == 0 {
                self.itemModel.removeAll()
            }
            if !success {
                self.isFound = false
                if self.itemModel.count == 0 {
                    self.noItemStackView.isHidden = false
                }
                else {
                    self.noItemStackView.isHidden = true
                }
            }
            else {
                if let result = self.viewModel.getItemModel?.result {
                    let existingIDs = Set(self.itemModel.compactMap { $0.id })
                    let uniqueNewItems = result.items.filter { item in
                        guard let itemId = item.id else { return true }
                        return !existingIDs.contains(itemId)
                    }
                    self.itemModel += uniqueNewItems
                    // Stop pagination cleanly when backend returns fewer than requested limit or only duplicates
                    self.isFound = result.items.count >= 50 && !uniqueNewItems.isEmpty
                    if (self.viewModel.getItemModel?.ads.count ?? 0) > 0 {
                        self.promotionTags = self.convertIntoJSONString(arrayObject: (self.viewModel.getItemModel?.ads ?? [String]())) ?? ""
                    }
                    else {
                        self.promotionTags = ""
                    }
                }
                else {
                    self.isFound = false
                }
                if self.itemModel.count == 0 {
                    self.noItemStackView.isHidden = false
                }
                else {
                    self.noItemStackView.isHidden = true
                }
            }
            self.refreshControl.endRefreshing()
            self.bottomLoader.stopAnimating()
            
            Utility.shared.stopAnimation(viewController: self)
            self.collectionView.reloadData()
            self.loadFilterData()
            
        }) { (failure) in
            self.isLoadingMore = false
            self.refreshControl.endRefreshing()
            self.bottomLoader.stopAnimating()
            Utility.shared.stopAnimation(viewController: self)
        }
    }
    func startTimer() {
        timer?.invalidate()
        timer = nil
        timer = Timer.scheduledTimer(timeInterval: 5.0, target: self, selector: #selector(self.timerAct), userInfo: nil, repeats: true)
    }
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    @objc func timerAct() {
        if let cell = self.collectionView.cellForItem(at: IndexPath(item: 0, section: 0)) as? HomeHeaderCollectionViewCell {
            guard cell.bannerData.count > 1 else { return }
            cell.itemCount += 1
            if cell.pageControll.currentPage < (cell.bannerData.count - 1) {
                cell.pageControll.currentPage += 1
                cell.collectionView.layoutIfNeeded()
                cell.collectionView.setContentOffset(CGPoint(x: cell.pageControll.currentPage * Int(cell.collectionView.bounds.width), y: 0), animated: true)
            } else {
                cell.pageControll.currentPage = 0
                cell.collectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .left, animated: true)
            }
        }
    }
    func getFilterArray() {
        if FILTER_DATA.Category_id != "", let category = ADMIN_VIEW_MODEL.productBeforeModel?.result.category.filter({$0.categoryId == (FILTER_DATA.Category_id)}).first {
            self.categoryFilterArray = category.filters
            if FILTER_DATA.subcategory_id != "", let subCategory = category.subcategory.filter({$0.subId == FILTER_DATA.subcategory_id}).first {
                self.categoryFilterArray = (self.categoryFilterArray + subCategory.filters)
                if FILTER_DATA.child_category_id != "",let childCategory = subCategory.childCategory.filter({$0.childId == FILTER_DATA.child_category_id}).first {
                    self.categoryFilterArray = (self.categoryFilterArray + childCategory.filters)
                }
            }
        }
    }
    
    @IBAction func SearchAct(_ sender: Any) {
        let pageObj = SearchViewController()
        pageObj.categoryData = FILTER_DATA
        pageObj.searchDelegate = self
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    
    @IBAction func FilterAct(_ sender: Any) {
        let pageObj = FilterViewController()
        pageObj.filterDelegate = self
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    
    @IBAction func LocationAct(_ sender: Any) {
        let pageObj = LocationViewController()
        pageObj.delegate = self
        pageObj.locationString = FILTER_DATA.location
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    
}
extension HomeViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == self.collectionView {
            if self.noItemStackView.isHidden {
                if section == 0 {
                    if self.shouldShowTopBannerCarousel || self.shouldShowTopNativeAd {
                        return 1
                    }
                } else if section == 1 {
                    if (ADMIN_VIEW_MODEL.adminModel?.result.category.count ?? 0) > 0 {
                        return 1
                    }
                } else {
                    return shouldShowInlineFeedAds ? (self.itemModel.count + (self.itemModel.count / 8)) : self.itemModel.count
                }
            }
            return 0
        }
        else {
            if section == 0 {
                return self.filterArray.count
            }
            else {
                return ((self.updateFilterDict?.dropdown.count ?? 0) + (self.updateFilterDict?.multilevel.count ?? 0) + (self.updateFilterDict?.range.count ?? 0))
            }
        }
    }
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        if collectionView == self.collectionView {
            return 3
        }
        else {
            return 2
        }
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == self.collectionView {
            if indexPath.section == 0 {
                if self.shouldShowTopBannerCarousel {
                    let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeHeaderCollectionViewCell", for: indexPath) as! HomeHeaderCollectionViewCell
                    cell.loadData(self.activeTopBanners)
                    cell.homeVC = self
                    return cell
                }
                let adCell = collectionView.dequeueReusableCell(withReuseIdentifier: "FeedBannerCollectionViewCell", for: indexPath) as! FeedBannerCollectionViewCell
                adCell.configure(
                    rootViewController: self,
                    adUnitID: self.activeNativeAdUnitID,
                    cachedAd: self.nativeAdsByRow[-1]
                ) { [weak self] loadedAd in
                    self?.nativeAdsByRow[-1] = loadedAd
                }
                return adCell
             }
            else if indexPath.section == 1 {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeCatogoryCollectionViewCell", for: indexPath) as! HomeCatogoryCollectionViewCell
                cell.loadCategoryData(ADMIN_VIEW_MODEL.adminModel?.result.category ?? [CategoryModel]())
                cell.homeVC = self
                return cell
            }
            else {
                if isFeedAdRow(indexPath.row) {
                    let adCell = collectionView.dequeueReusableCell(withReuseIdentifier: "FeedBannerCollectionViewCell", for: indexPath) as! FeedBannerCollectionViewCell
                    let rowKey = indexPath.row
                    adCell.configure(
                        rootViewController: self,
                        adUnitID: self.activeNativeAdUnitID,
                        cachedAd: self.nativeAdsByRow[rowKey]
                    ) { [weak self] loadedAd in
                        self?.nativeAdsByRow[rowKey] = loadedAd
                    }
                    return adCell
                }
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ImageCollectionViewCell", for: indexPath) as! ImageCollectionViewCell
                let itemIdx = productIndex(forDisplayRow: indexPath.row)
                if self.itemModel.count > itemIdx && itemIdx >= 0 {
                    cell.loadData(self.itemModel[itemIdx], at: itemIdx)
                    cell.delegate = self  // Set delegate for like button
                }
                if self.itemModel.count >= 50 && itemIdx == (self.itemModel.count - 1) && self.isFound && !self.isLoadingMore {
                    self.offset = self.itemModel.count
                    self.bottomLoader.startAnimating()
                    self.loadData()
                }
                
                return cell
            }
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeFilterCollectionViewCell", for: indexPath) as! HomeFilterCollectionViewCell
                  cell.isFromChat = false
                  cell.filterLabel.text = ""
                 if indexPath.section == 0 {
                    if self.filterArray.count > indexPath.row {
                        cell.filterLabel.text = FILTER_DATA.toDictionary()[self.filterArray[indexPath.row]]
                    }
                    else {
                        cell.filterLabel.text = "\(getLanguage["within"] ?? "within") \(Int(FILTER_DATA.distance ?? "") ?? 0) \(FILTER_DATA.distance_type ?? "")"
                    }
                    cell.cancelButton.tag = (indexPath.row * 10) + indexPath.section
                 }
                else {
                    for filterVal in self.categoryFilterArray {
                        if (self.updateFilterDict?.dropdown.count ?? 0) > indexPath.row {
                            if let filter = filterVal.values.filter({$0.parentId == (self.updateFilterDict?.dropdown[indexPath.row].id ?? "") && (self.updateFilterDict?.dropdown[indexPath.row].catType ?? "") == filterVal.categoryType}).first {
                                cell.filterLabel.text = filter.parentLabel
                                cell.cancelButton.tag = (((Int(self.updateFilterDict?.dropdown[indexPath.row].id ?? "") ?? 0)*10) + indexPath.section)
                            }
                        }
                        else if (self.updateFilterDict?.multilevel.count ?? 0) > (indexPath.row - ((self.updateFilterDict?.dropdown.count ?? 0))) {
                            let row = (indexPath.row - ((self.updateFilterDict?.dropdown.count ?? 0)))
                            for multiFilter in filterVal.values {
                                let childFilter = multiFilter.parentValues.filter({$0.childId == (self.updateFilterDict?.multilevel[row].id ?? "") && filterVal.categoryType == (self.updateFilterDict?.multilevel[row].catType ?? "")})
                                for childVal in childFilter {
                                    if childVal.childId == (self.updateFilterDict?.multilevel[row].id ?? "") {
                                        cell.filterLabel.text = childVal.childName
                                        cell.cancelButton.tag = (((Int(self.updateFilterDict?.multilevel[row].id ?? "") ?? 0) * 10) + indexPath.section)
                                     }
                                }
                            }
                        }
                        else {
                            let row = (indexPath.row - (((self.updateFilterDict?.dropdown.count ?? 0)+(self.updateFilterDict?.multilevel.count ?? 0))))
                            if (self.updateFilterDict?.range.count ?? 0) > row {
                                 if self.updateFilterDict?.range[row].id == filterVal.id {
    //                                cell.filterLabel.text = filterVal.label
                                    cell.filterLabel.text = "\(self.updateFilterDict?.range[row].min_value ?? "")-\(self.updateFilterDict?.range[row].max_value ?? "")"
                                    cell.cancelButton.tag = ((Int(self.updateFilterDict?.range[row].id ?? "") ?? 0)*10 + indexPath.section)
                                 }
                            }
                        }
                    }
                }
                 cell.cancelButton.addTarget(self, action: #selector(self.cancelButtonAct(_:)), for: .touchUpInside)
              return cell
           }
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == self.collectionView && indexPath.section == 2 {
            guard !isFeedAdRow(indexPath.row) else { return }
            let itemIdx = productIndex(forDisplayRow: indexPath.row)
            if self.itemModel.count > itemIdx && itemIdx >= 0 {
                let pageObj = ItemDetailsViewController()
                pageObj.itemDetails = self.itemModel[itemIdx]
                pageObj.likeDelegate = self
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
        }
    }
    @objc func LikeedAct(){
        let Vm = ItemDetailsViewModel()
        Vm.itemLikedAct(user_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), item_id: "", onSuccess: { (success) in
        }) { (failure) in
        }
    }
    @objc func bannerURLAct(_ url: String) {
        if let bannerURL = URL(string: url.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "") {
            if UIApplication.shared.canOpenURL(bannerURL) {
                UIApplication.shared.open(bannerURL, options: [:], completionHandler: nil)
            }
        }
        else {
        }
    }
    @objc func cancelButtonAct(_ sender: UIButton) {
        let section = sender.tag % 10
        let row = sender.tag / 10
        if section == 0 && self.filterArray.count > row {
            if self.filterArray[row] == "type" {
                FILTER_DATA.type = ""
            }
            if self.filterArray[row] == "Price" {
                FILTER_DATA.Price = "0-99999999"
            }
            if self.filterArray[row] == "Search_key" {
                FILTER_DATA.Search_key = ""
            }
            if self.filterArray[row] == "Category" {
                FILTER_DATA.Category_id = ""
                FILTER_DATA.subcategory_id = ""
                FILTER_DATA.child_category_id = ""
                FILTER_DATA.product_condition = ""
                FILTER_DATA.filters = ""
            }
            if self.filterArray[row] == "sorting_id" {
                FILTER_DATA.sorting_id = ""
            }
            if self.filterArray[row] == "posted_within" {
                FILTER_DATA.posted_within = ""
            }
            if self.filterArray[row] == "distance" {
                FILTER_DATA.distance = ""
                FILTER_DATA.isDistanceSlider = false
            }
            if self.filterArray[row] == "product_condition" {
                FILTER_DATA.product_condition = ""
            }
            if self.filterArray[row] == "location" {
                FILTER_DATA.location = ""
                FILTER_DATA.lat = ""
                FILTER_DATA.long = ""
            }
            let keys = Array(FILTER_DATA.toDictionary().keys)
            self.filterArray = keys
            self.updateFilterDict = Utility.shared.filterStringToDict(FILTER_DATA.filters)
        }
        else {
            if section == 0 {
                FILTER_DATA.distance = ""
                FILTER_DATA.isDistanceSlider = false
            }
            else {
                if self.updateFilterDict?.dropdown.contains(where: {$0.id == "\(row)"}) ?? false {
                    self.updateFilterDict?.dropdown.removeAll(where: {$0.id == "\(row)"})
                }
                else if self.updateFilterDict?.multilevel.contains(where: {$0.id == "\(row)"}) ?? false {
                    self.updateFilterDict?.multilevel.removeAll(where: {$0.id == "\(row)"})
                }
                else if self.updateFilterDict?.range.contains(where: {$0.id == "\(row)"}) ?? false {
                    self.updateFilterDict?.range.removeAll(where: {$0.id == "\(row)"})
                }
                if let updateFilter = self.updateFilterDict {
                    FILTER_DATA.filters = Utility.shared.filterDictToString(updateFilter)
                }
            }
        }
        UserDefaultModule.shared.setFilterData(FILTER_DATA)
        self.offset = 0
        self.isFound = true
        self.noItemStackView.isHidden = true
        self.itemModel.removeAll()
        
        if self.filterArray.count == 0 {
            if (FILTER_DATA.distance != "" && FILTER_DATA.isDistanceSlider && FILTER_DATA.location.lowercased() != CURRENT_LOCATION.lowercased()) {
            }
            else {
                self.refreshFilter!(true)
                self.filterCollectionView.isHidden = true
            }
        }
        self.filterCollectionView.reloadData()
        self.collectionView.reloadData()
        self.loadData()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == self.collectionView {
            var widthMode = (self.collectionView.frame.width/2 - 15)
            var heightMode = CGFloat(255)
            if indexPath.section == 0 || indexPath.section == 1 {
                if indexPath.section == 0 {
                    if self.shouldShowTopBannerCarousel {
                        widthMode = self.collectionView.frame.width
                        heightMode = 250
                    } else {
                        widthMode = max(0, self.collectionView.frame.width - 20)
                        heightMode = 290
                    }
                }
                else {
                    widthMode = self.collectionView.frame.width
                    heightMode = 90
                }
            }
            else if isFeedAdRow(indexPath.row) {
                widthMode = max(0, self.collectionView.frame.width - 20)
                heightMode = 290
            }
            else {
                heightMode = 255
            }
            return CGSize(width: widthMode, height: heightMode)
        }
        else {
            return CGSize(width: 70, height: 30)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        if section == 2 {
            return UIEdgeInsets(top: 10, left: 10, bottom: 0, right: 10)
        }
        return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        if collectionView.contentOffset.y < 150 {
            self.locationView.isHidden = false
            self.isviewVisible = false
            DispatchQueue.main.asyncAfter(deadline: .now()+2) {
                self.isviewVisible = true
                self.locationView.isHidden = true
            }
        }
        else if self.locationView.isHidden == true && self.isviewVisible == true {
            self.locationView.isHidden = false
//            UIView.transition(with: self.locationView, duration: 0.5, options: .transitionCrossDissolve, animations: {
//                self.locationView.isHidden = false
//            }) { (bool) in
//                self.isviewVisible = false
//                DispatchQueue.main.asyncAfter(deadline: .now()+2) {
//                    self.isviewVisible = true
//                    self.locationView.isHidden = true
//                }
//            }
        }
    }
    @objc func selectedCategoryAct(_ selectedIndex: Int) {
        if ADMIN_VIEW_MODEL.adminModel?.result.category[selectedIndex].subcategory.count ?? 0 > 0 {
            let pageObj = CategoryViewController()
            let selectedCategory = ADMIN_VIEW_MODEL.adminModel?.result.category[selectedIndex]
            pageObj.CategoryDetails = CategoryDetailsModel(Category_id: "\(selectedCategory?.categoryId ?? 0)", subcategory_id: "", child_category_id: "")
            
            if "\(selectedCategory?.categoryId ?? 0)" == FILTER_DATA.Category_id {
                pageObj.CategoryDetails = CategoryDetailsModel(Category_id: "\(selectedCategory?.categoryId ?? 0)", subcategory_id: FILTER_DATA.subcategory_id, child_category_id: FILTER_DATA.child_category_id)
            }
            pageObj.subCategory = selectedCategory?.subcategory ?? [SubcategoryModel]()
            pageObj.delegate = self
            pageObj.categoryViewType = 2
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else {
            
            FILTER_DATA.subcategory_id = ""
            FILTER_DATA.child_category_id = ""
            FILTER_DATA.filters = ""
            FILTER_DATA.Category_id = "\(ADMIN_VIEW_MODEL.adminModel?.result.category[selectedIndex].categoryId ?? 0)"
            UserDefaultModule.shared.setFilterData(FILTER_DATA)
            self.loadFilterData()
            self.itemModel.removeAll()
            indicatorView.startAnimating()
            self.loadData()
            
        }
    }
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        self.lastContentOffset = scrollView.contentOffset.y
    }
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if scrollView == self.collectionView && self.lastContentOffset > scrollView.contentOffset.y {
            let contentOffset = scrollView.contentOffset.y
            if contentOffset <= 50 && !self.isLoadingMore {
                //                self.refreshControl.beginRefreshing()
                //                self.isLoadingMore = true
                DispatchQueue.global(qos: .background).async {
                    //                    self.offSet = self.chatModelArray.count
                    //                    print("self.offSet\(self.offSet)")
                }
            }
        }
    }
}
extension HomeViewController: SearchDelegate, CategoryDelegate {
    func updateSearchData(_ searchData: FilterDataModel) {
        FILTER_DATA = searchData
        UserDefaultModule.shared.setFilterData(FILTER_DATA)
        self.itemModel.removeAll()
        self.collectionView.reloadData()
        self.offset = 0
        self.isFound = true
        self.loadFilterData()
        self.loadData()
    }
    func updateCategoryData(_ searchData: CategoryDetailsModel) {
        FILTER_DATA.Category_id = searchData.Category_id
        FILTER_DATA.subcategory_id = searchData.subcategory_id
        FILTER_DATA.child_category_id = searchData.child_category_id
        FILTER_DATA.filters = ""
        UserDefaultModule.shared.setFilterData(FILTER_DATA)
        self.itemModel.removeAll()
        self.collectionView.reloadData()
        self.offset = 0
        self.isFound = true
        self.loadFilterData()
        self.loadData()
    }
    func locationAct(city: String, state: String, country: String,  countryCode: String, lat: String, long: String, location: String) {
        let rule = FilterDataModel.distanceRule(for: location)
        FILTER_DATA.distance = rule.defaultKm
        FILTER_DATA.isDistanceSlider = false
        FILTER_DATA.location = location
        FILTER_DATA.city = city
        FILTER_DATA.state = state
        FILTER_DATA.lat = lat
        FILTER_DATA.long = long
        FILTER_DATA.country = country
        UserDefaultModule.shared.setFilterData(FILTER_DATA)
        // Clear stale location banner cache and re-fetch for new location
        self.localBannerData.removeAll()
        self.isBannerEnabled = false
        self.fetchBanners()
        self.loadBannerAddOns()
        self.itemModel.removeAll()
        self.collectionView.reloadData()
        self.offset = 0
        self.isFound = true
        self.isLoadingMore = false
        self.loadFilterData()
        self.loadData()
    }
}
extension HomeViewController: likeDelegate, LikeButtonDelegate {
    func likeAct(_ id: Int, isLiked: String) {
        self.itemModel.filter({$0.id == id}).first?.liked = isLiked
        self.collectionView.reloadData()
    }
    
    func likeButtonTapped(at index: Int, itemId: Int) {
        // Optimistic UI update
        let isLiked = self.itemModel[index].liked == "yes"
        let newStatus = isLiked ? "no" : "yes"
        self.itemModel[index].liked = newStatus
        
        // Update like count
        if var count = self.itemModel[index].likesCount {
            if newStatus == "yes" {
                count += 1
            } else {
                count = max(0, count - 1)
            }
            self.itemModel[index].likesCount = count
        }
        
        // Reload specific cell using display row index
        let row = self.displayRow(forProductIndex: index)
        if row < self.collectionView.numberOfItems(inSection: 2) {
            self.collectionView.reloadItems(at: [IndexPath(item: row, section: 2)])
        } else {
            self.collectionView.reloadData()
        }
        
        // Call API
        let Vm = ItemDetailsViewModel()
        Vm.itemLikedAct(user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "", item_id: "\(itemId)", onSuccess: { (success) in
            // API success, UI already updated
        }) { (failure) in
            // Revert on failure
            self.itemModel[index].liked = isLiked ? "yes" : "no"
            // Revert count
            if var count = self.itemModel[index].likesCount {
                if newStatus == "yes" {
                    count = max(0, count - 1)
                } else {
                    count += 1
                }
                self.itemModel[index].likesCount = count
            }
            let revertRow = self.displayRow(forProductIndex: index)
            if revertRow < self.collectionView.numberOfItems(inSection: 2) {
                self.collectionView.reloadItems(at: [IndexPath(item: revertRow, section: 2)])
            } else {
                self.collectionView.reloadData()
            }
        }
    }
}

extension HomeViewController: GADBannerViewDelegate{
    /// Tells the delegate an ad request loaded an ad.
    func bannerViewDidReceiveAd(_ bannerView: GADBannerView) {
        print("bannerViewDidReceiveAd")
        bannerView.isHidden = false
        bannerView.alpha = 0
        UIView.animate(withDuration: 1, animations: {
            bannerView.alpha = 1
        })
    }

    func adViewDidReceiveAd(_ bannerView: GADBannerView) {
        bannerViewDidReceiveAd(bannerView)
    }

    /// Tells the delegate an ad request failed.
    func bannerView(_ bannerView: GADBannerView, didFailToReceiveAdWithError error: Error) {
      print("adView:didFailToReceiveAdWithError: \(error.localizedDescription)")
    }
    
    /// Tells the delegate that a full-screen view will be presented in response
    /// to the user clicking on an ad.
    func adViewWillPresentScreen(_ bannerView: GADBannerView) {
      print("adViewWillPresentScreen")
    }

    /// Tells the delegate that the full-screen view will be dismissed.
    func adViewWillDismissScreen(_ bannerView: GADBannerView) {
      print("adViewWillDismissScreen")
    }

    /// Tells the delegate that the full-screen view has been dismissed.
    func adViewDidDismissScreen(_ bannerView: GADBannerView) {
      print("adViewDidDismissScreen")
    }

    /// Tells the delegate that a user click will open another app (such as
    /// the App Store), backgrounding the current app.
    func adViewWillLeaveApplication(_ bannerView: GADBannerView) {
      print("adViewWillLeaveApplication")
    }
    
 }

/// Collection cell wrapper for inline Google AdMob Native Ad cards matching the original Fasak layout, shown after every 8 product items.
final class FeedBannerCollectionViewCell: UICollectionViewCell, GADNativeAdLoaderDelegate {
    private let nativeAdView = GADNativeAdView()
    private let adChoicesView = GADAdChoicesView()
    private let mediaView = GADMediaView()
    private let iconImageView = UIImageView()
    private let headlineLabel = UILabel()
    private let adBadgeLabel = UILabel()
    private let advertiserLabel = UILabel()
    private let ctaButton = UIButton(type: .system)
    private let placeholderLabel = UILabel()

    private var adLoader: GADAdLoader?
    private weak var hostViewController: UIViewController?
    private var loadedUnitID: String = ""
    private var hasRetriedWithTestID = false
    private var onAdLoaded: ((GADNativeAd) -> Void)?
    private var isLoading = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayout()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupLayout() {
        contentView.backgroundColor = .clear

        // Clean white card matching old Fasak Native Ad layout
        nativeAdView.translatesAutoresizingMaskIntoConstraints = false
        nativeAdView.backgroundColor = .white
        nativeAdView.layer.cornerRadius = 2
        nativeAdView.clipsToBounds = true
        contentView.addSubview(nativeAdView)

        // Top-left gold/amber "Ad" badge
        adBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        adBadgeLabel.text = "Ad"
        adBadgeLabel.font = UIFont.systemFont(ofSize: 11, weight: .bold)
        adBadgeLabel.textColor = .white
        adBadgeLabel.backgroundColor = UIColor(red: 0.96, green: 0.72, blue: 0.16, alpha: 1.0) // #F5B829
        adBadgeLabel.textAlignment = .center
        adBadgeLabel.layer.cornerRadius = 2
        adBadgeLabel.clipsToBounds = true
        nativeAdView.addSubview(adBadgeLabel)

        // Top-right AdChoices icon
        adChoicesView.translatesAutoresizingMaskIntoConstraints = false
        nativeAdView.addSubview(adChoicesView)

        // Center hero media view
        mediaView.translatesAutoresizingMaskIntoConstraints = false
        mediaView.backgroundColor = UIColor(white: 0.96, alpha: 1.0)
        mediaView.contentMode = .scaleAspectFill
        mediaView.clipsToBounds = true
        nativeAdView.addSubview(mediaView)

        // Loading placeholder text
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        placeholderLabel.text = "Loading Ad..."
        placeholderLabel.textColor = UIColor(white: 0.55, alpha: 1.0)
        placeholderLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        placeholderLabel.textAlignment = .center
        mediaView.addSubview(placeholderLabel)

        // Bottom-left square app icon
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.layer.cornerRadius = 6
        iconImageView.clipsToBounds = true
        nativeAdView.addSubview(iconImageView)

        // Headline beside icon
        headlineLabel.translatesAutoresizingMaskIntoConstraints = false
        headlineLabel.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        headlineLabel.textColor = UIColor(red: 0.13, green: 0.13, blue: 0.13, alpha: 1.0)
        headlineLabel.numberOfLines = 1
        headlineLabel.lineBreakMode = .byTruncatingTail
        nativeAdView.addSubview(headlineLabel)

        // Subtle secondary advertiser/rating text beneath headline
        advertiserLabel.translatesAutoresizingMaskIntoConstraints = false
        advertiserLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        advertiserLabel.textColor = UIColor(red: 0.50, green: 0.50, blue: 0.50, alpha: 1.0)
        advertiserLabel.numberOfLines = 1
        nativeAdView.addSubview(advertiserLabel)

        // Bottom-right clean blue text CTA button (no solid bar)
        ctaButton.translatesAutoresizingMaskIntoConstraints = false
        ctaButton.backgroundColor = .clear
        ctaButton.setTitleColor(UIColor(red: 0.0, green: 0.478, blue: 1.0, alpha: 1.0), for: .normal)
        ctaButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        ctaButton.titleLabel?.numberOfLines = 1
        ctaButton.titleLabel?.adjustsFontSizeToFitWidth = true
        ctaButton.titleLabel?.minimumScaleFactor = 0.75
        ctaButton.contentHorizontalAlignment = .right
        ctaButton.setContentHuggingPriority(.required, for: .horizontal)
        ctaButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        ctaButton.isUserInteractionEnabled = false // GADNativeAdView handles clicks
        nativeAdView.addSubview(ctaButton)

        // Bind GADNativeAdView outlets (set adChoicesView before nativeAd)
        nativeAdView.adChoicesView = adChoicesView
        nativeAdView.mediaView = mediaView
        nativeAdView.iconView = iconImageView
        nativeAdView.headlineView = headlineLabel
        nativeAdView.advertiserView = advertiserLabel
        nativeAdView.callToActionView = ctaButton

        NSLayoutConstraint.activate([
            nativeAdView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            nativeAdView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            nativeAdView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            nativeAdView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            adBadgeLabel.topAnchor.constraint(equalTo: nativeAdView.topAnchor, constant: 6),
            adBadgeLabel.leadingAnchor.constraint(equalTo: nativeAdView.leadingAnchor, constant: 8),
            adBadgeLabel.widthAnchor.constraint(equalToConstant: 24),
            adBadgeLabel.heightAnchor.constraint(equalToConstant: 16),

            adChoicesView.centerYAnchor.constraint(equalTo: adBadgeLabel.centerYAnchor),
            adChoicesView.trailingAnchor.constraint(equalTo: nativeAdView.trailingAnchor, constant: -8),
            adChoicesView.widthAnchor.constraint(equalToConstant: 20),
            adChoicesView.heightAnchor.constraint(equalToConstant: 20),

            mediaView.topAnchor.constraint(equalTo: adBadgeLabel.bottomAnchor, constant: 6),
            mediaView.leadingAnchor.constraint(equalTo: nativeAdView.leadingAnchor, constant: 8),
            mediaView.trailingAnchor.constraint(equalTo: nativeAdView.trailingAnchor, constant: -8),
            mediaView.heightAnchor.constraint(equalToConstant: 168),

            placeholderLabel.centerXAnchor.constraint(equalTo: mediaView.centerXAnchor),
            placeholderLabel.centerYAnchor.constraint(equalTo: mediaView.centerYAnchor),

            iconImageView.topAnchor.constraint(equalTo: mediaView.bottomAnchor, constant: 10),
            iconImageView.leadingAnchor.constraint(equalTo: nativeAdView.leadingAnchor, constant: 8),
            iconImageView.widthAnchor.constraint(equalToConstant: 56),
            iconImageView.heightAnchor.constraint(equalToConstant: 56),
            iconImageView.bottomAnchor.constraint(lessThanOrEqualTo: nativeAdView.bottomAnchor, constant: -10),

            headlineLabel.topAnchor.constraint(equalTo: iconImageView.topAnchor, constant: 4),
            headlineLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 10),
            headlineLabel.trailingAnchor.constraint(lessThanOrEqualTo: ctaButton.leadingAnchor, constant: -8),

            advertiserLabel.topAnchor.constraint(equalTo: headlineLabel.bottomAnchor, constant: 4),
            advertiserLabel.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),
            advertiserLabel.trailingAnchor.constraint(lessThanOrEqualTo: ctaButton.leadingAnchor, constant: -8),

            ctaButton.topAnchor.constraint(equalTo: iconImageView.topAnchor, constant: 2),
            ctaButton.trailingAnchor.constraint(equalTo: nativeAdView.trailingAnchor, constant: -10),
            ctaButton.widthAnchor.constraint(lessThanOrEqualToConstant: 130),
            ctaButton.heightAnchor.constraint(equalToConstant: 32)
        ])
    }

    func configure(
        rootViewController: UIViewController,
        adUnitID: String,
        cachedAd: GADNativeAd?,
        onLoaded: @escaping (GADNativeAd) -> Void
    ) {
        self.onAdLoaded = onLoaded
        if let cachedAd = cachedAd {
            apply(nativeAd: cachedAd)
            return
        }
        guard !adUnitID.isEmpty else { return }
        if isLoading && loadedUnitID == adUnitID {
            return
        }

        // Clear stale content while fetching
        placeholderLabel.text = "Loading Ad..."
        placeholderLabel.isHidden = false
        headlineLabel.text = ""
        advertiserLabel.text = ""
        advertiserLabel.isHidden = true
        iconImageView.image = nil
        ctaButton.isHidden = true
        adBadgeLabel.isHidden = false

        isLoading = true
        hostViewController = rootViewController
        loadedUnitID = adUnitID
        hasRetriedWithTestID = (adUnitID == "ca-app-pub-3940256099942544/3986624511")
        let loader = GADAdLoader(
            adUnitID: adUnitID,
            rootViewController: rootViewController,
            adTypes: [.native],
            options: nil
        )
        loader.delegate = self
        adLoader = loader
        loader.load(GADRequest())
    }

    private func apply(nativeAd: GADNativeAd) {
        placeholderLabel.isHidden = true
        headlineLabel.text = nativeAd.headline

        if let iconImage = nativeAd.icon?.image {
            iconImageView.image = iconImage
            iconImageView.isHidden = false
        } else {
            iconImageView.image = nil
            iconImageView.isHidden = true
        }

        var secondaryParts = [String]()
        if let rating = nativeAd.starRating?.doubleValue, rating > 0 {
            secondaryParts.append(String(format: "★ %.1f", rating))
        }
        if let advertiser = nativeAd.advertiser, !advertiser.isEmpty {
            secondaryParts.append(advertiser)
        } else if let store = nativeAd.store, !store.isEmpty {
            secondaryParts.append(store)
        }
        advertiserLabel.text = secondaryParts.joined(separator: "  ")
        advertiserLabel.isHidden = secondaryParts.isEmpty

        if let cta = nativeAd.callToAction, !cta.isEmpty {
            ctaButton.setTitle(cta, for: .normal)
            ctaButton.isHidden = false
        } else {
            ctaButton.isHidden = true
        }

        mediaView.mediaContent = nativeAd.mediaContent
        nativeAdView.nativeAd = nativeAd
    }

    func adLoader(_ adLoader: GADAdLoader, didReceive nativeAd: GADNativeAd) {
        isLoading = false
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.apply(nativeAd: nativeAd)
            self.onAdLoaded?(nativeAd)
        }
    }

    func adLoader(_ adLoader: GADAdLoader, didFailToReceiveAdWithError error: Error) {
        isLoading = false
        print("Feed native ad failed to load (\(loadedUnitID)): \(error.localizedDescription)")
        #if DEBUG
        let testNativeID = "ca-app-pub-3940256099942544/3986624511"
        if !hasRetriedWithTestID && loadedUnitID != testNativeID, let host = hostViewController {
            hasRetriedWithTestID = true
            isLoading = true
            loadedUnitID = testNativeID
            let fallbackLoader = GADAdLoader(
                adUnitID: testNativeID,
                rootViewController: host,
                adTypes: [.native],
                options: nil
            )
            fallbackLoader.delegate = self
            self.adLoader = fallbackLoader
            fallbackLoader.load(GADRequest())
            return
        }
        #endif
        DispatchQueue.main.async { [weak self] in
            self?.placeholderLabel.text = "Ad unavailable"
        }
    }
}

