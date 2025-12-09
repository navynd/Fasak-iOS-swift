//
//  BillingAddressViewController.swift
//  Joysale_Swift
//
//  Created by Antigravity on 24/11/25.
//  Copyright © 2025 Hitasoft. All rights reserved.
//

import UIKit
import GooglePlaces
import GoogleMaps

class BillingAddressViewController: UIViewController {
    
    // MARK: - Properties
    var scrollView: UIScrollView!
    var contentView: UIView!
    
    // Address Section
    var addressContainerView: UIView!
    var addressLabel: UILabel!
    var addressTextView: UITextView!
    
    // GSTIN Section
    var gstinContainerView: UIView!
    var gstinLabel: UILabel!
    var gstinTextField: UITextField!
    
    // State Section
    var stateContainerView: UIView!
    var stateLabel: UILabel!
    var selectedStateLabel: UILabel!
    var stateArrowImageView: UIImageView!
    
    // Autocomplete
    var autoCompleteTableView: UITableView!
    var autoCompleteContainerView: UIView!
    var fetcher: GMSAutocompleteFetcher?
    var locationArray: [GMSAutocompletePrediction] = []
    
    // State Picker
    var pickerBackgroundView: UIView!
    var pickerContainerView: UIView!
    var statePicker: UIPickerView!
    var stateListArray: [String] = []
    var selectedStateIndex: Int = 0
    
    // Bottom Button
    var saveButton: UIButton!
    
