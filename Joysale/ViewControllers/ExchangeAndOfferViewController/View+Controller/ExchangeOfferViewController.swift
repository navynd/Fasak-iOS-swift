//
//  ExchangeOfferViewController.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 23/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import GoogleMobileAds

class ExchangeOfferViewController: UIViewController {
    private var offerBannerView: GADBannerView?
    
    @IBOutlet weak var activityIndicatorView: UIActivityIndicatorView!
    @IBOutlet weak var stackViewBottomConst: NSLayoutConstraint!
    @IBOutlet weak var userImageView: UIImageView!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var priceTextField: UITextField!
    @IBOutlet weak var descTextView: UITextView!
    @IBOutlet weak var sendButton: UIButton!
    var itemDetails: ItemModel?
    var viewModel = ItemDetailsViewModel()
    
    // Track decimal point location for price validation
    private var dotLocation: Int = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        self.configUI()
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
          return .lightContent
    }
    func configUI() {
        self.userImageView.cornerViewRadius()
        self.userNameLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "")
//        self.priceTextField.config(color: UIColor(named: "AppTextColor"), align: .left, placeHolder: "type_your_offer", font: UIFont(name: APP_FONT_REGULAR, size: 15))
        self.priceTextField.config(color: UIColor(named: "AppTextColor"), align: .left, placeHolder: "type_your_offer", font: UIFont(name: APP_FONT_REGULAR, size: 15), placeHolder_color: "Placeholdercolor")
        self.descTextView.config(color: UIColor(named: "Placeholdercolor") ?? .white, font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "type_your_message")
        self.sendButton.cornerViewMiniumRadius()
        
        // Set delegates explicitly
        self.priceTextField.delegate = self
        self.descTextView.delegate = self
        self.priceTextField.keyboardType = .numberPad
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(sender:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(sender:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        self.userImageView.sd_setImage(with: URL(string: (itemDetails?.sellerImg ?? "")), placeholderImage: #imageLiteral(resourceName: "applogo") , completed: nil)
        self.userImageView.setViewBorder(color: (UIColor(named: "whitecolor") ?? .white))
        self.userNameLabel.text = (itemDetails?.sellerName ?? "")
        self.descTextView.textContainerInset = UIEdgeInsets.zero
        self.descTextView.textContainer.lineFragmentPadding = 0
        self.view.isUserInteractionEnabled = true
//        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.dismissViewAct)))
        self.loadOfferBannerAd()
    }
    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func loadOfferBannerAd() {
        let admin = ADMIN_VIEW_MODEL.adminModel?.result
        let enabled = ((admin?.adsenseEnable ?? 0) == 1 || (admin?.googleAds ?? "").lowercased() == "enable") && !BANNNER_ID.isEmpty
        guard enabled, let contentStack = self.sendButton.superview?.superview?.superview as? UIStackView else { return }

        let bannerContainer = UIView()
        bannerContainer.backgroundColor = .white
        bannerContainer.layer.borderColor = UIColor.lightGray.cgColor
        bannerContainer.layer.borderWidth = 1
        bannerContainer.layer.cornerRadius = 4
        bannerContainer.clipsToBounds = true
        bannerContainer.translatesAutoresizingMaskIntoConstraints = false
        bannerContainer.heightAnchor.constraint(equalToConstant: 52).isActive = true

        let banner = GADBannerView(adSize: GADAdSizeBanner)
        banner.adUnitID = BANNNER_ID
        banner.rootViewController = self
        banner.translatesAutoresizingMaskIntoConstraints = false
        bannerContainer.addSubview(banner)
        NSLayoutConstraint.activate([
            banner.centerXAnchor.constraint(equalTo: bannerContainer.centerXAnchor),
            banner.centerYAnchor.constraint(equalTo: bannerContainer.centerYAnchor)
        ])
        contentStack.addArrangedSubview(bannerContainer)
        banner.load(GADRequest())
        self.offerBannerView = banner
    }
    @objc func dismissViewAct() {
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func endViewButtonAct(_ sender: UIButton) {
        self.dismiss(animated: true, completion: nil)
    }
    @objc func keyboardWillShow(sender: NSNotification) {
        let info = sender.userInfo!
        let keyboardFrame: CGRect = (info[UIResponder.keyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        var newHeight = keyboardFrame.height
        if #available(iOS 11.0, *) {
            newHeight = keyboardFrame.height - view.safeAreaInsets.bottom
        } else {
            newHeight = keyboardFrame.height
        }
        self.stackViewBottomConst.constant = newHeight
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
        print(self.stackViewBottomConst.constant)
        self.viewDidLayoutSubviews()
    }
    @objc func keyboardWillHide(sender: NSNotification) {
        self.stackViewBottomConst.constant = 0
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
    }
    @IBAction func sendButtonAct(_ sender: UIButton) {
        let alert = UIAlertController(title: getLanguage["alert"] ?? "", message: "Should not be Empty, Please Enter some text", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
        self.descTextView.endEditing(true)
        
        // Remove commas from price for validation (matching Objective-C)
        let cleanPrice = priceTextField.text?.replacingOccurrences(of: ",", with: "") ?? ""
        
        if priceTextField.text == "" {
            alert.message = getLanguage["price should not be empty"] ?? ""
            self.present(alert, animated: true, completion: nil)
        }
        else if (Float(cleanPrice) ?? 0) == 0 {
            alert.message = getLanguage["entervalidprice"] ?? ""
            self.present(alert, animated: true, completion: nil)
        }
        else if (Float(cleanPrice) ?? 0) > (Float(self.itemDetails?.price ?? "0") ?? 0) {
            alert.message = getLanguage["Offer price should less than product price"] ?? ""
            self.present(alert, animated: true, completion: nil)
        }
        else if (Float(cleanPrice) ?? 0) == (Float(self.itemDetails?.price ?? "0") ?? 0){
            alert.message = getLanguage["offer price should not same"] ?? ""
            self.present(alert, animated: true, completion: nil)
        }
        else if self.descTextView.tag == 0 || self.descTextView.text == "" {
            alert.message = getLanguage["Should not be Empty, Please Enter some text"] ?? ""
            self.present(alert, animated: true, completion: nil)
        }
            
        else {
            self.getChatIdValue()
        }
    }
    func getChatIdValue() {
        self.view.endEditing(true)
        self.activityIndicatorView.startAnimating()
        self.sendButton.tintColor = UIColor(named: "lightWhite")
        self.view.isUserInteractionEnabled = false
        self.viewModel.getChatIdAct(sender_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), receiver_id: (self.itemDetails?.sellerId ?? ""), product_id: "\(self.itemDetails?.id ?? 0)", onSuccess: { (success) in
            if success {
                self.sendChatAfterID(self.viewModel.itemChatModel?.chatId ?? "")
            }
            else {
                self.view.isUserInteractionEnabled = true
                self.activityIndicatorView.stopAnimating()
                self.sendButton.tintColor = UIColor(named: "whitecolor")
            }
        }) { (failure) in
            self.view.isUserInteractionEnabled = true
            self.activityIndicatorView.stopAnimating()
            self.sendButton.tintColor = UIColor(named: "whitecolor")
        }
    }
    func sendChatAfterID(_ chatID: String) {
        // Remove commas from price before sending (matching Objective-C)
        let cleanPrice = self.priceTextField.text!.replacingOccurrences(of: ",", with: "")
        
        self.viewModel.sendofferRequest(sender_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), source_id: "\(self.itemDetails?.id ?? 0)", chat_id: chatID, message: self.descTextView.text!, offer_price: cleanPrice, onSuccess: { (success) in
            let alert = UIAlertController(title: getLanguage["alert"] ?? "", message: getLanguage["message_send_successfully"], preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ok", style: .default, handler: { (UIAlertAction) in
                self.dismiss(animated: true, completion: nil)
            }))
            self.sendButton.tintColor = UIColor(named: "whitecolor")
            self.view.isUserInteractionEnabled = true
            self.activityIndicatorView.stopAnimating()
            self.present(alert, animated: true, completion: nil )
        }) { (failure) in
            // Fixed: Should enable UI on failure, not disable it
            self.view.isUserInteractionEnabled = true
            self.activityIndicatorView.stopAnimating()
            self.sendButton.tintColor = UIColor(named: "whitecolor")
        }
    }
}
extension ExchangeOfferViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // Block emoji input
        if string.containsEmoji {
            return false
        }
        
        // Only validate price text field
        guard textField == priceTextField else {
            return true
        }
        
        // Define allowed characters (numbers and decimal point)
        let allowedCharacterSet = CharacterSet(charactersIn: "0123456789.")
        let characterSet = CharacterSet(charactersIn: string)
        
        // Allow backspace (empty string with range.length > 0)
        if range.length > 0 && string.isEmpty {
            // Reset dot location if deleting the decimal point
            if range.location == dotLocation {
                dotLocation = 0
            }
            return true
        }
        
        // Check if input contains only allowed characters
        guard allowedCharacterSet.isSuperset(of: characterSet) else {
            return false
        }
        
        // Handle decimal point
        if string == "." {
            // Don't allow decimal at the start
            if range.location == 0 {
                return false
            }
            // Only allow one decimal point
            if dotLocation == 0 {
                dotLocation = range.location
                return true
            } else {
                return false
            }
        }
        
        // Limit to 2 decimal places after decimal point
        if dotLocation > 0 && range.location > dotLocation + 2 {
            return false
        }
        
        // Hardcoded limits matching Objective-C implementation
        // Maximum total length: 15 characters
        // Maximum before decimal: 10 digits
        if range.location >= 15 {
            if dotLocation >= 10 || string.isEmpty {
                return true
            } else if range.location > dotLocation + 2 {
                return false
            }
        }
        
        return true
    }
}
extension ExchangeOfferViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        self.textViewAct(textView)
    }
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == "" {
            textView.tag = 0
        }
        self.textViewAct(textView)
    }
    func textViewAct(_ textView: UITextView) {
        if textView.tag == 0 {
            textView.text = ""
            textView.textColor = UIColor(named: "AppTextColor") ?? .white
            textView.tag = 1
        }
        else {
            if textView.text == "" && textView.tag == 1{
                textView.text = getLanguage["type_your_message"] ?? ""
                textView.tag = 0
                textView.textColor = UIColor(named: "Placeholdercolor") ?? .white
            }
            else {
                textView.textColor = UIColor(named: "AppTextColor")
            }
        }
    }
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if text.containsEmoji {
            return false
        }
        let newText = (textView.text as NSString).replacingCharacters(in: range, with: text)
        let numberOfChars = newText.count
        if text == "\n" {
            textView.endEditing(true)
            return false
        }
         else if numberOfChars > 500 {
            textView.endEditing(true)
            let alert = UIAlertController(title: getLanguage[""] ?? "", message: getLanguage["Maximum 500 Character only allowed"] ?? "", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: getLanguage["ok"], style: .cancel, handler: { (UIAlertAction) in
            }))
            self.present(alert, animated: true, completion: nil)
        }
        return numberOfChars <= 500
    }
}
    