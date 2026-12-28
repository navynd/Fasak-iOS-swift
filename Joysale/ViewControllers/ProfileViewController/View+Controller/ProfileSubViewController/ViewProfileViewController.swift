//
//  ViewProfileViewController.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 11/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import MXSegmentedPager
import WebKit

class ViewProfileViewController: MXSegmentedPagerController {

    let myListingVC = ListAndLikeViewController()
    let myLikeVC = ListAndLikeViewController()
    let followerVC = FollowAndReviewViewController()
    let followingVC = FollowAndReviewViewController()
    let reviewVC = FollowAndReviewViewController()
    var myProfileArray = [UIViewController]()
    var titleArray = ["my_listing", "liked", "followers", "followings"]
    let headerView = ViewProfileHeaderView()
    var viewModel = ProfileViewModel()
    var statusBaStyle = 0
    var userId = ""
    var isTabBar = false
    let delegate = UIApplication.shared.delegate as! AppDelegate
    var previousIndex = 0
    private var privacyPopupOverlay: UIView?
    private var hasShownAccountStateAlert = false
    private var isOwnProfile: Bool {
        let loggedInId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
        return !loggedInId.isEmpty && self.userId == loggedInId
    }
    /*
    var block = false
    var blockedByMe = false
    */

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        self.configUI()
        // Do any additional setup after loading the view.
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        if self.statusBaStyle == 0 {
            return .default
        }
        else {
            return .lightContent
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        self.loadData()
        self.segmentedPager.segmentedControl.removeAll()
        self.segmentedPager.reloadData()
        self.segmentedPager.segmentedControl.layoutSubviews()
    }
    override func viewWillDisappear(_ animated: Bool) {
        self.setStatusBarBackgroundColor(color: UIColor(named: "AppThemeColor") ?? .black)
        self.navigationController?.isNavigationBarHidden = false
    }
    func configUI() {
        // Match Android Profile.java:1271-1285 tabs for own vs other user profile
        if self.isOwnProfile {
            if (ADMIN_VIEW_MODEL.adminModel?.result.buynow ?? "") == "disable" {
                self.titleArray = ["my_listing", "liked", "followers", "followings"]
                self.myProfileArray = [myListingVC, myLikeVC, followerVC, followingVC]
            }
            else {
                self.titleArray = ["my_listing", "liked", "followers", "followings", "review"]
                self.myProfileArray = [myListingVC, myLikeVC, followerVC, followingVC, reviewVC]
            }
        }
        else {
            self.titleArray = ["listing"]
            self.myProfileArray = [myListingVC]
        }
         
        self.navigationController?.isNavigationBarHidden = true
        segmentedPager.backgroundColor = UIColor(named: "BackGroundColor")
        segmentedPager.segmentedControl.backgroundColor = UIColor(named: "whitecolor")
        segmentedPager.segmentedControl.textColor = (UIColor(named: "AppTextColor") ?? .white)
        segmentedPager.segmentedControl.segmentEdgeInsets = UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 10)
        segmentedPager.segmentedControl.font = (UIFont(name: APP_FONT_BOLD, size: 16) ?? UIFont.systemFont(ofSize: 16))
        segmentedPager.segmentedControl.selectedTextColor = (UIColor(named: "AppRedcolur") ?? .white)
        segmentedPager.segmentedControl.indicator.lineView.backgroundColor = (UIColor(named: "AppRedcolur") ?? .white)
        
