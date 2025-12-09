//
//  ReportPageViewController.swift
//  Joysale
//
//  Created by Naveeen on 04/12/24.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

import UIKit

class ReportPageViewController: UIViewController {
    
    // MARK: - Properties
    private var mainView: UIView!
    private var listTableView: UITableView!
    private var otherCommentLabel: UILabel!
    private var commentTextView: UITextView!
    private var bottomView: UIView!
    private var submitButton: UIButton!
    private var cancelButton: UIButton!
    
    private var listArray: [String] = []
    private var selectedReason: String = ""
    private var isDeselect: Bool = true
    
    var itemDetails: ItemModel?
    var pageFrom: String = "item"
    
    private let viewModel = ReportPageViewModel()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupNavigationBar()
        allocData()
        configBottomButtons()
        setupKeyboardToolbar()
        registerKeyboardNotifications()
        
        // Hide tab bar
        self.tabBarController?.tabBar.isHidden = true
        self.view.backgroundColor = .white
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        bottomView.isHidden = true
        bottomView.removeFromSuperview()
        
        // Remove keyboard observers
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    // MARK: - Setup UI
    private func setupUI() {
       
        // Main View
        mainView = UIView()
        mainView.backgroundColor = UIColor(named: "BackGroundColor")
        mainView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainView)
        
        // TableView
        listTableView = UITableView()
        listTableView.delegate = self
        listTableView.dataSource = self
        listTableView.separatorStyle = .none
        listTableView.backgroundColor = UIColor(named: "BackGroundColor")
        listTableView.translatesAutoresizingMaskIntoConstraints = false
        mainView.addSubview(listTableView)
        
        // Other Comment Label
        otherCommentLabel = UILabel()
        otherCommentLabel.text = getLanguage["other_report"] ?? "Other (Please specify)"
        otherCommentLabel.textColor = UIColor(named: "headercolor")
        otherCommentLabel.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        otherCommentLabel.translatesAutoresizingMaskIntoConstraints = false
        otherCommentLabel.isHidden = true
        mainView.addSubview(otherCommentLabel)
        
        // Comment TextView
        commentTextView = UITextView()
        commentTextView.backgroundColor = UIColor(named: "whitecolor")
        commentTextView.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        commentTextView.textColor = .lightGray
        commentTextView.text = getLanguage["addcomment"] ?? "Post comment"
        commentTextView.layer.cornerRadius = 5
        commentTextView.clipsToBounds = true
        commentTextView.delegate = self
        commentTextView.translatesAutoresizingMaskIntoConstraints = false
        commentTextView.isHidden = true
        mainView.addSubview(commentTextView)
        
