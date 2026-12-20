//
//  InitialViewController.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 08/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import FBSDKLoginKit
import FBSDKCoreKit
import SwiftyJSON
import AuthenticationServices
import GoogleSignIn
import FirebaseAuthUI
import FirebasePhoneAuthUI
import PhoneNumberKit
import AVFoundation
import WebKit

class InitialViewController: UIViewController {
        
    @IBOutlet weak var playerView: UIView!
    @IBOutlet weak var mobileButton: UIButton!
    @IBOutlet weak var mobileView: UIView!
    @IBOutlet weak var appleView: UIView!
    @IBOutlet weak var skipButton: UIButton!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var facebookButton: UIButton!
    @IBOutlet weak var googleButton: UIButton!
    @IBOutlet weak var appleButton: UIButton!
    @IBOutlet weak var continueDescLabel: UILabel!
    @IBOutlet weak var loginButton: UIButton!
    @IBOutlet weak var signupButton: UIButton!
    let delegate = UIApplication.shared.delegate as! AppDelegate
    var viewModel = AuthenticationViewModel()
    let authUI = FUIAuth.defaultAuthUI()
    var isFromList = false
    var player : AVPlayer?
    private var redesignedContainer: UIView?
    private weak var legalTextViewRef: UITextView?
    private var legalLinkRanges: [(range: NSRange, type: String, title: String)] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.configUI()
        self.setupReferenceLayout()
        self.view.addSubview(indicatorView)
    }
    func configUI() {
        self.navigationController?.isNavigationBarHidden = true
        self.skipButton.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 17), align: .right, title: "skip")
        self.facebookButton.cornerMiniumRadius()
        self.googleButton.cornerMiniumRadius()
        self.appleButton.cornerMiniumRadius()
        self.mobileView.cornerViewMiniumRadius()
        self.facebookButton.backgroundColor = UIColor(named: "MessengerColor")
        self.googleButton.backgroundColor = UIColor(named: "AppThemeColor")
        self.appleButton.backgroundColor = UIColor(named: "BlackColor")
        self.facebookButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 16), align: .center, title: "Facebook")
        self.googleButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 16), align: .center, title: "Google")
        self.appleButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 16), align: .center, title: "apple_sign_in")
        self.loginButton.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 16), align: .center, title: "login")
        self.mobileButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 16), align: .center, title: "login_mobile")
        self.signupButton.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 16), align: .center, title: "signup")
        self.descLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 18), align: .center, text: "startmaking")
        self.continueDescLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 16), align: .center, text: "or Continue with email")

        if #available(iOS 13.0, *) {
            self.appleView.isHidden = false
        }
        else {
            self.appleView.isHidden = true
        }
        let navigationBarAppearace = UINavigationBar.appearance()
        navigationBarAppearace.barTintColor = UIColor(named: "AppThemeColor")
        navigationBarAppearace.isTranslucent = false
        
        // MARK: Social & Mobile Login visibility driven by Admin Panel flags
        let adminFlags = ADMIN_VIEW_MODEL.adminModel?.result
        self.mobileView.isHidden = !(adminFlags?.phoneLoginEnabled ?? true)
        self.googleButton.superview?.isHidden = !(adminFlags?.googleLoginEnabled ?? true)
        self.facebookButton.superview?.isHidden = !(adminFlags?.facebookLoginEnabled ?? true)
  
        let providers: [FUIAuthProvider] = [
            FUIPhoneAuth(authUI:FUIAuth.defaultAuthUI()!),
        ]
        self.authUI?.providers = providers
        self.authUI?.delegate = self
       
         

    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Clean white design matching the updated Fasak login screen (no background video)
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        self.setStatusBarBackgroundColor(color: .white)
        self.setNeedsStatusBarAppearanceUpdate()
    }
    @IBAction func skipButtonAct(_ sender: UIButton) {
        if isFromList {
            self.dismiss(animated: true, completion: nil)
        }
        else {
            self.delegate.initVC(initialView: TabbarController())
        }
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        if #available(iOS 13.0, *) {
            return .darkContent
        }
        return .default
    }
    @IBAction func facebookButtonAct(_ sender: UIButton) {
        self.handleFacebookAuthentication()
    }
    
    @IBAction func googleButtonAct(_ sender: UIButton) {
        self.googleSignin()
//        GIDSignIn.sharedInstance().delegate = self
//        GIDSignIn.sharedInstance()?.presentingViewController = self
//        GIDSignIn.sharedInstance().signIn()
    }
    
    @IBAction func appleButtonAct(_ sender: UIButton) {
        if #available(iOS 13.0, *) {
            let appleIDProvider = ASAuthorizationAppleIDProvider()
            let request = appleIDProvider.createRequest()

            request.requestedScopes = [.fullName, .email]

            let authorizationController = ASAuthorizationController(authorizationRequests: [request])

            authorizationController.delegate = self

            authorizationController.presentationContextProvider = self

            authorizationController.performRequests()
        } else {
            // Fallback on earlier versions
        }
    }
    
    @IBAction func mobileLoginAct(_ sender: UIButton) {
        PhoneVerificationViewController.present(from: self, firebaseFallback: {
            UINavigationBar.appearance().tintColor = UIColor(named: "whitecolor")
            if let phoneProvider = FUIAuth.defaultAuthUI()?.providers.first as? FUIPhoneAuth {
                phoneProvider.signIn(withPresenting: self, phoneNumber: nil)
            }
        }) { [weak self] _, strippedPhone in
            self?.completeMobileLogin(phone: strippedPhone)
        }
    }
    @IBAction func authenticationButtonAct(_ sender: UIButton) {
        if sender == loginButton {
            let pageObj = LoginViewController()
            pageObj.modalPresentationStyle = .fullScreen
            self.present(pageObj, animated: true, completion: nil)
        }
        else if sender == signupButton {
            let pageObj = SignupViewController()
            pageObj.modalPresentationStyle = .fullScreen
            self.present(pageObj, animated: true, completion: nil)
        }
    }

    // MARK: - Redesigned Fasak Login Screen Layout
    private func setupReferenceLayout() {
        // Hide legacy XIB subviews while keeping outlets connected for safety.
        self.view.subviews.forEach { $0.isHidden = true }
        self.view.backgroundColor = .white

        let root = UIView()
        root.translatesAutoresizingMaskIntoConstraints = false
        root.backgroundColor = .white
        self.view.addSubview(root)
        self.redesignedContainer = root

        NSLayoutConstraint.activate([
            root.topAnchor.constraint(equalTo: self.view.topAnchor),
            root.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            root.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            root.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
        ])

        // Top-right "Skip" button
        let skipBtn = UIButton(type: .system)
        skipBtn.translatesAutoresizingMaskIntoConstraints = false
        skipBtn.setTitle(getLanguage["skip"] ?? "Skip", for: .normal)
        skipBtn.setTitleColor(UIColor(red: 0.20, green: 0.20, blue: 0.20, alpha: 1.0), for: .normal)
        skipBtn.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 17) ?? UIFont.systemFont(ofSize: 17, weight: .regular)
        skipBtn.addTarget(self, action: #selector(skipButtonAct(_:)), for: .touchUpInside)
        root.addSubview(skipBtn)

        // Center content stack (Logo + Social Buttons + Terms)
        let centerStack = UIStackView()
        centerStack.translatesAutoresizingMaskIntoConstraints = false
        centerStack.axis = .vertical
        centerStack.alignment = .fill
        centerStack.spacing = 0
        root.addSubview(centerStack)

        // Circular Fasak Logo
        let logoContainer = UIView()
        logoContainer.translatesAutoresizingMaskIntoConstraints = false
        let logoSize: CGFloat = 166
        let logoImageView = UIImageView()
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        logoImageView.image = UIImage(named: "fasak_login_logo")
        logoImageView.contentMode = .scaleAspectFill
        logoImageView.layer.cornerRadius = logoSize / 2
        logoImageView.clipsToBounds = true
        logoContainer.addSubview(logoImageView)
        NSLayoutConstraint.activate([
            logoImageView.widthAnchor.constraint(equalToConstant: logoSize),
            logoImageView.heightAnchor.constraint(equalToConstant: logoSize),
            logoImageView.centerXAnchor.constraint(equalTo: logoContainer.centerXAnchor),
            logoImageView.topAnchor.constraint(equalTo: logoContainer.topAnchor),
            logoImageView.bottomAnchor.constraint(equalTo: logoContainer.bottomAnchor, constant: -28)
        ])
        centerStack.addArrangedSubview(logoContainer)

        // Stacked Social Login Buttons
        let buttonsStack = UIStackView()
        buttonsStack.translatesAutoresizingMaskIntoConstraints = false
        buttonsStack.axis = .vertical
        buttonsStack.spacing = 12
        buttonsStack.alignment = .fill

        let adminFlags = ADMIN_VIEW_MODEL.adminModel?.result
        let showGoogle = adminFlags?.googleLoginEnabled ?? true
        let showPhone = adminFlags?.phoneLoginEnabled ?? true

        let googleRow = makeSocialButtonRow(
            title: "Login via Google+",
            backgroundColor: UIColor(red: 0.85, green: 0.29, blue: 0.24, alpha: 1.0),
            iconName: "g_icon",
            tintWhite: true,
            action: #selector(googleButtonAct(_:))
        )
        googleRow.isHidden = !showGoogle
        buttonsStack.addArrangedSubview(googleRow)

        let phoneRow = makeSocialButtonRow(
            title: "Login via Phone",
            backgroundColor: UIColor(red: 0.34, green: 0.34, blue: 0.34, alpha: 1.0),
            iconName: "phone",
            tintWhite: true,
            action: #selector(mobileLoginAct(_:))
        )
        phoneRow.isHidden = !showPhone
        buttonsStack.addArrangedSubview(phoneRow)

        let appleRow = makeSocialButtonRow(
            title: "Sign in with Apple",
            backgroundColor: .black,
            iconName: "apple",
            tintWhite: true,
            action: #selector(appleButtonAct(_:))
        )
        if #unavailable(iOS 13.0) {
            appleRow.isHidden = true
        }
        buttonsStack.addArrangedSubview(appleRow)

        centerStack.addArrangedSubview(buttonsStack)

        // Legal agreement text with clickable red links (non-copyable only for this label)
        let legalTextView = NonCopyableLegalTextView()
        legalTextView.translatesAutoresizingMaskIntoConstraints = false
        legalTextView.backgroundColor = .clear
        legalTextView.isEditable = false
        legalTextView.isSelectable = false
        legalTextView.isScrollEnabled = false
        legalTextView.isUserInteractionEnabled = true
        legalTextView.textContainerInset = UIEdgeInsets(top: 18, left: 0, bottom: 0, right: 0)
        legalTextView.textContainer.lineFragmentPadding = 0

        let linkColor = UIColor(named: "AppRedcolur") ?? UIColor(red: 0.89, green: 0.0, blue: 0.27, alpha: 1.0)
        let normalFont = UIFont(name: APP_FONT_REGULAR, size: 16) ?? UIFont.systemFont(ofSize: 16, weight: .regular)
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        paragraphStyle.lineSpacing = 6

        let fullText = "By Signing up you agree to our Terms & Conditions • Privacy Policy • Cookie Policy"
        let attributed = NSMutableAttributedString(
            string: fullText,
            attributes: [
                .font: normalFont,
                .foregroundColor: UIColor.black,
                .paragraphStyle: paragraphStyle
            ]
        )
        let links: [(phrase: String, type: String, title: String)] = [
            ("Terms & Conditions", "tos", "Terms & Conditions"),
            ("Privacy Policy", "privacy", "Privacy Policy"),
            ("Cookie Policy", "cookie", "Cookie Policy")
        ]
        legalLinkRanges.removeAll()
        for item in links {
            let range = (fullText as NSString).range(of: item.phrase)
            if range.location != NSNotFound {
                attributed.addAttribute(.foregroundColor, value: linkColor, range: range)
                legalLinkRanges.append((range: range, type: item.type, title: item.title))
            }
        }
        legalTextView.attributedText = attributed
        let legalTap = UITapGestureRecognizer(target: self, action: #selector(handleLegalTextTap(_:)))
        legalTextView.addGestureRecognizer(legalTap)
        self.legalTextViewRef = legalTextView
        centerStack.addArrangedSubview(legalTextView)

        // Bottom "or Continue with email" + 50/50 split Login / Sign up bar
        let emailLabel = UILabel()
        emailLabel.translatesAutoresizingMaskIntoConstraints = false
        emailLabel.text = getLanguage["or Continue with email"] ?? "or Continue with email"
        emailLabel.textColor = UIColor(red: 0.27, green: 0.27, blue: 0.27, alpha: 1.0)
        emailLabel.font = UIFont(name: APP_FONT_REGULAR, size: 15) ?? UIFont.systemFont(ofSize: 15, weight: .regular)
        emailLabel.textAlignment = .center
        root.addSubview(emailLabel)

        let splitBar = UIStackView()
        splitBar.translatesAutoresizingMaskIntoConstraints = false
        splitBar.axis = .horizontal
        splitBar.distribution = .fillEqually
        splitBar.alignment = .fill
        root.addSubview(splitBar)

        let navyColor = UIColor(red: 0.114, green: 0.216, blue: 0.278, alpha: 1.0)   // #1D3747
        let peachColor = UIColor(red: 0.937, green: 0.784, blue: 0.749, alpha: 1.0)  // #EFC8BF

        let emailLoginBtn = UIButton(type: .system)
        emailLoginBtn.backgroundColor = navyColor
        emailLoginBtn.setTitle(getLanguage["login"] ?? "Login", for: .normal)
        emailLoginBtn.setTitleColor(peachColor, for: .normal)
        emailLoginBtn.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 16) ?? UIFont.systemFont(ofSize: 16, weight: .regular)
        emailLoginBtn.addTarget(self, action: #selector(handleEmailLoginTap), for: .touchUpInside)

        let emailSignupBtn = UIButton(type: .system)
        emailSignupBtn.backgroundColor = peachColor
        emailSignupBtn.setTitle(getLanguage["signup"] ?? "Sign up", for: .normal)
        emailSignupBtn.setTitleColor(navyColor, for: .normal)
        emailSignupBtn.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 16) ?? UIFont.systemFont(ofSize: 16, weight: .regular)
        emailSignupBtn.addTarget(self, action: #selector(handleEmailSignupTap), for: .touchUpInside)

        splitBar.addArrangedSubview(emailLoginBtn)
        splitBar.addArrangedSubview(emailSignupBtn)

        let centerYConstraint = centerStack.centerYAnchor.constraint(equalTo: root.centerYAnchor, constant: -16)
        centerYConstraint.priority = .defaultHigh

        NSLayoutConstraint.activate([
            skipBtn.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: 10),
            skipBtn.trailingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.trailingAnchor, constant: -18),
            skipBtn.heightAnchor.constraint(equalToConstant: 36),

            centerStack.leadingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            centerStack.trailingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            centerStack.topAnchor.constraint(greaterThanOrEqualTo: skipBtn.bottomAnchor, constant: 12),
            centerStack.bottomAnchor.constraint(lessThanOrEqualTo: emailLabel.topAnchor, constant: -20),
            centerYConstraint,

            emailLabel.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 16),
            emailLabel.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -16),
            emailLabel.bottomAnchor.constraint(equalTo: splitBar.topAnchor, constant: -14),

            splitBar.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            splitBar.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            splitBar.heightAnchor.constraint(equalToConstant: 50),
            splitBar.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    private func makeSocialButtonRow(title: String, backgroundColor: UIColor, iconName: String, tintWhite: Bool, action: Selector) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = backgroundColor
        container.layer.cornerRadius = 4
        container.clipsToBounds = true
        container.heightAnchor.constraint(equalToConstant: 46).isActive = true

        let iconView = UIImageView()
        iconView.translatesAutoresizingMaskIntoConstraints = false
        let rawImage = UIImage(named: iconName)
        iconView.image = tintWhite ? rawImage?.withRenderingMode(.alwaysTemplate) : rawImage
        iconView.tintColor = .white
        iconView.contentMode = .scaleAspectFit
        iconView.isUserInteractionEnabled = false

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.textColor = .white
        titleLabel.font = UIFont(name: APP_FONT_REGULAR, size: 16) ?? UIFont.systemFont(ofSize: 16, weight: .regular)
        titleLabel.textAlignment = .center
        titleLabel.isUserInteractionEnabled = false

        let button = UIButton(type: .custom)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = .clear
        button.addTarget(self, action: action, for: .touchUpInside)

        container.addSubview(iconView)
        container.addSubview(titleLabel)
        container.addSubview(button)

        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14),
            iconView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 22),
            iconView.heightAnchor.constraint(equalToConstant: 22),

            titleLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: iconView.trailingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor, constant: -14),

            button.topAnchor.constraint(equalTo: container.topAnchor),
            button.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            button.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            button.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])

        return container
    }

    @objc private func handleEmailLoginTap() {
        let pageObj = LoginViewController()
        pageObj.modalPresentationStyle = .fullScreen
        self.present(pageObj, animated: true, completion: nil)
    }

    @objc private func handleEmailSignupTap() {
        let pageObj = SignupViewController()
        pageObj.modalPresentationStyle = .fullScreen
        self.present(pageObj, animated: true, completion: nil)
    }

    private func openLegalDocument(type: String, title: String) {
        Utility.shared.startAnimation(viewController: self)
        CallParsingFunction().postDataCall(subURl: "termsandpolicy", params: [:], onSuccess: { [weak self] response in
            guard let self = self else { return }
            Utility.shared.stopAnimation(viewController: self)
            let result = response["result"]
            let htmlContent: String
            switch type {
            case "privacy":
                htmlContent = result["privacy_policy"].stringValue
            case "cookie":
                htmlContent = result["cookie_policy"].stringValue
            default:
                htmlContent = result["tos"].stringValue
            }
            if !htmlContent.isEmpty {
                self.presentLegalViewer(title: title, html: htmlContent)
            } else {
                self.openFallbackTOS(title: title)
            }
        }) { [weak self] _ in
            guard let self = self else { return }
            Utility.shared.stopAnimation(viewController: self)
            self.openFallbackTOS(title: title)
        }
    }

    private func openFallbackTOS(title: String) {
        let helpVC = HelpViewController()
        helpVC.viewType = title
        let nav = UINavigationController(rootViewController: helpVC)
        nav.modalPresentationStyle = .fullScreen
        self.present(nav, animated: true, completion: nil)
    }

    @objc private func handleLegalTextTap(_ gesture: UITapGestureRecognizer) {
        guard let textView = legalTextViewRef else { return }
        let layoutManager = textView.layoutManager
        var location = gesture.location(in: textView)
        location.x -= textView.textContainerInset.left
        location.y -= textView.textContainerInset.top
        let characterIndex = layoutManager.characterIndex(
            for: location,
            in: textView.textContainer,
            fractionOfDistanceBetweenInsertionPoints: nil
        )
        guard characterIndex < textView.textStorage.length else { return }
        for item in legalLinkRanges {
            if NSLocationInRange(characterIndex, item.range) {
                openLegalDocument(type: item.type, title: item.title)
                return
            }
        }
    }

    private func presentLegalViewer(title: String, html: String) {
        let vc = LegalAgreementViewController(pageTitle: title, htmlContent: html)
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .fullScreen
        self.present(nav, animated: true, completion: nil)
    }
}

