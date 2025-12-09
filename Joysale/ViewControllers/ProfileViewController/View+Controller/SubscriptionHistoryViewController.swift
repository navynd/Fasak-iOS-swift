//
//  SubscriptionHistoryViewController.swift
//  Joysale_Swift
//
//  Created by Antigravity on 24/11/25.
//  Copyright © 2025 Hitasoft. All rights reserved.
//

import UIKit

class SubscriptionHistoryViewController: UIViewController {
    
    // MARK: - Properties
    var tableView: UITableView!
    var refreshControl: UIRefreshControl!
    var emptyStateView: UIView!
    var viewModel = AdminViewModel()
    var profileViewModel = ProfileViewModel()
    var subscriptionArray: [SubscribeResultModel] = []
    var userEmail: String = ""
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor(named: "BackGroundColor") ?? .white
        
        // Get user email
        if let userData = UserDefaultModule.shared.getUserData() {
            userEmail = userData.email ?? ""
        }
        
        setupNavigationBar()
        setupUI()
        setupEmptyState()
        loadSubscriptionData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden = false
        self.tabBarController?.tabBar.isHidden = true
        NotificationCenter.default.addObserver(self, selector: #selector(barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    // MARK: - Setup Methods
    func setupNavigationBar() {
        self.navigationController?.customRightBarButtonView(
            title: "",
            fColor: "whitecolor",
            fontName: UIFont(name: APP_FONT_REGULAR, size: 14),
            imageName: "detail_back",
            isLeft: true,
            vc: self,
            transparantView: false
        )
        self.navigationController?.customNavigationBarView(
            title: "sub_det",
            fColor: "whitecolor",
            fontName: UIFont(name: APP_FONT_REGULAR, size: 20),
            vc: self
        )
    }
    
    func setupUI() {
        // Table View
        tableView = UITableView()
        tableView.backgroundColor = UIColor(named: "BackGroundColor") ?? .white
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.register(SubscriptionHistoryCell.self, forCellReuseIdentifier: "SubscriptionHistoryCell")
        self.view.addSubview(tableView)
        
        // Refresh Control
        refreshControl = UIRefreshControl()
        refreshControl.tintColor = .gray
        refreshControl.addTarget(self, action: #selector(refreshTable), for: .valueChanged)
        tableView.addSubview(refreshControl)
        tableView.alwaysBounceVertical = true
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: 10),
            tableView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
        ])
    }
    
    func setupEmptyState() {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        
        emptyStateView = UIView()
        emptyStateView.backgroundColor = .clear
        emptyStateView.isHidden = true
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        tableView.addSubview(emptyStateView)
        
        // Image
        let imageView = UIImageView()
        imageView.image = UIImage(named: "noItemImg")
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.addSubview(imageView)
        
        // Sorry Label
        let sorryLabel = UILabel()
        sorryLabel.text = getLanguage["sorry"] ?? "Sorry"
        sorryLabel.textColor = UIColor(named: "NoItemFindColor") ?? .gray
        sorryLabel.font = UIFont(name: APP_FONT_BOLD, size: 16)
        sorryLabel.textAlignment = .center
        sorryLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.addSubview(sorryLabel)
        
        // No Subscription Label
        let noSubLabel = UILabel()
        noSubLabel.text = getLanguage["noSubscriptionfound"] ?? "No Subscription found"
        noSubLabel.textColor = UIColor(named: "NoItemFindColor") ?? .gray
        noSubLabel.font = UIFont(name: APP_FONT_BOLD, size: 16)
        noSubLabel.textAlignment = .center
        noSubLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.addSubview(noSubLabel)
        
        NSLayoutConstraint.activate([
            emptyStateView.topAnchor.constraint(equalTo: view.topAnchor),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyStateView.heightAnchor.constraint(equalToConstant: screenHeight),
            
            imageView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: emptyStateView.centerYAnchor, constant: -100),
            imageView.widthAnchor.constraint(equalToConstant: 100),
            imageView.heightAnchor.constraint(equalToConstant: 100),
            
            sorryLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 10),
            sorryLabel.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            sorryLabel.widthAnchor.constraint(equalToConstant: 200),
            sorryLabel.heightAnchor.constraint(equalToConstant: 30),
            
            noSubLabel.topAnchor.constraint(equalTo: sorryLabel.bottomAnchor, constant: 5),
            noSubLabel.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            noSubLabel.widthAnchor.constraint(equalToConstant: 250),
            noSubLabel.heightAnchor.constraint(equalToConstant: 30)
        ])
    }
    
    // MARK: - API Methods
    func loadSubscriptionData() {
        Utility.shared.startAnimation(viewController: self)
        
        viewModel.getSubscriData(user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "") { [weak self] success in
            Utility.shared.stopAnimation(viewController: self ?? UIViewController())
            self?.refreshControl.endRefreshing()
            
            if success {
                self?.subscriptionArray = self?.viewModel.subcribeDetailModel?.result ?? []
                self?.tableView.reloadData()
                self?.checkIfHasData()
            } else {
                self?.checkIfHasData()
            }
        } onFailure: { [weak self] error in
            Utility.shared.stopAnimation(viewController: self ?? UIViewController())
            self?.refreshControl.endRefreshing()
            self?.checkIfHasData()
            print("Error loading subscriptions: \(error)")
        }
    }
    
    func sendInvoice(at index: Int) {
        guard index < subscriptionArray.count else { return }
        
        let subscription = subscriptionArray[index]
        let transactionId = subscription.transactionId ?? ""
        
        Utility.shared.startAnimation(viewController: self)
        
        profileViewModel.sendInvoice(
            user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "",
            transaction_id: transactionId
        ) { [weak self] success in
            Utility.shared.stopAnimation(viewController: self ?? UIViewController())
            
            if success {
                let message = self?.profileViewModel.tosModel?.message ?? (getLanguage["successfully send invoice format"] ?? "Invoice sent successfully")
                self?.showAlert(title: getLanguage["Message"] ?? "Message", message: message)
            }
        } onFailure: { [weak self] error in
            Utility.shared.stopAnimation(viewController: self ?? UIViewController())
            self?.showAlert(title: getLanguage["alert"] ?? "Alert", message: error)
        }
    }
    
    // MARK: - Helper Methods
    func checkIfHasData() {
        // Filter out "Live" status subscriptions
        let visibleSubscriptions = subscriptionArray.filter { subscription in
            let status = subscription.status ?? ""
            return status.lowercased() != "live"
        }
        
        if visibleSubscriptions.isEmpty {
            emptyStateView.isHidden = false
        } else {
            emptyStateView.isHidden = true
        }
    }
    
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "OK", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
    
    // MARK: - Actions
    @objc func refreshTable() {
        subscriptionArray.removeAll()
        tableView.reloadData()
        loadSubscriptionData()
    }
    
    @objc func barButtonAction(_ notification: Notification) {
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            if isLeft == 0 {
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
}

// MARK: - UITableViewDelegate, UITableViewDataSource
extension SubscriptionHistoryViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return subscriptionArray.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        // Hide "Live" status subscriptions
        if indexPath.row < subscriptionArray.count {
            let subscription = subscriptionArray[indexPath.row]
            if subscription.status?.lowercased() == "live" {
                return 0
            }
        }
        return 320
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SubscriptionHistoryCell", for: indexPath) as! SubscriptionHistoryCell
        
        if indexPath.row < subscriptionArray.count {
            let subscription = subscriptionArray[indexPath.row]
            cell.configure(with: subscription)
            cell.sendInvoiceAction = { [weak self] in
                self?.sendInvoice(at: indexPath.row)
            }
        }
        
        cell.selectionStyle = .none
        return cell
    }
}