        let showOptionsMenu = BUYNOW_MODEL_FLAG || EXCHANGE_MODEL_FLAG || PROMOTION_FLAG
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.editButton.setImage(nil, for: .normal)
        headerView.configureProfileOwnership(isOwnProfile: self.isOwnProfile, showOptionsMenu: showOptionsMenu)
        headerView.onViewMobileTapped = { [weak self] in
            self?.presentPrivacyPopupForMobile()
        }
        headerView.wholeRatingView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.ratingViewAct)))
        segmentedPager.parallaxHeader.view = headerView
        segmentedPager.parallaxHeader.height = self.isOwnProfile ? 320 : 270
        segmentedPager.bounces = false
        segmentedPager.parallaxHeader.mode = .fill
        self.headerView.backButton.addTarget(self, action: #selector(self.backButtonAct(_:)), for: .touchUpInside)
        self.headerView.editButton.addTarget(self, action: #selector(self.editButtonAct(_:)), for: .touchUpInside)
        self.headerView.optionsButton.addTarget(self, action: #selector(self.optionsButtonAct(_:)), for: .touchUpInside)
        var wholeHeight = 60
        if #available(iOS 11.0, *) {
            let window = UIApplication.shared.keyWindow
            wholeHeight = Int((window?.safeAreaInsets.top ?? 0) + 44)
        }
        segmentedPager.parallaxHeader.minimumHeight = CGFloat(wholeHeight)
        headerView.widthAnchor.constraint(equalTo: self.view.widthAnchor).isActive = true
        myListingVC.userId = self.userId
        myLikeVC.userId = self.userId
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
//            self.view.transform = CGAffineTransform(scaleX: -1, y: 1)
            self.segmentedPager.segmentedControl.transform = CGAffineTransform(scaleX: -1, y: 1)
            self.segmentedPager.pager.transform = CGAffineTransform(scaleX: -1, y: 1)
            self.myListingVC.view.transform = CGAffineTransform(scaleX: -1, y: 1)
            self.myLikeVC.view.transform = CGAffineTransform(scaleX: -1, y: 1)
            self.followerVC.view.transform  = CGAffineTransform(scaleX: -1, y: 1)
            self.followingVC.view.transform  = CGAffineTransform(scaleX: -1, y: 1)
            self.reviewVC.view.transform  = CGAffineTransform(scaleX: -1, y: 1)
        }else{
//            self.view.transform = .identity
            self.segmentedPager.segmentedControl.transform = .identity
            self.segmentedPager.pager.transform = .identity
            self.myListingVC.view.transform = .identity
            self.myLikeVC.view.transform = .identity
            self.followerVC.view.transform  = .identity
            self.followingVC.view.transform  = .identity
            self.reviewVC.view.transform  = .identity
         
        }
    }
    @objc func ratingViewAct() {
        DispatchQueue.main.async {
            if let index = self.titleArray.firstIndex(of: "review") {
                self.segmentedPager.segmentedControl.select(index: index, animated: true)
             }
        }
    }
    @objc func backButtonAct(_ sender: UIButton) {
        if isTabBar {
            delegate.initVC(initialView: TabbarController())
        }
        else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    @objc func optionsButtonAct(_ sender: UIButton) {
        let sheet = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        if EXCHANGE_MODEL_FLAG {
            sheet.addAction(UIAlertAction(title: getLanguage["myexchange"] ?? "My Exchanges", style: .default, handler: { [weak self] _ in
                guard let self = self else { return }
                InterstitialAdManager.shared.presentIfEnabled(from: self.delegate.navigationController)
                self.navigationController?.pushViewController(ExchangeListViewController(), animated: true)
            }))
        }
        if PROMOTION_FLAG {
            sheet.addAction(UIAlertAction(title: getLanguage["my_promotions"] ?? "My Promotions", style: .default, handler: { [weak self] _ in
                self?.navigationController?.pushViewController(MyPromotionViewController(), animated: true)
            }))
        }
        if BUYNOW_MODEL_FLAG {
            sheet.addAction(UIAlertAction(title: getLanguage["myordersale"] ?? "My Orders & Sales", style: .default, handler: { [weak self] _ in
                self?.navigationController?.pushViewController(MyOrderSegmentViewController(), animated: true)
            }))
        }
        sheet.addAction(UIAlertAction(title: getLanguage["Subscription and Invoice"] ?? "Billing and Invoice", style: .default, handler: { [weak self] _ in
            guard let self = self else { return }
            InterstitialAdManager.shared.presentIfEnabled(from: self.delegate.navigationController)
            self.navigationController?.pushViewController(BillingAndInvoiceViewController(), animated: true)
        }))
        sheet.addAction(UIAlertAction(title: getLanguage["cancel"] ?? "Cancel", style: .cancel, handler: nil))
        if let popover = sheet.popoverPresentationController {
            popover.sourceView = sender
            popover.sourceRect = sender.bounds
        }
        self.present(sheet, animated: true, completion: nil)
    }

    private func presentPrivacyPopupForMobile() {
        guard self.privacyPopupOverlay == nil else { return }
        let overlay = UIView(frame: self.view.bounds)
        overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        overlay.backgroundColor = UIColor.black.withAlphaComponent(0.0)
        self.privacyPopupOverlay = overlay
        self.view.addSubview(overlay)

        let cardWidth = min(self.view.bounds.width - 32, 380)
        let cardHeight = min(self.view.bounds.height * 0.65, 480)
        let card = UIView(frame: CGRect(x: 0, y: 0, width: cardWidth, height: cardHeight))
        card.center = overlay.center
        card.backgroundColor = .white
        card.layer.cornerRadius = 12
        card.clipsToBounds = true
        card.alpha = 0
        card.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        overlay.addSubview(card)

        let alertIcon = UIImageView(frame: CGRect(x: 15, y: 16, width: 24, height: 21))
        if #available(iOS 13.0, *) {
            alertIcon.image = UIImage(systemName: "exclamationmark.triangle.fill")
        }
        alertIcon.tintColor = UIColor(named: "AppRedcolur") ?? .systemRed
        card.addSubview(alertIcon)

        let titleLabel = UILabel(frame: CGRect(x: 50, y: 8, width: cardWidth - 65, height: 42))
        titleLabel.text = ADMIN_VIEW_MODEL.adminModel?.result.privacyContent?.title ?? "Safety Tips & by clicking ok you accept Terms and Condition"
        titleLabel.textColor = UIColor(named: "AppRedcolur") ?? .systemRed
        titleLabel.font = UIFont(name: APP_FONT_REGULAR, size: 15)
        titleLabel.numberOfLines = 2
        card.addSubview(titleLabel)

        let divider = UIView(frame: CGRect(x: 15, y: 55, width: cardWidth - 30, height: 1))
        divider.backgroundColor = UIColor(named: "graycolor") ?? .lightGray
        card.addSubview(divider)

        let webView = WKWebView(frame: CGRect(x: 15, y: 62, width: cardWidth - 30, height: cardHeight - 114))
        webView.scrollView.bounces = false
        let content = ADMIN_VIEW_MODEL.adminModel?.result.privacyContent?.content ?? ""
        let header = "<header><meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no'></header>"
        let html = "<div style=\"font-family: \(APP_FONT_REGULAR); text-align: justify; word-wrap: break-word; font-size: 16px;\">\(content)</div>"
        webView.loadHTMLString(header + html, baseURL: nil)
        card.addSubview(webView)

        let okButton = UIButton(frame: CGRect(x: 0, y: cardHeight - 44, width: cardWidth, height: 44))
        okButton.backgroundColor = UIColor(named: "AppRedcolur") ?? .systemRed
        okButton.setTitleColor(.white, for: .normal)
        okButton.titleLabel?.font = UIFont(name: APP_FONT_BOLD, size: 15)
        okButton.setTitle(getLanguage["ok"] ?? "OK", for: .normal)
        okButton.addTarget(self, action: #selector(self.acceptPrivacyPopupAct), for: .touchUpInside)
        card.addSubview(okButton)

        UIView.animate(withDuration: 0.25) {
            overlay.backgroundColor = UIColor.black.withAlphaComponent(0.65)
            card.alpha = 1
            card.transform = .identity
        }
    }

    @objc private func acceptPrivacyPopupAct() {
        self.privacyPopupOverlay?.removeFromSuperview()
        self.privacyPopupOverlay = nil
        self.headerView.revealMobileNumber()
    }

    @objc func editButtonAct(_ sender: UIButton) {
        let loggedInId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
        if self.userId != loggedInId && !loggedInId.isEmpty {
            let isFollowing = (self.viewModel.followerModel?.result ?? []).contains(self.userId)
            let type = isFollowing ? "unfollow" : "follow"
            Utility.shared.startAnimation(viewController: self)
            self.viewModel.followUser(user_id: loggedInId, follow_id: userId, type: type, onSuccess: { [weak self] (success) in
                guard let self = self else { return }
                Utility.shared.stopAnimation(viewController: self)
                if success {
                    if type == "follow" {
                        if !(self.viewModel.followerModel?.result ?? []).contains(self.userId) {
                            self.viewModel.followerModel?.result.append(self.userId)
                        }
                        self.headerView.editButton.setImage(#imageLiteral(resourceName: "following_red"), for: .normal)
                    }
                    else {
                        self.viewModel.followerModel?.result.removeAll(where: { $0 == self.userId })
                        self.headerView.editButton.setImage(#imageLiteral(resourceName: "unFollow"), for: .normal)
                    }
                }
            }) { [weak self] (failure) in
                guard let self = self else { return }
                Utility.shared.stopAnimation(viewController: self)
            }
        }
        else if !loggedInId.isEmpty {
            let pageObj = EditProfileViewController()
            pageObj.profileData = self.viewModel.profileModel?.result
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
    }
    func loadData() {
        let loggedInId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
        let group = DispatchGroup()
        group.enter()
        self.viewModel.getProfileData(user_id: userId, user_name: "", profile_id: userId, type: "", login_userid: loggedInId, onSuccess: { [weak self] (success) in
            guard let self = self else {
                group.leave()
                return
            }
            if success {
                if let profileData = self.viewModel.profileModel?.result {
                    self.headerView.loadData(profileData, isOwnProfile: self.isOwnProfile)
                }
            }
            else if self.viewModel.profileModel?.rawStatus == "error" && !self.hasShownAccountStateAlert {
                self.hasShownAccountStateAlert = true
                let message = self.viewModel.profileModel?.message ?? (getLanguage["account_deleted"] ?? "Account unavailable")
                let alert = UIAlertController(title: getLanguage["alert"] ?? "Alert", message: message, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "OK", style: .default, handler: { [weak self] _ in
                    self?.navigationController?.popViewController(animated: true)
                }))
                DispatchQueue.main.async {
                    self.present(alert, animated: true, completion: nil)
                }
            }
            group.leave()
        }) { (failure) in
            group.leave()
        }
        
        group.enter()
        self.viewModel.getFollowedUserId(user_id: loggedInId, onSuccess: { (success) in
            group.leave()
        }) { (failure) in
            group.leave()
        }
        group.notify(queue: DispatchQueue.main) {
            if self.userId != loggedInId && !loggedInId.isEmpty {
                self.headerView.editButton.imageEdgeInsets = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
                self.headerView.editButton.backgroundColor = UIColor(named: "lightWhite")
                self.headerView.editButton.setImage(#imageLiteral(resourceName: "unFollow"), for: .normal)

                if let followedIDArr = self.viewModel.followerModel?.result, followedIDArr.contains(self.userId) {
                    self.headerView.editButton.setImage(#imageLiteral(resourceName: "following_red"), for: .normal)
                }
            }
            else {
                if !loggedInId.isEmpty {
                    self.headerView.editButton.backgroundColor = UIColor(named: "clearcolor")
                    self.headerView.editButton.setImage(#imageLiteral(resourceName: "profile_settingheader"), for: .normal)
                    self.headerView.editButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
                }
                else {
                    self.headerView.editButton.setImage(nil, for: .normal)
                    self.headerView.editButton.isUserInteractionEnabled = false
                }
            }
        }
    }
    override func segmentedPager(_ segmentedPager: MXSegmentedPager, titleForSectionAt index: Int) -> String {
        let key = titleArray[index]
        return getLanguage[key] ?? (key == "listing" ? "Listing" : key)
    }
    override func segmentedPager(_ segmentedPager: MXSegmentedPager, didScrollWith parallaxHeader: MXParallaxHeader) {
        self.headerView.updateView(val: (parallaxHeader.progress * parallaxHeader.height))
        if (parallaxHeader.progress * parallaxHeader.height) <= 150{
            self.statusBaStyle = 0
            self.setNeedsStatusBarAppearanceUpdate()
            self.setStatusBarBackgroundColor(color: UIColor(named: "whitecolor") ?? .black)
        }
        else {
            DispatchQueue.main.async {
                self.statusBaStyle = 1
                self.setNeedsStatusBarAppearanceUpdate()
            }
            self.setStatusBarBackgroundColor(color: UIColor(named: "AppThemeColor") ?? .black)
        }
        
    }
    override func numberOfPages(in segmentedPager: MXSegmentedPager) -> Int {
        return titleArray.count
    }
    override func segmentedPager(_ segmentedPager: MXSegmentedPager, viewControllerForPageAt index: Int) -> UIViewController {
        if index == 0 || index == 1 {
            let vc: ListAndLikeViewController = myProfileArray[index] as! ListAndLikeViewController
            vc.userId = self.userId
            vc.view.tag = index
            previousIndex = index
            return vc
        }
        else {
            let vc: FollowAndReviewViewController = myProfileArray[index] as! FollowAndReviewViewController
            vc.view.tag = index
            vc.userId = self.userId
            return vc
        }
    }
}