private final class NonCopyableLegalTextView: UITextView {
    override var canBecomeFirstResponder: Bool { return false }
    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        return false
    }
}

private final class LegalAgreementViewController: UIViewController, WKNavigationDelegate {
    private let pageTitle: String
    private let htmlContent: String
    private let navyColor = UIColor(red: 0.114, green: 0.216, blue: 0.278, alpha: 1.0) // #1D3747
    private var webView: WKWebView!

    init(pageTitle: String, htmlContent: String) {
        self.pageTitle = pageTitle
        self.htmlContent = htmlContent
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        if #available(iOS 13.0, *) {
            return .darkContent
        }
        return .default
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        configureNavigationBar()
        configureContentAndFooter()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setStatusBarBackgroundColor(color: .white)
        setNeedsStatusBarAppearanceUpdate()
    }

    private func configureNavigationBar() {
        title = pageTitle
        guard let navBar = navigationController?.navigationBar else { return }
        navBar.isTranslucent = false
        navBar.tintColor = navyColor
        if #available(iOS 13.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .white
            appearance.shadowColor = UIColor(white: 0.85, alpha: 1.0)
            appearance.titleTextAttributes = [
                .foregroundColor: navyColor,
                .font: UIFont(name: APP_FONT_SEMIBOLD, size: 18) ?? UIFont.systemFont(ofSize: 18, weight: .semibold)
            ]
            navBar.standardAppearance = appearance
            navBar.scrollEdgeAppearance = appearance
            navBar.compactAppearance = appearance
            if #available(iOS 15.0, *) {
                navBar.compactScrollEdgeAppearance = appearance
            }
        } else {
            navBar.barTintColor = .white
            navBar.titleTextAttributes = [
                .foregroundColor: navyColor,
                .font: UIFont(name: APP_FONT_SEMIBOLD, size: 18) ?? UIFont.systemFont(ofSize: 18, weight: .semibold)
            ]
        }

        let backImage: UIImage?
        if #available(iOS 13.0, *) {
            backImage = UIImage(systemName: "chevron.left")
        } else {
            backImage = UIImage(named: "detail_back")?.withRenderingMode(.alwaysTemplate)
        }
        let backBtn = UIBarButtonItem(
            image: backImage,
            style: .plain,
            target: self,
            action: #selector(handleBackOrAccept)
        ).withoutLiquidGlass()
        backBtn.tintColor = navyColor
        navigationItem.leftBarButtonItem = backBtn
    }

    private func configureContentAndFooter() {
        // Bottom Deny / Accept action bar
        let footerView = UIView()
        footerView.translatesAutoresizingMaskIntoConstraints = false
        footerView.backgroundColor = .white

        let divider = UIView()
        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.backgroundColor = UIColor(white: 0.88, alpha: 1.0)
        footerView.addSubview(divider)

        let buttonsStack = UIStackView()
        buttonsStack.translatesAutoresizingMaskIntoConstraints = false
        buttonsStack.axis = .horizontal
        buttonsStack.distribution = .fillEqually
        buttonsStack.spacing = 12
        footerView.addSubview(buttonsStack)

        let denyButton = UIButton(type: .system)
        denyButton.backgroundColor = .white
        denyButton.setTitle(getLanguage["deny"] ?? "Deny", for: .normal)
        denyButton.setTitleColor(navyColor, for: .normal)
        denyButton.titleLabel?.font = UIFont(name: APP_FONT_SEMIBOLD, size: 16) ?? UIFont.systemFont(ofSize: 16, weight: .semibold)
        denyButton.layer.cornerRadius = 4
        denyButton.layer.borderWidth = 1.2
        denyButton.layer.borderColor = navyColor.cgColor
        denyButton.addTarget(self, action: #selector(handleDenyTap), for: .touchUpInside)

        let acceptButton = UIButton(type: .system)
        acceptButton.backgroundColor = navyColor
        acceptButton.setTitle(getLanguage["accept"] ?? "Accept", for: .normal)
        acceptButton.setTitleColor(.white, for: .normal)
        acceptButton.titleLabel?.font = UIFont(name: APP_FONT_SEMIBOLD, size: 16) ?? UIFont.systemFont(ofSize: 16, weight: .semibold)
        acceptButton.layer.cornerRadius = 4
        acceptButton.addTarget(self, action: #selector(handleBackOrAccept), for: .touchUpInside)

        buttonsStack.addArrangedSubview(denyButton)
        buttonsStack.addArrangedSubview(acceptButton)
        view.addSubview(footerView)

        // Disable text selection, copy, and long-press callout ONLY in this legal WKWebView
        let disableCopyScript = WKUserScript(
            source: """
            document.addEventListener('copy', function(e) { e.preventDefault(); });
            document.addEventListener('cut', function(e) { e.preventDefault(); });
            document.addEventListener('contextmenu', function(e) { e.preventDefault(); });
            document.addEventListener('selectstart', function(e) { e.preventDefault(); });
            """,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: false
        )
        let config = WKWebViewConfiguration()
        config.userContentController.addUserScript(disableCopyScript)

        webView = WKWebView(frame: .zero, configuration: config)
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.backgroundColor = .white
        webView.isOpaque = false
        webView.scrollView.backgroundColor = .white
        view.addSubview(webView)

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: footerView.topAnchor),

            footerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            footerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            footerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            divider.topAnchor.constraint(equalTo: footerView.topAnchor),
            divider.leadingAnchor.constraint(equalTo: footerView.leadingAnchor),
            divider.trailingAnchor.constraint(equalTo: footerView.trailingAnchor),
            divider.heightAnchor.constraint(equalToConstant: 1),

            buttonsStack.topAnchor.constraint(equalTo: footerView.topAnchor, constant: 10),
            buttonsStack.leadingAnchor.constraint(equalTo: footerView.leadingAnchor, constant: 10),
            buttonsStack.trailingAnchor.constraint(equalTo: footerView.trailingAnchor, constant: -10),
            buttonsStack.heightAnchor.constraint(equalToConstant: 46),
            buttonsStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10)
        ])

        let styledHTML = """
        <!DOCTYPE html>
        <html>
        <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
        <style>
            * {
                -webkit-user-select: none !important;
                user-select: none !important;
                -webkit-touch-callout: none !important;
            }
            html, body {
                margin: 0;
                padding: 12px 14px 20px 14px;
                background-color: #ffffff;
                color: #111111;
                font-size: 15px;
                line-height: 1.45;
            }
            h1, h2, h3, strong, b {
                color: #000000;
            }
            ol, ul {
                padding-left: 22px;
            }
            li {
                margin-bottom: 10px;
            }
            a {
                color: #0000EE;
                text-decoration: underline;
                -webkit-user-select: none !important;
                user-select: none !important;
            }
        </style>
        </head>
        <body>
        \(htmlContent)
        </body>
        </html>
        """
        webView.loadHTMLString(styledHTML, baseURL: URL(string: "https://www.fasak.com"))
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if navigationAction.navigationType == .linkActivated, let url = navigationAction.request.url {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }

    @objc private func handleDenyTap() {
        exit(0)
    }

    @objc private func handleBackOrAccept() {
        dismiss(animated: true, completion: nil)
    }
}

