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
    
    func loadBannerAddOns() {
        //        self.bannerView.isHidden = true
        
        if self.isBannerEnabled {
            self.bannerView.isHidden = true
            return
        }
        
        if (ADMIN_VIEW_MODEL.adminModel?.result.googleAds ?? "").lowercased() == "enable" {
            // MARK: Banner Ads AddOn
            bannerView1 = GADBannerView(adSize: GADAdSizeBanner)
            bannerView1.translatesAutoresizingMaskIntoConstraints = false
            bannerView.addSubview(bannerView1)
            bannerView1.leftAnchor.constraint(equalTo: bannerView.leftAnchor, constant: 0).isActive = true
            bannerView1.rightAnchor.constraint(equalTo: bannerView.rightAnchor, constant: 0).isActive = true
            bannerView1.topAnchor.constraint(equalTo: bannerView.topAnchor, constant: 0).isActive = true
            bannerView1.bottomAnchor.constraint(equalTo: bannerView.bottomAnchor, constant: 0).isActive = true
            
            
            
            self.bannerView1.frame  = self.bannerView.bounds
            self.bannerView.isHidden = false
            self.bannerView1.adUnitID = BANNNER_ID
            self.bannerView1.rootViewController = self
            self.bannerView1.load(GADRequest())
            self.bannerView1.delegate = self
        } else {
            self.bannerView.isHidden = true
        }
        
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
        self.navigationController?.pushViewController(pageObj, animated: true)
        
    }
    @objc func refreshAct() {
        self.offset = 0
        self.isFound = true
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
        }) { (failure) in
            self.collectionView.reloadData()
        }
        self.loadData()
    }
    
    func fetchBanners() {
        let lat = FILTER_DATA.lat == "" ? "0" : FILTER_DATA.lat
        let lon = FILTER_DATA.long == "" ? "0" : FILTER_DATA.long
        let userId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
        
        self.viewModel.getBanners(lat: lat!, lon: lon!, user_id: userId, onSuccess: { (banners, status) in
            self.localBannerData = banners
            self.isBannerEnabled = (status == "enable")
            
            DispatchQueue.main.async {
                self.collectionView.reloadSections(IndexSet(integer: 0))
                self.loadBannerAddOns()
            }
        }) { (error) in
            print("Banner fetch error: \(error)")
        }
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
        
        
        print(FILTER_DATA.distance ?? "")
        if FILTER_DATA.distance == ""{
            FILTER_DATA.distance = "\(ADMIN_VIEW_MODEL.adminModel?.result.distance ?? "")"
            FILTER_DATA.distance_type = "\(ADMIN_VIEW_MODEL.adminModel?.result.distanceType ?? "")"
            print(FILTER_DATA.distance ?? "")
        }
        
        var Finalprice = ""
        switch FILTER_DATA.Price {
        case "0-99999999":
            Finalprice = "0"
        default:
            Finalprice = FILTER_DATA.Price
        }
        
        self.viewModel.getItems(type: "search", price: Finalprice, search_key: FILTER_DATA.Search_key, category_id: FILTER_DATA.Category_id, subcategory_id: FILTER_DATA.subcategory_id, user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "", item_id: FILTER_DATA.item_id, seller_id: FILTER_DATA.seller_id, sorting_id: FILTER_DATA.getSortID(), offset: "\(self.offset)", limit: "50", posted_within: FILTER_DATA.posted_within, distance: FILTER_DATA.distance, distance_type: FILTER_DATA.distance_type, lang_type: DEFAULT_LANGUAGE_CODE, filters: filterString, product_condition: "\(product_id)", child_category_id: FILTER_DATA.child_category_id, lon: FILTER_DATA.long, lat: FILTER_DATA.lat,search_type: search_type,promotionTags: self.promotionTags, onSuccess: { (success) in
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
                if self.viewModel.getItemModel?.result != nil {
                    self.itemModel += self.viewModel.getItemModel!.result.items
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
            self.refreshControl.endRefreshing()
            self.bottomLoader.stopAnimating()
            Utility.shared.stopAnimation(viewController: self)
        }
    }
    func startTimer() {
        if timer != nil {
            timer = nil
            timer?.invalidate()
        }
        timer = Timer.scheduledTimer(timeInterval: 5.0, target: self, selector: #selector(self.timerAct), userInfo: nil, repeats: true)
    }
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    @objc func timerAct() {
        
        if let cell = self.collectionView.cellForItem(at: IndexPath(item: 0, section: 0)) as? HomeHeaderCollectionViewCell {
            cell.itemCount += 1
            if cell.bannerData.count > 0 && cell.pageControll.currentPage < (cell.bannerData.count - 1) {
                cell.pageControll.currentPage += 1
                cell.collectionView.layoutIfNeeded()
                cell.collectionView.setContentOffset(CGPoint.init(x: cell.pageControll.currentPage * Int(self.view.frame.size.width), y: 0), animated: true)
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
                if section == 0 || section == 1 {
                    if self.localBannerData.count > 0 && section == 0 {
                        return 1
                    }
                    else if (ADMIN_VIEW_MODEL.adminModel?.result.category.count ?? 0) > 0 && section == 1{
                        return 1
                    }
                } else {
                    return self.itemModel.count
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
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeHeaderCollectionViewCell", for: indexPath) as! HomeHeaderCollectionViewCell
                if self.localBannerData.count > 0 {
                    cell.loadData(self.localBannerData)
                    cell.homeVC = self
                 }
                return cell
             }
            else if indexPath.section == 1 {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeCatogoryCollectionViewCell", for: indexPath) as! HomeCatogoryCollectionViewCell
                cell.loadCategoryData(ADMIN_VIEW_MODEL.adminModel?.result.category ?? [CategoryModel]())
                cell.homeVC = self
                return cell
            }
            else {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ImageCollectionViewCell", for: indexPath) as! ImageCollectionViewCell
                if self.itemModel.count > indexPath.row{
                    cell.loadData(self.itemModel[indexPath.row], at: indexPath.row)
                    cell.delegate = self  // Set delegate for like button
                }
                if FILTER_DATA.getSortID() == "2"{
                    if self.itemModel.count > indexPath.row && self.itemModel.count >= 50 {
                        if indexPath.row == (self.itemModel.count - 1) && self.isFound {
                            self.offset = self.itemModel.count
                            self.bottomLoader.startAnimating()
                            self.loadData()
                        }
                    }
                }else{
                    if self.itemModel.count > indexPath.row && self.itemModel.count >= 20 {
                        if indexPath.row == (self.itemModel.count - 1) && self.isFound {
                            self.offset = self.itemModel.count
                            self.bottomLoader.startAnimating()
                            self.loadData()
                        }
                    }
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
            if self.itemModel.count > indexPath.row {
                let pageObj = ItemDetailsViewController()
                pageObj.itemDetails = self.itemModel[indexPath.row]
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
                widthMode = self.collectionView.frame.width
                if indexPath.section == 0 {
                    heightMode = 250
                }
                else {
                    heightMode = 90
                }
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
        if location == "worldwide" {
            FILTER_DATA.distance = ""
        }
        FILTER_DATA.location = location
        FILTER_DATA.city = city
        FILTER_DATA.state = state
        FILTER_DATA.lat = lat
        FILTER_DATA.long = long
        FILTER_DATA.country = country
        UserDefaultModule.shared.setFilterData(FILTER_DATA)
        self.itemModel.removeAll()
        self.collectionView.reloadData()
        self.offset = 0
        self.isFound = true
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
        
        // Reload specific cell
        self.collectionView.reloadItems(at: [IndexPath(item: index, section: 2)])
        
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
            self.collectionView.reloadItems(at: [IndexPath(item: index, section: 2)])
        }
    }
}

extension HomeViewController: GADBannerViewDelegate{
    /// Tells the delegate an ad request loaded an ad.
    func adViewDidReceiveAd(_ bannerView: GADBannerView) {
        print("adViewDidReceiveAd")
        bannerView.isHidden = false
        bannerView.alpha = 0
        UIView.animate(withDuration: 1, animations: {
            bannerView.alpha = 1
        })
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

