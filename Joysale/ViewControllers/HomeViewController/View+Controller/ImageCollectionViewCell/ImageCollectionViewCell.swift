//
//  ImageCollectionViewCell.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 12/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import SDWebImage

// Protocol for like button tap communication
protocol LikeButtonDelegate: AnyObject {
    func likeButtonTapped(at index: Int, itemId: Int)
}

class ImageCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var imageViewHeightConst: NSLayoutConstraint!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var statusButton: UIButton!
    @IBOutlet weak var dateButton: UIButton!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var productTitleLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var shadowView: UIView!
    @IBOutlet weak var likeButton: UIButton!  // Like/unlike button
    
    weak var delegate: LikeButtonDelegate?
    var itemIndex: Int = 0
    var itemId: Int = 0
    private let gradientLayer: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [UIColor.black.withAlphaComponent(0.5).cgColor, UIColor.clear]
        gradient.startPoint = CGPoint(x: 0.3, y: 1)
        gradient.endPoint = CGPoint(x: 0.3, y: 0)
        return gradient
    }()
    
    var Item__ID = 0
    var ItemLikeedStatus = ""
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    
    func configUI() {
        self.statusButton.cornerMiniumRadius(2)
        self.shadowView.cornerViewMiniumRadius()
        self.priceLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 14), align: .left, text: "")
        self.productTitleLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "")
        self.locationLabel.config(color: UIColor(named: "ThirdryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 12), align: .left, text: "")
        self.statusButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 12), align: .center, title: "")
        self.dateButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 13), align: .right, title: "")
    }
    func loadData(_ itemData: ItemModel, at index: Int) {
        // Store index and ID for like button
        self.itemIndex = index
        self.itemId = itemData.id
        
        // Image loading
        
        Item__ID = itemData.id
        if itemData.photos.count > 0 {
            self.profileImageView.sd_setImage(with: URL(string: itemData.photos?.first?.itemUrlMain350 ?? ""), placeholderImage: nil , completed: nil)
        }
        else {
            self.profileImageView.image = #imageLiteral(resourceName: "profilelogo")
        }
        
        // Status badge (Urgent/Premium Ad/Waiting for approval/Sold/Expired/Ad Blocked)
        self.statusButton.setTitleColor(UIColor(named: "whitecolor") ?? .white, for: .normal)
        self.statusButton.contentEdgeInsets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
        let promoLower = (itemData.promotionType ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let statusLower = (itemData.itemStatus ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if statusLower == "sold" {
            self.statusButton.setTitle(getLanguage["sold"] ?? "", for: .normal)
            self.statusButton.setBackgroundColor(color: UIColor(named: "soldOutColor") ?? .white, forState: .normal)
        }
        else if statusLower == "expired" {
            self.statusButton.setTitle(getLanguage["expired"] ?? "", for: .normal)
            self.statusButton.setBackgroundColor(color: UIColor.black, forState: .normal)
        }
        else if statusLower == "blocked" || promoLower == "ad blocked" {
            self.statusButton.setTitle(getLanguage["ad_blocked"] ?? "Ad Blocked", for: .normal)
            self.statusButton.setBackgroundColor(color: UIColor.systemRed, forState: .normal)
        }
        else if itemData.itemApprove == "0" || promoLower == "waiting for approval" {
            // Matches Android MyListing.java: active_yellow (#ffdd00) with black text
            self.statusButton.setTitle(getLanguage["Product is waiting for admin Approval"] ?? "Waiting for approval", for: .normal)
            self.statusButton.setTitleColor(.black, for: .normal)
            self.statusButton.setBackgroundColor(color: UIColor(red: 1.0, green: 221.0/255.0, blue: 0.0, alpha: 1.0), forState: .normal)
        }
        else if statusLower == "onsale" && (itemData.promotionType ?? "Normal") != "Normal" && PROMOTION_FLAG {
            if itemData.promotionType == "Urgent" {
                self.statusButton.setTitle(getLanguage["urgent"] ?? "", for: .normal)
                self.statusButton.setBackgroundColor(color: UIColor(named: "UrgentColor") ?? .white, forState: .normal)
            }
            else if promoLower == "ad" {
                // Matches Android strings.xml ("Premium Ad") + adbg.xml (#2bc248)
                let adTitle = (getLanguage["ad"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let displayTitle = (adTitle.isEmpty || adTitle.lowercased() == "ad") ? "Premium Ad" : adTitle
                self.statusButton.setTitle(displayTitle, for: .normal)
                self.statusButton.setBackgroundColor(color: UIColor(red: 43.0/255.0, green: 194.0/255.0, blue: 72.0/255.0, alpha: 1.0), forState: .normal)
            }
            else {
                self.statusButton.setTitle("", for: .normal)
                self.statusButton.setBackgroundColor(color: UIColor(named: "clearcolor") ?? .clear, forState: .normal)
            }
        }
        else {
            self.statusButton.setTitle("", for: .normal)
            self.statusButton.setBackgroundColor(color: UIColor(named: "clearcolor") ?? .clear, forState: .normal)
        }
        
        // Price with comma formatting (matching Objective-C)
        if Float(itemData.price ?? "0") != 0 {
            let currency = itemData.currencyCode?.components(separatedBy: "-").first ?? ""
            let formattedPrice = formatPriceWithCommas(itemData.price ?? "0")
            self.priceLabel.text = "\(currency) \(formattedPrice)"
            self.priceLabel.textColor = UIColor(named: "headercolor") ?? UIColor(named: "AppTextColor") ?? .black
        }
        else {
            self.priceLabel.text = getLanguage["giving_away"]
            self.priceLabel.textColor = UIColor(named: "AppRedcolur") ?? .red
        }
        
        // Posted time with hide_date and admin posted_time_enable logic
        let hideForSort = (FILTER_DATA.getSortID() == "6")
        let postedTimeEnabled = ADMIN_VIEW_MODEL.adminModel?.result.postedTimeEnable ?? true
        if itemData.hideDate == "true" || !postedTimeEnabled || hideForSort {
            self.dateButton.isHidden = true
        } else {
            self.dateButton.isHidden = false
            self.dateButton.setTitle("\(itemData.postedTime ?? "")", for: .normal)
        }
        
        // HTML title rendering (async in background thread)
        if let itemTitle = itemData.itemTitle {
            DispatchQueue.global(qos: .default).async {
                if let htmlData = itemTitle.data(using: .utf8),
                   let attributedString = try? NSAttributedString(
                       data: htmlData,
                       options: [.documentType: NSAttributedString.DocumentType.html],
                       documentAttributes: nil
                   ) {
                    DispatchQueue.main.async {
                        self.productTitleLabel.attributedText = attributedString
                    }
                } else {
                    DispatchQueue.main.async {
                        self.productTitleLabel.text = itemTitle
                    }
                }
            }
        }
        
        // Like button logic (matching Objective-C)
        let currentUserId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
        let sellerId = itemData.sellerId ?? ""
        
        if currentUserId != sellerId {
            self.likeButton.isHidden = false
            // Set liked/unliked image based on status
            ItemLikeedStatus = itemData.liked
            if ItemLikeedStatus == "yes" {
                self.likeButton.setImage(UIImage(named: "likeRed"), for: .normal)
            } else {
                self.likeButton.setImage(UIImage(named: "like-count"), for: .normal)
            }
        } else {
            // Hide like button for seller's own items
            self.likeButton.isHidden = true
        }
        
        self.likeButton.imageView?.contentMode = .scaleAspectFit
        
        self.locationLabel.text = itemData.location
        self.imageViewHeightConst.constant = self.frame.width
        self.dateButton.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    // Helper method for price formatting with commas
    private func formatPriceWithCommas(_ price: String) -> String {
        guard let priceValue = Double(price) else { return price }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.groupingSize = 3
        return formatter.string(from: NSNumber(value: priceValue)) ?? price
    }
    override func layoutSubviews() {
        super.layoutSubviews() // Call super.layoutSubviews() first
        self.imageViewHeightConst.constant = self.frame.width
        // Ensure gradientLayer frame is updated on layout changes
        gradientLayer.frame = CGRect(x: 0, y: 0, width: self.dateButton.bounds.width, height: self.dateButton.bounds.height)
        self.dateButton.layer.insertSublayer(gradientLayer, at: 0)
    }
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        gradientLayer.locations = [0, 1]
        gradientLayer.frame = CGRect(x: 0, y: 0, width: self.dateButton.bounds.width, height: self.dateButton.bounds.height)
    }
    @IBAction func likeButtonTapped(_ sender: UIButton) {
        // Check if user is logged in
        guard UserDefaultModule.shared.getUserData()?.user_id != nil else {
            // User not logged in - show login screen
            // This will be handled by the delegate
            return
        }
        
        // Notify delegate to handle like action
        delegate?.likeButtonTapped(at: itemIndex, itemId: itemId)
    }
}