extension InitialViewController {
    
    func googleSignin() {
        let signInConfig = GIDConfiguration.init(clientID: GOOGLE_CLIENT_KEY)
        GIDSignIn.sharedInstance.signIn(with: signInConfig, presenting: self) { user, error in
            guard error == nil else {
                Utility.shared.stopAnimation(viewController: self)
                return
            }
            guard let user = user else {
                Utility.shared.stopAnimation(viewController: self)
                return
            }
            let name: String = "\(user.profile?.name ?? "")"
            let nameArray = name.components(separatedBy: " ")
            _ = user.profile?.imageURL(withDimension: 320)
            let pageObj = CallParsingFunction()
            
            Utility.shared.startAnimation(viewController: self)
            self.viewModel.SocialLogin(type: "google", id: user.userID ?? "", first_name: user.profile?.name ?? "", last_name: user.profile?.familyName ?? "", email: user.profile?.email ?? "", image_url: user.profile?.imageURL(withDimension: 100)?.absoluteString ?? "", country_name: (self.delegate.currentLocation?.country ?? ""), state_name: (self.delegate.currentLocation?.subAdministrativeArea ?? ""), city_name: (self.delegate.currentLocation?.locality ?? ""), onSuccess: { (success) in
                Utility.shared.stopAnimation(viewController: self)
                if success {
                    self.delegate.initVC(initialView: TabbarController())
                }
                else {
                    let alert = UIAlertController(title: "", message: "", preferredStyle: .alert)
                    alert.message = (self.viewModel.loginModel?.message ?? "")
                    alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: { (UIAlertAction) in
                    }))
                    self.present(alert, animated: true, completion: nil)
                }
            }) { (failure) in
                Utility.shared.stopAnimation(viewController: self)
            }
            // If sign in succeeded, display the app's main content View.
        }
    }
}
extension InitialViewController {
  
