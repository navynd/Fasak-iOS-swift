//
//  EditProfileViewController.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 13/07/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import FirebaseAuthUI
import FirebasePhoneAuthUI
import PhoneNumberKit
import FBSDKLoginKit
import FBSDKCoreKit
import SwiftyJSON

class EditProfileViewController: UIViewController, customLocationDelegate {

    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    var profileData: ProfileResultModel?
    var imagePicker: ImagePicker!
    let authUI = FUIAuth.defaultAuthUI()
    var viewModel = ProfileViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        self.configUI()
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
          return .lightContent
    }
    override func viewWillAppear(_ animated: Bool) {
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.navigationController?.isNavigationBarHidden = false
    }
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 1 {
            }
            else {
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    func configUI() {
        self.imagePicker = ImagePicker(presentationController: self , delegate: self)
        self.tableView.register(UINib(nibName: "EditProfileTableViewCell", bundle: nil), forCellReuseIdentifier: "EditProfileTableViewCell")
        self.navigationController?.customNavigationBarView(title: "edit_profile", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 20), vc: self)
        self.navigationController?.customRightBarButtonView(title: "", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 14), imageName: "detail_back", isLeft: true, vc: self, transparantView: false)
        self.tableView.sectionHeaderHeight = UITableView.automaticDimension
        self.tableView.estimatedSectionHeaderHeight = 50
        self.tableView.sectionFooterHeight = UITableView.automaticDimension
        self.tableView.estimatedSectionFooterHeight = 50
        self.saveButton.backgroundColor = UIColor(named: "AppThemeColor") ?? .white
        self.saveButton.cornerMiniumRadius()
        self.saveButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, title: "save")
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(sender:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(sender:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        let providers: [FUIAuthProvider] = [
            FUIPhoneAuth(authUI:FUIAuth.defaultAuthUI()!),
        ]
        Auth.auth().languageCode = DEFAULT_LANGUAGE_CODE
        self.authUI?.providers = providers
        self.authUI?.delegate = self
        self.loadData()
    }
    func loadData() {
        self.viewModel.getProfileData(user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "", user_name: "",profile_id: "",type: "", onSuccess: { (success) in
            print(success)
            if success {
                if let profileData = self.viewModel.profileModel?.result {
                    self.profileData = profileData
                    self.tableView.reloadData()
                }
            }
        }) { (failure) in
        }
    }
    @objc func keyboardWillShow(sender: NSNotification) {
        let info = sender.userInfo!
        let keyboardFrame: CGRect = (info[UIResponder.keyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardFrame.height, right: 0)
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
        self.viewDidLayoutSubviews()
    }
    @objc func keyboardWillHide(sender: NSNotification) {
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
    }
    @IBAction func saveButtonAct(_ sender: UIButton) {
        if (self.profileData?.fullName ?? "") != "" {
            if (self.profileData?.userImg ?? "").contains("/logo/") {
                    self.profileData?.userImg = ""
                        }
            Utility.shared.startAnimation(viewController: self)
            self.viewModel.editProfileData(user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "", email: self.profileData?.email ?? "", full_name: self.profileData?.fullName ?? "", first_name: "", last_name: "", mobile_no: self.profileData?.mobileNo ?? "", isFromFB: 0, show_mobile_no: self.profileData?.showMobileNo ?? false, user_img: self.profileData?.userImg ?? "", fb_profileurl: "", facebook_id: self.profileData?.facebookId ?? "", fb_phone: "", country_name: self.profileData?.country ?? "", city_name: self.profileData?.city ?? "", state_name: self.profileData?.state ?? "", location: self.profileData?.location ?? "", show_location_pop: "", old_mobile_no: self.profileData?.mobileNo ?? "", BucketId: "", onSuccess: { (success) in
                Utility.shared.stopAnimation(viewController: self)
                let alert = UIAlertController(title: nil, message: getLanguage["your_changes_saved"] ?? "", preferredStyle: .alert)
                if !success {
                    alert.message = self.viewModel.tosModel?.message ?? ""
                }
                alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .default, handler: { (UIAlertAction) in
                    if success {
                        self.navigationController?.popViewController(animated: true)
                    }
                }))
                self.present(alert, animated: true, completion: nil)
            }) { (failure) in
                Utility.shared.stopAnimation(viewController: self)
            }
        }
        else {
            let alert = UIAlertController(title: nil, message: getLanguage["enter_the_name"] ?? "", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }
    }
    
}
extension EditProfileViewController: UITableViewDelegate, UITableViewDataSource, editProfileDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 1 {
            return 3
        }
        else if section == 2 {
            return 7
        }
        return 1
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 0
    }
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 10
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 2 && indexPath.row == 5 {
//            if (self.profileData?.mobileNo ?? "") == "" {
//                return 0
//            }
            return 0
        }
        else if (indexPath.section == 2 && indexPath.row == 1) {
            if (ADMIN_VIEW_MODEL.adminModel?.result.buynow ?? "") == "disable" {
                return 0
            }
        }
