//
//  ViewProfileHeaderView.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 12/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import Cosmos

class ViewProfileHeaderView: UIView {
    
    @IBOutlet weak var wholeRatingView: UIView!
    @IBOutlet weak var navTopConst: NSLayoutConstraint!
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var userImageView: UIImageView!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var ratingView: CosmosView!
    @IBOutlet weak var mailVerifyImageView: UIImageView!
    @IBOutlet weak var facebookVerifyImageView: UIImageView!
    @IBOutlet weak var mobileVerifyImageView: UIImageView!
    @IBOutlet weak var ratingStackView: UIStackView!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var contentView: UIView!
    @IBOutlet weak var wholeHeaderView: UIView!
    @IBOutlet weak var navUserNameLabel: UILabel!
    @IBOutlet weak var navFirstNameLabel: UILabel!
    @IBOutlet weak var navigationView: UIView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var navUserImageView: UIImageView!
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var wholeStackView: UIStackView!
    @IBOutlet weak var nameStackView: UIStackView!

    let handleLabel = UILabel()
    let phoneButton = UIButton(type: .system)
    let optionsButton = UIButton(type: .system)
    let postCountBar = UIView()
    private let freePostCountLabel = UILabel()
    private let paidPostCountLabel = UILabel()
    private var postCountBarHeightConstraint: NSLayoutConstraint?
    private var isOwnProfileHeader = true
    private var isMobileNumberRevealed = false
    private var currentMobileNumber = ""
    var onViewMobileTapped: (() -> Void)?
    
     override init(frame: CGRect) {
        super.init(frame: frame)
        self.customUI()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        customUI()
    }
    
    func customUI() {
        Bundle.main.loadNibNamed("ViewProfileHeaderView", owner: self, options: nil)
        self.contentView.frame = self.bounds
        self.contentView.fixInView(self)
        self.userImageView.cornerViewRadius()
        self.navUserImageView.cornerViewRadius()
        self.userNameLabel.config(color: UIColor(named: "appblackcolor"), font: UIFont(name: APP_FONT_BOLD, size: 20), align: .left, text: "")
        self.navFirstNameLabel.config(color: UIColor(named: "appblackcolor"), font: UIFont(name: APP_FONT_BOLD, size: 15), align: .left, text: "")
        self.navUserNameLabel.config(color: UIColor(named: "appblackcolor"), font: UIFont(name: APP_FONT_REGULAR, size: 12), align: .left, text: "")
        self.ratingLabel.config(color: UIColor(named: "appblackcolor"), font: UIFont(name: APP_FONT_REGULAR, size: 20), align: .left, text: "")
        self.editButton.cornerMiniumRadius()
        self.ratingView.isUserInteractionEnabled = false
        self.backButton.setImage(#imageLiteral(resourceName: "detail_back").imageFlippedForRightToLeftLayoutDirection(), for: .normal)
//        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
////            self
//            self.backButton.semanticContentAttribute = .forceRightToLeft
//        }
//        else {
//            self.backButton.semanticContentAttribute = .forceLeftToRight
//        }
        self.navUserImageView.isHidden = true
        self.nameStackView.isHidden = true
        var wholeHeight = 0
        if #available(iOS 11.0, *) {
            let window = UIApplication.shared.keyWindow
            wholeHeight = Int(window?.safeAreaInsets.top ?? 0)
        }
        self.navTopConst.constant = CGFloat(wholeHeight)
        self.wholeRatingView.isHidden = !BUYNOW_MODEL_FLAG
        self.setupAndroidParityViews()
    }

    private func setupAndroidParityViews() {
        // 1. Handle / username label shown under full name when BUYNOW is disabled
        self.handleLabel.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .center, text: "")
        self.handleLabel.numberOfLines = 1
        self.handleLabel.isHidden = true
        if self.handleLabel.superview == nil {
            self.wholeStackView.insertArrangedSubview(self.handleLabel, at: min(1, self.wholeStackView.arrangedSubviews.count))
        }

