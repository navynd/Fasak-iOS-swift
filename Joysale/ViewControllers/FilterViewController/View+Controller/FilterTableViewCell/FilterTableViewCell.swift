 //
 //  FilterTableViewCell.swift
 //  Joysale_Swift
 //
 //  Created by Hitasoft on 13/06/20.
 //  Copyright © 2020 Hitasoft. All rights reserved.
 //

 import UIKit
 import SwiftRangeSlider

class FilterTableViewCell: UITableViewCell, UITextFieldDelegate {

     @IBOutlet weak var destinationFilterImageView: UIImageView!
     @IBOutlet weak var homeFilterImageView: UIImageView!
     @IBOutlet weak var filterDescLabel: UILabel!
     @IBOutlet weak var distanceButtonLeadingConst: NSLayoutConstraint!
     @IBOutlet weak var distanceButton: UIButton!
     @IBOutlet weak var priceStackView: UIStackView!
     @IBOutlet weak var maximumPriceLabel: UILabel!
     @IBOutlet weak var minimumPriceLabel: UILabel!
     @IBOutlet weak var arrowImageView: UIImageView!
     @IBOutlet weak var distanceFilterStackView: UIStackView!
     @IBOutlet weak var titleStackView: UIStackView!
     @IBOutlet weak var priceSlider: RangeSlider!
     @IBOutlet weak var slider: CustomSlider!
     @IBOutlet weak var filterLabel: UILabel!
     
     // Price text fields and labels
     @IBOutlet weak var minPriceTextField: UITextField!
     @IBOutlet weak var maxPriceTextField: UITextField!
    
     @IBOutlet weak var MinTitle: UILabel!
     @IBOutlet weak var MaxTitle: UILabel!
     private var distanceSliderTopConstraint: NSLayoutConstraint?
     