        // Constraints
        NSLayoutConstraint.activate([
            mainView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            mainView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mainView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mainView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            listTableView.topAnchor.constraint(equalTo: mainView.topAnchor),
            listTableView.leadingAnchor.constraint(equalTo: mainView.leadingAnchor),
            listTableView.trailingAnchor.constraint(equalTo: mainView.trailingAnchor),
            listTableView.heightAnchor.constraint(equalToConstant: 350),
            
            otherCommentLabel.topAnchor.constraint(equalTo: listTableView.bottomAnchor),
            otherCommentLabel.leadingAnchor.constraint(equalTo: mainView.leadingAnchor, constant: 10),
            otherCommentLabel.trailingAnchor.constraint(equalTo: mainView.trailingAnchor, constant: -10),
            otherCommentLabel.heightAnchor.constraint(equalToConstant: 50),
            
            commentTextView.topAnchor.constraint(equalTo: otherCommentLabel.bottomAnchor, constant: 5),
            commentTextView.leadingAnchor.constraint(equalTo: mainView.leadingAnchor, constant: 10),
            commentTextView.trailingAnchor.constraint(equalTo: mainView.trailingAnchor, constant: -10),
            commentTextView.heightAnchor.constraint(equalToConstant: 100)
        ])
    }
    
    private func setupNavigationBar() {
        self.navigationController?.customNavigationBarView(title: getLanguage["ReporThisAd"] ?? "Report Ad", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 20), vc: self)
        self.navigationController?.customRightBarButtonView(title: "", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 17), imageName: "detail_back", isLeft: true, vc: self, transparantView: false)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 1 {
            }
            else {
                UserDefaults.standard.set("", forKey: "reportContent")
                UserDefaults.standard.set("", forKey: "reportReason")
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    private func allocData() {
        listArray = [
            "Fraud",
            "Asking for money in advance",
            "Asking ATM Pin or Scan QR Code",
            "Spam",
            "Product already sold",
            "Adult content",
            "Others"
        ]
        listTableView.reloadData()
    }
    
    private func configBottomButtons() {
        let windowHeight = UIScreen.main.bounds.height
        let windowWidth = UIScreen.main.bounds.width
        let isIPhoneX = UIDevice.current.hasNotch
        
        bottomView = UIView()
        bottomView.backgroundColor = UIColor(named: "whitecolor")
        
        if isIPhoneX {
            bottomView.frame = CGRect(x: 0, y: windowHeight - 70, width: windowWidth, height: 70)
        } else {
            bottomView.frame = CGRect(x: 0, y: windowHeight - 60, width: windowWidth, height: 60)
        }
        
        // Cancel Button
        cancelButton = UIButton(type: .custom)
        cancelButton.frame = CGRect(x: 5, y: 10, width: (windowWidth / 2) - 7.5, height: 40)
        cancelButton.setTitle(getLanguage["cancel"] ?? "Cancel", for: .normal)
        cancelButton.layer.borderWidth = 1
        cancelButton.layer.borderColor = UIColor(named: "AppThemeColor")?.cgColor
        cancelButton.layer.cornerRadius = 4
        cancelButton.layer.masksToBounds = true
        cancelButton.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        cancelButton.backgroundColor = UIColor(named: "whitecolor")
        cancelButton.setTitleColor(UIColor(named: "AppThemeColor"), for: .normal)
        cancelButton.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        bottomView.addSubview(cancelButton)
        
        // Submit Button
        submitButton = UIButton(type: .custom)
        submitButton.frame = CGRect(x: (windowWidth / 2) + 2.5, y: 10, width: (windowWidth / 2) - 7.5, height: 40)
        submitButton.setTitle(getLanguage["send"] ?? "Submit", for: .normal)
        submitButton.layer.borderWidth = 1
        submitButton.layer.borderColor = UIColor(named: "AppThemeColor")?.cgColor
        submitButton.layer.cornerRadius = 4
        submitButton.layer.masksToBounds = true
        submitButton.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        submitButton.backgroundColor = UIColor(named: "AppThemeColor")
        submitButton.setTitleColor(UIColor(named: "whitecolor"), for: .normal)
        submitButton.addTarget(self, action: #selector(submitButtonTapped), for: .touchUpInside)
        bottomView.addSubview(submitButton)
        
        navigationController?.view.addSubview(bottomView)
        navigationController?.view.bringSubviewToFront(bottomView)
    }
    
    // MARK: - Keyboard Toolbar Setup
    private func setupKeyboardToolbar() {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.barTintColor = UIColor(named: "whitecolor")
        toolbar.tintColor = UIColor(named: "AppThemeColor")
        
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: getLanguage["done"] ?? "Done", style: .done, target: self, action: #selector(doneButtonTapped))
        
        toolbar.items = [flexSpace, doneButton]
        commentTextView.inputAccessoryView = toolbar
    }
    
    @objc private func doneButtonTapped() {
        view.endEditing(true)
    }
    
    // MARK: - Keyboard Notifications
    private func registerKeyboardNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        guard let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else { return }
        
        let keyboardHeight = keyboardFrame.height
        
        // Animate the view up
        UIView.animate(withDuration: duration) {
            // Calculate offset: only move up enough to show the comment field above keyboard
            // Add padding of 20pt between TextView and keyboard for better UX
            let bottomButtonHeight: CGFloat = UIDevice.current.hasNotch ? 70 : 60
            let padding: CGFloat = 20
            
            // Only move the view up by the amount needed to show the comment section
            let commentFieldBottom = self.commentTextView.frame.maxY + self.otherCommentLabel.frame.height
            let visibleHeight = UIScreen.main.bounds.height - keyboardHeight - bottomButtonHeight
            
            if commentFieldBottom > visibleHeight {
                let offset = commentFieldBottom - visibleHeight + padding
                self.view.frame.origin.y = -offset
            }
        }
    }
    
    @objc private func keyboardWillHide(_ notification: Notification) {
        guard let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else { return }
        
        // Animate the view back to original position
        UIView.animate(withDuration: duration) {
            self.view.frame.origin.y = 0
        }
    }
    
    // MARK: - Actions
    
    @objc private func cancelButtonTapped() {
        UserDefaults.standard.set("", forKey: "reportContent")
        UserDefaults.standard.set("", forKey: "reportReason")
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func submitButtonTapped() {
        let reportContent = UserDefaults.standard.string(forKey: "reportContent") ?? ""
        
        // Validation
        if reportContent.isEmpty {
            showAlert(message: "Please choose one option")
            return
        }
        
        if reportContent == "Others" && (commentTextView.text == getLanguage["addcomment"] || commentTextView.text.isEmpty) {
            showAlert(message: "Please post your comment")
            return
        }
        
        // Check if already reported
        guard itemDetails?.report?.lowercased() != "yes" else {
            return
        }
        
        // Submit report
        Utility.shared.startAnimation(viewController: self)
        
        viewModel.reportItem(
            user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "",
            item_id: "\(itemDetails?.id ?? 0)",
            report_content: reportContent,
            onSuccess: { [weak self] success in
                guard let self = self else { return }
                Utility.shared.stopAnimation(viewController: self)
                
                if success {
                    // Update item details
                    self.itemDetails?.report = "yes"
                    
                    // Show success message
                    self.showAlert(message: getLanguage["reported_successfully"] ?? "Reported Successfully") {
                        UserDefaults.standard.set("", forKey: "reportContent")
                        UserDefaults.standard.set("", forKey: "reportReason")
                        self.navigationController?.popViewController(animated: true)
                    }
                }
            },
            onFailure: { [weak self] error in
                guard let self = self else { return }
                Utility.shared.stopAnimation(viewController: self)
                self.showAlert(message: error)
            }
        )
    }
    
    private func showAlert(message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: "", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "OK", style: .default, handler: { _ in
            completion?()
        }))
        present(alert, animated: true, completion: nil)
    }
}

