//
//  FilterViewController.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 11/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import SwiftRangeSlider
import Stripe
import GoogleMobileAds

protocol FilterDelegate {
    func filterAct(_ filterData: FilterDataModel)
}

class FilterViewController: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    var filterTitleArray = ["location", "Distance", "Price", "Categories","advance_search", "itemcondition", "Posted_within", "Sort_by"]
    var filterData = [ProductFilterModel]()
    var updateFilterData: UpdateFilterModel?
    var filterDelegate: FilterDelegate?
    var isFromFilter = false
    var bannerView1: GADBannerView!
    
    // Price range properties
    var minimumPrice: Int64 = 0
    var maximumPrice: Int64 = 999999999999
    
    var IsFromHome = false
    override func viewDidLoad() {
        super.viewDidLoad()
        self.configUI()
        // Do any additional setup after loading the view.
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
          return .lightContent
    }
    func configUI() {
        if (ADMIN_VIEW_MODEL.adminModel?.result.promotion ?? "") == "disable" {
            SORTBYARRAY = ["near_me", "recent", "popular", "hightolow", "lowtohigh"]
        }
        else {
            SORTBYARRAY = ["near_me", "recent", "popular", "urgent", "hightolow", "lowtohigh"]
        }
        self.saveButton.cornerMiniumRadius()
        self.view.addSubview(indicatorView)
        self.navigationController?.customRightBarButtonView(title: "cancel", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 15), imageName: "", isLeft: true, vc: self, transparantView: true)
        self.navigationController?.customNavigationBarView(title: "filter", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 20), vc: self)
        self.navigationController?.customRightBarButtonView(title: "reset", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 15), imageName: "", isLeft: false, vc: self, transparantView: false)

        self.tableView.register(UINib(nibName: "FilterTableViewCell", bundle: nil), forCellReuseIdentifier: "FilterTableViewCell")
        self.tableView.register(UINib(nibName: "FilterHeaderTableViewCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "FilterHeaderTableViewCell")
        self.tableView.sectionHeaderHeight = UITableView.automaticDimension
        self.tableView.estimatedSectionHeaderHeight = 50
        self.tableView.rowHeight = UITableView.automaticDimension
        self.tableView.estimatedRowHeight = 50
        self.saveButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_BOLD, size: 15), align: .center, title: "save")
        self.tableView.scrollsToTop = true
        DispatchQueue.main.async {
            self.loadData()
        }
    }
    
    private var isFilterAdEnabled: Bool {
        let admin = ADMIN_VIEW_MODEL.adminModel?.result
        return ((admin?.adsenseEnable ?? 0) == 1 || (admin?.googleAds ?? "").lowercased() == "enable") && !BANNNER_ID.isEmpty
    }

    func loadBannerView() {
      
        if isFilterAdEnabled {
            // MARK: Banner Ads AddOn\
            bannerView1 = GADBannerView(adSize: GADAdSizeBanner)
            bannerView1.translatesAutoresizingMaskIntoConstraints = false
            bannerView1.frame = CGRect(x: 0, y: 0, width: self.view.frame.width, height: 50)
            self.bannerView1.adUnitID = BANNNER_ID
            self.bannerView1.load(GADRequest())
            self.bannerView1.delegate = self
            self.bannerView1.rootViewController = self
        }

         
    }
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        self.setStatusBarBackgroundColor(color: UIColor(named: "AppThemeColor") ?? .black)
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        if FILTER_DATA.Category_id != "", let category = ADMIN_VIEW_MODEL.productBeforeModel?.result.category.filter({$0.categoryId == (FILTER_DATA.Category_id)}).first {
            filterData = category.filters
            if FILTER_DATA.subcategory_id != "", let subCategory = category.subcategory.filter({$0.subId == FILTER_DATA.subcategory_id}).first {
                filterData = (filterData + subCategory.filters)
                if FILTER_DATA.child_category_id != "",let childCategory = subCategory.childCategory.filter({$0.childId == FILTER_DATA.child_category_id}).first {
                    filterData = (filterData + childCategory.filters)
                }
            }
            
        }
        self.updateFilterData = Utility.shared.filterStringToDict(FILTER_DATA.filters)
        self.tableView.reloadData()
        self.loadBannerView()
        
        if IsFromHome{
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                let postedWithinSection = 6
                if postedWithinSection < self.tableView.numberOfSections {
                    self.tableView.scrollToRow(at: IndexPath(row: 0, section: postedWithinSection), at: .top, animated: true)
                }
            }
        }
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = true
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    @objc func barButtonAction(_ notification: Notification) {
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            // Utility.customRightBarButtonView tags: left ("cancel") = 0, right ("reset") = 1
            if isLeft == 0 {
                // Cancel: leave previous filters intact and go back
                self.navigationController?.popViewController(animated: true)
            }
            else if isLeft == 1 {
                // Reset: clear all filters, refresh local state, persist, and notify delegate
                FILTER_DATA = FilterDataModel()
                UserDefaultModule.shared.setFilterData(FILTER_DATA)
                self.filterData.removeAll()
                self.updateFilterData = nil
                self.minimumPrice = 0
                self.maximumPrice = 999999999999
                self.tableView.reloadData()
                self.filterDelegate?.filterAct(FILTER_DATA)
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    func loadData() {
        let group = DispatchGroup()
        group.enter()

        ADMIN_VIEW_MODEL.getAdminData(onSuccess: { (success) in
            StripeAPI.defaultPublishableKey = (ADMIN_VIEW_MODEL.adminModel?.result.stripePublicKey ?? "")
            group.leave()
        }) { (failure) in
            group.leave()
        }
        
        group.notify(queue: DispatchQueue.main) {
            self.updateFilterData = Utility.shared.filterStringToDict(FILTER_DATA.filters)
            self.tableView.reloadData()
        }
    }
    @IBAction func saveButtonAct(_ sender: UIButton) {
        // Price validation
        if let cell = self.tableView.cellForRow(at: IndexPath(row: 0, section: 2)) as? FilterTableViewCell {
            var minText = (cell.minPriceTextField?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            var maxText = (cell.maxPriceTextField?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Auto-fill missing bound when only one price field is entered
            if minText.isEmpty && !maxText.isEmpty {
                cell.minPriceTextField?.text = "0"
                minText = "0"
                minimumPrice = 0
            } else if maxText.isEmpty && !minText.isEmpty {
                cell.maxPriceTextField?.text = "999,99,99,999"
                maxText = "9999999999"
                maximumPrice = 9999999999
            }
            
            let minDigits = minText.replacingOccurrences(of: ",", with: "")
            let maxDigits = maxText.replacingOccurrences(of: ",", with: "")
            if let parsedMin = Int64(minDigits) {
                minimumPrice = parsedMin
            }
            if let parsedMax = Int64(maxDigits) {
                maximumPrice = parsedMax
            }
            if !minDigits.isEmpty || !maxDigits.isEmpty {
                FILTER_DATA.Price = "\(minimumPrice)-\(maximumPrice)"
            }
            
            // Validate: Maximum price should be greater than or equal to Minimum price
            if !minDigits.isEmpty && !maxDigits.isEmpty && maximumPrice < minimumPrice {
                let alert = UIAlertController(title: getLanguage["error"] ?? "Error", 
                                             message: "Maximum price should greater than Minimum price", 
                                             preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "OK", 
                                             style: .destructive, 
                                             handler: nil))
                self.present(alert, animated: true, completion: nil)
                return
            }
        }
        
        UserDefaultModule.shared.setFilterData(FILTER_DATA)
        //print("newissue1:\(UserDefaultModule.shared.getFilterData().distance ?? "0")")
        self.filterDelegate?.filterAct(FILTER_DATA)
        //print("newissue2:\(UserDefaultModule.shared.getFilterData().distance ?? "0")")
        
        self.navigationController?.popViewController(animated: true)
    }
    
    // MARK: - Near Me Hiding Logic
    func shouldShowNearMeOption() -> Bool {
        let locationComponents = FILTER_DATA.location.components(separatedBy: ",")
        
        // Hide if Worldwide
        if FILTER_DATA.location.lowercased() == "worldwide" {
            return false
        }
        
        // Hide if location has ≤2 components
        if locationComponents.count <= 2 {
            return false
        }
        
        return true
    }
    
    func getVisibleSortOptions() -> [String] {
        var options = SORTBYARRAY
        
        if !shouldShowNearMeOption() {
            // Remove "near_me" option key from SORTBYARRAY
            options = options.filter { $0 != "near_me" }
        }
        
        return options
    }
    
    // MARK: - Price Formatting Helpers
    func formatPriceWithCommas(_ price: String) -> String {
        guard !price.isEmpty else { return "" }
        
        // Remove existing commas
        let numberWithoutCommas = price.replacingOccurrences(of: ",", with: "")
        guard let priceValue = Int64(numberWithoutCommas) else { return price }
        
        var formatted = numberWithoutCommas
        let characterCount = formatted.count
        
        // Indian numbering system
        if characterCount == 4 {
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 1))
        } else if characterCount == 5 {
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 2))
        } else if characterCount == 6 {
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 1))
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 4))
        } else if characterCount == 7 {
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 2))
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 5))
        } else if characterCount == 8 {
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 1))
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 4))
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 7))
        } else if characterCount == 9 {
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 2))
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 5))
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 8))
        } else if characterCount == 10 {
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 3))
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 6))
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 9))
        } else if characterCount == 11 {
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 4))
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 7))
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 10))
        } else if characterCount == 12 {
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 5))
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 8))
            formatted.insert(",", at: formatted.index(formatted.startIndex, offsetBy: 11))
        }
        
        return formatted
    }
    
    func getPriceLabel(for price: Int64) -> String {
        if price == 0 {
            return "Zero"
        }
        
        let priceStr = "\(price)"
        let length = priceStr.count
        
        if length < 3 {
            return ""
        } else if length == 3 {
            return "Hundred"
        } else if length == 4 || length == 5 {
            return "Thousand"
        } else if length == 6 || length == 7 {
            return "Lakh"
        } else if length >= 8 {
            return "Crore"
        }
        
        return ""
    }
    
    // MARK: - Keyboard Handling
    @objc func dismissKeyboard() {
        self.view.endEditing(true)
    }
    
    // MARK: - UITextFieldDelegate Methods
    func textFieldDidBeginEditing(_ textField: UITextField) {
        // Clear leading zero if present
        if textField.text == "0" {
            textField.text = ""
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        guard let text = textField.text, !text.isEmpty else { return }
        
        // Remove commas for processing
        let numberWithoutCommas = text.replacingOccurrences(of: ",", with: "")
        guard let priceValue = Int64(numberWithoutCommas) else { return }
        
        // Determine if min or max field (tag 405 = min, 406 = max)
        if textField.tag == 405 {
            // Min price
            minimumPrice = priceValue
            
            // Update price range in FILTER_DATA
            let priceRange = "\(minimumPrice)-\(maximumPrice)"
            FILTER_DATA.Price = priceRange
            
        } else if textField.tag == 406 {
            // Max price
            maximumPrice = priceValue
            
            // Update price range in FILTER_DATA
            let priceRange = "\(minimumPrice)-\(maximumPrice)"
            FILTER_DATA.Price = priceRange
        }
        
        // Reload table to update price labels
        self.tableView.reloadData()
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // Get the current text
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        
        // Remove commas for validation
        let numberWithoutCommas = updatedText.replacingOccurrences(of: ",", with: "")
        
        // Limit to 13 characters (without commas) - matches Objective-C < 14
        if numberWithoutCommas.count > 13 {
            return false
        }
        
        // Allow deletion/backspace (empty string)
        if string.isEmpty {
            return true
        }
        
        // Allow only numbers (matches Objective-C character set validation)
        let allowedCharacters = CharacterSet.decimalDigits
        let characterSet = CharacterSet(charactersIn: string)
        if !allowedCharacters.isSuperset(of: characterSet) {
            return false
        }
        
        // Format with commas and update labels
        if !numberWithoutCommas.isEmpty, let priceValue = Int64(numberWithoutCommas) {
            var formatted = formatPriceWithCommas(numberWithoutCommas)
            
            // Remove leading zero when count is 2 (matches Objective-C line 896-900)
            if numberWithoutCommas.count == 2 {
                formatted = "\(Int(numberWithoutCommas) ?? 0)"
            }
            
            textField.text = formatted
            
            // Update price value
            if textField.tag == 405 {
                minimumPrice = priceValue
            } else if textField.tag == 406 {
                maximumPrice = priceValue
            }
            
            // ✨ Real-time price label update (matches Objective-C behavior)
            if let cell = self.tableView.cellForRow(at: IndexPath(row: 0, section: 2)) as? FilterTableViewCell {
                let priceLabel = getPriceLabel(for: priceValue)
                if textField.tag == 405 {
                    cell.minimumPriceLabel.text = priceLabel
                } else if textField.tag == 406 {
                    cell.maximumPriceLabel.text = priceLabel
                }
            }
            
            return false
        }
        
        return true
    }
}
extension FilterViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 1 {
            // Hide distance section when location is worldwide/empty or disabled by Admin
            let sliderEnabled = ADMIN_VIEW_MODEL.adminModel?.result.distanceSliderEnable ?? true
            if !sliderEnabled || FILTER_DATA.location.lowercased() == "worldwide" || FILTER_DATA.location.isEmpty {
                return 0
            }
        }
        else if section == 4 {
            return self.filterData.count
        }
        else if section == 5 {
            if let category = ADMIN_VIEW_MODEL.productBeforeModel?.result.category.filter({$0.categoryId == FILTER_DATA.Category_id}).first, category.productCondition == "enable" {
                return 1
            }
            return 0
        }
        else if section == 6 {
            return POSTEDARRAY.count
        }
        else if section == 7
        {
            return getVisibleSortOptions().count  // Dynamic based on location
        }
        return 1
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return self.filterTitleArray.count
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 1 {
            // Hide distance section when location is worldwide/empty or disabled by Admin
            let sliderEnabled = ADMIN_VIEW_MODEL.adminModel?.result.distanceSliderEnable ?? true
            if !sliderEnabled || FILTER_DATA.location.lowercased() == "worldwide" || FILTER_DATA.location.isEmpty {
                return 0
            }
        }
        else if section == 4 {
            if self.filterData.count == 0 {
                return 0
            }
        }
        else if section == 5 {
            if let category = ADMIN_VIEW_MODEL.productBeforeModel?.result.category.filter({$0.categoryId == FILTER_DATA.Category_id}).first {
                return category.productCondition != "enable" ? 0 : 40
            }
            else {
                return 0
            }
        }
        return 40
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 2 {
            return 168
        }
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let cell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "FilterHeaderTableViewCell") as! FilterHeaderTableViewCell
        cell.headerLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 15), align: .left, text: "")
        cell.overAllView.backgroundColor = UIColor(named: "BackGroundColor")
        cell.lineView.isHidden = false
        cell.viewBottomConst.constant = 0
        cell.lineView.backgroundColor = UIColor(named: "clearcolor")
        cell.headerLabel.text = (getLanguage[filterTitleArray[section]] ?? "").uppercased()
        return cell
    }
  
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        if section == 2 {
             if isFilterAdEnabled {
                 return 50
             } else {
                 return 0
             }
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        if section == 2 {
            if isFilterAdEnabled, let adView = self.bannerView1 {
                let footerView = UIView(frame: CGRect(x: 0, y: 0, width: tableView.frame.size.width, height: 50))
                footerView.clipsToBounds = true
                adView.frame = footerView.bounds
                footerView.addSubview(adView)
                return footerView
            } else {
                return nil
            }
        }
        else {
            return nil
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FilterTableViewCell") as! FilterTableViewCell
        cell.priceSlider.tag = ((indexPath.section*1000)+indexPath.row)
        cell.priceSlider.removeTarget(self, action: #selector(self.rangeSliderAct(_:)), for: .valueChanged)
        cell.priceSlider.addTarget(self, action: #selector(self.rangeSliderAct(_:)), for: .valueChanged)
        cell.slider.tag = ((indexPath.section*10)+indexPath.row)
        cell.slider.removeTarget(self, action: #selector(self.distanceSliderAct(_:)), for: .valueChanged)
        cell.slider.addTarget(self, action: #selector(self.distanceSliderAct(_:)), for: .valueChanged)

        if indexPath.section == 6 {
            cell.loadData(section: indexPath.section, row: indexPath.row, text: POSTEDARRAY[indexPath.row])
            if POSTEDARRAY[indexPath.row] == FILTER_DATA.posted_within {
                cell.arrowImageView.isHidden = false
                cell.filterLabel.textColor = UIColor(named: "AppRedcolur")
            }
            else {
                cell.arrowImageView.isHidden = true
                cell.filterLabel.textColor = UIColor(named: "AppTextColor")
            }
        }
        else if indexPath.section == 7 {
            let visibleOptions = getVisibleSortOptions()
            cell.loadData(section: indexPath.section, row: indexPath.row, text: visibleOptions[indexPath.row])
            if visibleOptions[indexPath.row] == (FILTER_DATA.sorting_id ?? "") {
                cell.arrowImageView.isHidden = false
                cell.filterLabel.textColor = UIColor(named: "AppRedcolur")
            }
            else {
                cell.arrowImageView.isHidden = true
                cell.filterLabel.textColor = UIColor(named: "AppTextColor")
            }
        }
        else if indexPath.section == 4 {
            cell.loadFilterData(self.filterData[indexPath.row])
        }
        else if indexPath.section == 2 {
            cell.loadData(section: indexPath.section, row: indexPath.row, text: "")
            
            // Configure price text fields
            if let minTextField = cell.minPriceTextField, let maxTextField = cell.maxPriceTextField {
                // Set delegates
                minTextField.delegate = self
                maxTextField.delegate = self
                
                // Set tags for identification
                minTextField.tag = 405  // Min price
                maxTextField.tag = 406  // Max price
                
                // Parse existing price range
                let rangeArray = FILTER_DATA.Price.components(separatedBy: "-")
                if let minPriceStr = rangeArray.first, let minPrice = Int64(minPriceStr.replacingOccurrences(of: ",", with: "")) {
                    minimumPrice = minPrice
                    minTextField.text = formatPriceWithCommas(minPriceStr.replacingOccurrences(of: ",", with: ""))
                    
                    // Update min price label with range indicator
                    cell.minimumPriceLabel.text = getPriceLabel(for: minPrice)
                }
                
                if rangeArray.count > 1, let maxPriceStr = rangeArray.last, let maxPrice = Int64(maxPriceStr.replacingOccurrences(of: ",", with: "")) {
                    maximumPrice = maxPrice
                    maxTextField.text = formatPriceWithCommas(maxPriceStr.replacingOccurrences(of: ",", with: ""))
                    
                    // Update max price label with range indicator
                    cell.maximumPriceLabel.text = getPriceLabel(for: maxPrice)
                }
                
                // Configure text field appearance
                minTextField.keyboardType = .numberPad
                maxTextField.keyboardType = .numberPad
                minTextField.placeholder = getLanguage["Min Price"] ?? "Min Price"
                maxTextField.placeholder = getLanguage["Max Price"] ?? "Max Price"
                
                // Add Done button toolbar to number pad
                let toolbar = UIToolbar()
                toolbar.sizeToFit()
                let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
                let doneButton = UIBarButtonItem(title: getLanguage["done"] ?? "Done", style: .done, target: self, action: #selector(dismissKeyboard))
                toolbar.items = [flexSpace, doneButton]
                
                minTextField.inputAccessoryView = toolbar
                maxTextField.inputAccessoryView = toolbar
            }
        }
        else if indexPath.section == 5 {
            cell.loadData(section: indexPath.section, row: indexPath.row, text: "itemcondition")
        }
        else {
            cell.loadData(section: indexPath.section, row: indexPath.row, text: "")
        }
        return cell
    }
    @objc func distanceSliderAct(_ sender: UISlider) {
        if FILTER_DATA.location != "" && FILTER_DATA.location != "worldwide" && FILTER_DATA.location.lowercased() != CURRENT_LOCATION.lowercased() {
            let section = (sender.tag / 10)
             
            if section == 1 {
                let rule = FilterDataModel.distanceRule(for: FILTER_DATA.location)
                let unit = !(FILTER_DATA.distance_type ?? "").isEmpty ? FILTER_DATA.distance_type! : (ADMIN_VIEW_MODEL.adminModel?.result.distanceType ?? "km")
                if sender.value <= 0.0 {
                    FILTER_DATA.distance = rule.defaultKm
                    FILTER_DATA.isDistanceSlider = false
                } else {
                    FILTER_DATA.distance = "\(Int(sender.value))"
                    FILTER_DATA.isDistanceSlider = true
                }
                
                // Update the cell's distance button in real-time without reloading entire table
                if let cell = self.tableView.cellForRow(at: IndexPath(row: 0, section: 1)) as? FilterTableViewCell {
                    let displayVal = Int(FILTER_DATA.distance ?? "") ?? 0
                    if displayVal <= 0 {
                        cell.distanceButton.isHidden = true
                        cell.homeFilterImageView.tintColor = UIColor(named: "headercolor")
                        cell.destinationFilterImageView.tintColor = UIColor(named: "headercolor")
                    } else {
                        cell.distanceButton.setTitle("\(displayVal) \(unit)", for: .normal)
                        cell.distanceButton.isHidden = false
                        cell.homeFilterImageView.tintColor = UIColor(named: "AppRedcolur")
                        cell.destinationFilterImageView.tintColor = UIColor(named: "AppRedcolur")
                    }
                    
                    // Update button position
                    let trackRect = sender.trackRect(forBounds: sender.frame)
                    let thumbRect = sender.thumbRect(forBounds: sender.bounds, trackRect: trackRect, value: roundf(sender.value))
                    if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                        cell.distanceButtonLeadingConst.constant = sender.frame.width - thumbRect.minX
                    } else {
                        cell.distanceButtonLeadingConst.constant = thumbRect.minX
                    }
                }
            }
            
            FILTER_DATA.isDistanceSlider = true
            FILTER_DATA.distance_type = (ADMIN_VIEW_MODEL.adminModel?.result.distanceType ?? "")

            
        }
        else {
            
            sender.setValue(0, animated: true)
            FILTER_DATA.distance = ""
            let alert = UIAlertController(title: getLanguage["error"] ?? "error", message: getLanguage["select_location"] ?? "", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }
        // Removed tableView.reloadData() for smooth sliding
    }
    @objc func rangeSliderAct(_ sender: RangeSlider) {
        let section = (sender.tag / 1000)
        let row = (sender.tag % 1000)
        let minVal = Int64(round(sender.lowerValue))
        let maxVal = Int64(round(sender.upperValue))

        if section == 2 {
            // Update values in place without reloadRows mid-drag so the slider never jumps, drops touch, or overlaps
            minimumPrice = minVal
            maximumPrice = maxVal
            FILTER_DATA.Price = "\(minVal)-\(maxVal)"
            if let cell = self.tableView.cellForRow(at: IndexPath(row: row, section: section)) as? FilterTableViewCell {
                let minStr = "\(minVal)"
                let maxStr = "\(maxVal)"
                cell.minPriceTextField?.text = formatPriceWithCommas(minStr)
                cell.maxPriceTextField?.text = formatPriceWithCommas(maxStr)
                cell.minimumPriceLabel.text = getPriceLabel(for: minVal)
                cell.maximumPriceLabel.text = getPriceLabel(for: maxVal)
            }
        }
        else if section == 4 {
            if row < self.filterData.count {
                let filterDict = self.filterData[row]
                if filterDict.type == "range" {
                    self.updateFilterData?.range.removeAll(where: {$0.id == filterDict.id})
                    self.updateFilterData?.range.append(FilterRangeModel(max_value: "\(maxVal)", id: filterDict.id, min_value: "\(minVal)"))
                    if let updateFilter = self.updateFilterData {
                        FILTER_DATA.filters = Utility.shared.filterDictToString(updateFilter)
                    }
                    if let cell = self.tableView.cellForRow(at: IndexPath(row: row, section: section)) as? FilterTableViewCell {
                        cell.minimumPriceLabel.text = "\(minVal)"
                        cell.maximumPriceLabel.text = "\(maxVal)"
                    }
                }
            }
        }
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 {
            // MARK: Mabbox Addon
            /*
            let pageObj = MapViewController()
            pageObj.locationString = FILTER_DATA.location
            pageObj.lat = FILTER_DATA.lat
            pageObj.isFromHome = true
            pageObj.long = FILTER_DATA.long
            pageObj.delegate = self
            pageObj.viewType = "filter"
            self.navigationController?.pushViewController(pageObj, animated: true)
             */
            
            let pageObj = LocationViewController()
            pageObj.locationString = FILTER_DATA.location
            pageObj.delegate = self
            pageObj.viewType = "filter"
            self.navigationController?.pushViewController(pageObj, animated: true)
             
        }
        if indexPath.section == 3 {
            let pageObj = CategoryViewController()
            pageObj.CategoryDetails = CategoryDetailsModel(Category_id: FILTER_DATA.Category_id, subcategory_id: FILTER_DATA.subcategory_id, child_category_id: FILTER_DATA.child_category_id)
            pageObj.delegate = self
            pageObj.categoryViewType = 1
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else if indexPath.section == 4 {
            if self.filterData[indexPath.row].type != "range" {
                let pageObj = ProductConditionViewController()
                pageObj.isProductCondition = false
                pageObj.isFromFilter = true
                pageObj.productDelegate = self
                pageObj.updateFilterData = self.updateFilterData
                pageObj.categoryFilter = self.filterData[indexPath.row]
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
        }
        else if indexPath.section == 5 {
            let pageObj = ProductConditionViewController()
            pageObj.isFromFilter = true
            pageObj.productDelegate = self
            pageObj.selectedProductCondition = FILTER_DATA.product_condition
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else if indexPath.section == 6 || indexPath.section == 7{
            if indexPath.section == 6 {
                FILTER_DATA.posted_within = POSTEDARRAY[indexPath.row]
            }
            else {
                let visibleOptions = getVisibleSortOptions()
                FILTER_DATA.sorting_id = visibleOptions[indexPath.row]
            }
            self.tableView.reloadData()
        }
        
    }
}
extension FilterViewController: SearchDelegate, CategoryDelegate, ProductConditionDelegate, customLocationDelegate { // locationDelegate
    
    // Update Location Data
    func locationAct(city: String, state: String, country: String, countryCode: String,lat: String, long: String, location: String) {
        let rule = FilterDataModel.distanceRule(for: location)
        FILTER_DATA.distance = rule.defaultKm
        FILTER_DATA.isDistanceSlider = false
        FILTER_DATA.location = location
        FILTER_DATA.city = city
        FILTER_DATA.state = state
        FILTER_DATA.country = country
        FILTER_DATA.lat = lat
        FILTER_DATA.long = long
        if !shouldShowNearMeOption() && FILTER_DATA.sorting_id == "near_me" {
            FILTER_DATA.sorting_id = "recent"
        }
        self.tableView.reloadData()
    }
    func updateSearchData(_ searchData: FilterDataModel) {
        FILTER_DATA = searchData
    }
    func updateCategoryData(_ searchData: CategoryDetailsModel) {
        FILTER_DATA.Category_id = searchData.Category_id
        FILTER_DATA.subcategory_id = searchData.subcategory_id
        FILTER_DATA.child_category_id = searchData.child_category_id
        FILTER_DATA.filters = ""
        self.updateFilterData = Utility.shared.filterStringToDict(FILTER_DATA.filters)
        self.tableView.reloadData()
    }
    // UpdateProductCondition & Filter
    func updateFilterData(_ updateFilterData: UpdateFilterModel) {
        self.updateFilterData = updateFilterData
        FILTER_DATA.filters = Utility.shared.filterDictToString(updateFilterData)
        self.tableView.reloadData()
    }
    
    func updateProductCondition(_ productCondition: String) {
        FILTER_DATA.product_condition = productCondition
        self.tableView.reloadData()
    }
}

extension FilterViewController: GADBannerViewDelegate{
    //banner view delegate
    func bannerViewDidReceiveAd(_ bannerView: GADBannerView) {
    }

    func adViewDidReceiveAd(_ bannerView: GADBannerView) {
        bannerViewDidReceiveAd(bannerView)
    }

    func bannerView(_ bannerView: GADBannerView, didFailToReceiveAdWithError error: Error) {
        print("BANNER ERROR \(error.localizedDescription)")
    }
}