    // Data
    var billingAddress: String = ""
    var billingCity: String = ""
    var billingState: String = ""
    var billingCountry: String = ""
    var viewModel = ProfileViewModel()
    
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor(named: "BackGroundColor") ?? .white
        setupNavigationBar()
        setupUI()
        configureGooglePlaces()
        loadStateList()
        loadBillingData()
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
            title: "billing_address",
            fColor: "whitecolor",
            fontName: UIFont(name: APP_FONT_REGULAR, size: 20),
            vc: self
        )
    }
    
    func setupUI() {
        // ScrollView
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        self.view.addSubview(scrollView)
        
        contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
        setupAddressSection()
        setupGSTINSection()
        setupStateSection()
        setupSaveButton()
        setupAutoCompleteView()
        setupStatePicker()
    }
    
    func setupAddressSection() {
        addressContainerView = UIView()
        addressContainerView.backgroundColor = .white
        addressContainerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(addressContainerView)
        
        addressLabel = UILabel()
        addressLabel.text = getLanguage["address"] ?? "Address"
        addressLabel.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        addressLabel.textColor = UIColor(named: "AppTextColor")
        addressLabel.translatesAutoresizingMaskIntoConstraints = false
        addressContainerView.addSubview(addressLabel)
        
        addressTextView = UITextView()
        addressTextView.backgroundColor = .white
        addressTextView.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        addressTextView.textColor = UIColor(named: "headercolor")
        addressTextView.layer.borderColor = UIColor(named: "mapgreycolor")?.cgColor ?? UIColor.lightGray.cgColor
        addressTextView.layer.borderWidth = 2
        addressTextView.layer.cornerRadius = 5
        addressTextView.layer.masksToBounds = true
        addressTextView.delegate = self
        addressTextView.tag = 111
        addressTextView.translatesAutoresizingMaskIntoConstraints = false
        
        // RTL support
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" || UserDefaultModule.shared.getAppLanguage().capitalized == "Urdu" {
            addressTextView.textAlignment = .right
        } else {
            addressTextView.textAlignment = .left
        }
        
        addressContainerView.addSubview(addressTextView)
        
        // Add toolbar with Done button for address TextView
        let addressToolbar = UIToolbar()
        addressToolbar.sizeToFit()
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: getLanguage["Done"] ?? "Done", style: .done, target: self, action: #selector(dismissKeyboard))
        addressToolbar.items = [flexSpace, doneButton]
        addressTextView.inputAccessoryView = addressToolbar
        
        NSLayoutConstraint.activate([
            addressContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            addressContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            addressContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            addressContainerView.heightAnchor.constraint(equalToConstant: 230),
            
            addressLabel.topAnchor.constraint(equalTo: addressContainerView.topAnchor, constant: 5),
            addressLabel.leadingAnchor.constraint(equalTo: addressContainerView.leadingAnchor, constant: 15),
            addressLabel.trailingAnchor.constraint(equalTo: addressContainerView.trailingAnchor, constant: -15),
            addressLabel.heightAnchor.constraint(equalToConstant: 30),
            
            addressTextView.topAnchor.constraint(equalTo: addressLabel.bottomAnchor, constant: 5),
            addressTextView.leadingAnchor.constraint(equalTo: addressContainerView.leadingAnchor, constant: 10),
            addressTextView.trailingAnchor.constraint(equalTo: addressContainerView.trailingAnchor, constant: -10),
            addressTextView.bottomAnchor.constraint(equalTo: addressContainerView.bottomAnchor, constant: -10)
        ])
    }
    
    func setupGSTINSection() {
        gstinContainerView = UIView()
        gstinContainerView.backgroundColor = .white
        gstinContainerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(gstinContainerView)
        
        gstinLabel = UILabel()
        gstinLabel.text = "GSTIN"
        gstinLabel.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        gstinLabel.textColor = UIColor(named: "AppTextColor")
        gstinLabel.translatesAutoresizingMaskIntoConstraints = false
        gstinContainerView.addSubview(gstinLabel)
        
        gstinTextField = UITextField()
        gstinTextField.placeholder = getLanguage["enter_gstin"] ?? "Enter GSTIN Number here"
        gstinTextField.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        gstinTextField.textColor = UIColor(named: "AppTextColor")
        gstinTextField.layer.borderColor = UIColor(named: "mapgreycolor")?.cgColor ?? UIColor.lightGray.cgColor
        gstinTextField.layer.borderWidth = 2
        gstinTextField.layer.cornerRadius = 5
        gstinTextField.layer.masksToBounds = true
        gstinTextField.borderStyle = .none
        gstinTextField.delegate = self
        gstinTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 46))
        gstinTextField.leftViewMode = .always
        gstinTextField.translatesAutoresizingMaskIntoConstraints = false
        gstinContainerView.addSubview(gstinTextField)
        
        // Add toolbar with Done button for GSTIN TextField
        let gstinToolbar = UIToolbar()
        gstinToolbar.sizeToFit()
        let flexSpace2 = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton2 = UIBarButtonItem(title: getLanguage["Done"] ?? "Done", style: .done, target: self, action: #selector(dismissKeyboard))
        gstinToolbar.items = [flexSpace2, doneButton2]
        gstinTextField.inputAccessoryView = gstinToolbar
        
        NSLayoutConstraint.activate([
            gstinContainerView.topAnchor.constraint(equalTo: addressContainerView.bottomAnchor, constant: 10),
            gstinContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            gstinContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            gstinContainerView.heightAnchor.constraint(equalToConstant: 100),
            
            gstinLabel.topAnchor.constraint(equalTo: gstinContainerView.topAnchor, constant: 5),
            gstinLabel.leadingAnchor.constraint(equalTo: gstinContainerView.leadingAnchor, constant: 15),
            gstinLabel.trailingAnchor.constraint(equalTo: gstinContainerView.trailingAnchor, constant: -15),
            gstinLabel.heightAnchor.constraint(equalToConstant: 40),
            
            gstinTextField.topAnchor.constraint(equalTo: gstinLabel.bottomAnchor, constant: 0),
            gstinTextField.leadingAnchor.constraint(equalTo: gstinContainerView.leadingAnchor, constant: 10),
            gstinTextField.trailingAnchor.constraint(equalTo: gstinContainerView.trailingAnchor, constant: -10),
            gstinTextField.heightAnchor.constraint(equalToConstant: 46)
        ])
    }
    
    func setupStateSection() {
        stateContainerView = UIView()
        stateContainerView.backgroundColor = .white
        stateContainerView.layer.borderColor = UIColor(named: "mapgreycolor")?.cgColor ?? UIColor.lightGray.cgColor
        stateContainerView.layer.borderWidth = 2
        stateContainerView.layer.cornerRadius = 5
        stateContainerView.layer.masksToBounds = true
        stateContainerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stateContainerView)
        
        stateLabel = UILabel()
        stateLabel.text = "STATE"
        stateLabel.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        stateLabel.textColor = UIColor(named: "AppTextColor")
        stateLabel.translatesAutoresizingMaskIntoConstraints = false
        stateContainerView.addSubview(stateLabel)
        
        selectedStateLabel = UILabel()
        selectedStateLabel.text = ""
        selectedStateLabel.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        selectedStateLabel.textColor = UIColor(named: "AppTextColor")
        selectedStateLabel.textAlignment = .right
        selectedStateLabel.translatesAutoresizingMaskIntoConstraints = false
        stateContainerView.addSubview(selectedStateLabel)
        
        stateArrowImageView = UIImageView()
        stateArrowImageView.image = UIImage(named: "InArrowImg.png")?.withRenderingMode(.alwaysTemplate)
        stateArrowImageView.tintColor = UIColor(named: "AppThemeColor")
        stateArrowImageView.contentMode = .scaleAspectFit
        stateArrowImageView.translatesAutoresizingMaskIntoConstraints = false
        stateContainerView.addSubview(stateArrowImageView)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(stateContainerTapped))
        stateContainerView.addGestureRecognizer(tapGesture)
        stateContainerView.isUserInteractionEnabled = true
        
        NSLayoutConstraint.activate([
            stateContainerView.topAnchor.constraint(equalTo: gstinContainerView.bottomAnchor, constant: 10),
            stateContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            stateContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            stateContainerView.heightAnchor.constraint(equalToConstant: 50),
            
            stateLabel.centerYAnchor.constraint(equalTo: stateContainerView.centerYAnchor),
            stateLabel.leadingAnchor.constraint(equalTo: stateContainerView.leadingAnchor, constant: 15),
            stateLabel.widthAnchor.constraint(equalToConstant: 100),
            
            stateArrowImageView.centerYAnchor.constraint(equalTo: stateContainerView.centerYAnchor),
            stateArrowImageView.trailingAnchor.constraint(equalTo: stateContainerView.trailingAnchor, constant: -15),
            stateArrowImageView.widthAnchor.constraint(equalToConstant: 18),
            stateArrowImageView.heightAnchor.constraint(equalToConstant: 18),
            
            selectedStateLabel.centerYAnchor.constraint(equalTo: stateContainerView.centerYAnchor),
            selectedStateLabel.leadingAnchor.constraint(equalTo: stateLabel.trailingAnchor, constant: 10),
            selectedStateLabel.trailingAnchor.constraint(equalTo: stateArrowImageView.leadingAnchor, constant: -10)
        ])
    }
    
    func setupSaveButton() {
        saveButton = UIButton(type: .system)
        saveButton.setTitle(getLanguage["save"] ?? "Save", for: .normal)
        saveButton.backgroundColor = UIColor(named: "AppThemeColor")
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 16)
        saveButton.layer.cornerRadius = 4
        saveButton.layer.masksToBounds = true
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        contentView.addSubview(saveButton)
        
        let bottomConstraint: CGFloat = UIDevice.current.hasNotch ? 60 : 50
        
        NSLayoutConstraint.activate([
            saveButton.topAnchor.constraint(equalTo: stateContainerView.bottomAnchor, constant: 30),
            saveButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 5),
            saveButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -5),
            saveButton.heightAnchor.constraint(equalToConstant: bottomConstraint),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    func setupAutoCompleteView() {
        autoCompleteContainerView = UIView()
        autoCompleteContainerView.backgroundColor = .white
        autoCompleteContainerView.layer.cornerRadius = 5
        autoCompleteContainerView.layer.shadowColor = UIColor.black.cgColor
        autoCompleteContainerView.layer.shadowOpacity = 0.2
        autoCompleteContainerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        autoCompleteContainerView.layer.shadowRadius = 4
        autoCompleteContainerView.isHidden = true
        autoCompleteContainerView.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(autoCompleteContainerView)
        
        autoCompleteTableView = UITableView()
        autoCompleteTableView.delegate = self
        autoCompleteTableView.dataSource = self
        autoCompleteTableView.separatorStyle = .none
        autoCompleteTableView.translatesAutoresizingMaskIntoConstraints = false
        autoCompleteContainerView.addSubview(autoCompleteTableView)
        
        NSLayoutConstraint.activate([
            autoCompleteContainerView.topAnchor.constraint(equalTo: addressContainerView.bottomAnchor, constant: -80),
            autoCompleteContainerView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 20),
            autoCompleteContainerView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -20),
            autoCompleteContainerView.heightAnchor.constraint(equalToConstant: 150),
            
            autoCompleteTableView.topAnchor.constraint(equalTo: autoCompleteContainerView.topAnchor),
            autoCompleteTableView.leadingAnchor.constraint(equalTo: autoCompleteContainerView.leadingAnchor),
            autoCompleteTableView.trailingAnchor.constraint(equalTo: autoCompleteContainerView.trailingAnchor),
            autoCompleteTableView.bottomAnchor.constraint(equalTo: autoCompleteContainerView.bottomAnchor)
        ])
    }
    
    func setupStatePicker() {
        pickerBackgroundView = UIView()
        pickerBackgroundView.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        pickerBackgroundView.isHidden = true
        pickerBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(pickerBackgroundView)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(pickerCancelButtonTapped))
        pickerBackgroundView.addGestureRecognizer(tapGesture)
        
        pickerContainerView = UIView()
        pickerContainerView.backgroundColor = .white
        pickerContainerView.translatesAutoresizingMaskIntoConstraints = false
        pickerBackgroundView.addSubview(pickerContainerView)
        
        // Toolbar
        let toolbar = UIToolbar()
        toolbar.barTintColor = UIColor(named: "AppThemeColor")
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        pickerContainerView.addSubview(toolbar)
        
        let cancelButton = UIBarButtonItem(title: getLanguage["cancel"] ?? "Cancel", style: .plain, target: self, action: #selector(pickerCancelButtonTapped))
        cancelButton.setTitleTextAttributes([
            .font: UIFont(name: APP_FONT_REGULAR, size: 17) ?? UIFont.systemFont(ofSize: 17),
            .foregroundColor: UIColor(named: "redcolor") ?? .red
        ], for: .normal)
        
        let spacer = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        
        let doneButton = UIBarButtonItem(title: getLanguage["Done"] ?? "Done", style: .plain, target: self, action: #selector(pickerDoneButtonTapped))
        doneButton.setTitleTextAttributes([
            .font: UIFont(name: APP_FONT_REGULAR, size: 15) ?? UIFont.systemFont(ofSize: 15),
            .foregroundColor: UIColor(named: "redcolor") ?? .red
        ], for: .normal)
        
        toolbar.items = [cancelButton, spacer, doneButton]
        
        statePicker = UIPickerView()
        statePicker.delegate = self
        statePicker.dataSource = self
        statePicker.backgroundColor = .clear
        statePicker.translatesAutoresizingMaskIntoConstraints = false
        pickerContainerView.addSubview(statePicker)
        
        NSLayoutConstraint.activate([
            pickerBackgroundView.topAnchor.constraint(equalTo: self.view.topAnchor),
            pickerBackgroundView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            pickerBackgroundView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            pickerBackgroundView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            
            pickerContainerView.leadingAnchor.constraint(equalTo: pickerBackgroundView.leadingAnchor),
            pickerContainerView.trailingAnchor.constraint(equalTo: pickerBackgroundView.trailingAnchor),
            pickerContainerView.bottomAnchor.constraint(equalTo: pickerBackgroundView.bottomAnchor),
            pickerContainerView.heightAnchor.constraint(equalToConstant: 260),
            
            toolbar.topAnchor.constraint(equalTo: pickerContainerView.topAnchor),
            toolbar.leadingAnchor.constraint(equalTo: pickerContainerView.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: pickerContainerView.trailingAnchor),
            toolbar.heightAnchor.constraint(equalToConstant: 44),
            
            statePicker.topAnchor.constraint(equalTo: toolbar.bottomAnchor),
            statePicker.leadingAnchor.constraint(equalTo: pickerContainerView.leadingAnchor),
            statePicker.trailingAnchor.constraint(equalTo: pickerContainerView.trailingAnchor),
            statePicker.bottomAnchor.constraint(equalTo: pickerContainerView.bottomAnchor)
        ])
    }
    
    func configureGooglePlaces() {
        GMSServices.provideAPIKey(GOOGLE_API_KEY)
        GMSPlacesClient.provideAPIKey(GOOGLE_API_KEY)
        
        let sessionToken = GMSAutocompleteSessionToken()
        let filter = GMSAutocompleteFilter()
        filter.type = .noFilter
        
        fetcher = GMSAutocompleteFetcher()
        fetcher?.delegate = self
        fetcher?.provide(sessionToken)
        fetcher?.autocompleteFilter = filter
    }
    
    // MARK: - API Methods
    func loadStateList() {
        viewModel.getStateList { [weak self] states in
            self?.stateListArray = states
            self?.statePicker.reloadAllComponents()
        } onFailure: { error in
            print("Error loading states: \(error)")
        }
    }
    
    func loadBillingData() {
        Utility.shared.startAnimation(viewController: self)
        viewModel.getProfileData(
            user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "",
            user_name: "",
            profile_id: "",
            type: ""
        ) { [weak self] success in
            Utility.shared.stopAnimation(viewController: self ?? UIViewController())
            if success, let result = self?.viewModel.profileModel?.result {
                self?.populateFields(with: result)
            }
        } onFailure: { [weak self] error in
            Utility.shared.stopAnimation(viewController: self ?? UIViewController())
            print("Error loading billing data: \(error)")
        }
    }
    
    func populateFields(with result: ProfileResultModel) {
        if let billingAddr = result.billingAddress, !billingAddr.isEmpty {
            billingAddress = billingAddr
            addressTextView.text = billingAddr
            addressTextView.textColor = UIColor(named: "headercolor")
        } else {
            addressTextView.text = "User did not update address"
            addressTextView.textColor = .red
        }
        
        if let gstin = result.gstin, !gstin.isEmpty {
            gstinTextField.text = gstin
        }
        
        if let billingState = result.billingState, !billingState.isEmpty {
            selectedStateLabel.text = billingState
        }
    }
    
    func updateBillingAddress() {
        guard validateForm() else { return }
        
        Utility.shared.startAnimation(viewController: self)
        
        var addressToSave = billingAddress
        if addressTextView.text == "User did not update address" {
            addressToSave = ""
        }
        
        viewModel.updateBillingAddress(
            user_id: UserDefaultModule.shared.getUserData()?.user_id ?? "",
            billing_fullname: "",
            billing_address: addressToSave,
            billing_city: billingCity,
            billing_state: billingState,
            billing_country: billingCountry,
            billing_zip: "",
            gstin: gstinTextField.text ?? ""
        ) { [weak self] success in
            Utility.shared.stopAnimation(viewController: self ?? UIViewController())
            if success {
                self?.navigationController?.popViewController(animated: true)
            } else {
                self?.showAlert(message: getLanguage["error_occurred"] ?? "An error occurred")
            }
        } onFailure: { [weak self] error in
            Utility.shared.stopAnimation(viewController: self ?? UIViewController())
            self?.showAlert(message: error)
        }
    }
    
    // MARK: - Actions
    @objc func saveButtonTapped() {
        billingAddress = addressTextView.text
        updateBillingAddress()
    }
    
    @objc func stateContainerTapped() {
        self.view.endEditing(true)
        showStatePicker()
    }
    
    @objc func pickerDoneButtonTapped() {
        selectedStateLabel.text = stateListArray[selectedStateIndex]
        hideStatePicker()
    }
    
    @objc func pickerCancelButtonTapped() {
        hideStatePicker()
    }
    
    @objc func barButtonAction(_ notification: Notification) {
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            if isLeft == 0 {
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    @objc func dismissKeyboard() {
        self.view.endEditing(true)
    }
    
    // MARK: - Helper Methods
    func showStatePicker() {
        selectedStateIndex = 0
        if let currentState = selectedStateLabel.text,
           let index = stateListArray.firstIndex(of: currentState) {
            selectedStateIndex = index
        }
        statePicker.selectRow(selectedStateIndex, inComponent: 0, animated: false)
        pickerBackgroundView.isHidden = false
    }
    
    func hideStatePicker() {
        pickerBackgroundView.isHidden = true
    }
    
    func getLocationFromAddress(_ address: String) {
        let urlString = "\(GOOGLE_URL)&address=\(address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&key=\(GOOGLE_API_KEY)"
        
        guard let url = URL(string: urlString) else { return }
        
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, error == nil else { return }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let status = json["status"] as? String, status == "OK",
                   let results = json["results"] as? [[String: Any]],
                   let firstResult = results.first,
                   let addressComponents = firstResult["address_components"] as? [[String: Any]] {
                    
                    var locality = ""
                    var administrativeArea = ""
                    var country = ""
                    
                    for component in addressComponents {
                        if let types = component["types"] as? [String] {
                            if types.contains("locality") {
                                locality = component["long_name"] as? String ?? ""
                            } else if types.contains("administrative_area_level_1") {
                                administrativeArea = component["long_name"] as? String ?? ""
                            } else if types.contains("country") {
                                country = component["long_name"] as? String ?? ""
                            }
                        }
                    }
                    
                    DispatchQueue.main.async {
                        self?.billingCity = locality
                        self?.billingState = administrativeArea
                        self?.billingCountry = country
                        
                        if locality.isEmpty {
                            self?.billingAddress = "\(administrativeArea), \(country)"
                        } else if administrativeArea.isEmpty {
                            self?.billingAddress = country
                        } else {
                            self?.billingAddress = "\(locality), \(administrativeArea), \(country)"
                        }
                    }
                }
            } catch {
                print("Error parsing geocoding response: \(error)")
            }
        }
        task.resume()
    }
    
    func validateForm() -> Bool {
        if selectedStateLabel.text?.isEmpty ?? true {
            showAlert(message: "Billing Address cant be empty")
            return false
        }
        return true
    }
    
    func showAlert(message: String) {
        let alert = UIAlertController(title: getLanguage["alert"] ?? "Alert", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "Okay", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}

// MARK: - UITextViewDelegate
extension BillingAddressViewController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.tag == 111 {
            if textView.text == "User did not update address" {
                textView.text = ""
                textView.textColor = UIColor(named: "headercolor")
            }
        }
        
        if textView.text.count < 3 {
            autoCompleteContainerView.isHidden = true
        } else {
            let sessionToken = GMSAutocompleteSessionToken()
            fetcher?.provide(sessionToken)
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.tag == 111 {
            if textView.text.isEmpty {
                textView.text = "User did not update address"
                textView.textColor = .red
            }
        }
        autoCompleteContainerView.isHidden = true
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if textView.text.count < 3 {
            autoCompleteContainerView.isHidden = true
            return true
        }
        
        let searchStr = (textView.text as NSString).replacingCharacters(in: range, with: text)
        fetcher?.sourceTextHasChanged(searchStr)
        return true
    }
}

// MARK: - UITextFieldDelegate
extension BillingAddressViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        return updatedText.count <= 30
    }
}