// MARK: - UITableView DataSource & Delegate
extension ReportPageViewController: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listArray.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellIdentifier = "ReportCell"
        var cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier)
        
        if cell == nil {
            cell = UITableViewCell(style: .default, reuseIdentifier: cellIdentifier)
        }
        
        guard let cell = cell else { return UITableViewCell() }
        
        // Remove all subviews
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }
        cell.selectionStyle = .none
        cell.backgroundColor = .clear
        
        // Content view
        let contentView = UIView()
        contentView.backgroundColor = UIColor(named: "whitecolor")
        contentView.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 50)
        
        // Label
        let label = UILabel()
        label.frame = CGRect(x: 10, y: 0, width: UIScreen.main.bounds.width - 60, height: 50)
        label.text = listArray[indexPath.row]
        label.textColor = UIColor(named: "headercolor")
        label.font = UIFont(name: APP_FONT_REGULAR, size: 14)
        contentView.addSubview(label)
        
        // Separator
        let separator = UIView()
        separator.frame = CGRect(x: 10, y: 49, width: UIScreen.main.bounds.width, height: 1)
        separator.backgroundColor = UIColor(named: "lineviewColor")
        contentView.addSubview(separator)
        
        // Check icon
        let savedContent = UserDefaults.standard.string(forKey: "reportContent") ?? ""
        if isDeselect && listArray[indexPath.row] == savedContent {
            label.textColor = UIColor(named: "AppRedcolur")
            
            let checkIcon = UIImageView()
            checkIcon.frame = CGRect(x: UIScreen.main.bounds.width - 40, y: 15, width: 20, height: 20)
            checkIcon.image = UIImage(named: "checkicon")
            contentView.addSubview(checkIcon)
        }
        
        cell.contentView.addSubview(contentView)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedContent = listArray[indexPath.row]
        
        // Save selection
        UserDefaults.standard.set(selectedContent, forKey: "reportContent")
        
        // Show/hide comment field
        if selectedContent == "Others" {
            otherCommentLabel.isHidden = false
            commentTextView.isHidden = false
        } else {
            otherCommentLabel.isHidden = true
            commentTextView.isHidden = true
        }
        
        // Reload table
        isDeselect = true
        listTableView.reloadData()
    }
}

// MARK: - UITextView Delegate
extension ReportPageViewController: UITextViewDelegate {
    
    func textViewShouldBeginEditing(_ textView: UITextView) -> Bool {
        isDeselect = true
        listTableView.reloadData()
        
        if textView.text == getLanguage["addcomment"] {
            textView.text = ""
            textView.textColor = UIColor(named: "headercolor")
        }
        
        return true
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: text)
        
        // Limit to 120 characters
        return updatedText.count <= 120 || text.isEmpty
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = getLanguage["addcomment"] ?? "Post comment"
            textView.textColor = .lightGray
            UserDefaults.standard.set(textView.text, forKey: "reportReason")
        } else {
            UserDefaults.standard.set(textView.text, forKey: "reportContent")
        }
    }
}