// MARK: - Custom Cell
class SubscriptionHistoryCell: UITableViewCell {
    
    // MARK: - Properties
    var containerView: UIView!
    var subscriptionPlanTitleLabel: UILabel!
    var subscriptionPlanValueLabel: UILabel!
    var transactionTitleLabel: UILabel!
    var transactionValueLabel: UILabel!
    var availablePostTitleLabel: UILabel!
    var availablePostValueLabel: UILabel!
    var statusTitleLabel: UILabel!
    var statusValueLabel: UILabel!
    var sendInvoiceButton: UIButton!
    
    var sendInvoiceAction: (() -> Void)?
    
    // MARK: - Initialization
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    func setupViews() {
        contentView.backgroundColor = .clear
        backgroundColor = .clear
        
        let screenWidth = UIScreen.main.bounds.width
        
        // Container View
        containerView = UIView()
        containerView.backgroundColor = .white
        containerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(containerView)
        
        // Subscription Plan Title
        subscriptionPlanTitleLabel = UILabel()
        subscriptionPlanTitleLabel.font = UIFont(name: APP_FONT_REGULAR, size: 14)
        subscriptionPlanTitleLabel.textColor = UIColor(named: "SecondaryTextColor")
        subscriptionPlanTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(subscriptionPlanTitleLabel)
        
        // Subscription Plan Value
        subscriptionPlanValueLabel = UILabel()
        subscriptionPlanValueLabel.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        subscriptionPlanValueLabel.textColor = UIColor(named: "JoysaleColor")
        subscriptionPlanValueLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(subscriptionPlanValueLabel)
        
        // Transaction Title
        transactionTitleLabel = UILabel()
        transactionTitleLabel.font = UIFont(name: APP_FONT_REGULAR, size: 14)
        transactionTitleLabel.textColor = UIColor(named: "SecondaryTextColor")
        transactionTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(transactionTitleLabel)
        
        // Transaction Value
        transactionValueLabel = UILabel()
        transactionValueLabel.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        transactionValueLabel.textColor = UIColor(named: "AppTextColor")
        transactionValueLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(transactionValueLabel)
        
        // Available Post Title
        availablePostTitleLabel = UILabel()
        availablePostTitleLabel.font = UIFont(name: APP_FONT_REGULAR, size: 14)
        availablePostTitleLabel.textColor = UIColor(named: "SecondaryTextColor")
        availablePostTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(availablePostTitleLabel)
        
        // Available Post Value
        availablePostValueLabel = UILabel()
        availablePostValueLabel.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        availablePostValueLabel.textColor = UIColor(named: "AppTextColor")
        availablePostValueLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(availablePostValueLabel)
        
        // Status Title
        statusTitleLabel = UILabel()
        statusTitleLabel.font = UIFont(name: APP_FONT_REGULAR, size: 14)
        statusTitleLabel.textColor = UIColor(named: "SecondaryTextColor")
        statusTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(statusTitleLabel)
        
        // Status Value
        statusValueLabel = UILabel()
        statusValueLabel.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        statusValueLabel.textColor = UIColor(named: "JoysaleColor")
        statusValueLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(statusValueLabel)
        
        // Send Invoice Button
        sendInvoiceButton = UIButton(type: .system)
        sendInvoiceButton.setTitle(getLanguage["send invoice"] ?? "Send Invoice", for: .normal)
        sendInvoiceButton.backgroundColor = UIColor(named: "JoysaleColor")
        sendInvoiceButton.setTitleColor(.white, for: .normal)
        sendInvoiceButton.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 15)
        sendInvoiceButton.layer.cornerRadius = 5
        sendInvoiceButton.layer.masksToBounds = true
        sendInvoiceButton.translatesAutoresizingMaskIntoConstraints = false
        sendInvoiceButton.addTarget(self, action: #selector(invoiceButtonTapped), for: .touchUpInside)
        containerView.addSubview(sendInvoiceButton)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.heightAnchor.constraint(equalToConstant: 310),
            
            subscriptionPlanTitleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 20),
            subscriptionPlanTitleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            subscriptionPlanTitleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            subscriptionPlanTitleLabel.heightAnchor.constraint(equalToConstant: 30),
            
