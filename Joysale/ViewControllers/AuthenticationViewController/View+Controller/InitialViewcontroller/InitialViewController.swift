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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        self.configUI()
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
        
        // MARK: Mobile Login with OTP
        self.mobileView.isHidden = false
  
        let providers: [FUIAuthProvider] = [
            FUIPhoneAuth(authUI:FUIAuth.defaultAuthUI()!),
        ]
        self.authUI?.providers = providers
        self.authUI?.delegate = self
       
         

    }
    override func viewDidAppear(_ animated: Bool) {
        self.initializeVideoPlayerWithVideo()
    }
    func initializeVideoPlayerWithVideo() {
        
        // get the path string for the video from assets
        var videoString:String?
            videoString = Bundle.main.path(forResource: "background video", ofType: "mp4")
       
        print("video path \(String(describing: videoString))")
        
        guard let unwrappedVideoPath = videoString else {return}
        // convert the path string to a url
        let videoUrl = URL(fileURLWithPath: unwrappedVideoPath)
        
        // initialize the video player with the url
        self.player = AVPlayer(url: videoUrl)
        
        // create a video layer for the player
        let layer: AVPlayerLayer = AVPlayerLayer(player: player)
        
        // make the layer the same size as the container view
        layer.frame = CGRect(x:0,y:0,width:FULL_WIDTH,height:FULL_HEIGHT)
        
        // make the video fill the layer as much as possible while keeping its aspect size
        layer.videoGravity = AVLayerVideoGravity.resizeAspectFill
        
        // add the layer to the container view
        self.playerView.layer.addSublayer(layer)
        player?.play()
        
        // repeat video
        NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: self.player?.currentItem, queue: .main) { _ in
            self.player?.seek(to: CMTime.zero)
            self.player?.play()
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        navigationController?.setNavigationBarHidden(true, animated: animated)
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
        return .lightContent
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
      
        UINavigationBar.appearance().tintColor = UIColor(named: "whitecolor")
        let phoneProvider = FUIAuth.defaultAuthUI()?.providers.first as! FUIPhoneAuth
        phoneProvider.signIn(withPresenting: self, phoneNumber: nil)
  
         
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
}
extension InitialViewController{
    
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
    func authUI(_ authUI: FUIAuth, didSignInWith authDataResult: AuthDataResult?, error: Error?) {
        
        
        print(error?.localizedDescription ?? "")
        if authDataResult?.user != nil{
            if authDataResult?.user.phoneNumber != nil{
                let phoneNumberKit = PhoneNumberKit()
                do {
                    let phoneNumbers = try phoneNumberKit.parse(authDataResult?.user.phoneNumber ?? "")
                    print("Phone Number -->\(String(describing: (authDataResult?.user.phoneNumber)))")
                    self.viewModel.MobileLogin(phone: "\(phoneNumbers.countryCode)\(phoneNumbers.nationalNumber)", onSuccess: { (success) in
                        Utility.shared.stopAnimation(viewController: self)
                        if success {
                            self.delegate.initVC(initialView: TabbarController())
                        }
                        else {
                            //let alert = UIAlertController(title: "message", message: getLanguage[self.viewModel.loginModel?.message ?? "kindly signup your mobile number"] ?? "kindly signup your mobile number" , preferredStyle: .alert)

                            //                            alert.message = (self.viewModel.loginModel?.message ?? "")
                            var message = ""
                            if self.viewModel.loginModel?.message ?? "" == "Your account has been deleted. If you want to recover your account. Kindly contact the Admin."{
                                
                                message = "Account has been deleted"
                                
                            }else if self.viewModel.loginModel?.message ?? "" == "User not registered yet"{
                                message = "new_message"
                            }else {
                                message = self.viewModel.loginModel?.message ?? ""
                            }
                            let alert = UIAlertController(title: nil, message: getLanguage[message],preferredStyle: .alert)
                            
                            alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: { (UIAlertAction) in
                            }))
                            self.present(alert, animated: true, completion: nil)
                        }
                    }) { (failure) in
                        Utility.shared.stopAnimation(viewController: self)
                    }                }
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