// MARK: - GMSAutocompleteFetcherDelegate
extension BillingAddressViewController: GMSAutocompleteFetcherDelegate {
    func didAutocomplete(with predictions: [GMSAutocompletePrediction]) {
        locationArray = predictions
        if !locationArray.isEmpty {
            autoCompleteContainerView.isHidden = false
            autoCompleteTableView.reloadData()
        }
    }
    
    func didFailAutocompleteWithError(_ error: Error) {
        print("Autocomplete error: \(error.localizedDescription)")
    }
}

// MARK: - UITableViewDelegate, UITableViewDataSource
extension BillingAddressViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return locationArray.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 41
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellIdentifier = "cellIdentifier"
        var cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier)
        
        if cell == nil {
            cell = UITableViewCell(style: .default, reuseIdentifier: cellIdentifier)
        }
        
        cell?.selectionStyle = .none
        
        let location = locationArray[indexPath.row]
        cell?.textLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 14)
        cell?.textLabel?.attributedText = location.attributedFullText
        
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" || UserDefaultModule.shared.getAppLanguage().capitalized == "Urdu" {
            cell?.textLabel?.textAlignment = .right
        } else {
            cell?.textLabel?.textAlignment = .left
        }
        
        return cell ?? UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        addressTextView.resignFirstResponder()
        autoCompleteContainerView.isHidden = true
        
        let location = locationArray[indexPath.row]
        addressTextView.attributedText = location.attributedFullText
        addressTextView.textColor = UIColor(named: "headercolor")
        
        getLocationFromAddress(location.attributedFullText.string)
    }
}

// MARK: - UIPickerViewDelegate, UIPickerViewDataSource
extension BillingAddressViewController: UIPickerViewDelegate, UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return stateListArray.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return stateListArray[row]
    }
    
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: pickerView.frame.width, height: 44))
        label.backgroundColor = .white
        label.textColor = UIColor(named: "headercolor")
        label.textAlignment = .center
        label.font = UIFont(name: APP_FONT_REGULAR, size: 15)
        label.text = stateListArray[row]
        return label
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedStateIndex = row
    }
}

// MARK: - UIDevice Extension
extension UIDevice {
    var hasNotch: Bool {
        if #available(iOS 11.0, *) {
            let bottom = UIApplication.shared.keyWindow?.safeAreaInsets.bottom ?? 0
            return bottom > 0
        }
        return false
    }
}