     override func awakeFromNib() {
         super.awakeFromNib()
         self.distanceSliderTopConstraint = self.contentView.constraints.first { constraint in
             (constraint.firstItem as? UIView === self.slider && constraint.secondItem as? UIView === self.distanceButton)
                 || (constraint.firstItem as? UIView === self.distanceButton && constraint.secondItem as? UIView === self.slider)
         }
         self.configUI()
         // Initialization code
     }
    func configUI() {
        self.filterDescLabel.isHidden = true
        self.distanceButton.cornerRoundRadius()
        self.distanceButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 10), align: .center, title: "")
        self.maximumPriceLabel.config(color: UIColor(named: "AppRedcolur"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .right, text: "")
        self.MinTitle.config(color: UIColor(named: "AppRedcolur"), font: UIFont(name: APP_FONT_SEMIBOLD, size: 15), align: .center, text: "minimum")
        self.MaxTitle.config(color: UIColor(named: "AppRedcolur"), font: UIFont(name: APP_FONT_SEMIBOLD, size: 15), align: .center, text: "maximun")
        self.filterDescLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .right, text: "")
        self.minimumPriceLabel.config(color: UIColor(named: "AppRedcolur"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "")
        self.filterLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "")
        
        minPriceTextField.borderStyle = .none
        maxPriceTextField.borderStyle = .none
        
        // Set border width + fallback color if named color missing
        let appRed = UIColor(named: "AppRedcolur") ?? UIColor.red
        minPriceTextField.layer.borderColor = appRed.cgColor
        maxPriceTextField.layer.borderColor = appRed.cgColor
        minPriceTextField.layer.borderWidth = 1.0
        maxPriceTextField.layer.borderWidth = 1.0
        
        // Nice touches
        minPriceTextField.layer.cornerRadius = 6
        maxPriceTextField.layer.cornerRadius = 6
        minPriceTextField.layer.masksToBounds = true
        maxPriceTextField.layer.masksToBounds = true
        
        // delegate & alignment
        minPriceTextField.delegate = self
        maxPriceTextField.delegate = self
        minPriceTextField.textAlignment = .center
        maxPriceTextField.textAlignment = .center
    }
     func loadData(section: Int, row: Int, text: String) {
         self.setDistanceConstraintActive(section == 1)
         self.titleStackView.isHidden = true
         self.filterDescLabel.isHidden = true
         self.distanceFilterStackView.isHidden = true
         self.priceStackView.isHidden = true
         self.arrowImageView.isHidden = true
         self.arrowImageView.image = #imageLiteral(resourceName: "InArrowImg").imageFlippedForRightToLeftLayoutDirection()
         self.arrowImageView.contentMode = .scaleAspectFit
         self.distanceButton.isHidden = true
         if section == 0 {
             if FILTER_DATA.location != "" {
                 self.filterLabel.text = FILTER_DATA.location
             }
             else{
//                 self.filterLabel.text = getLanguage["WorldWide"]
                self.filterLabel.text = CURRENT_LOCATION
             }
             self.titleStackView.isHidden = false
             self.arrowImageView.isHidden = false
             self.filterLabel.textColor = UIColor(named: "AppTextColor")
         }
         else if section == 1 {
             
             self.distanceFilterStackView.isHidden = false
             let rule = FilterDataModel.distanceRule(for: FILTER_DATA.location)
             self.slider.minimumValue = 0
             self.slider.maximumValue = rule.maxKm
             print("\(FILTER_DATA.distance ?? "")")
             
             self.distanceButtonLeadingConst.constant = 0
             if rule.fieldCount > 0 {
                 if !FILTER_DATA.isDistanceSlider || (FILTER_DATA.distance ?? "").isEmpty {
                     FILTER_DATA.distance = rule.defaultKm
                 }
                 // Fall back to level default if switching from 3000/500 down to city scale
                 if let distVal = Float(FILTER_DATA.distance ?? ""), distVal > rule.maxKm {
                     FILTER_DATA.distance = rule.defaultKm
                 }
                 self.distanceButton.isHidden = false
                 let distInt = Int(FILTER_DATA.distance ?? "") ?? 0
                 let unit = !(FILTER_DATA.distance_type ?? "").isEmpty ? FILTER_DATA.distance_type! : (ADMIN_VIEW_MODEL.adminModel?.result.distanceType ?? "km")
                 if FILTER_DATA.distance == "" || distInt == 0 {
                     self.distanceButton.isHidden = true
                 } else {
                     self.distanceButton.setTitle("\(distInt) \(unit)", for: .normal)
                 }
                 self.slider.value = min(Float(distInt), rule.maxKm)
                 self.slider.layoutIfNeeded()
                 let trackRect = self.slider.trackRect(forBounds: self.slider.bounds)
                 let thumbRect = self.slider.thumbRect(forBounds: self.slider.bounds, trackRect: trackRect, value: self.slider.value)
                 if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                     self.distanceButtonLeadingConst.constant = max(0, self.slider.frame.width - thumbRect.minX)
                 }
                 else {
                     self.distanceButtonLeadingConst.constant = max(0, min(thumbRect.minX, self.slider.frame.width - 60))
                 }
                 self.homeFilterImageView.tintColor = UIColor(named: "AppRedcolur")
                 self.destinationFilterImageView.tintColor = UIColor(named: "AppRedcolur")
                 
             } else {
                 
                 self.slider.value = 0
                 FILTER_DATA.distance = ""
                 self.distanceButton.isHidden = true
                 self.homeFilterImageView.tintColor = UIColor(named: "headercolor")
                 self.destinationFilterImageView.tintColor = UIColor(named: "headercolor")
             }
         }
         else if section == 2 {
             let rangeArray = FILTER_DATA.Price.components(separatedBy: "-")
             let sliderMin: Double = 0
             let sliderMax: Double = 99999999
             self.priceStackView.isHidden = false
             self.priceSlider.minimumValue = sliderMin
             self.priceSlider.maximumValue = sliderMax
             // Prevent the two 31pt thumbs from crossing or overlapping on the track
             self.priceSlider.minimumDistance = (sliderMax - sliderMin) * 0.12
             if let lastVal = Int64(rangeArray.last?.replacingOccurrences(of: ",", with: "") ?? ""),
                let firstVal = Int64(rangeArray.first?.replacingOccurrences(of: ",", with: "") ?? "") {
                 let clampedLower = max(sliderMin, min(Double(firstVal), sliderMax))
                 let clampedUpper = max(clampedLower, min(Double(lastVal), sliderMax))
                 self.priceSlider.lowerValue = clampedLower
                 self.priceSlider.upperValue = clampedUpper
                 self.minimumPriceLabel.text = "\(firstVal)"
                 self.maximumPriceLabel.text = "\(lastVal)"
                 self.priceSlider.semanticContentAttribute = .unspecified
                 if lastVal >= 99999999 {
                     self.maximumPriceLabel.text = "\(lastVal)+"
                 }
             }
             else {
                 self.priceSlider.lowerValue = sliderMin
                 self.priceSlider.upperValue = sliderMax
                 self.minimumPriceLabel.text = "\(0)"
                 self.maximumPriceLabel.text = "\(99999999)+"
             }
             if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                 self.priceSlider.transform = CGAffineTransform(scaleX: -1, y: 1)
             }
             else {
                 self.priceSlider.transform = .identity
             }
         }
         else if section == 3 {
             self.arrowImageView.isHidden = false
             self.titleStackView.isHidden = false
             if FILTER_DATA.Category_id != "",let categoryData = ADMIN_VIEW_MODEL.adminModel?.result.category.filter({$0.categoryId == (Int(FILTER_DATA.Category_id) ?? 0)}).first {
                 self.filterLabel.text = categoryData.categoryName
                 if FILTER_DATA.subcategory_id != "", let subCategory = categoryData.subcategory.filter({$0.subId == (Int(FILTER_DATA.subcategory_id) ?? 0)}).first {
                     self.filterLabel.text = "\(categoryData.categoryName ?? "") · \(subCategory.subName ?? "")"

                     if FILTER_DATA.child_category_id != "", let childCategory = subCategory.childCategory.filter({$0.childId == (Int(FILTER_DATA.child_category_id) ?? 0)}).first {
                         self.filterLabel.text = "\(categoryData.categoryName ?? "") · \(subCategory.subName ?? "") · \((childCategory.childName ?? ""))"
                     }
                 }
             }
             else {
                 self.filterLabel.text = getLanguage["all_category"]
             }
             
         }
         else {
             self.titleStackView.isHidden = false
             self.arrowImageView.isHidden = true
             self.filterLabel.text = getLanguage["all_category"]
             if section == 5 {
                 self.arrowImageView.isHidden = false
                 self.filterLabel.text = getLanguage[text]
                 if FILTER_DATA.product_condition != "" {
                     if let itemCondition = ADMIN_VIEW_MODEL.productBeforeModel?.result.productCondition.filter({$0.id == Int(FILTER_DATA.product_condition ?? "0")}).first {
                         self.filterLabel.text = itemCondition.name
                     }
                     
                 }
             }
             else if section == 6 {
                 self.arrowImageView.contentMode = .scaleToFill
                 self.arrowImageView.image = #imageLiteral(resourceName: "checkicon")
                 self.filterLabel.text = getLanguage[text]
             }
             else if section == 7 {
                 self.arrowImageView.contentMode = .scaleToFill
                 self.arrowImageView.image = #imageLiteral(resourceName: "checkicon")
                 self.filterLabel.text = getLanguage[text]
             }
         }
     }
     func loadFilterData(_ filterData: ProductFilterModel) {
         self.setDistanceConstraintActive(false)
         let updatedFilter = Utility.shared.filterStringToDict(FILTER_DATA.filters)
         self.distanceButton.isHidden = true
         self.titleStackView.isHidden = true
         self.arrowImageView.image = #imageLiteral(resourceName: "InArrowImg").imageFlippedForRightToLeftLayoutDirection()
         self.arrowImageView.contentMode = .scaleAspectFit
         self.distanceFilterStackView.isHidden = true
         self.priceStackView.isHidden = true
         self.arrowImageView.isHidden = true
         self.filterDescLabel.isHidden = true
         self.filterLabel.text = filterData.label
         if filterData.type == "dropdown" || filterData.type == "multilevel" {
             self.arrowImageView.isHidden = false
             self.filterDescLabel.isHidden = false
             self.titleStackView.isHidden = false
             var text = [String]()
             var childValues = [String]()
             for filterArray in filterData.values {
                 if filterData.type == "multilevel" {
                     for value in updatedFilter.multilevel {
                         let childFilter = filterArray.parentValues.filter({$0.childId == value.id && value.catType == filterData.categoryType})
                         if childFilter.count > 0 {
                             if !childValues.contains(where: {i in (childFilter.contains(where: {$0.childName == i}))}) {
                                 let childArray = childFilter.map({$0.childName ?? ""})
                                 childValues.append(contentsOf: childArray)
                             }
                         }
                     }
                     text = childValues
                 }
                 else {
                     if updatedFilter.dropdown.contains(where: {$0.id == filterArray.parentId && $0.catType == filterData.categoryType}) {
                         text.append(filterArray.parentLabel)
                     }
                 }
             }
             self.filterDescLabel.text = text.joined(separator: ",")
         }
         else if filterData.type == "range" {
             self.titleStackView.isHidden = false
             self.priceStackView.isHidden = false
             let rMin = Double(filterData.minValue) ?? 0
             let rMax = Double(filterData.maxValue) ?? 0
             self.priceSlider.minimumValue = rMin
             self.priceSlider.maximumValue = rMax
             self.priceSlider.minimumDistance = rMax > rMin ? (rMax - rMin) * 0.12 : 0
             if let filterDict = updatedFilter.range.filter({$0.id == filterData.id}).first {
                 self.priceSlider.lowerValue = Double(filterDict.min_value ?? "0") ?? 0
                 self.priceSlider.upperValue = Double(filterDict.max_value ?? "0") ?? 0
                 self.maximumPriceLabel.text = (filterDict.max_value ?? "0")
                 self.minimumPriceLabel.text = (filterDict.min_value ?? "0")
             }
             else {
                 self.priceSlider.lowerValue = Double(filterData.minValue) ?? 0
                 self.priceSlider.upperValue = Double(filterData.maxValue) ?? 0
                 self.maximumPriceLabel.text = filterData.maxValue
                 self.minimumPriceLabel.text = filterData.minValue
             }
             if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                 self.priceSlider.transform = CGAffineTransform(scaleX: -1, y: 1)
             }
             else {
                 self.priceSlider.transform = .identity
             }
         }
     }
     /// Deactivates XIB constraint `0FC-9K-Gi4` (distance slider top -> distanceButton bottom) on non-Distance rows
     /// so hidden distance constraints never clip the top of the Price section boxes.
     private func setDistanceConstraintActive(_ active: Bool) {
         self.distanceSliderTopConstraint?.isActive = active
     }

     func rangeSliderViewAct(value: String) {
         if value != "" {
             let rangeArray = value.components(separatedBy: "-")
             self.minimumPriceLabel.text = rangeArray.first
             self.maximumPriceLabel.text = rangeArray.last
         }
     }
     override func setSelected(_ selected: Bool, animated: Bool) {
         super.setSelected(selected, animated: animated)

         // Configure the view for the selected state
     }
     
 }