  /// Our custom functions
  private func handleFacebookAuthentication() {
    let loginManager = LoginManager()
    loginManager.logOut()
    loginManager.logIn(permissions: ["email", "public_profile"], from: self) { (result, error) in
        if error != nil {
//          self.showPopup(isSuccess: false, type: .facebook)
            return
        }
        guard let token = AccessToken.current else {
            print("Failed to get access token")
//            self.showPopup(isSuccess: false, type: .facebook)
            return
        }
        print("AppID\(token.appID)")
//      self.viewModel.token = token.appID
        GraphRequest(graphPath: "me", parameters: ["fields": "id,name,first_name,last_name,email,birthday,gender,location,hometown,about,likes,work,education,picture,photos"]).start { (connection, result, error) -> Void in
            if (error == nil), let result = result as? [String: Any], let _ = result["email"] as? String {
                print("Email:: \(result)")
                let resJson = JSON(result)
                self.viewModel.SocialLogin(type: "facebook", id: resJson["id"].stringValue, first_name: resJson["first_name"].stringValue, last_name: resJson["last_name"].stringValue, email: resJson["email"].stringValue, image_url: resJson["picture","data","url"].stringValue, country_name: (self.delegate.currentLocation?.country ?? ""), state_name: (self.delegate.currentLocation?.administrativeArea ?? ""), city_name: (self.delegate.currentLocation?.locality ?? ""), onSuccess: { (success) in
                    Utility.shared.stopAnimation(viewController: self)
                    if success {
                        self.delegate.initVC(initialView: TabbarController())
                    }
                    else {
                        let alert = UIAlertController(title: "", message: "", preferredStyle: .alert)
                        alert.message = (self.viewModel.loginModel?.message ?? "")
                        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: { (UIAlertAction) in
                        }))
                        self.present(alert, animated: true, completion: nil)
                    }
                }) { (failure) in
                    Utility.shared.stopAnimation(viewController: self)
                }
            }
        }

    }
  }
}
@available(iOS 13.0, *)
extension InitialViewController: ASAuthorizationControllerDelegate {

