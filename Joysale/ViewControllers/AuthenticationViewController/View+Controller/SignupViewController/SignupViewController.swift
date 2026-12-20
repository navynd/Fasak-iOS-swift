//
//  SignupViewController.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 09/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import FirebaseAuth
import FirebaseAuthUI
import FirebasePhoneAuthUI
import PhoneNumberKit

class SignupViewController: UIViewController {

    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var mobileTextField: FloatingTF!
    @IBOutlet weak var mobileTitleLabel: UILabel!
    @IBOutlet weak var mobileStackView: UIStackView!
    @IBOutlet weak var stackViewBottomConst: NSLayoutConstraint!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var emailTitleLabel: UILabel!
    @IBOutlet weak var emailTextField: FloatingTF!
    @IBOutlet weak var userNameTitleLabel: UILabel!
    @IBOutlet weak var userNameTextfield: FloatingTF!
    @IBOutlet weak var fullNameTitleLabel: UILabel!
    @IBOutlet weak var fullNameTextField: FloatingTF!
    @IBOutlet weak var passwordTitleLabel: UILabel!
    @IBOutlet weak var passwordTextField: FloatingTF!
    @IBOutlet weak var confirmPasswordTitleLabel: UILabel!
    @IBOutlet weak var confirmPasswordTextField: FloatingTF!
    @IBOutlet weak var signupButton: UIButton!
    @IBOutlet weak var loginButton: UIButton!
    @IBOutlet var errorCollectionLabel: [UILabel]!
    var viewModel = AuthenticationViewModel()
    let delegate = UIApplication.shared.delegate as! AppDelegate
    let authUI = FUIAuth.defaultAuthUI()
    var mobileNo = ""

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        self.configUI()
        // Do any additional setup after loading the view.
    }
    func configUI() {
        self.setStatusBarBackgroundColor(color: UIColor(named: "AppThemeColor") ?? .black)
        self.navigationController?.isNavigationBarHidden = true

        self.titleLabel.config(color: UIColor(named: "appblackcolor"), font: UIFont(name: APP_FONT_BOLD, size: 30.0), align: .center, text: "register")
        self.descLabel.config(color: UIColor(named: "appblackcolor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, text: "startmaking")
        self.emailTextField.config(color: UIColor(named: "AppTextColor"), align: .left, placeHolder: "", font: UIFont(name: APP_FONT_REGULAR, size: 14))
        self.emailTitleLabel.config(color: UIColor(named: "SignSignupTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "email")
        self.passwordTextField.config(color: UIColor(named: "AppTextColor"), align: .left, placeHolder: "", font: UIFont(name: APP_FONT_REGULAR, size: 14))
        self.passwordTitleLabel.config(color: UIColor(named: "SignSignupTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "password")
        self.confirmPasswordTextField.config(color: UIColor(named: "AppTextColor"), align: .left, placeHolder: "", font: UIFont(name: APP_FONT_REGULAR, size: 14))
        self.confirmPasswordTitleLabel.config(color: UIColor(named: "SignSignupTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "confirmpassword")
        self.userNameTextfield.config(color: UIColor(named: "AppTextColor"), align: .left, placeHolder: "", font: UIFont(name: APP_FONT_REGULAR, size: 14))
        self.userNameTitleLabel.config(color: UIColor(named: "SignSignupTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "username")
        self.fullNameTextField.config(color: UIColor(named: "AppTextColor"), align: .left, placeHolder: "", font: UIFont(name: APP_FONT_REGULAR, size: 14))
        self.fullNameTitleLabel.config(color: UIColor(named: "SignSignupTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "fullname")
        self.mobileTextField.config(color: UIColor(named: "AppTextColor"), align: .left, placeHolder: "", font: UIFont(name: APP_FONT_REGULAR, size: 14))
        self.mobileTitleLabel.config(color: UIColor(named: "SignSignupTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "mobile")

        self.signupButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, title: "register")
        self.loginButton.config(color: UIColor(named: "AppThemeColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, title: "already_member_login")
        self.signupButton.cornerMiniumRadius()
        self.loginButton.cornerMiniumRadius()
        self.loginButton.setBorder(color: UIColor(named: "AppThemeColor"))
        self.loginButton.backgroundColor = UIColor(named: "clearcolor")
        self.signupButton.backgroundColor = UIColor(named: "AppThemeColor")
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(sender:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(sender:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        for errorLabel in errorCollectionLabel {
            errorLabel.config(color: UIColor(named: "AppThemeColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "")
            errorLabel.isHidden = true
        }
        
        self.mobileTextField.keyboardType = .phonePad
        self.backButton.setImage(#imageLiteral(resourceName: "detail_back").imageFlippedForRightToLeftLayoutDirection(), for: .normal)
        // Firebase Mobile_No Authentication
        let navigationBarAppearace = UINavigationBar.appearance()
        navigationBarAppearace.barTintColor = UIColor(named: "AppThemeColor")
        navigationBarAppearace.isTranslucent = false
        
        // MARK: Mobile Login with OTP
        self.mobileStackView.isHidden = false
    
        let providers: [FUIAuthProvider] = [
            FUIPhoneAuth(authUI:FUIAuth.defaultAuthUI()!),
        ]
        self.authUI?.providers = providers
        self.authUI?.delegate = self
    
         
    }
    override func viewWillAppear(_ animated: Bool) {
        navigationController?.setNavigationBarHidden(true, animated: animated)
     }
    override func viewWillDisappear(_ animated: Bool) {
    }
    @objc func keyboardWillShow(sender: NSNotification) {
        let info = sender.userInfo!
        let keyboardFrame: CGRect = (info[UIResponder.keyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        self.stackViewBottomConst.constant = 20 + keyboardFrame.height
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
        print(self.stackViewBottomConst.constant)
        self.viewDidLayoutSubviews()
    }
    @objc func keyboardWillHide(sender: NSNotification) {
        self.stackViewBottomConst.constant = 20
        print(self.stackViewBottomConst.constant)
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
    }
    
    @IBAction func backButtonAct(_ sender: UIButton) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func authenticationButtonAct(_ sender: UIButton) {
        if sender == loginButton {
            let vc = LoginViewController()
            vc.modalPresentationStyle = .fullScreen
            self.present(vc, animated: true, completion: nil)
        }
        else {
            if self.updateErrorData(self.emailTextField) && self.updateErrorData(self.userNameTextfield) && self.updateErrorData(self.fullNameTextField) && self.updateErrorData(self.passwordTextField) && self.updateErrorData(self.confirmPasswordTextField) && self.updateErrorData(self.mobileTextField){ //  && self.updateErrorData(self.mobileTextField)
                //
                /*
                var set = CharacterSet()
                set.insert(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLKMNOPQRSTUVWXYZ0123456789")
                let encodedPassword = self.passwordTextField.text?.addingPercentEncoding(withAllowedCharacters: set) ?? ""
                */
                var location_val = false
                if (self.delegate.currentLocation?.country ?? "") != "" {
                    location_val = true
                }
                Utility.shared.startAnimation(viewController: self)
                let location = "\(self.delegate.currentLocation?.locality ?? ""), \(self.delegate.currentLocation?.subAdministrativeArea ?? ""), \(self.delegate.currentLocation?.country ?? "")"
                self.viewModel.signUp(email: self.emailTextField.text!, user_name: self.userNameTextfield.text!, full_name: self.fullNameTextField.text!, password: self.passwordTextField.text!, country_name: (self.delegate.currentLocation?.country ?? "") , state_name: (self.delegate.currentLocation?.subAdministrativeArea ?? ""), city_name: (self.delegate.currentLocation?.locality ?? ""), is_location: location_val, phone: self.mobileNo, location: location, onSuccess: { (success) in
                    Utility.shared.stopAnimation(viewController: self)
                    let alert = UIAlertController(title: "", message: getLanguage[self.viewModel.signupModel?.message ?? ""] ?? (self.viewModel.signupModel?.message.capitalized ?? ""), preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: { (UIAlertAction) in
                        self.configUI()
                        if success {
                            DispatchQueue.main.async {
                                let pageObj = LoginViewController()
                                pageObj.isFromSignup = true
                                pageObj.modalPresentationStyle = .fullScreen
                                self.present(pageObj, animated: true, completion: nil)
                            }
                        }
                        else {
                            if (self.viewModel.signupModel?.message ?? "") == "Email already exists" {
                                self.emailTextField.becomeFirstResponder()
                                self.emailTextField.text = ""
                            }
                            else if (self.viewModel.signupModel?.message ?? "") == "Username already exists" {
                                self.userNameTextfield.becomeFirstResponder()
                                self.userNameTextfield.text = ""
                            }
                        }
                    }))
                    self.present(alert, animated: true, completion: nil)
                    
                }) { (failure) in
                    Utility.shared.stopAnimation(viewController: self)
                }
            }
        }
    }
}
extension SignupViewController: UITextFieldDelegate {
    func updateErrorData(_ sender: UITextField) -> Bool {
        var isValid = true
        var errorMessage = ""
        
        if sender == emailTextField {
            if sender.text == "" || !sender.isValidEmail() {
                isValid = false
                errorMessage = getLanguage["Please enter valid Email address"] ?? ""
            }
        }
        else if sender == userNameTextfield {
            if sender.text == "" {
                isValid = false
                errorMessage = getLanguage["Please enter the Username"] ?? ""
            }
            else if (sender.text?.count ?? 0) < 3 {
                isValid = false
                errorMessage = getLanguage["Last name allows atleast 3 to 30 charcters"] ?? ""
            }
        }
        else if sender == fullNameTextField {
            if sender.text == "" {
                isValid = false
                errorMessage = getLanguage["fullnamealert"] ?? ""
            }
            else if (sender.text?.count ?? 0) < 3 {
                isValid = false
                errorMessage = getLanguage["Last name allows atleast 3 to 30 charcters"] ?? ""
            }
        }

        else if sender == mobileTextField{
            if sender.text == "" {
                isValid = false
                errorMessage = getLanguage["mobile_no_error"] ?? ""
            }
        }
         
        else if sender == passwordTextField  {
            if sender.text == "" {
                isValid = false
                errorMessage = getLanguage["Please enter the password"] ?? ""
                self.passwordTextField.setErrorAlertActive = true
            }
            else if (sender.text?.count ?? 0) < 6 {
                isValid = false
                errorMessage = getLanguage["Password should be in minimum six characters"] ?? ""
                self.passwordTextField.setErrorAlertActive = true
            }
        }
        else if sender == confirmPasswordTextField {
            if sender.text != passwordTextField.text {
                isValid = false
                errorMessage = getLanguage["Password and confirm password is not matching"] ?? ""
                self.passwordTextField.setErrorAlertActive = true

            }
        }
        if let errorLabel = errorCollectionLabel.filter({$0.tag == sender.tag}).first {
            if isValid == false {
                errorLabel.isHidden = false
                errorLabel.text = errorMessage
            }
            else {
                errorLabel.isHidden = true
            }
        }
        return isValid
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if string.containsEmoji {
            return false
        }
        let  char = string.cString(using: String.Encoding.utf8)!
        let isBackSpace = strcmp(char, "\\b")

        if isBackSpace == -92 {
            return true
        }
        if textField == userNameTextfield {
            if string.containsEmoji || string.contains(" ") {
                return false
            }
            let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_.-"))
            return allowed.isSuperset(of: CharacterSet(charactersIn: string))
        }
        else if textField == fullNameTextField {
            if string.containsEmoji {
                return false
            }
            let allowedCharacters = CharacterSet.letters.union(CharacterSet(charactersIn: " ."))
            return allowedCharacters.isSuperset(of: CharacterSet(charactersIn: string))
        }
        else if textField == mobileTextField {
            let allowedCharacters = CharacterSet(charactersIn:".0123456789")//Here change this characters based on your requirement
            let characterSet = CharacterSet(charactersIn: string)
            if allowedCharacters.isSuperset(of: characterSet) {
                return true
            }
        }
        return true
    }
    func textFieldDidBeginEditing(_ textField: UITextField) {

        if textField == mobileTextField {
            textField.resignFirstResponder()
            PhoneVerificationViewController.present(from: self, firebaseFallback: {
                UINavigationBar.appearance().tintColor = UIColor(named: "whitecolor")
                if let phoneProvider = FUIAuth.defaultAuthUI()?.providers.first as? FUIPhoneAuth {
                    phoneProvider.signIn(withPresenting: self, phoneNumber: nil)
                }
            }) { [weak self] fullE164, strippedPhone in
                self?.applyVerifiedPhone(fullE164: fullE164, strippedPhone: strippedPhone)
            }
        }
        
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if updateErrorData(textField) {
            if textField == emailTextField {
                userNameTextfield.becomeFirstResponder()
            }
            else if textField == userNameTextfield {
                fullNameTextField.becomeFirstResponder()
            }
            else if textField == fullNameTextField {
                passwordTextField.becomeFirstResponder()
            }
            else if textField == passwordTextField {
                confirmPasswordTextField.becomeFirstResponder()
            }
            else {
                textField.resignFirstResponder()
            }
        }
        else {
            return false
        }
        return true
    }
}

extension SignupViewController: FUIAuthDelegate {
    fileprivate func applyVerifiedPhone(fullE164: String, strippedPhone: String) {
        self.mobileTextField.text = fullE164
        self.mobileNo = strippedPhone
    }

    func authUI(_ authUI: FUIAuth, didSignInWith authDataResult: AuthDataResult?, error: Error?) {
        print(error?.localizedDescription ?? "")
        if error == nil {
            print(authDataResult?.user.phoneNumber ?? "")
            let phoneNumberKit = PhoneNumberKit()
            do {
                let phoneNumbers = try phoneNumberKit.parse(authDataResult?.user.phoneNumber ?? "")
                self.applyVerifiedPhone(
                    fullE164: "+\(phoneNumbers.countryCode)\(phoneNumbers.nationalNumber)",
                    strippedPhone: "\(phoneNumbers.countryCode)\(phoneNumbers.nationalNumber)"
                )
            }
            catch {
                print("Generic parser error")
            }
        }
    }
    
    func authUI(_ authUI: FUIAuth, didFinish operation: FUIAccountSettingsOperationType, error: Error?) {
        print(error?.localizedDescription ?? "")
    }
    
}

/// Shared native Phone/OTP verification controller supporting VerifyKit-parity mode
/// (`.oneTimeCode` SMS QuickType auto-fill, `verifykit_manual_block` enforcement,
/// and clean phone-number reset on Back / Change Number) and Firebase Phone Auth.
final class PhoneVerificationViewController: UIViewController, UITextFieldDelegate {

    var onVerified: ((_ fullE164: String, _ countryAndNational: String) -> Void)?
    var onCancel: (() -> Void)?

    private var verificationID: String?
    private var lastVerifiedNumber: String = ""
    private var resendSecondsRemaining: Int = 0
    private var resendTimer: Timer?

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let phoneStepStack = UIStackView()
    private let countryCodeField = UITextField()
    private let phoneNumberField = UITextField()
    private let sendOtpButton = UIButton(type: .system)

    private let otpStepStack = UIStackView()
    private let targetPhoneLabel = UILabel()
    private let changeNumberButton = UIButton(type: .system)
    private let otpTextField = UITextField()
    private let otpHintLabel = UILabel()
    private let verifyOtpButton = UIButton(type: .system)
    private let resendOtpButton = UIButton(type: .system)
    private let statusLabel = UILabel()
    private let spinner = UIActivityIndicatorView(style: .medium)

    static func present(from presenter: UIViewController, firebaseFallback: () -> Void, onVerified: @escaping (_ fullE164: String, _ countryAndNational: String) -> Void) {
        let mode = (ADMIN_VIEW_MODEL.adminModel?.result.phoneloginoption ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if mode == "firebaselogin" {
            firebaseFallback()
            return
        }
        let vc = PhoneVerificationViewController()
        vc.onVerified = onVerified
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .fullScreen
        presenter.present(nav, animated: true)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        resetToPhoneEntry(clearNumber: false)
    }

    deinit {
        resendTimer?.invalidate()
    }

    private func setupUI() {
        view.backgroundColor = UIColor(named: "whitecolor") ?? .systemBackground
        title = getLanguage["verify_mobile_number"] ?? "Verify Mobile Number"

        let backTitle = getLanguage["back"] ?? "Back"
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: backTitle, style: .plain, target: self, action: #selector(handleBack))

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        let container = UIStackView()
        container.axis = .vertical
        container.spacing = 16
        container.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(container)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            container.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 28),
            container.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 24),
            container.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -24),
            container.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -24),
            container.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -48)
        ])

        titleLabel.text = getLanguage["mobile_verification"] ?? "Mobile Verification"
        titleLabel.font = UIFont(name: APP_FONT_BOLD, size: 24) ?? .boldSystemFont(ofSize: 24)
        titleLabel.textColor = UIColor(named: "appblackcolor") ?? .label
        container.addArrangedSubview(titleLabel)

        subtitleLabel.text = "Enter your mobile number to receive a 6-digit SMS verification code."
        subtitleLabel.font = UIFont(name: APP_FONT_REGULAR, size: 14) ?? .systemFont(ofSize: 14)
        subtitleLabel.textColor = UIColor(named: "SignSignupTextColor") ?? .secondaryLabel
        subtitleLabel.numberOfLines = 0
        container.addArrangedSubview(subtitleLabel)

        // Step 1: Phone entry
        phoneStepStack.axis = .vertical
        phoneStepStack.spacing = 14

        let phoneRow = UIStackView()
        phoneRow.axis = .horizontal
        phoneRow.spacing = 10

        countryCodeField.text = defaultCountryDialCode()
        countryCodeField.keyboardType = .phonePad
        countryCodeField.textAlignment = .center
        countryCodeField.borderStyle = .roundedRect
        countryCodeField.font = UIFont(name: APP_FONT_REGULAR, size: 16) ?? .systemFont(ofSize: 16)
        countryCodeField.widthAnchor.constraint(equalToConstant: 78).isActive = true
        countryCodeField.heightAnchor.constraint(equalToConstant: 48).isActive = true

        phoneNumberField.placeholder = getLanguage["mobile"] ?? "Mobile Number"
        phoneNumberField.keyboardType = .numberPad
        phoneNumberField.textContentType = .telephoneNumber
        phoneNumberField.borderStyle = .roundedRect
        phoneNumberField.font = UIFont(name: APP_FONT_REGULAR, size: 16) ?? .systemFont(ofSize: 16)
        phoneNumberField.heightAnchor.constraint(equalToConstant: 48).isActive = true

        phoneRow.addArrangedSubview(countryCodeField)
        phoneRow.addArrangedSubview(phoneNumberField)
        phoneStepStack.addArrangedSubview(phoneRow)

        stylePrimaryButton(sendOtpButton, title: getLanguage["send_otp"] ?? "Send OTP")
        sendOtpButton.addTarget(self, action: #selector(sendOtpTapped), for: .touchUpInside)
        phoneStepStack.addArrangedSubview(sendOtpButton)
        container.addArrangedSubview(phoneStepStack)

        // Step 2: OTP entry (.oneTimeCode)
        otpStepStack.axis = .vertical
        otpStepStack.spacing = 14

        let targetRow = UIStackView()
        targetRow.axis = .horizontal
        targetRow.spacing = 8
        targetPhoneLabel.font = UIFont(name: APP_FONT_REGULAR, size: 14) ?? .systemFont(ofSize: 14)
        targetPhoneLabel.textColor = UIColor(named: "AppTextColor") ?? .label
        targetPhoneLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

        changeNumberButton.setTitle("Change Number", for: .normal)
        changeNumberButton.setTitleColor(UIColor(named: "AppThemeColor") ?? .systemBlue, for: .normal)
        changeNumberButton.titleLabel?.font = UIFont(name: APP_FONT_BOLD, size: 14) ?? .boldSystemFont(ofSize: 14)
        changeNumberButton.addTarget(self, action: #selector(changeNumberTapped), for: .touchUpInside)

        targetRow.addArrangedSubview(targetPhoneLabel)
        targetRow.addArrangedSubview(changeNumberButton)
        otpStepStack.addArrangedSubview(targetRow)

        otpTextField.placeholder = "6-digit OTP"
        otpTextField.keyboardType = .numberPad
        otpTextField.textContentType = .oneTimeCode
        otpTextField.textAlignment = .center
        otpTextField.borderStyle = .roundedRect
        otpTextField.font = UIFont.monospacedDigitSystemFont(ofSize: 22, weight: .semibold)
        otpTextField.heightAnchor.constraint(equalToConstant: 52).isActive = true
        otpTextField.delegate = self
        otpStepStack.addArrangedSubview(otpTextField)

        let manualBlocked = ADMIN_VIEW_MODEL.adminModel?.result.verifykitBlockManualOtp ?? false
        otpHintLabel.font = UIFont(name: APP_FONT_REGULAR, size: 12) ?? .systemFont(ofSize: 12)
        otpHintLabel.textColor = UIColor(named: "SignSignupTextColor") ?? .secondaryLabel
        otpHintLabel.numberOfLines = 0
        otpHintLabel.text = manualBlocked
            ? "SMS Auto-Fill required: tap the 6-digit code above your keyboard when the SMS arrives."
            : "Enter the 6-digit OTP or tap the SMS Auto-Fill suggestion above your keyboard."
        otpStepStack.addArrangedSubview(otpHintLabel)

        stylePrimaryButton(verifyOtpButton, title: getLanguage["verify"] ?? "Verify OTP")
        verifyOtpButton.addTarget(self, action: #selector(verifyOtpTapped), for: .touchUpInside)
        otpStepStack.addArrangedSubview(verifyOtpButton)

        resendOtpButton.setTitle("Resend OTP", for: .normal)
        resendOtpButton.setTitleColor(UIColor(named: "AppThemeColor") ?? .systemBlue, for: .normal)
        resendOtpButton.addTarget(self, action: #selector(resendOtpTapped), for: .touchUpInside)
        otpStepStack.addArrangedSubview(resendOtpButton)
        container.addArrangedSubview(otpStepStack)

        statusLabel.font = UIFont(name: APP_FONT_REGULAR, size: 13) ?? .systemFont(ofSize: 13)
        statusLabel.textColor = .systemRed
        statusLabel.numberOfLines = 0
        statusLabel.isHidden = true
        container.addArrangedSubview(statusLabel)

        spinner.hidesWhenStopped = true
        container.addArrangedSubview(spinner)
    }

    private func defaultCountryDialCode() -> String {
        let fallback = (ADMIN_VIEW_MODEL.adminModel?.result.defaultPhonenumber ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if fallback.hasPrefix("+") {
            let digits = String(fallback.dropFirst().prefix(while: { $0.isNumber }))
            if digits.count >= 1 && digits.count <= 3 {
                return "+\(digits)"
            }
        }
        return "+91"
    }

    private func stylePrimaryButton(_ button: UIButton, title: String) {
        button.setTitle(title, for: .normal)
        button.backgroundColor = UIColor(named: "AppThemeColor") ?? .systemBlue
        button.setTitleColor(UIColor(named: "whitecolor") ?? .white, for: .normal)
        button.titleLabel?.font = UIFont(name: APP_FONT_BOLD, size: 16) ?? .boldSystemFont(ofSize: 16)
        button.layer.cornerRadius = 8
        button.heightAnchor.constraint(equalToConstant: 48).isActive = true
    }

    private func resetToPhoneEntry(clearNumber: Bool) {
        resendTimer?.invalidate()
        verificationID = nil
        statusLabel.isHidden = true
        otpTextField.text = ""
        if clearNumber {
            phoneNumberField.text = ""
            lastVerifiedNumber = ""
        }
        phoneStepStack.isHidden = false
        otpStepStack.isHidden = true
        phoneNumberField.becomeFirstResponder()
    }

    @objc private func handleBack() {
        // Navigating back from OTP resets entered number first, matching client flow requirement
        if !otpStepStack.isHidden {
            resetToPhoneEntry(clearNumber: true)
            return
        }
        phoneNumberField.text = ""
        dismiss(animated: true) { [weak self] in
            self?.onCancel?()
        }
    }

    @objc private func changeNumberTapped() {
        resetToPhoneEntry(clearNumber: true)
    }

    @objc private func sendOtpTapped() {
        let rawCode = (countryCodeField.text ?? "+91").trimmingCharacters(in: .whitespacesAndNewlines)
        let codeDigits = rawCode.filter(\.isNumber)
        let phoneDigits = (phoneNumberField.text ?? "").filter(\.isNumber)
        guard !codeDigits.isEmpty, phoneDigits.count >= 6 else {
            showStatus("Please enter a valid mobile number.", isError: true)
            return
        }
        let fullNumber = "+\(codeDigits)\(phoneDigits)"
        dispatchOtp(to: fullNumber)
    }

    @objc private func resendOtpTapped() {
        guard resendSecondsRemaining <= 0, !lastVerifiedNumber.isEmpty else { return }
        dispatchOtp(to: lastVerifiedNumber)
    }

    private func dispatchOtp(to fullNumber: String) {
        setLoading(true)
        statusLabel.isHidden = true
        PhoneAuthProvider.provider().verifyPhoneNumber(fullNumber, uiDelegate: nil) { [weak self] verificationID, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.setLoading(false)
                if let error = error {
                    self.showStatus(error.localizedDescription, isError: true)
                    return
                }
                self.verificationID = verificationID
                self.lastVerifiedNumber = fullNumber
                self.targetPhoneLabel.text = "Code sent to \(fullNumber)"
                self.phoneStepStack.isHidden = true
                self.otpStepStack.isHidden = false
                self.otpTextField.text = ""
                self.otpTextField.becomeFirstResponder()
                self.startResendCooldown()
            }
        }
    }

    private func startResendCooldown() {
        resendTimer?.invalidate()
        resendSecondsRemaining = 30
        updateResendTitle()
        resendTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else { timer.invalidate(); return }
            self.resendSecondsRemaining -= 1
            if self.resendSecondsRemaining <= 0 {
                timer.invalidate()
            }
            self.updateResendTitle()
        }
    }

    private func updateResendTitle() {
        if resendSecondsRemaining > 0 {
            resendOtpButton.isEnabled = false
            resendOtpButton.setTitle("Resend OTP (\(resendSecondsRemaining)s)", for: .normal)
        } else {
            resendOtpButton.isEnabled = true
            resendOtpButton.setTitle("Resend OTP", for: .normal)
        }
    }

    @objc private func verifyOtpTapped() {
        let code = (otpTextField.text ?? "").filter(\.isNumber)
        guard let verificationID = verificationID, code.count == 6 else {
            showStatus("Please enter the 6-digit OTP.", isError: true)
            return
        }
        setLoading(true)
        statusLabel.isHidden = true
        let credential = PhoneAuthProvider.provider().credential(withVerificationID: verificationID, verificationCode: code)
        Auth.auth().signIn(with: credential) { [weak self] authResult, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.setLoading(false)
                if let error = error {
                    self.showStatus(error.localizedDescription, isError: true)
                    return
                }
                let rawPhone = authResult?.user.phoneNumber ?? self.lastVerifiedNumber
                let phoneNumberKit = PhoneNumberKit()
                if let parsed = try? phoneNumberKit.parse(rawPhone) {
                    let e164 = "+\(parsed.countryCode)\(parsed.nationalNumber)"
                    let stripped = "\(parsed.countryCode)\(parsed.nationalNumber)"
                    self.dismiss(animated: true) {
                        self.onVerified?(e164, stripped)
                    }
                } else {
                    let stripped = rawPhone.filter(\.isNumber)
                    let e164 = stripped.isEmpty ? rawPhone : "+\(stripped)"
                    self.dismiss(animated: true) {
                        self.onVerified?(e164, stripped)
                    }
                }
            }
        }
    }

    private func setLoading(_ loading: Bool) {
        sendOtpButton.isEnabled = !loading
        verifyOtpButton.isEnabled = !loading
        if loading {
            spinner.startAnimating()
        } else {
            spinner.stopAnimating()
        }
    }

    private func showStatus(_ message: String, isError: Bool) {
        statusLabel.text = message
        statusLabel.textColor = isError ? .systemRed : (UIColor(named: "AppThemeColor") ?? .systemGreen)
        statusLabel.isHidden = false
    }

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        guard textField === otpTextField else { return true }
        let manualBlocked = ADMIN_VIEW_MODEL.adminModel?.result.verifykitBlockManualOtp ?? false
        if !string.isEmpty {
            let digitsOnly = string.filter(\.isNumber)
            if digitsOnly.isEmpty {
                return false
            }
            if manualBlocked && digitsOnly.count == 1 {
                showStatus("Manual OTP entry is disabled. Tap the SMS Auto-Fill code above your keyboard.", isError: true)
                return false
            }
        }
        let current = textField.text ?? ""
        guard let swiftRange = Range(range, in: current) else { return false }
        let updated = current.replacingCharacters(in: swiftRange, with: string.filter(\.isNumber))
        if updated.count > 6 {
            let capped = String(updated.prefix(6))
            textField.text = capped
            if capped.count == 6 {
                DispatchQueue.main.async { [weak self] in
                    self?.verifyOtpTapped()
                }
            }
            return false
        }
        if updated.count == 6 && string.count >= 4 {
            textField.text = updated
            DispatchQueue.main.async { [weak self] in
                self?.verifyOtpTapped()
            }
            return false
        }
        return true
    }
}