        // 2. Phone number / "View Mobile Number" pill
        self.phoneButton.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 13)
        self.phoneButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 14, bottom: 5, right: 14)
        self.phoneButton.layer.cornerRadius = 13
        self.phoneButton.clipsToBounds = true
        self.phoneButton.isHidden = true
        self.phoneButton.addTarget(self, action: #selector(self.phoneButtonTapped), for: .touchUpInside)
        if self.phoneButton.superview == nil {
            self.wholeStackView.addArrangedSubview(self.phoneButton)
        }

        // 3. Overflow menu (⋮) button next to editButton inside header nav stack
        if let navStack = self.editButton.superview as? UIStackView, self.optionsButton.superview == nil {
            self.optionsButton.translatesAutoresizingMaskIntoConstraints = false
            self.optionsButton.widthAnchor.constraint(equalToConstant: 32).isActive = true
            self.optionsButton.heightAnchor.constraint(equalToConstant: 34).isActive = true
            if #available(iOS 13.0, *) {
                let cfg = UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
                self.optionsButton.setImage(UIImage(systemName: "ellipsis", withConfiguration: cfg), for: .normal)
                self.optionsButton.transform = CGAffineTransform(rotationAngle: .pi / 2)
            } else {
                self.optionsButton.setTitle("⋮", for: .normal)
                self.optionsButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 20)
            }
            self.optionsButton.tintColor = UIColor(named: "whitecolor") ?? .white
            self.optionsButton.isHidden = true

            navStack.removeArrangedSubview(self.editButton)
            self.editButton.removeFromSuperview()
            let rightActionsStack = UIStackView(arrangedSubviews: [self.editButton, self.optionsButton])
            rightActionsStack.axis = .horizontal
            rightActionsStack.alignment = .center
            rightActionsStack.spacing = 2
            navStack.addArrangedSubview(rightActionsStack)
        }

        // 4. Remaining Free Post / Remaining Paid Post bar at bottom of header (own profile only)
        guard self.postCountBar.superview == nil else { return }
        self.postCountBar.backgroundColor = UIColor(named: "AppThemeColor")
        self.postCountBar.translatesAutoresizingMaskIntoConstraints = false
        self.postCountBar.clipsToBounds = true
        self.postCountBar.isHidden = true
        self.wholeHeaderView.addSubview(self.postCountBar)

        let freeTitle = UILabel()
        freeTitle.text = (getLanguage["remaining_free_post"] ?? "Remaining Free Post") + "  "
        freeTitle.font = UIFont(name: APP_FONT_REGULAR, size: 12)
        freeTitle.textColor = .white
        freeTitle.adjustsFontSizeToFitWidth = true
        freeTitle.minimumScaleFactor = 0.8

        self.freePostCountLabel.text = "0"
        self.freePostCountLabel.font = UIFont(name: APP_FONT_BOLD, size: 12)
        self.freePostCountLabel.textColor = .white

        let freeStack = UIStackView(arrangedSubviews: [freeTitle, self.freePostCountLabel])
        freeStack.axis = .horizontal
        freeStack.alignment = .center
        freeStack.distribution = .fill
        freeStack.spacing = 2

        let paidTitle = UILabel()
        paidTitle.text = (getLanguage["remaining_paid_post"] ?? "Remaining Paid Post") + "  "
        paidTitle.font = UIFont(name: APP_FONT_REGULAR, size: 12)
        paidTitle.textColor = .white
        paidTitle.adjustsFontSizeToFitWidth = true
        paidTitle.minimumScaleFactor = 0.8

        self.paidPostCountLabel.text = "0"
        self.paidPostCountLabel.font = UIFont(name: APP_FONT_BOLD, size: 12)
        self.paidPostCountLabel.textColor = .white

        let paidStack = UIStackView(arrangedSubviews: [paidTitle, self.paidPostCountLabel])
        paidStack.axis = .horizontal
        paidStack.alignment = .center
        paidStack.distribution = .fill
        paidStack.spacing = 2

        let rowStack = UIStackView(arrangedSubviews: [freeStack, paidStack])
        rowStack.axis = .horizontal
        rowStack.alignment = .center
        rowStack.distribution = .equalSpacing
        rowStack.translatesAutoresizingMaskIntoConstraints = false
        self.postCountBar.addSubview(rowStack)

        for constraint in self.wholeHeaderView.constraints {
            let matchesBottom =
                (constraint.firstItem as? UIView === self.wholeStackView && constraint.firstAttribute == .bottom && constraint.secondItem as? UIView === self.wholeHeaderView && constraint.secondAttribute == .bottom) ||
                (constraint.firstItem as? UIView === self.wholeHeaderView && constraint.firstAttribute == .bottom && constraint.secondItem as? UIView === self.wholeStackView && constraint.secondAttribute == .bottom)
            if matchesBottom {
                constraint.isActive = false
            }
        }

        let barHeight = self.postCountBar.heightAnchor.constraint(equalToConstant: 0)
        self.postCountBarHeightConstraint = barHeight

        NSLayoutConstraint.activate([
            self.postCountBar.leadingAnchor.constraint(equalTo: self.wholeHeaderView.leadingAnchor),
            self.postCountBar.trailingAnchor.constraint(equalTo: self.wholeHeaderView.trailingAnchor),
            self.postCountBar.bottomAnchor.constraint(equalTo: self.wholeHeaderView.bottomAnchor),
            barHeight,

            rowStack.leadingAnchor.constraint(equalTo: self.postCountBar.leadingAnchor, constant: 16),
            rowStack.trailingAnchor.constraint(equalTo: self.postCountBar.trailingAnchor, constant: -16),
            rowStack.centerYAnchor.constraint(equalTo: self.postCountBar.centerYAnchor),

            self.wholeStackView.bottomAnchor.constraint(equalTo: self.postCountBar.topAnchor, constant: -8)
        ])
    }

    @objc private func phoneButtonTapped() {
        if !self.isOwnProfileHeader && !self.isMobileNumberRevealed {
            self.onViewMobileTapped?()
        }
    }

    func revealMobileNumber() {
        guard !self.currentMobileNumber.isEmpty else { return }
        self.isMobileNumberRevealed = true
        self.phoneButton.setTitle(self.currentMobileNumber, for: .normal)
        self.phoneButton.setTitleColor(UIColor(named: "AppTextColor") ?? .darkText, for: .normal)
        self.phoneButton.backgroundColor = .clear
        self.phoneButton.isUserInteractionEnabled = false
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.userImageView.cornerViewRadius()
        self.navUserImageView.cornerViewRadius()
    }

    func configureProfileOwnership(isOwnProfile: Bool, showOptionsMenu: Bool) {
        self.isOwnProfileHeader = isOwnProfile
        self.optionsButton.isHidden = !(isOwnProfile && showOptionsMenu)
        self.postCountBar.isHidden = !isOwnProfile
        self.postCountBarHeightConstraint?.constant = isOwnProfile ? 36 : 0
    }

    func updateView(val: CGFloat) {
        if val > 180 {
            self.backButton.tintColor = (UIColor(named: "whitecolor") ?? .white)
            self.editButton.tintColor = (UIColor(named: "whitecolor") ?? .white)
            self.optionsButton.tintColor = (UIColor(named: "whitecolor") ?? .white)
            self.nameStackView.isHidden = true
            self.wholeStackView.isHidden = false
            self.navUserImageView.isHidden = true
            self.userImageView.isHidden = false
        }
        else if val > 150 {
            self.backButton.tintColor = (UIColor(named: "whitecolor") ?? .white)
            self.editButton.tintColor = (UIColor(named: "whitecolor") ?? .white)
            self.optionsButton.tintColor = (UIColor(named: "whitecolor") ?? .white)
            self.navUserNameLabel.textColor = (UIColor(named: "whitecolor") ?? .white)
            self.navFirstNameLabel.textColor = (UIColor(named: "whitecolor") ?? .white)
            self.nameStackView.isHidden = false
            self.wholeStackView.isHidden = false
            self.userImageView.isHidden = true
            self.navUserImageView.isHidden = false
        }
        else {
            self.backButton.tintColor = (UIColor(named: "AppTextColor") ?? .white)
            self.editButton.tintColor = (UIColor(named: "AppTextColor") ?? .white)
            self.optionsButton.tintColor = (UIColor(named: "AppTextColor") ?? .white)
            self.navUserNameLabel.textColor = (UIColor(named: "AppTextColor") ?? .white)
            self.navFirstNameLabel.textColor = (UIColor(named: "AppTextColor") ?? .white)
            self.nameStackView.isHidden = false
            self.navUserImageView.isHidden = false
            self.wholeStackView.isHidden = true
            self.userImageView.isHidden = true
        }
    }
    func loadData(_ profileData: ProfileResultModel, isOwnProfile: Bool = true) {
        self.isOwnProfileHeader = isOwnProfile
        self.userNameLabel.text = profileData.fullName
        self.navUserNameLabel.text = profileData.userName
        self.navFirstNameLabel.text = profileData.fullName
        self.handleLabel.text = profileData.userName
        self.handleLabel.isHidden = BUYNOW_MODEL_FLAG || (profileData.userName ?? "").isEmpty
        self.wholeRatingView.isHidden = !BUYNOW_MODEL_FLAG
        self.ratingView.rating = Double(profileData.rating ?? "0") ?? Double(0)
        self.ratingLabel.text = "(\(profileData.ratingUserCount ?? "0"))"
        self.userImageView.sd_setImage(with: URL(string: (profileData.userImg ?? ""))) { (image, error, chache, url) in
            if error != nil {
                self.userImageView.image = #imageLiteral(resourceName: "applogo")
            }
        }
        self.navUserImageView.sd_setImage(with: URL(string: (profileData.userImg ?? "")), placeholderImage: #imageLiteral(resourceName: "applogo") , completed: nil)
        
        if (ADMIN_VIEW_MODEL.adminModel?.result.emailVerification) == "disable" {
            self.mailVerifyImageView.isHidden = true
        }
        else {
            self.mailVerifyImageView.isHidden = false
            self.mailVerifyImageView.image = profileData.verification?.email == true ? #imageLiteral(resourceName: "mail-veri") : #imageLiteral(resourceName: "mail-unveri")
        }
        self.mobileVerifyImageView.image = profileData.verification?.mobNo == true ? #imageLiteral(resourceName: "mob-veri") : #imageLiteral(resourceName: "mob-unveri")
        self.facebookVerifyImageView.image = profileData.verification?.facebook == true ? #imageLiteral(resourceName: "fac-veri") : #imageLiteral(resourceName: "fac-unveri")

        // Post counts bar (own profile only)
        let freePost = (profileData.remainingFreePost ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let paidPost = (profileData.remainingPaidPost ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        self.freePostCountLabel.text = freePost.isEmpty ? "0" : freePost
        self.paidPostCountLabel.text = paidPost.isEmpty ? "0" : paidPost

        // Phone number / "View Mobile Number" pill (matching Android Profile.java:639-694)
        let loggedInId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
        let mobile = (profileData.mobileNo ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        self.currentMobileNumber = mobile
        if isOwnProfile {
            if !mobile.isEmpty {
                self.phoneButton.isHidden = false
                self.phoneButton.setTitle(mobile, for: .normal)
                self.phoneButton.setTitleColor(UIColor(named: "AppRedcolur") ?? .systemRed, for: .normal)
                self.phoneButton.backgroundColor = .clear
                self.phoneButton.isUserInteractionEnabled = false
            }
            else {
                self.phoneButton.isHidden = true
            }
        }
        else if !loggedInId.isEmpty && (profileData.showMobileNo == true) && !mobile.isEmpty {
            self.phoneButton.isHidden = false
            if self.isMobileNumberRevealed {
                self.revealMobileNumber()
            }
            else {
                self.phoneButton.setTitle(getLanguage["view_mobile_number"] ?? "View Mobile Number", for: .normal)
                self.phoneButton.setTitleColor(.white, for: .normal)
                self.phoneButton.backgroundColor = UIColor(named: "AppRedcolur") ?? .systemRed
                self.phoneButton.isUserInteractionEnabled = true
            }
        }
        else {
            self.phoneButton.isHidden = true
        }
    }
}
extension UIView
{
    func fixInView(_ container: UIView!) -> Void{
        self.translatesAutoresizingMaskIntoConstraints = false;
        self.frame = container.frame;
        container.addSubview(self);
        NSLayoutConstraint(item: self, attribute: .leading, relatedBy: .equal, toItem: container, attribute: .leading, multiplier: 1.0, constant: 0).isActive = true
        NSLayoutConstraint(item: self, attribute: .trailing, relatedBy: .equal, toItem: container, attribute: .trailing, multiplier: 1.0, constant: 0).isActive = true
        NSLayoutConstraint(item: self, attribute: .top, relatedBy: .equal, toItem: container, attribute: .top, multiplier: 1.0, constant: 0).isActive = true
        NSLayoutConstraint(item: self, attribute: .bottom, relatedBy: .equal, toItem: container, attribute: .bottom, multiplier: 1.0, constant: 0).isActive = true
    }
}