     // ASAuthorizationControllerDelegate function for authorization failed
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {

        print(error.localizedDescription)

    }

       // ASAuthorizationControllerDelegate function for successful authorization

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            
            // Create an account as per your requirement
            
            let appleId = appleIDCredential.user
            let appleUserLastName = appleIDCredential.fullName?.familyName
            let appleUserEmail = appleIDCredential.email
            let userData = UserDefaultModule.shared.getAppleLoginData()
            let client_id = BUNDLE_NAME
            print("Bundle ID \(client_id)")
            let idToken = appleIDCredential.identityToken!
            let client_secret = String(data: idToken, encoding: .utf8)
            print("JSON web token \(client_secret!)")
            let token = appleIDCredential.authorizationCode
            let encodedToken = String(data: token!, encoding: .utf8)
            print("Token access \(encodedToken)")
            let token_type_hint = "access_token"
            print("token hint \(token_type_hint)")
            print("pop:\(userData)")
            let userDefaults = UserDefaultModule.shared
            userDefaults.setType(key: "Apple")
            userDefaults.setClientId(key: client_id)
            userDefaults.setClientSecret(key: client_secret!)
            userDefaults.setAccesssToken(key: encodedToken!)
            userDefaults.setTokenType(key: token_type_hint)
            if appleUserEmail != "" {
                userData.email = appleUserEmail ?? ""
                print("AppleUserEmail ===> \(appleUserEmail)")
                userData.fName = appleIDCredential.fullName?.givenName ?? ""
                print("AppleUserName ===> \(appleIDCredential.fullName?.givenName ?? "")")
                userData.lName = appleIDCredential.fullName?.familyName ?? ""
                userData.id = appleId
                UserDefaultModule.shared.setAppleLogin(fName: userData.fName, Id: userData.id, email: userData.email, lName: userData.lName)
            } else {
                userData.id = appleId
            }
            
        
            
            
            
//            let appleId = appleIDCredential.user
//
//
//          //  let appleUserLastName = appleIDCredential.fullName?.familyName
//
//            let appleUserEmail = appleIDCredential.email
//            print("lala:\(appleIDCredential.email)")
//            let userData = UserDefaultModule.shared.getAppleLoginData()
//            if appleUserEmail != "" {
//                userData.email = appleUserEmail ?? ""
//                print("lala1:\(userData.email ?? "intha vanthutaan la")")
//                userData.fName = (appleIDCredential.fullName?.givenName ?? "")
//                userData.lName = (appleIDCredential.fullName?.familyName ?? "")
//                userData.id = appleId
//                UserDefaultModule.shared.setAppleLogin(fName: userData.fName, Id: userData.id, email: userData.email, lName: userData.lName)
//            }
//            else {
//                userData.id = appleId
////                userData.email = appleUserEmail ?? ""
//            }
            self.viewModel.SocialLogin(type: "apple", id: userData.id, first_name: userData.fName, last_name: userData.lName, email: userData.email, image_url: userData.image, country_name: (self.delegate.currentLocation?.country ?? ""), state_name: (self.delegate.currentLocation?.subAdministrativeArea ?? ""), city_name: (self.delegate.currentLocation?.locality ?? ""), onSuccess: { (success) in

                Utility.shared.stopAnimation(viewController: self)
                if success {
                    self.delegate.initVC(initialView: TabbarController())
                }
                else {
                    let alert = UIAlertController(title: "", message: "", preferredStyle: .alert)
                    alert.message = (self.viewModel.loginModel?.message ?? "")
                    alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: { (UIAlertAction) in
                    }))
                    self.present(alert, animated: true, completion: nil)
                }
            }) { (failure) in
                Utility.shared.stopAnimation(viewController: self)
            }
        }
        else if let passwordCredential = authorization.credential as? ASPasswordCredential {
            //Write your code
        }
        
    }

}
@available(iOS 13.0, *)
extension InitialViewController: ASAuthorizationControllerPresentationContextProviding {
    //For present window

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return self.view.window!
    }

}

