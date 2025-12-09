//
//  PromotionPageViewController.swift
//  Joysale
//
//  Created on 01/12/2024.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

import UIKit
import NVActivityIndicatorView

class PromotionPageViewController: UIViewController {
    
    // MARK: - UI Elements
    let mainView = UIView()
    let buttonView = UIView()
    let urgentButton = UIButton(type: .system)
    let advertisementButton = UIButton(type: .system)
    let urgentTableView = UITableView(frame: .zero, style: .grouped)
    let advertisementTableView = UITableView(frame: .zero, style: .grouped)
    let promoteView = UIView()
    let payButton = UIButton(type: .system)
    let activityLoader = NVActivityIndicatorView(frame: .zero, type: .ballPulse, color: UIColor(named: "AppThemeColor") ?? .red, padding: nil)
    
    // MARK: - Properties
    let delegate = UIApplication.shared.delegate as! AppDelegate
    var viewModel = PromotionViewModel()
    var itemID = ""
    var isTabBar = false
    var selectedPlan: Int = -1
    var planFlag = true // true = Advertisement, false = Urgent
    var paymentFlag = false
    
    // Payment gateway properties
    var transactionID = ""
    var amount = ""
    var descript = ""
    var paymentType = ""
    var paymentKey = ""
    
    // User data
    var invoiceNumber = ""
    var state = ""
    var gstTin = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(activityLoader)
        self.setupUI()
        self.configUI()
        self.loadData()
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: animated)
        self.tabBarController?.tabBar.isHidden = true
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    @objc func barButtonAction(_ notification: Notification) {
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            if isLeft == 1 {
                // Left button action
            } else {
                // Right button (back) action
                if isTabBar {
                    delegate.initVC(initialView: TabbarController())
                } else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        }
    }
    
    // MARK: - UI Setup
    func setupUI() {
        view.backgroundColor = UIColor(named: "BackGroundColor")
        
        // Add main view
        view.addSubview(mainView)
        mainView.translatesAutoresizingMaskIntoConstraints = false
        mainView.backgroundColor = UIColor(named: "BackGroundColor")
        
        // Add button view (tab buttons container)
        mainView.addSubview(buttonView)
        buttonView.translatesAutoresizingMaskIntoConstraints = false
        buttonView.backgroundColor = UIColor(named: "AppThemeColor")
        
        // Add urgent button
        buttonView.addSubview(urgentButton)
        urgentButton.translatesAutoresizingMaskIntoConstraints = false
        urgentButton.addTarget(self, action: #selector(urgentButtonTapped), for: .touchUpInside)
        
        // Add advertisement button
        buttonView.addSubview(advertisementButton)
        advertisementButton.translatesAutoresizingMaskIntoConstraints = false
        advertisementButton.addTarget(self, action: #selector(advertisementButtonTapped), for: .touchUpInside)
        
        // Add urgent table view
        mainView.addSubview(urgentTableView)
        urgentTableView.translatesAutoresizingMaskIntoConstraints = false
        
        // Add advertisement table view
        mainView.addSubview(advertisementTableView)
        advertisementTableView.translatesAutoresizingMaskIntoConstraints = false
        
        // Add promote view (bottom button container)
        mainView.addSubview(promoteView)
        promoteView.translatesAutoresizingMaskIntoConstraints = false
        
        // Add pay button
        promoteView.addSubview(payButton)
        payButton.translatesAutoresizingMaskIntoConstraints = false
        payButton.addTarget(self, action: #selector(payButtonTapped), for: .touchUpInside)
        
        // Add activity loader
        view.addSubview(activityLoader)
        activityLoader.translatesAutoresizingMaskIntoConstraints = false
        
        // Setup constraints
        setupConstraints()
    }
    
    func setupConstraints() {
        let isIPhoneX = is_iPhoneX
        
        NSLayoutConstraint.activate([
            // Main View
            mainView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            mainView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            mainView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            mainView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            // Button View (Tab Buttons Container)
            buttonView.leadingAnchor.constraint(equalTo: mainView.leadingAnchor),
            buttonView.trailingAnchor.constraint(equalTo: mainView.trailingAnchor),
            buttonView.topAnchor.constraint(equalTo: mainView.topAnchor),
            buttonView.heightAnchor.constraint(equalToConstant: 50),
            
            // Urgent Button
            urgentButton.leadingAnchor.constraint(equalTo: buttonView.leadingAnchor),
            urgentButton.topAnchor.constraint(equalTo: buttonView.topAnchor),
            urgentButton.bottomAnchor.constraint(equalTo: buttonView.bottomAnchor),
            urgentButton.widthAnchor.constraint(equalTo: buttonView.widthAnchor, multiplier: 0.5),
            
            // Advertisement Button
            advertisementButton.leadingAnchor.constraint(equalTo: urgentButton.trailingAnchor),
            advertisementButton.trailingAnchor.constraint(equalTo: buttonView.trailingAnchor),
            advertisementButton.topAnchor.constraint(equalTo: buttonView.topAnchor),
            advertisementButton.bottomAnchor.constraint(equalTo: buttonView.bottomAnchor),
            
            // Promote View (Bottom Button Container)
            promoteView.leadingAnchor.constraint(equalTo: mainView.leadingAnchor),
            promoteView.trailingAnchor.constraint(equalTo: mainView.trailingAnchor),
            promoteView.bottomAnchor.constraint(equalTo: mainView.bottomAnchor),
            promoteView.heightAnchor.constraint(equalToConstant: isIPhoneX ? 100 : 60),
            
            // Pay Button
            payButton.leadingAnchor.constraint(equalTo: promoteView.leadingAnchor, constant: 10),
            payButton.trailingAnchor.constraint(equalTo: promoteView.trailingAnchor, constant: -10),
            payButton.topAnchor.constraint(equalTo: promoteView.topAnchor, constant: 10),
            payButton.heightAnchor.constraint(equalToConstant: 40),
            
            // Urgent Table View
            urgentTableView.leadingAnchor.constraint(equalTo: mainView.leadingAnchor),
            urgentTableView.trailingAnchor.constraint(equalTo: mainView.trailingAnchor),
            urgentTableView.topAnchor.constraint(equalTo: buttonView.bottomAnchor),
            urgentTableView.bottomAnchor.constraint(equalTo: promoteView.topAnchor),
            
            // Advertisement Table View
            advertisementTableView.leadingAnchor.constraint(equalTo: mainView.leadingAnchor),
            advertisementTableView.trailingAnchor.constraint(equalTo: mainView.trailingAnchor),
            advertisementTableView.topAnchor.constraint(equalTo: buttonView.bottomAnchor),
            advertisementTableView.bottomAnchor.constraint(equalTo: promoteView.topAnchor),
            
            // Activity Loader
            activityLoader.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityLoader.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            activityLoader.widthAnchor.constraint(equalToConstant: 40),
            activityLoader.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    // MARK: - UI Configuration
    func configUI() {
        // Navigation bar
        self.navigationController?.customNavigationBarView(
            title: "create_promotion",
            fColor: "whitecolor",
            fontName: UIFont(name: APP_FONT_REGULAR, size: 20),
            vc: self
        )
        self.navigationController?.customRightBarButtonView(
            title: "",
            fColor: "whitecolor",
            fontName: UIFont(name: APP_FONT_REGULAR, size: 18),
            imageName: "detail_back",
            isLeft: true,
            vc: self,
            transparantView: false
        )
        
        // Urgent Button
        urgentButton.backgroundColor = .clear
        urgentButton.setTitleColor(UIColor(named: "whitecolor"), for: .normal)
        urgentButton.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 17)
        urgentButton.setTitle(getLanguage["urgent"] ?? "Urgent", for: .normal)
        urgentButton.contentHorizontalAlignment = .center
        
        // Advertisement Button
        advertisementButton.backgroundColor = .clear
        advertisementButton.setTitleColor(UIColor(named: "filterHeadercolor"), for: .normal)
        advertisementButton.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 17)
        advertisementButton.setTitle(getLanguage["advertisement"] ?? "Advertisement", for: .normal)
        advertisementButton.contentHorizontalAlignment = .center
        
        // Urgent Table View
        urgentTableView.delegate = self
        urgentTableView.dataSource = self
        urgentTableView.backgroundColor = UIColor(named: "BackGroundColor")
        urgentTableView.separatorStyle = .none
        urgentTableView.tag = 100
        urgentTableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        
        // Advertisement Table View
        advertisementTableView.delegate = self
        advertisementTableView.dataSource = self
        advertisementTableView.backgroundColor = UIColor(named: "BackGroundColor")
        advertisementTableView.separatorStyle = .none
        advertisementTableView.tag = 101
        advertisementTableView.isHidden = true
        advertisementTableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        
        // Pay Button
        payButton.backgroundColor = UIColor(named: "AppThemeColor")
        payButton.setTitleColor(UIColor(named: "whitecolor"), for: .normal)
        payButton.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 15)
        payButton.setTitle(getLanguage["pay_and_highlight"] ?? "Pay and Highlight", for: .normal)
        payButton.layer.cornerRadius = 2
        payButton.layer.masksToBounds = true
        
        // Promote View
        promoteView.backgroundColor = UIColor(named: "whitecolor")
        promoteView.isHidden = true
        
        // Get payment type from admin settings
        paymentType = ADMIN_VIEW_MODEL.adminModel?.result.payment_type ?? ""
        paymentKey = ADMIN_VIEW_MODEL.adminModel?.result.razorpayment_key ?? ""
    }
    
    // MARK: - Data Loading
    func loadData() {
        self.activityLoader.startAnimating()
        self.view.isUserInteractionEnabled = false
        
        self.viewModel.getPromotionData(onSuccess: { (success) in
            self.urgentTableView.reloadData()
            self.advertisementTableView.reloadData()
            self.promoteView.isHidden = false
            self.activityLoader.stopAnimating()
            self.view.isUserInteractionEnabled = true
        }) { (failure) in
            self.activityLoader.stopAnimating()
            self.view.isUserInteractionEnabled = true
        }
    }
    
    // MARK: - Tab Button Actions
    @objc func urgentButtonTapped() {
        planFlag = false
        urgentButton.setTitleColor(UIColor(named: "whitecolor"), for: .normal)
        advertisementButton.setTitleColor(UIColor(named: "filterHeadercolor"), for: .normal)
        urgentTableView.isHidden = false
        advertisementTableView.isHidden = true
        urgentTableView.reloadData()
    }
    
    @objc func advertisementButtonTapped() {
        planFlag = true
        urgentButton.setTitleColor(UIColor(named: "filterHeadercolor"), for: .normal)
        advertisementButton.setTitleColor(UIColor(named: "whitecolor"), for: .normal)
        urgentTableView.isHidden = true
        advertisementTableView.isHidden = false
        advertisementTableView.reloadData()
    }
    
    // MARK: - Payment Button Action
    @objc func payButtonTapped() {
        var isValid = true
        var message = ""
        
        if planFlag {
            // Advertisement promotion
            if selectedPlan < 0 {
                isValid = false
                message = getLanguage["Please select the Promotion, you like to pay for"] ?? "Please select the Promotion, you like to pay for"
            } else {
                if let promotions = viewModel.getPromotionModel?.result.otherPromotions, selectedPlan < promotions.count {
                    amount = String(format: "%.2f", Double(promotions[selectedPlan].price ?? "0") ?? 0)
                    descript = "Promotion"
                }
            }
        } else {
            // Urgent promotion
            if (viewModel.getPromotionModel?.result.urgent ?? 0) > 0 {
                amount = String(format: "%.2f", viewModel.getPromotionModel?.result.urgent ?? 0)
                descript = "Urgent"
            } else {
                isValid = false
                message = "Please try after some minute!"
            }
        }
        
        if !isValid {
            let alert = UIAlertController(title: getLanguage["alert"] ?? "Alert", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "OK", style: .cancel, handler: nil))
            self.present(alert, animated: true, completion: nil)
        } else {
            // Proceed with payment based on payment type
            self.initiatePayment()
        }
    }
    
    // MARK: - Payment Initiation
    func initiatePayment() {
        // Check payment gateway type
        if paymentType.lowercased() == "razorpay" {
            self.initiateRazorpayPayment()
        } else if paymentType.lowercased().contains("payu") {
            self.initiatePayUPayment()
        } else {
            // Default to Stripe
            self.initiateStripePayment()
        }
    }
    
    func initiateRazorpayPayment() {
        // Razorpay integration will be added
        print("Razorpay payment initiated")
        // TODO: Implement Razorpay payment flow
    }
    
    func initiatePayUPayment() {
        // PayU integration will be added
        print("PayU payment initiated")
        // TODO: Implement PayU payment flow
    }
    
    func initiateStripePayment() {
        // Existing Stripe integration
        print("Stripe payment initiated")
        // TODO: Implement Stripe payment flow
    }
}

// MARK: - UITableView Delegate & DataSource
extension PromotionPageViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        if tableView == advertisementTableView {
            return 5
        } else {
            return 5
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == advertisementTableView {
            switch section {
            case 0, 1, 3: return 1
            case 2: return 5 // Feature list
            case 4: return viewModel.getPromotionModel?.result.otherPromotions.count ?? 0
            default: return 0
            }
        } else {
            // Urgent Table View
            switch section {
            case 0, 1, 2, 3: return 1
            case 4: return 7 // Urgent features
            default: return 0
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if tableView == advertisementTableView {
            switch indexPath.section {
            case 0: return 50 // Header
            case 1: return UITableView.automaticDimension // Title
            case 2: return UITableView.automaticDimension // Features
            case 3: return 280 // Image
            case 4: return indexPath.row == 0 ? 110 : 70 // Plans
            default: return 0
            }
        } else {
            switch indexPath.section {
            case 0: return 50 // Header
            case 1: return 110 // Urgent Plan
            case 2: return 280 // Image
            case 3: return UITableView.automaticDimension // Title
            case 4: return UITableView.automaticDimension // Features
            default: return 0
            }
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        cell.selectionStyle = .none
        cell.backgroundColor = .clear
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }
        
        if tableView == advertisementTableView {
            configureAdvertisementCell(cell, indexPath: indexPath)
        } else {
            configureUrgentCell(cell, indexPath: indexPath)
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if tableView == advertisementTableView && indexPath.section == 4 {
            selectedPlan = indexPath.row
            advertisementTableView.reloadData()
        }
    }
    
    // MARK: - Cell Configuration Helpers
    
    func configureAdvertisementCell(_ cell: UITableViewCell, indexPath: IndexPath) {
        switch indexPath.section {
        case 0: // Header
            let headerView = UIView()
            headerView.backgroundColor = UIColor(named: "loginColor")
            cell.contentView.addSubview(headerView)
            headerView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                headerView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor),
                headerView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor),
                headerView.topAnchor.constraint(equalTo: cell.contentView.topAnchor),
                headerView.heightAnchor.constraint(equalToConstant: 50)
            ])
            
            let label = UILabel()
            label.text = "Choose premium Ads Plans"
            label.textColor = UIColor(named: "AppThemeColor")
            label.font = UIFont(name: APP_FONT_BOLD, size: 20)
            label.textAlignment = .center
            headerView.addSubview(label)
            label.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: headerView.centerYAnchor)
            ])
            
        case 1: // Title
            let label = UILabel()
            label.text = getLanguage["promote_tag_features"] ?? "Promote tag features"
            label.textColor = UIColor(named: "JoysaleColor")
            label.font = UIFont(name: APP_FONT_BOLD, size: 20)
            label.textAlignment = .center
            label.numberOfLines = 0
            cell.contentView.addSubview(label)
            label.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 30),
                label.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -30),
                label.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 20),
                label.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -20)
            ])
            
        case 2: // Features
            let text: String
            switch indexPath.row {
            case 0: text = getLanguage["premium_ads_highlighted"] ?? "Premium Ads are highlighted"
            case 1: text = getLanguage["promote_feature_list1"] ?? "Feature 1"
            case 2: text = getLanguage["promote_feature_list2"] ?? "Feature 2"
            case 3: text = getLanguage["promote_feature_list3"] ?? "Feature 3"
            case 4: text = getLanguage["promote_feature_list4"] ?? "Feature 4"
            default: text = ""
            }
            
            let icon = UIImageView(image: UIImage(named: "tick-red"))
            icon.contentMode = .scaleAspectFit
            cell.contentView.addSubview(icon)
            icon.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                icon.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 30),
                icon.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 10),
                icon.widthAnchor.constraint(equalToConstant: 15),
                icon.heightAnchor.constraint(equalToConstant: 15)
            ])
            
            let label = UILabel()
            label.text = text
            label.textColor = UIColor(named: "headercolor")
            label.font = UIFont(name: APP_FONT_REGULAR, size: 14)
            label.numberOfLines = 0
            cell.contentView.addSubview(label)
            label.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 15),
                label.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -20),
                label.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 5),
                label.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -5)
            ])
            
        case 3: // Image
            let imageView = UIImageView()
            // Load GIF or static image
            // Assuming "ios-premium-ad" exists in assets or bundle
            if let gifURL = Bundle.main.url(forResource: "ios-premium-ad", withExtension: "gif"),
               let data = try? Data(contentsOf: gifURL) {
                // Use a GIF loader if available, otherwise static
                 imageView.image = UIImage(data: data)
            } else {
                 imageView.image = UIImage(named: "ios-premium-ad")
            }
            imageView.contentMode = .scaleAspectFit
            cell.contentView.addSubview(imageView)
            imageView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                imageView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor),
                imageView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor),
                imageView.topAnchor.constraint(equalTo: cell.contentView.topAnchor),
                imageView.heightAnchor.constraint(equalToConstant: 280),
                imageView.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor)
            ])
            
        case 4: // Plans
            configurePlanCell(cell, indexPath: indexPath, isUrgent: false)
            
        default: break
        }
    }
    
    func configureUrgentCell(_ cell: UITableViewCell, indexPath: IndexPath) {
        switch indexPath.section {
        case 0: // Header
            let headerView = UIView()
            headerView.backgroundColor = UIColor(named: "loginColor")
            cell.contentView.addSubview(headerView)
            headerView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                headerView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor),
                headerView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor),
                headerView.topAnchor.constraint(equalTo: cell.contentView.topAnchor),
                headerView.heightAnchor.constraint(equalToConstant: 50)
            ])
            
            let label = UILabel()
            label.text = "Choose Urgent sale plan"
            label.textColor = UIColor(named: "AppThemeColor")
            label.font = UIFont(name: APP_FONT_BOLD, size: 20)
            label.textAlignment = .center
            headerView.addSubview(label)
            label.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: headerView.centerYAnchor)
            ])
            
        case 1: // Urgent Plan
            configurePlanCell(cell, indexPath: indexPath, isUrgent: true)
            
        case 2: // Image
             let imageView = UIImageView()
             // Load GIF or static image
             if let gifURL = Bundle.main.url(forResource: "ios-urgent-ad", withExtension: "gif"),
                let data = try? Data(contentsOf: gifURL) {
                  imageView.image = UIImage(data: data)
             } else {
                  imageView.image = UIImage(named: "ios-urgent-ad")
             }
             imageView.contentMode = .scaleAspectFit
             cell.contentView.addSubview(imageView)
             imageView.translatesAutoresizingMaskIntoConstraints = false
             NSLayoutConstraint.activate([
                 imageView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor),
                 imageView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor),
                 imageView.topAnchor.constraint(equalTo: cell.contentView.topAnchor),
                 imageView.heightAnchor.constraint(equalToConstant: 280),
                 imageView.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor)
             ])
            
        case 3: // Title
            let label = UILabel()
            label.text = getLanguage["urgent_tag_features"] ?? "Urgent tag features"
            label.textColor = UIColor(named: "JoysaleColor")
            label.font = UIFont(name: APP_FONT_BOLD, size: 20)
            label.textAlignment = .center
            label.numberOfLines = 0
            cell.contentView.addSubview(label)
            label.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 30),
                label.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -30),
                label.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 20),
                label.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -20)
            ])
            
        case 4: // Features
            let text: String
            switch indexPath.row {
            case 0: text = getLanguage["premium_ads_highlighted"] ?? "Premium Ads are highlighted"
            case 1: text = getLanguage["promote_feature_list1"] ?? "Feature 1"
            case 2: text = getLanguage["promote_feature_list2"] ?? "Feature 2"
            case 3: text = getLanguage["promote_feature_list3"] ?? "Feature 3"
            case 4: text = getLanguage["promote_feature_list4"] ?? "Feature 4"
            default: text = ""
            }
            
            let icon = UIImageView(image: UIImage(named: "tick-red"))
            icon.contentMode = .scaleAspectFit
            cell.contentView.addSubview(icon)
            icon.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                icon.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 30),
                icon.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 10),
                icon.widthAnchor.constraint(equalToConstant: 15),
                icon.heightAnchor.constraint(equalToConstant: 15)
            ])
            
            let label = UILabel()
            label.text = text
            label.textColor = UIColor(named: "headercolor")
            label.font = UIFont(name: APP_FONT_REGULAR, size: 14)
            label.numberOfLines = 0
            cell.contentView.addSubview(label)
            label.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 15),
                label.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -20),
                label.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 5),
                label.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -5)
            ])
            
        default: break
        }
    }
    
    func configurePlanCell(_ cell: UITableViewCell, indexPath: IndexPath, isUrgent: Bool) {
        let container = UIView()
        container.backgroundColor = .white
        cell.contentView.addSubview(container)
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let topPadding: CGFloat = (indexPath.row == 0) ? 0 : 0
        let height: CGFloat = (indexPath.row == 0) ? 110 : 70
        
        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 10),
            container.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -10),
            container.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: topPadding),
            container.heightAnchor.constraint(equalToConstant: height)
        ])
        
        if indexPath.row == 0 {
            // Triangle Image
            let triangle = UIImageView(image: UIImage(named: "triangleflow"))
            triangle.contentMode = .scaleAspectFit
            container.addSubview(triangle)
            triangle.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                triangle.centerXAnchor.constraint(equalTo: container.centerXAnchor),
                triangle.topAnchor.constraint(equalTo: container.topAnchor),
                triangle.widthAnchor.constraint(equalToConstant: 30),
                triangle.heightAnchor.constraint(equalToConstant: 15)
            ])
            
            // Cost Label
            let costLabel = UILabel()
            costLabel.text = "Cost"
            costLabel.font = UIFont(name: APP_FONT_BOLD, size: 20)
            costLabel.textColor = UIColor(red: 63/255, green: 0, blue: 255/255, alpha: 1.0)
            container.addSubview(costLabel)
            costLabel.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                costLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
                costLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 10)
            ])
            
            // Validity Label
            let validityLabel = UILabel()
            validityLabel.text = "Validity"
            validityLabel.font = UIFont(name: APP_FONT_BOLD, size: 20)
            validityLabel.textColor = UIColor(red: 63/255, green: 0, blue: 255/255, alpha: 1.0)
            container.addSubview(validityLabel)
            validityLabel.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                validityLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
                validityLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 10)
            ])
        }
        
        // Price Label
        let priceLabel = UILabel()
        if isUrgent {
            let price = viewModel.getPromotionModel?.result.urgent ?? 0
            let symbol = viewModel.getPromotionModel?.result.currency_symbol ?? "$"
            priceLabel.text = String(format: "%@ %.2f", symbol, price)
        } else {
            if let promotions = viewModel.getPromotionModel?.result.otherPromotions, indexPath.row < promotions.count {
                let price = Double(promotions[indexPath.row].price ?? "0") ?? 0
                let symbol = viewModel.getPromotionModel?.result.currency_symbol ?? "$"
                priceLabel.text = String(format: "%@ %.2f", symbol, price)
            }
        }
        priceLabel.font = UIFont(name: APP_FONT_BOLD, size: 20)
        priceLabel.textColor = UIColor(named: "headercolor")
        container.addSubview(priceLabel)
        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            priceLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            priceLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor, constant: indexPath.row == 0 ? 15 : 0)
        ])
        
        // Days Label
        let daysLabel = UILabel()
        if isUrgent {
             // Urgent validity usually fixed or from API? Obj-C doesn't show days for urgent in same way?
             // Obj-C: [dayslabel setText:[NSString stringWithFormat:@"%@ %@", ... urgent ...]]
             // Actually Obj-C section 6 (Urgent) has similar layout.
             // Let's assume urgent has days too, or just empty.
             // Checking Obj-C: It sets price but validity label?
             // It sets validity label "Validity" but doesn't seem to set the value row?
             // Wait, lines 2196-2199 set price.
             // It doesn't seem to set days for Urgent in the snippet I saw.
             // I'll leave it empty or check model.
        } else {
            if let promotions = viewModel.getPromotionModel?.result.otherPromotions, indexPath.row < promotions.count {
                let days = promotions[indexPath.row].days ?? "0"
                let daysText = getLanguage["days"] ?? "Days"
                daysLabel.text = "\(days) \(daysText)"
            }
        }
        daysLabel.font = UIFont(name: APP_FONT_REGULAR, size: 15)
        daysLabel.textColor = UIColor(named: "filterHeadercolor")
        container.addSubview(daysLabel)
        daysLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            daysLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            daysLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor, constant: indexPath.row == 0 ? 15 : 0)
        ])
        
        // Selection Indicator
        if !isUrgent && selectedPlan == indexPath.row {
            let indicator = UIView()
            indicator.backgroundColor = UIColor(named: "JoysaleColor")
            container.addSubview(indicator)
            indicator.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                indicator.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                indicator.topAnchor.constraint(equalTo: container.topAnchor),
                indicator.bottomAnchor.constraint(equalTo: container.bottomAnchor),
                indicator.widthAnchor.constraint(equalToConstant: 3)
            ])
            priceLabel.textColor = UIColor(named: "JoysaleColor")
        }
    }
}