            subscriptionPlanValueLabel.topAnchor.constraint(equalTo: subscriptionPlanTitleLabel.bottomAnchor),
            subscriptionPlanValueLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            subscriptionPlanValueLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            subscriptionPlanValueLabel.heightAnchor.constraint(equalToConstant: 30),
            
            transactionTitleLabel.topAnchor.constraint(equalTo: subscriptionPlanValueLabel.bottomAnchor),
            transactionTitleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            transactionTitleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            transactionTitleLabel.heightAnchor.constraint(equalToConstant: 30),
            
            transactionValueLabel.topAnchor.constraint(equalTo: transactionTitleLabel.bottomAnchor),
            transactionValueLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            transactionValueLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            transactionValueLabel.heightAnchor.constraint(equalToConstant: 30),
            
            availablePostTitleLabel.topAnchor.constraint(equalTo: transactionValueLabel.bottomAnchor),
            availablePostTitleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            availablePostTitleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            availablePostTitleLabel.heightAnchor.constraint(equalToConstant: 30),
            
            availablePostValueLabel.topAnchor.constraint(equalTo: availablePostTitleLabel.bottomAnchor),
            availablePostValueLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            availablePostValueLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            availablePostValueLabel.heightAnchor.constraint(equalToConstant: 30),
            
            statusTitleLabel.topAnchor.constraint(equalTo: availablePostValueLabel.bottomAnchor),
            statusTitleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            statusTitleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            statusTitleLabel.heightAnchor.constraint(equalToConstant: 30),
            
            statusValueLabel.topAnchor.constraint(equalTo: statusTitleLabel.bottomAnchor),
            statusValueLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            statusValueLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            statusValueLabel.heightAnchor.constraint(equalToConstant: 30),
            
            sendInvoiceButton.topAnchor.constraint(equalTo: statusValueLabel.bottomAnchor, constant: 5),
            sendInvoiceButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            sendInvoiceButton.widthAnchor.constraint(equalToConstant: 105),
            sendInvoiceButton.heightAnchor.constraint(equalToConstant: 28)
        ])
    }
    
    // MARK: - Configuration
    func configure(with subscription: SubscribeResultModel) {
        subscriptionPlanTitleLabel.text = (getLanguage["Subscription plan"] ?? "SUBSCRIPTION PLAN").uppercased()
        subscriptionPlanValueLabel.text = subscription.subscriptionPlan ?? ""
        
        transactionTitleLabel.text = (getLanguage["Transaction_id"] ?? "TRANSACTION_ID").uppercased()
        transactionValueLabel.text = subscription.transactionId ?? ""
        
        availablePostTitleLabel.text = (getLanguage["Available post"] ?? "AVAILABLE POST").uppercased()
        availablePostValueLabel.text = "\(subscription.totalPost ?? 0)"
        
        statusTitleLabel.text = (getLanguage["Status"] ?? "STATUS").uppercased()
        statusValueLabel.text = subscription.status ?? ""
    }
    
    // MARK: - Actions
    @objc func invoiceButtonTapped() {
        sendInvoiceAction?()
    }
}