extension InitialViewController: FUIAuthDelegate {
    private func completeMobileLogin(phone: String) {
        Utility.shared.startAnimation(viewController: self)
        self.viewModel.MobileLogin(phone: phone, onSuccess: { (success) in
            Utility.shared.stopAnimation(viewController: self)
            if success {
                self.delegate.initVC(initialView: TabbarController())
            }
            else {
                var message = ""
                if self.viewModel.loginModel?.message ?? "" == "Your account has been deleted. If you want to recover your account. Kindly contact the Admin."{
                    message = "Account has been deleted"
                }else if self.viewModel.loginModel?.message ?? "" == "User not registered yet"{
                    message = "new_message"
                }else {
                    message = self.viewModel.loginModel?.message ?? ""
                }
                let alert = UIAlertController(title: nil, message: getLanguage[message] ?? message, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                self.present(alert, animated: true, completion: nil)
            }
        }) { (failure) in
            Utility.shared.stopAnimation(viewController: self)
        }
    }

    func authUI(_ authUI: FUIAuth, didSignInWith authDataResult: AuthDataResult?, error: Error?) {
        print(error?.localizedDescription ?? "")
        if authDataResult?.user != nil{
            if authDataResult?.user.phoneNumber != nil{
                let phoneNumberKit = PhoneNumberKit()
                do {
                    let phoneNumbers = try phoneNumberKit.parse(authDataResult?.user.phoneNumber ?? "")
                    print("Phone Number -->\(String(describing: (authDataResult?.user.phoneNumber)))")
                    self.completeMobileLogin(phone: "\(phoneNumbers.countryCode)\(phoneNumbers.nationalNumber)")
                }
                catch {
                    print("Generic parser error")
                }
                
            }
        }
    }
    
    func authUI(_ authUI: FUIAuth, didFinish operation: FUIAccountSettingsOperationType, error: Error?) {
        print(error?.localizedDescription ?? "")
    }
}

