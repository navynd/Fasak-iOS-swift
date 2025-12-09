//
//  SubcriptionDetailPage.swift
//  Joysale_Swift
//
//  Created by MAC pro 2.9Ghz on 07/12/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit

class SubcriptionDetailPage: UIViewController {
    
    @IBOutlet weak var subscripeButton: UIButton!
    @IBOutlet weak var wholeView: UIView!
    @IBOutlet weak var currentSubscriptionTitleLabel: UILabel!
    @IBOutlet weak var currentSubscriptionLabel: UILabel!
    @IBOutlet weak var availablePostTitleLabel: UILabel!
    @IBOutlet weak var availablePostLabel: UILabel!
    @IBOutlet weak var statusTitleLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var noItemDesLabel: UILabel!
    @IBOutlet weak var noItemTitleLabel: UILabel!
    @IBOutlet weak var noItemStackView: UIStackView!
    
    @IBOutlet weak var validityLabel: UILabel!
    @IBOutlet weak var remainingFreePostTitleLabel: UILabel!
    @IBOutlet weak var remainingFreePostLabel: UILabel!
    @IBOutlet weak var remainingPaidPostTitleLabel: UILabel!
    @IBOutlet weak var remainingPaidPostLabel: UILabel!

    let viewModel = AdminViewModel()
    var subscribeProfileData = [SubscribtionStatusResultModel]()
    let delegate = UIApplication.shared.delegate as! AppDelegate
    var isTabBar = false

    override func viewDidLoad() {
        super.viewDidLoad()
        self.loadData()
        self.configUI()
        
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden = false
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    @objc func barButtonAction(_ notification: Notification) {
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            if isTabBar {
                delegate.initVC(initialView: TabbarController())
            }
            else {
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    func configUI(){
        self.title = getLanguage["sub_det"] ?? "Subscription Details"
        
        self.navigationController?.customRightBarButtonView(title: "", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 14), imageName: "detail_back", isLeft: true, vc: self, transparantView: false)
        
        let historyBtn = UIBarButtonItem(image: UIImage(named: "advertise_history"), style: .plain, target: self, action: #selector(historyBtnTapped))
        historyBtn.tintColor = .white
        self.navigationItem.rightBarButtonItem = historyBtn
        
        // Configure existing outlets if they are connected
        if let btn = subscripeButton {
            btn.isHidden = true
            btn.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 16), align: .center, title: "subscribe now")
            btn.setBorder(color: UIColor(named: "AppThemeColor"))
            btn.backgroundColor = UIColor(named: "AppThemeColor")
        }
        
        if let stack = noItemStackView {
            stack.isHidden = true
        }
        
        // Use optional binding to configure labels if they exist in XIB
        currentSubscriptionTitleLabel?.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "current_subscription")
        currentSubscriptionLabel?.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "")
        
        availablePostTitleLabel?.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "available_post")
        availablePostLabel?.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "")
        
        statusTitleLabel?.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "Status")
        statusLabel?.config(color: UIColor(named: "redcolor"), font: UIFont(name: APP_FONT_REGULAR, size: 19), align: .left, text: "")
        
        noItemTitleLabel?.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 15), align: .center, text: "sorry")
        noItemDesLabel?.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 14), align: .center, text: "no subscribtion found")
        
        
        remainingFreePostTitleLabel?.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 11), align: .left, text: "Remaining Free Post")
        remainingPaidPostTitleLabel?.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 11), align: .left, text: "Remaining Paid Post")
        
      
    }
    
    func loadData(){
        Utility.shared.startAnimation(viewController: self)
        
        self.viewModel.getSubscriData(user_id: "\(UserDefaultModule().getUserData()?.user_id ?? "")" , onSuccess:{ (success) in
            Utility.shared.stopAnimation(viewController: self)
            
            self.viewModel.getProfileData(user_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), user_name: "",profile_id: "",type: "", onSuccess: { (success) in
                Utility.shared.stopAnimation(viewController: self)
                if success, let result = self.viewModel.profileModel?.result {
                    self.updateUI(with: result)
                } else if self.viewModel.profileModel?.status == false {
                     self.wholeView?.isHidden = true
                     self.noItemStackView?.isHidden = false
                }
            }) { (failure) in
                Utility.shared.stopAnimation(viewController: self)
            }
        })
        { (failure) in
            Utility.shared.stopAnimation(viewController: self)
        }
    }
    
    func updateUI(with result: ProfileResultModel) {
        // Validity Text
        let validityText = "Subscription Plan Validity 30 Days Only"
        let attributedString = NSMutableAttributedString(string: validityText)
        let range = (validityText as NSString).range(of: "Subscription Plan Validity 30 Days")
        attributedString.addAttribute(.foregroundColor, value: UIColor.red, range: range)
        
        // If validityLabel is connected, use it. If not, maybe use currentSubscriptionTitleLabel?
        if let valLabel = validityLabel {
            valLabel.attributedText = attributedString
        } else {
             // Fallback: Use currentSubscriptionTitleLabel as validity label if needed, or just log warning
             // currentSubscriptionTitleLabel?.attributedText = attributedString
        }
        
        // Status
       // statusLabel?.text = getLanguage[(result.currentStatus ?? "").lowercased()] ?? (result.currentStatus ?? "")
        
        // Remaining Posts
        // If we have the specific outlets
        if let freeLabel = remainingFreePostLabel {
            freeLabel.text = result.remainingFreePost ?? "0"
        } else {
            // Fallback to availablePostLabel if specific one is missing
            availablePostLabel?.text = "Free: \(result.remainingFreePost ?? "0") | Paid: \(result.remainingPaidPost ?? "0")"
        }
        
        if let paidLabel = remainingPaidPostLabel {
            paidLabel.text = result.remainingPaidPost ?? "0"
        }
        
        // Subscription Plan Name
      //  currentSubscriptionLabel?.text = result.subscriptionPlan ?? "0"
        
        // Button visibility
//        if (result.availablePosts ?? "" == "" || result.availablePosts ?? "" == "0") {
//            subscripeButton?.isHidden = false
//        } else {
//            subscripeButton?.isHidden = true
//        }
    }
    
    @IBAction func subscripeButtonAct(_ sender: UIButton) {
        let pageObj = SubscribePlanPage()
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    
    @objc func historyBtnTapped() {
        let pageObj = SubscriptionHistoryViewController()
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
}
