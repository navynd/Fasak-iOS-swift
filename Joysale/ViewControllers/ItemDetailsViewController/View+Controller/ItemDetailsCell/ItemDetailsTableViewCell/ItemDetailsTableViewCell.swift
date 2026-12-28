 //
 //  ItemDetailsTableViewCell.swift
 //  Joysale_Swift
 //
 //  Created by Hitasoft on 22/06/20.
 //  Copyright © 2020 Hitasoft. All rights reserved.
 //

 import UIKit
 import Cosmos

 class ItemDetailsTableViewCell: UITableViewCell {
     
     @IBOutlet weak var textView: UITextView!
     @IBOutlet weak var adButton: UIButton!
     @IBOutlet weak var commentButton: UIButton!
     @IBOutlet weak var ratingLabel: UILabel!
     @IBOutlet weak var ratingView: CosmosView!
     @IBOutlet weak var ratingStackView: UIStackView!
     @IBOutlet weak var shareStackView: UIStackView!
     @IBOutlet weak var commentLabel: UILabel!
     @IBOutlet weak var likeLabel: UILabel!
     @IBOutlet weak var viewLabel: UILabel!
     @IBOutlet weak var itemDetailsStackView: UIStackView!
     @IBOutlet weak var dateLabel: UILabel!
     @IBOutlet weak var productConditionButton: UIButton!
     @IBOutlet weak var priceLabel: UILabel!
     @IBOutlet weak var itemNameLabel: UILabel!
     @IBOutlet weak var detailsDescriptionStackView: UIStackView!
     
     @IBOutlet weak var LoctionStack: UIStackView!     
     @IBOutlet weak var LocationLabel: UILabel!
     @IBOutlet weak var detailsStack: UIStackView!
     
     @IBOutlet weak var detailsValueLabel: UILabel!
     @IBOutlet weak var detailsTitleLabel: UILabel!
     @IBOutlet weak var moreButton: UIButton!
     @IBOutlet weak var whatsappButton: UIButton!
     @IBOutlet weak var twitterButton: UIButton!
     @IBOutlet weak var facebookButton: UIButton!
     @IBOutlet weak var viewLikeCommentStackView: UIStackView!
     @IBOutlet weak var DescLable: UILabel!
     
     @IBOutlet weak var stacKTop: NSLayoutConstraint!
     @IBOutlet weak var stacKBottom: NSLayoutConstraint!
     @IBOutlet weak var reportAdBtn: UIButton!
     // item Description
     var item_description = ""
     var pairedFiltersSection2: [[FilterModel]] = []

     override func awakeFromNib() {
         super.awakeFromNib()
         self.configUI()
         // Initialization code
     }
     func configUI() {
         self.ratingStackView.isHidden = true
         self.itemDetailsStackView.isHidden = true
         self.viewLikeCommentStackView.isHidden = true
         self.detailsDescriptionStackView.isHidden = true
         self.adButton.cornerMiniumRadius(2)
         
         self.adButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 16), align: .center, title: "")
         self.itemNameLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 22), align: .left, text: "")
         self.priceLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 18), align: .left, text: "")
         self.dateLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "")
         self.LocationLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "")
       //  self.descriptionLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "")
         self.textView.config(color: UIColor(named: "AppTextColor") ?? .black, font: UIFont(name: APP_FONT_REGULAR, size: 18), align: .left, text: "")
         self.textView.textContainerInset = .zero
         self.textView.textContainer.lineFragmentPadding = 0
         self.textView.contentInset = .zero
         self.textView.layoutMargins = .zero
         
         // Programmatically set leading constraint to 0
         if let constraints = self.textView.superview?.constraints {
             for constraint in constraints {
                 if constraint.firstItem as? NSObject == self.textView && constraint.firstAttribute == .leading {
                     constraint.constant = 0
                 }
             }
         }

         self.productConditionButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .center, title: "")
         self.productConditionButton.cornerMiniumRadius()
         self.detailsTitleLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "")
         self.detailsValueLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "")
         self.viewLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "views")
         self.commentLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "likes")
         self.likeLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "comments")
         self.DescLable.config(color: UIColor(named: "AppRedcolur"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "")
         
         reportAdBtn.config(color: UIColor(named: "AppRedcolur"), font: UIFont(name: APP_FONT_BOLD, size: 14), align: .center, title: "")
         reportAdBtn.layer.cornerRadius = 2
         reportAdBtn.layer.borderWidth = 1
         reportAdBtn.layer.borderColor = UIColor(named: "AppRedcolur")?.cgColor
     }
     
     func loadData(index: IndexPath, item: ItemModel) {
         self.itemDetailsStackView.isHidden = true
         self.viewLikeCommentStackView.isHidden = true
         self.detailsDescriptionStackView.isHidden = true
         // self.descriptionLabel.isHidden = true
         self.textView.isHidden = true
         self.DescLable.isHidden = true
         self.adButton.isHidden = true
         self.reportAdBtn.isHidden = true
         if index.section == 0 {
             self.itemDetailsStackView.isHidden = false
             
             // Title with HTML rendering
             if let htmlData = item.itemTitle?.data(using: .unicode),
                let attributedString = try? NSAttributedString(
                    data: htmlData,
                    options: [.documentType: NSAttributedString.DocumentType.html],
                    documentAttributes: nil
                ) {
                 let mutableAttr = NSMutableAttributedString(attributedString: attributedString)
                 mutableAttr.addAttribute(.font,
                                          value: UIFont(name: APP_FONT_BOLD, size: 20) ?? UIFont.boldSystemFont(ofSize: 20),
                                          range: NSRange(location: 0, length: mutableAttr.length))
                 mutableAttr.addAttribute(.foregroundColor,
                                          value: UIColor(named: "headercolor") ?? .black,
                                          range: NSRange(location: 0, length: mutableAttr.length))
                 self.itemNameLabel.attributedText = mutableAttr
             } else {
                 self.itemNameLabel.text = item.itemTitle
                 self.itemNameLabel.font = UIFont(name: APP_FONT_BOLD, size: 20)
                 self.itemNameLabel.textColor = UIColor(named: "headercolor")
             }
             
             // Price with comma formatting
             if Float(item.price ?? "0") != 0 {
                 let currency = item.currencyCode?.components(separatedBy: "-").first ?? ""
                 let formattedPrice = formatPriceWithCommas(item.price ?? "0")
                 self.priceLabel.text = "\(currency) \(formattedPrice)"
                 self.priceLabel.textColor = UIColor(named: "headercolor")
             }
             else {
                 priceLabel.textColor = UIColor(named: "AppRedcolur")
                 self.priceLabel.text = getLanguage["giving_away"]
             }
             
             self.dateLabel.text = "\(item.postedTime ?? "")"
             if item.itemCondition != "" {
                 self.productConditionButton.setTitle((getLanguage[item.itemCondition] ?? item.itemCondition), for: .normal)
                 self.productConditionButton.isHidden = false
             } else {
                 self.productConditionButton.isHidden = true
             }
             if item.itemStatus == "onsale" {
                 if item.promotionType != "Normal" && PROMOTION_FLAG {
                     self.adButton.setTitle(item.promotionType, for: .normal)
                     if item.promotionType == "Urgent" {
                         self.adButton.setTitle(getLanguage["urgent"] ?? "", for: .normal)
                         self.adButton.isHidden = false
                         self.adButton.backgroundColor = UIColor(named: "UrgentColor")
                     }
                     else if item.promotionType.lowercased() == "ad" {
                         let adTitle = (getLanguage["ad"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                         let displayTitle = (adTitle.isEmpty || adTitle.lowercased() == "ad") ? "Premium Ad" : adTitle
                         self.adButton.isHidden = false
                         self.adButton.setTitle(displayTitle, for: .normal)
                         self.adButton.backgroundColor = UIColor(red: 43.0/255.0, green: 194.0/255.0, blue: 72.0/255.0, alpha: 1.0)
                     }
                 }
                 else {
                     self.adButton.isHidden = true
                 }
             }
             else if item.itemStatus == "sold" {
                 self.adButton.isHidden = false
                 self.adButton.setTitle(getLanguage["sold"] ?? "", for: .normal)
                 self.adButton.backgroundColor = UIColor(named: "soldOutColor")
             }else{
                 self.adButton.isHidden = true
             }
         }
         else if index.section == 2 {
             // show the details stack for filters
             self.detailsDescriptionStackView.isHidden = false
             self.detailsStack.isHidden = false
             self.LoctionStack.isHidden = true
             self.detailsValueLabel.isHidden = false
             self.detailsTitleLabel.isHidden = false
             self.stacKTop.constant = 5
             self.stacKBottom.constant = 5
             
             // Safety: ensure pairedFiltersSection2 is prepared and has the requested row
             guard pairedFiltersSection2.indices.contains(index.row) else {
                 // nothing to show for this row
                 self.detailsValueLabel.isHidden = true
                 self.detailsTitleLabel.isHidden = true
                 return
             }

             let rowData = pairedFiltersSection2[index.row] // [FilterModel] with 1 or 2 items

             // Check if this is a header row
             if rowData.count == 1 && rowData.first?.value == "__HEADER__" {
                 // This is a header row - show only the parent label
                 self.detailsTitleLabel.isHidden = true
                 self.detailsValueLabel.isHidden = true
                 return
             }
             
             // Check if this is a single non-Amenities filter (old flow)
             if rowData.count == 1 && rowData.first?.parentLabel?.lowercased() != "amenities" {
                 // Old flow: show parent label in title, value in value label
                 let filter = rowData.first!
                 var parent = filter.parentLabel ?? ""
                 if !parent.contains(":"){
                     parent.append(":")
                 }
                 self.detailsTitleLabel.text = parent
                 self.detailsTitleLabel.font = UIFont(name: APP_FONT_BOLD, size: 14)
                 self.detailsTitleLabel.isHidden = false
                 
                 let value = (filter.childLabel?.isEmpty == false) ? filter.childLabel! : (filter.value ?? "")
                 self.detailsValueLabel.text = value
                 self.detailsValueLabel.isHidden = value.isEmpty
                 return
             }
             
             // Amenities flow: 2-column format
             // Filter out empty / "•" values.
             let texts: [String] = rowData.compactMap { filter in
                 // prefer childLabel if present, otherwise value
                 let raw = (filter.childLabel?.isEmpty == false) ? filter.childLabel! : (filter.value ?? "")
                 let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                 // ignore empty or just the bullet separator
                 if trimmed.isEmpty || trimmed == "•" || trimmed == "•" {
                     return nil
                 }
                 return trimmed
             }

             // If nothing meaningful, hide the labels
             if texts.isEmpty {
                 self.detailsValueLabel.isHidden = true
                 self.detailsTitleLabel.isHidden = true
             } else {
                 // Check if this is the first Amenities row (row 1, since row 0 is header)
                 // Show "Amenities:" label only on first row
                 if index.row == 1 {
                     // First Amenities row: show parent label with colon only
                     var parent = rowData.first?.parentLabel ?? ""
                     if !parent.contains(":") {
                         parent.append(":")
                     }
                     self.detailsTitleLabel.text = parent
                     self.detailsTitleLabel.font = UIFont(name: APP_FONT_BOLD, size: 14)
                     self.detailsTitleLabel.isHidden = false
                     
                     // Hide right label on first row
                     self.detailsValueLabel.text = ""
                     self.detailsValueLabel.isHidden = true
                 } else {
                     // Subsequent Amenities rows: 2-column format
                     // Left column (detailsTitleLabel): First item
                     // Right column (detailsValueLabel): Second item (if exists)
                     
                     self.detailsTitleLabel.text = texts.first ?? ""
                     self.detailsTitleLabel.font = UIFont(name: APP_FONT_REGULAR, size: 14)
                     self.detailsTitleLabel.isHidden = false
                     
                     if texts.count > 1 {
                         // Two items: show both columns
                         self.detailsValueLabel.text = texts[1]
                         self.detailsValueLabel.isHidden = false
                     } else {
                         // Only one item: hide right column
                         self.detailsValueLabel.text = ""
                         self.detailsValueLabel.isHidden = true
                     }
                 }
             }
         }else if index.section == 1{
             self.detailsDescriptionStackView.isHidden = false
            
             self.detailsStack.isHidden = true
             self.LoctionStack.isHidden = false
             self.LocationLabel.text = item.location
             
         }
         else if index.section == 3 {
             // self.descriptionLabel.isHidden = false
             self.textView.isHidden = false
             self.DescLable.isHidden = true
             self.item_description = item.itemDescription
             //.replacingOccurrences(of: "\n", with: "<br>")
             self.item_description = self.item_description.html2String
             self.loadItemDescription()
             // self.descriptionLabel.isUserInteractionEnabled = true
             self.textView.isUserInteractionEnabled = true
             // self.descriptionLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.descTapAct(_:))))
         }
         else if index.section == 4 {
             self.viewLikeCommentStackView.isHidden = false
             self.viewLabel.text = "\(item.viewsCount ?? 0) \((getLanguage["views"] ?? ""))"
             self.likeLabel.text = "\(item.likesCount ?? 0) \(getLanguage["likes"] ?? "")"
             self.commentLabel.text = "\(Int(item.commentsCount) ?? 0) \((getLanguage["comments"] ?? ""))"
         }else{
             self.DescLable.isHidden = false
             if item.report == "no"{
                 self.reportAdBtn.setTitle((getLanguage["ReporThisAd"] ?? ""), for: .normal)
             }else{
                 self.reportAdBtn.setTitle((getLanguage["UndoReporThisAd"] ?? ""), for: .normal)
             }
             if UserDefaultModule.shared.getUserData()?.user_id ?? "" != item.sellerId ?? "" {
                 self.reportAdBtn.isHidden = false
             }
             self.DescLable.text = "\(item.id ?? 0)"
         }
     }
     
     @objc func descTapAct(_ gesture: UITapGestureRecognizer) {

             self.loadItemDescription()
     }
     func loadItemDescription() {
        // Render HTML description
        if let htmlData = self.item_description.data(using: .unicode),
           let attributedString = try? NSAttributedString(
               data: htmlData,
               options: [
                   .documentType: NSAttributedString.DocumentType.html,
                   .characterEncoding: String.Encoding.utf8.rawValue
               ],
               documentAttributes: nil
           ) {
            self.textView.attributedText = attributedString
            self.DescLable.attributedText = attributedString
            self.textView.font = UIFont(name: APP_FONT_REGULAR, size: 16)
            self.DescLable.font = UIFont(name: APP_FONT_REGULAR, size: 16)
            self.textView.textColor = UIColor(named: "AppTextColor")
            self.DescLable.textColor = UIColor(named: "AppTextColor")
        } else {
            self.textView.text = self.item_description
            self.DescLable.text = self.item_description
        }
        self.textView.dataDetectorTypes = .link
        UITextView.appearance().linkTextAttributes = [ .foregroundColor: UIColor.blue ]
     }
     
     // Helper method for price formatting
     func formatPriceWithCommas(_ price: String) -> String {
         guard let priceValue = Double(price) else { return price }
         let formatter = NumberFormatter()
         formatter.numberStyle = .decimal
         formatter.groupingSeparator = ","
         formatter.groupingSize = 3
         return formatter.string(from: NSNumber(value: priceValue)) ?? price
     }
     func loadBuyNowData(_ item: ItemModel) {
         self.itemDetailsStackView.isHidden = true
         self.viewLikeCommentStackView.isHidden = true
         self.detailsDescriptionStackView.isHidden = true
        // self.descriptionLabel.isHidden = true
         self.textView.isHidden = true
         self.itemDetailsStackView.isHidden = false
         self.shareStackView.isHidden = true
         self.productConditionButton.isHidden = true
         self.dateLabel.isHidden = true
         self.itemNameLabel.text = item.itemTitle
         if Float(item.price ?? "0") != 0 {
             self.priceLabel.text = item.formattedPrice
         }
         else {
             priceLabel.textColor = UIColor(named: "AppRedcolur")
             self.priceLabel.text = getLanguage["giving_away"]
         }
     }

     func loadOrderData(_ item: MyOrderResultModel, viewType: Int) {
         
         self.itemDetailsStackView.isHidden = true
         self.viewLikeCommentStackView.isHidden = true
         self.detailsDescriptionStackView.isHidden = true
         self.textView.isHidden = true
         self.itemDetailsStackView.isHidden = false
         self.shareStackView.isHidden = true
         self.productConditionButton.isHidden = false
         self.dateLabel.isHidden = true
         self.itemNameLabel.text = item.orderitems.itemname
         
         if (Float(item.orderitems.price) ?? 0) != 0 {
             self.priceLabel.text = item.orderitems.formattedPrice
         }
         else {
             
             self.priceLabel.text = getLanguage["giving_away"]
         }

         if item.status == "cancelled" {
             self.productConditionButton.setTitle(getLanguage["Order Canceled"] ?? item.status, for: .normal)
             self.productConditionButton.setBackgroundColor(color: UIColor(named: "redcolor") ?? .white, forState: .normal)
         }
         else if item.status == "pending" {
             self.productConditionButton.setTitle(getLanguage["Pending"] ?? item.status, for: .normal)
             self.productConditionButton.backgroundColor = UIColor(named: "appblackcolor")
         }
         else if item.status == "processing" {
             self.productConditionButton.setTitle(getLanguage["Under Processing"] ?? item.status, for: .normal)
             self.productConditionButton.setBackgroundColor(color: UIColor(named: "appblackcolor") ?? .white, forState: .normal)
         }
         else if item.status == "delivered" {
             self.productConditionButton.setTitle(getLanguage["Item delivered"] ?? item.status, for: .normal)
             self.productConditionButton.setBackgroundColor(color: UIColor(named: "AppThemeColor") ?? .white, forState: .normal)
         }
         else if item.status == "claimed" {
             self.productConditionButton.setTitle(getLanguage["Claimed"] ?? item.status, for: .normal)
             self.productConditionButton.setBackgroundColor(color: UIColor(named: "appblackcolor") ?? .white, forState: .normal)
         }
         else if item.status == "paid" {
             self.productConditionButton.setTitle(getLanguage["Paid"] ?? item.status, for: .normal)
             self.productConditionButton.setBackgroundColor(color: UIColor(named: "AppThemeColor") ?? .white, forState: .normal)
         }
         else if item.status == "shipped" {
             self.productConditionButton.setTitle(getLanguage["Item shipped"] ?? item.status, for: .normal)
             self.productConditionButton.setBackgroundColor(color: UIColor(named: "soldOutColor") ?? .white, forState: .normal)
         }
          
     }
     
     override func setSelected(_ selected: Bool, animated: Bool) {
         super.setSelected(selected, animated: animated)
         // Configure the view for the selected state
     }
 }

 extension UITapGestureRecognizer {

     func didTapAttributedTextInLabel(label: UILabel, inRange targetRange: NSRange) -> Bool {
         // Create instances of NSLayoutManager, NSTextContainer and NSTextStorage
         let layoutManager = NSLayoutManager()
         let textContainer = NSTextContainer(size: CGSize.zero)
         let textStorage = NSTextStorage(attributedString: label.attributedText!)

         // Configure layoutManager and textStorage
         layoutManager.addTextContainer(textContainer)
         textStorage.addLayoutManager(layoutManager) 

         // Configure textContainer
         textContainer.lineFragmentPadding = 0.0
         textContainer.lineBreakMode = label.lineBreakMode
         textContainer.maximumNumberOfLines = label.numberOfLines
         let labelSize = label.bounds.size
         textContainer.size = labelSize

         // Find the tapped character location and compare it to the specified range
         let locationOfTouchInLabel = self.location(in: label)
         let textBoundingBox = layoutManager.usedRect(for: textContainer)
         let textContainerOffset = CGPoint(x: (labelSize.width - textBoundingBox.size.width) * 0.5 - textBoundingBox.origin.x, y: (labelSize.height - textBoundingBox.size.height) * 0.5 - textBoundingBox.origin.y)
         let locationOfTouchInTextContainer = CGPoint(x: locationOfTouchInLabel.x - textContainerOffset.x, y: locationOfTouchInLabel.y - textContainerOffset.y)
         let indexOfCharacter = layoutManager.characterIndex(for: locationOfTouchInTextContainer, in: textContainer, fractionOfDistanceBetweenInsertionPoints: nil)
         return NSLocationInRange(indexOfCharacter, targetRange)
     }

 }
 extension NSMutableAttributedString {

     public func setAsLink(textToFind:String, linkURL:String) -> Bool {

         let foundRange = self.mutableString.range(of: textToFind)
         if foundRange.location != NSNotFound {
             self.addAttribute(.link, value: linkURL, range: foundRange)
             return true
         }
         return false
     }
 }

 // MARK: - UITableViewCell Extension
 extension UITableViewCell {
     func parentViewController() -> UIViewController? {
         if let nextResponder = self.next as? UIViewController {
             return nextResponder
         } else if let nextResponder = self.next as? UIView {
             return nextResponder.findViewController()
         } else {
             return nil
         }
     }
 }

 extension UIView {
     func findViewController() -> UIViewController? {
         if let nextResponder = self.next as? UIViewController {
             return nextResponder
         } else if let nextResponder = self.next as? UIView {
             return nextResponder.findViewController()
         } else {
             return nil
         }
     }
 }