//        else if indexPath.section == 2 && indexPath.row == 6 {
//            return 0
//        }
        return UITableView.automaticDimension
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 3
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "EditProfileTableViewCell") as! EditProfileTableViewCell
        cell.delegate = self
        if let profileData = self.profileData {
            cell.loadData(profileData, index: indexPath)
        }
        cell.switchButton.removeTarget(self, action: #selector(self.switchControllAct(_:)), for: .valueChanged)
        cell.switchButton.addTarget(self, action: #selector(self.switchControllAct(_:)), for: .valueChanged)
        if indexPath.section == 2 && indexPath.row == 5 {
            if (self.profileData?.mobileNo ?? "") == "" {
                cell.isHidden = true
            }
        }
        else if indexPath.section == 2 && indexPath.row == 1 {
            if (ADMIN_VIEW_MODEL.adminModel?.result.buynow ?? "") == "disable" {
                cell.isHidden = true
            }
        }
        
//        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
//            cell.textField.transform =  CGAffineTransform(scaleX: -1, y: 1)
//            cell.userImageView.transform =  CGAffineTransform(scaleX: -1, y: 1)
//            cell.titleLabel.transform =  CGAffineTransform(scaleX: -1, y: 1)
//            cell.descLabel.transform =  CGAffineTransform(scaleX: -1, y: 1)
//            cell.verifyButton.transform =  CGAffineTransform(scaleX: -1, y: 1)
//            cell.verifyLabel.transform =  CGAffineTransform(scaleX: -1, y: 1)
//            cell.switchButton.semanticContentAttribute = .forceRightToLeft
////            cell.switchButton.transform =  CGAffineTransform(scaleX: -1, y: 1)
////            cell.nextButton.transform =  CGAffineTransform(scaleX: -1, y: 1)
//            
//        }else{
//            cell.textField.transform =  .identity
//            cell.userImageView.transform =   .identity
//            cell.titleLabel.transform =   .identity
//            cell.descLabel.transform =  .identity
//            cell.verifyButton.transform =  .identity
//            cell.verifyLabel.transform =  .identity
//            cell.switchButton.transform =  .identity
//            cell.switchButton.semanticContentAttribute = .forceRightToLeft
//            cell.nextButton.transform =  .identity
//            
//            
//        }
        
        
        return cell
    }
    @objc func switchControllAct(_ sender: UISwitch) {
        profileData?.showMobileNo = sender.isOn
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 {
            self.imagePicker.present(from: self.saveButton)
        }
        else if (indexPath.section == 1 && indexPath.row == 2) || (indexPath.section == 2 && indexPath.row == 1) {
            let pageObj = ChangePasswordViewController()
            if (indexPath.section == 1 && indexPath.row == 2) {
                pageObj.viewType = "changepassword"
            }
            else {
                pageObj.viewType = "manage_stripe"
            }
            pageObj.editProfileVC = self
            pageObj.profileData = self.profileData
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else if indexPath.section == 2 && indexPath.row == 0{
            // MARK: Mabbox Addon
            /*
             let pageObj = MapViewController()
             pageObj.locationString = self.profileData?.location ?? ""
             pageObj.delegate = self
             pageObj.viewType = "profile"
             self.navigationController?.pushViewController(pageObj, animated: true)
             */
            
            let pageObj = LocationViewController()
            pageObj.locationString = self.profileData?.location ?? ""
            pageObj.delegate = self
            pageObj.viewType = "profile"
            self.navigationController?.pushViewController(pageObj, animated: true)
            
        }
        else if indexPath.section == 2 && indexPath.row == 3 {
            PhoneVerificationViewController.present(from: self, firebaseFallback: {
                UINavigationBar.appearance().tintColor = UIColor(named: "whitecolor")
                if let phoneProvider = FUIAuth.defaultAuthUI()?.providers.first as? FUIPhoneAuth {
                    phoneProvider.signIn(withPresenting: self, phoneNumber: nil)
                }
            }) { [weak self] _, strippedPhone in
                self?.completeVerifiedPhoneUpdate(strippedPhone: strippedPhone)
            }
        }
          else if indexPath.section == 2 && indexPath.row == 4 {
        //            if (self.profileData?.verification.facebook == false){
        //                self.handleFacebookAuthentication()
        //            }
          }
        else if indexPath.section == 2 && indexPath.row == 6 {
            let pageObj = LanguageViewController()
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
    }
    func textFieldEndEditingAct(_ textField: UITextField) {
        if textField.tag == 0 {
            self.profileData?.fullName = textField.text!
        }
    }
}
extension EditProfileViewController: ImageDelegate {

    func didSelect(image: UIImage?) {
        self.navigationController?.isNavigationBarHidden = false
        if image != nil {
            Utility.shared.startAnimation(viewController: self)
            self.profileData?.userImage = image
            self.tableView.reloadData()
            CallParsingFunction().uploadImage(url: UPLOAD_IMAGE_URL, type: "user", image: image, onSuccess: { (success) in
                
                Utility.shared.stopAnimation(viewController: self)
                DispatchQueue.main.async {
                    self.navigationController?.isNavigationBarHidden = false
                    Utility.shared.stopAnimation(viewController: self)
                    if success["status"].boolValue {
                        self.profileData?.userImg = success["Image","Name"].stringValue
                        self.tableView.reloadData()
                    }
                    else {
                        let alert = UIAlertController(title: nil, message: getLanguage["Image cannot be uploaded"] ?? "Image cannot be uploaded", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "ok", style: .default, handler: { (UIAlertAction) in
                            
                        }))
                        self.present(alert, animated: true, completion: nil)
                    }
                }
            }) { (failure) in
                
            }
        }
    }
    func convertToJSON(_ images: [String]) -> (String) {
        let data = try! JSONSerialization.data(withJSONObject: images, options:.prettyPrinted)
        let jsonStr  = String(data: data, encoding: String.Encoding(rawValue: String.Encoding.utf8.rawValue))
        return (jsonStr ?? "")
    }
}
extension EditProfileViewController {
    func locationAct(city: String, state: String, country: String,countryCode: String, lat: String, long: String, location: String) {
        self.profileData?.location = "\(city), \(state), \(country)"
        self.profileData?.city = city
        self.profileData?.state = state
        self.profileData?.country = country
        self.tableView.reloadData()
    }
}
extension EditProfileViewController: FUIAuthDelegate {
    private func completeVerifiedPhoneUpdate(strippedPhone: String) {
        let previousMobile = self.profileData?.mobileNo ?? ""
        if previousMobile != strippedPhone {
            self.profileData?.mobileNo = strippedPhone
            if (self.profileData?.userImg ?? "").contains("/logo/") {
                self.profileData?.userImg = ""
            }
            Utility.shared.startAnimation(viewController: self)
            self.viewModel.editProfileData(user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "", email: self.profileData?.email ?? "", full_name: self.profileData?.fullName ?? "", first_name: "", last_name: "", mobile_no: strippedPhone, isFromFB: 2, show_mobile_no: self.profileData?.showMobileNo ?? false, user_img: self.profileData?.userImg ?? "", fb_profileurl: "", facebook_id: self.profileData?.facebookId ?? "", fb_phone: "", country_name: self.profileData?.country ?? "", city_name: self.profileData?.city ?? "", state_name: self.profileData?.state ?? "", location: self.profileData?.location ?? "", show_location_pop: "", old_mobile_no: previousMobile, BucketId: "", onSuccess: { (success) in
                Utility.shared.stopAnimation(viewController: self)
                if !success {
                    self.profileData?.mobileNo = previousMobile
                    let alert = UIAlertController(title: nil, message: self.viewModel.tosModel?.message ?? "", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .default, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                }
                else {
                    self.profileData?.verification.mobNo = true
                    self.loadData()
                }
                self.tableView.reloadData()
            }) { (failure) in
                self.profileData?.mobileNo = previousMobile
                Utility.shared.stopAnimation(viewController: self)
            }
        }
    }

    func authUI(_ authUI: FUIAuth, didSignInWith authDataResult: AuthDataResult?, error: Error?) {
        print(error?.localizedDescription ?? "")
        if error == nil {
            print(authDataResult?.user.phoneNumber ?? "")
            let phoneNumberKit = PhoneNumberKit()
            do {
                let phoneNumbers = try phoneNumberKit.parse(authDataResult?.user.phoneNumber ?? "")
                self.completeVerifiedPhoneUpdate(strippedPhone: "\(phoneNumbers.countryCode)\(phoneNumbers.nationalNumber)")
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
extension EditProfileViewController {
  
  private func handleFacebookAuthentication() {
//    let loginManager = LoginManager()
//    loginManager.logOut()
//    loginManager.logIn(permissions: ["email", "public_profile"], from: self) { (result, error) in
//        if error != nil {
//            return
//        }
//        guard let token = AccessToken.current else {
//            print("Failed to get access token")
//            return
//        }
//        print("AppID\(token.appID)")
//      
//      GraphRequest(graphPath: "me", parameters: ["fields": "id,name,first_name,last_name,email,birthday,gender,location,hometown,about,likes,work,education,picture,photos"]).start(completionHandler: { (connection, result, error) -> Void in
//          if (error == nil), let result = result as? [String: Any], let email = result["email"] as? String {
//            print("Email:: \(result)")
//            let resJson = JSON(result)
//            Utility.shared.startAnimation(viewController: self)
//            if (self.profileData?.userImg ?? "").contains("/logo/") {
//                self.profileData?.userImg = ""
//            }
//              self.viewModel.editProfileData(user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "", email: email, full_name: self.profileData?.fullName ?? "", first_name: resJson["first_name"].stringValue, last_name: resJson["last_name"].stringValue, mobile_no: self.profileData?.mobileNo ?? "", isFromFB: 1, show_mobile_no: self.profileData?.showMobileNo ?? false, user_img: self.profileData?.userImg ?? "", fb_profileurl: resJson["picture","data","url"].stringValue, facebook_id: resJson["id"].stringValue, fb_phone: "", country_name: self.profileData?.country ?? "", city_name: self.profileData?.city ?? "", state_name: self.profileData?.state ?? "", onSuccess: { (success) in
//                Utility.shared.stopAnimation(viewController: self)
//                if !success {
//                    let alert = UIAlertController(title: nil, message: self.viewModel.tosModel?.message ?? "", preferredStyle: .alert)
//
//                    alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .default, handler: { (UIAlertAction) in
//                        if success {
//                            self.navigationController?.popViewController(animated: true)
//                        }
//                    }))
//                    self.present(alert, animated: true, completion: nil)
//                }
//                else {
//                    self.loadData()
//                }
//            }) { (failure) in
//                Utility.shared.stopAnimation(viewController: self)
//            }
//          }
//      })
//    }
  }
}
