  //
  //  LocationViewController.swift
  //  Joysale_Swift
  //
  //  Created by Hitasoft on 18/06/20.
  //  Copyright © 2020 Hitasoft. All rights reserved.
  //
  
  import UIKit
  import GoogleMaps
  import GooglePlaces
  import DropDown
  import GoogleMobileAds
  
  // MARK: - Location Feature Mode
  enum LocationFeatureMode {
      case googleMaps
      case dummyMap
      case adSense(unitID: String)
      case staticImage(imageURL: String)
  }

  private struct ManualPlaceItem {
      let name: String
      let lat: String
      let lon: String
      let country: String
      let state: String
      let district: String
      let level: String
      let formatted: String
      let matchHow: String

      var isStrongMatch: Bool {
          let mh = matchHow.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
          return mh != "fuzzy" && mh != "weak" && mh != "partial"
      }
  }
  
  protocol customLocationDelegate {
    func locationAct(city: String, state: String, country: String, countryCode: String, lat: String, long: String, location: String)

  }
class LocationViewController: UIViewController, UITextFieldDelegate {
    @IBOutlet weak var markerButton: UIButton!
    @IBOutlet weak var currentLocationButton: UIButton!
    @IBOutlet weak var currentLocationView: UIView!
    @IBOutlet weak var mapView: GMSMapView!
    // @IBOutlet weak var mapView: MGLMapView!
    @IBOutlet weak var setLocationButton: UIButton!
    @IBOutlet weak var removeLocationButton: UIButton!
    @IBOutlet weak var bottomView: UIView!
    @IBOutlet weak var searchView: UIView!
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var bottomStackview: UIStackView!
    @IBOutlet weak var NewlocationView: UIView!
    
    // Container views for different modes
    @IBOutlet weak var adSenseContainerView: UIView!
    @IBOutlet weak var staticImageContainerView: UIView!
    
    // Static image subviews
    @IBOutlet weak var adImageView: UIImageView!
    @IBOutlet weak var clickImageView: UIImageView!
    @IBOutlet weak var advertisingLabel: UILabel!
    
    
    
    var locationManager = CLLocationManager()
    var fetcher: GMSAutocompleteFetcher?
    var session_token = GMSAutocompleteSessionToken()
    var locationArray = NSMutableArray()
    var activePredictions = [GMSAutocompletePrediction]()
    var placesClient: GMSPlacesClient?
    var SelectedCoordination = CLLocationCoordinate2D()
    let dropDown = DropDown()
    var viewType = ""
    var delegate: customLocationDelegate?
    let appDelegete = UIApplication.shared.delegate as! AppDelegate
    var getLocation = ""
    
    // Feature mode properties
    var featureMode: LocationFeatureMode = .dummyMap
    var redirectURL = ""
    var shouldAutoNavigateBack = false
    var adBannerView: GADBannerView?
    
    // Snapshot to preserve prior location if user cancels without selecting
    private var hasClearedForEditing = false
    private var initialLocationString = ""
    private var initialCity = ""
    private var initialState = ""
    private var initialCountry = ""
    private var initialCountryCode = ""
    private var initialLat = ""
    private var initialLong = ""
    
    // Manual hierarchical selection: Country -> State -> District -> Place
    private enum ManualLevel: Int {
        case country = 0
        case state = 1
        case district = 2
        case place = 3
    }
    private var manualLevel: ManualLevel = .country
    private var selectedManualCountry = ""
    private var selectedManualState = ""
    private var selectedManualDistrict = ""
    private var manualItems: [ManualPlaceItem] = []
    private var manualContainerView = UIView()
    private var manualHeaderLabel = UILabel()
    private var manualBackButton = UIButton(type: .system)
    private var manualCollectionView: UICollectionView!
    private var customSearchWorkItem: DispatchWorkItem?
    private var customSuggestions: [ManualPlaceItem] = []
    
    // Location Data
    var city = ""
    var state = ""
    var country = ""
    var countryCode = ""
    var lat = ""
    var long = ""
    var locationString = ""
    var coordinate = CLLocationCoordinate2D()
      
    override func viewDidLoad() {
        super.viewDidLoad()
        self.initialLocationString = self.locationString
        self.initialLat = FILTER_DATA.lat ?? ""
        self.initialLong = FILTER_DATA.long ?? ""
        self.initialCity = FILTER_DATA.city ?? ""
        self.initialState = FILTER_DATA.state ?? ""
        self.initialCountry = FILTER_DATA.country ?? ""
        self.determineFeatureMode()
        self.configUI()
    }
    
    // MARK: - Feature Mode Determination
    func determineFeatureMode() {
        guard let adminResult = ADMIN_VIEW_MODEL.adminModel?.result else {
            featureMode = .dummyMap
            return
        }
        
        let googlemapValue = (adminResult.googlemap ?? "").lowercased()
        let googlemapKey = adminResult.googlemapKey ?? ""
        self.redirectURL = adminResult.redirectUrl ?? ""
        let isOption1 = (adminResult.locationApiType == 1)
        
        switch googlemapValue {
        case "image":
            featureMode = .staticImage(imageURL: googlemapKey)
        case "adsense":
            let adUnit = googlemapKey.hasPrefix("ca-app-pub-") ? googlemapKey : BANNNER_ID
            featureMode = .adSense(unitID: adUnit)
        case "enable", "map":
            featureMode = (!isOption1 && GOOGLE_PLACES_SDK_INITIALIZED) ? .googleMaps : .dummyMap
        default:
            featureMode = .dummyMap
        }
        
        print("📍 Location Feature Mode: \(featureMode), option1=\(isOption1)")
    }
    
    func configUI() {
        
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.customRightBarButtonView(title: "", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 14), imageName: "detail_back", isLeft: true, vc: self, transparantView: false)
        self.navigationController?.customNavigationBarView(title: "location", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 20), vc: self)
        self.removeLocationButton.setBorder(color: UIColor(named: "AppThemeColor"))
        self.setLocationButton.backgroundColor = UIColor(named: "AppThemeColor")
        self.setLocationButton.cornerMiniumRadius()
        self.searchView.cornerViewMiniumRadius()
        self.NewlocationView.cornerViewMiniumRadius()
        self.removeLocationButton.config(color: UIColor(named: "AppThemeColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, title: "remove_location")
        self.setLocationButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, title: "set_location")
        if self.viewType == "chat" {
            self.setLocationButton.setTitle(getLanguage["share_your_location"], for: .normal)
            self.removeLocationButton.isHidden = true
        }
        else if self.viewType == "profile" || self.viewType == "addProduct"{
            self.setLocationButton.setTitle(getLanguage["set_location"], for: .normal)
            self.removeLocationButton.isHidden = true
        }
        
        self.searchTextField.config(color: UIColor(named: "appblackcolor"), align: .left, placeHolder: "search", font: UIFont(name: APP_FONT_REGULAR, size: 14))
        self.advertisingLabel.config(color: UIColor(named: "headercolor") ?? .black, font: UIFont(name: APP_FONT_REGULAR, size: 20), align: .center, text: "Advertise")
        advertisingLabel.numberOfLines = 2
        
        // Add Done button to keyboard
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissKeyboard))
        toolbar.items = [flexSpace, doneButton]
        self.searchTextField.inputAccessoryView = toolbar
        
        // Add shadow to searchView
        self.searchView.layer.shadowColor = UIColor.black.cgColor
        self.searchView.layer.shadowOffset = CGSize(width: 0, height: 0)
        self.searchView.layer.shadowOpacity = 0.3
        self.searchView.layer.shadowRadius = 4
        self.searchView.layer.masksToBounds = false
        
        self.setupFeatureView()
        self.setupManualSelectionView()
        self.setupAutocompleteIfAllowed()
        
        if !self.locationString.isEmpty && self.locationString.lowercased() != "worldwide" && self.locationString.lowercased() != CURRENT_LOCATION.lowercased() {
            self.searchTextField.text = self.locationString
        }
        
        if #available(iOS 13.0, *) {
            NotificationCenter.default.addObserver(self, selector: #selector(willEnterForeground), name: UIScene.willEnterForegroundNotification, object: nil)
        } else {
            NotificationCenter.default.addObserver(self, selector: #selector(willEnterForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
        }
    }
    
    // MARK: - Feature View Setup
    func setupFeatureView() {
        // Hide all containers initially
        self.adSenseContainerView.isHidden = true
        self.staticImageContainerView.isHidden = true
        self.mapView.isHidden = true
        self.markerButton.isHidden = true
        
        switch featureMode {
        case .googleMaps:
            setupMapView()
        case .dummyMap:
            setupDummyMapView()
        case .adSense(let unitID):
            setupAdSenseView(unitID: unitID)
        case .staticImage(let imageURL):
            setupStaticImageView(imageURL: imageURL)
        }
    }
    
    func setupDummyMapView() {
        self.mapView.isHidden = true
        self.markerButton.isHidden = true
        self.adSenseContainerView.isHidden = true
        self.staticImageContainerView.isHidden = false
        self.clickImageView.isHidden = true
        self.advertisingLabel.isHidden = true
        self.adImageView.image = UIImage(named: "location") ?? UIImage(named: "applogo.png")
        self.staticImageContainerView.backgroundColor = .white
        self.staticImageContainerView.isUserInteractionEnabled = false
    }
    
    func setupMapView() {
        self.loadMapView()
    }
    
    func setupAdSenseView(unitID: String) {
        self.mapView.isHidden = true
        self.markerButton.isHidden = true
        self.staticImageContainerView.isHidden = true
        self.adSenseContainerView.isHidden = false
        self.adSenseContainerView.backgroundColor = .white
        
        print("📱 AdSense Mode - Unit ID: \(unitID)")
        
        let frameWidth = max(self.adSenseContainerView.frame.width, UIScreen.main.bounds.width)
        let adaptiveSize = GADCurrentOrientationAnchoredAdaptiveBannerAdSizeWithWidth(frameWidth)
        
        self.adBannerView?.removeFromSuperview()
        self.adBannerView = GADBannerView(adSize: adaptiveSize)
        guard let adBannerView = self.adBannerView else { return }
        
        adBannerView.adUnitID = unitID
        adBannerView.rootViewController = self
        adBannerView.layer.borderColor = UIColor.lightGray.cgColor
        adBannerView.layer.borderWidth = 1
        adBannerView.translatesAutoresizingMaskIntoConstraints = false
        self.adSenseContainerView.addSubview(adBannerView)
        
        // Anchor AdSense banner cleanly above bottom action bar so it matches Android size and does not block search
        NSLayoutConstraint.activate([
            adBannerView.centerXAnchor.constraint(equalTo: self.adSenseContainerView.centerXAnchor),
            adBannerView.bottomAnchor.constraint(equalTo: self.adSenseContainerView.bottomAnchor, constant: -70)
        ])
        
        let request = GADRequest()
        adBannerView.load(request)
    }
    
    func setupStaticImageView(imageURL: String) {
        self.mapView.isHidden = true
        self.markerButton.isHidden = true
        self.staticImageContainerView.isHidden = false
        self.adSenseContainerView.isHidden = true
        self.clickImageView.isHidden = false
        self.advertisingLabel.isHidden = false
        self.staticImageContainerView.backgroundColor = .white
        
        print("🖼️ Static Image Mode - URL: \(imageURL)")
        
        if let url = URL(string: imageURL), !imageURL.isEmpty {
            self.adImageView.sd_setImage(with: url, placeholderImage: UIImage(named: "applogo.png"))
        } else {
            self.adImageView.image = UIImage(named: "applogo.png")
        }
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleAdImageTap))
        self.staticImageContainerView.addGestureRecognizer(tapGesture)
        self.staticImageContainerView.isUserInteractionEnabled = true
    }
    
    private func setupAutocompleteIfAllowed() {
        locationManager = CLLocationManager()
        locationManager.delegate = self
        self.currentLocationView.darkElevationEffect()
        
        let isOption1 = (ADMIN_VIEW_MODEL.adminModel?.result.locationApiType ?? 1) == 1
        guard !isOption1, GOOGLE_PLACES_SDK_INITIALIZED else {
            self.placesClient = nil
            self.fetcher = nil
            return
        }
        
        placesClient = GMSPlacesClient.shared()
        fetcher = GMSAutocompleteFetcher()
        fetcher?.delegate = self
        session_token = GMSAutocompleteSessionToken()
        fetcher?.provide(session_token)
        let fetcherFilter = GMSAutocompleteFilter()
        fetcherFilter.type = .geocode
        fetcher?.autocompleteFilter = fetcherFilter
    }
    
    @objc func handleAdImageTap() {
        // Open redirect URL from admin data
        if let url = URL(string: self.redirectURL), !self.redirectURL.isEmpty {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    @objc func dismissKeyboard() {
        self.searchTextField.resignFirstResponder()
        self.dropDown.hide()
    }
    
    @objc func willEnterForeground(_ notification: Notification) {
        if !checkLocationPermission() {
            let alertController = UIAlertController(title: getLanguage["alert"] ?? "alert", message: getLanguage["location_permission"] ?? "location_permission", preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: getLanguage["ok"] ?? "ok", style: .default, handler: { (UIAlertAction) in
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
            }))
            self.present(alertController, animated: true, completion: nil)
        }
        
        // Ensure map stays hidden in static image, dummy map, or AdSense mode
        switch featureMode {
        case .staticImage, .adSense, .dummyMap:
            self.mapView.isHidden = true
            self.markerButton.isHidden = true
        case .googleMaps:
            break
        }
    }
    func loadMapView() {
        // Never show live Google Maps unless explicit Google Maps mode + Option 2
        guard case .googleMaps = featureMode else {
            self.mapView.isHidden = true
            self.markerButton.isHidden = true
            return
        }
        self.mapView.isHidden = false
        self.markerButton.isHidden = true
        if checkLocationPermission() {
            self.currentLocationView.darkElevationEffect()
            self.mapView.isMyLocationEnabled = true
            self.mapView.delegate = self
            self.locationManager.requestWhenInUseAuthorization()
            // Do NOT auto-fetch location in background if a location is already set
            if !self.locationString.isEmpty && self.locationString.lowercased() != "worldwide" && self.locationString.lowercased() != CURRENT_LOCATION.lowercased() {
                self.searchTextField.text = self.locationString
            }
        }
        else {
            let alertController = UIAlertController(title: getLanguage["alert"] ?? "alert", message: getLanguage["location_permission"] ?? "location_permission", preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: getLanguage["ok"] ?? "ok", style: .default, handler: { (UIAlertAction) in
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
            }))
            self.present(alertController, animated: true, completion: nil)
        }
        
    }
    func checkLocationPermission()->Bool {
        var status = false
        let isGoogleMapMode: Bool
        if case .googleMaps = featureMode { isGoogleMapMode = true } else { isGoogleMapMode = false }
        if CLLocationManager.locationServicesEnabled() {
            switch CLLocationManager.authorizationStatus() {
            case .notDetermined, .restricted, .denied:
                print("No access")
                self.locationManager.requestWhenInUseAuthorization()
                self.mapView.isHidden = !isGoogleMapMode
                self.markerButton.isHidden = true
            case .authorizedAlways, .authorizedWhenInUse:
                status = true
                self.mapView.isHidden = !isGoogleMapMode
                self.markerButton.isHidden = !isGoogleMapMode
                print("Access")
            @unknown default:
                break
            }
        } else {
            self.locationManager.requestWhenInUseAuthorization()
            print("Location services are not enabled")
        }
        return status
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        self.setStatusBarBackgroundColor(color: UIColor(named: "AppThemeColor") ?? .black)
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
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
    @IBAction func currentLocationButtonAct(_ sender: UIButton) {
        self.locationString = ""
        self.shouldAutoNavigateBack = true
        self.locationManager.startUpdatingLocation()
    }
    
    @IBAction func NewLocationAct(_ sender: Any) {
        self.locationString = ""
        self.shouldAutoNavigateBack = true
        self.locationManager.startUpdatingLocation()
    }
    
    @IBAction func locationButtonAct(_ sender: UIButton) {
        if sender == removeLocationButton {
            
            self.locationString = "worldwide"
            self.lat = ""
            self.long = ""
             
            // MARK: Single Country Personalization
//            self.locationString = CURRENT_LOCATION
            self.city = ""
            self.state = ""
            self.country = ""
            self.countryCode = ""
            self.delegate?.locationAct(city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, long: self.long, location: self.locationString)
            self.navigationController?.popViewController(animated: true)
            
        }
        else {
            let trimmedText = (self.searchTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if self.lat != "" && self.long != "" {
                self.delegate?.locationAct(city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, long: self.long, location: trimmedText)
                self.navigationController?.popViewController(animated: true)
            }
            else if !trimmedText.isEmpty && trimmedText.lowercased() != "worldwide" {
                // Free Apple CLGeocoder fallback if user picked from manual list without lat/lon
                CLGeocoder().geocodeAddressString(trimmedText) { [weak self] placemarks, _ in
                    guard let self = self else { return }
                    if let coord = placemarks?.first?.location?.coordinate {
                        self.lat = "\(coord.latitude)"
                        self.long = "\(coord.longitude)"
                        self.delegate?.locationAct(city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, long: self.long, location: trimmedText)
                        self.navigationController?.popViewController(animated: true)
                    } else {
                        let alert = UIAlertController(title: nil, message: getLanguage["select_location_from_dropdown"] ?? "", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                        self.present(alert, animated: true, completion: nil)
                    }
                }
            }
            else {
                let alert = UIAlertController(title: nil, message: getLanguage["select_location_from_dropdown"] ?? "", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                self.present(alert, animated: true, completion: nil)
            }
        }
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if !hasClearedForEditing {
            hasClearedForEditing = true
            textField.text = ""
        }
        if (ADMIN_VIEW_MODEL.adminModel?.result.locationApiType ?? 1) != 1, GOOGLE_PLACES_SDK_INITIALIZED {
            self.session_token = GMSAutocompleteSessionToken.init()
            self.fetcher?.provide(self.session_token)
        }
        self.locationManager.stopUpdatingLocation()
        locationManager.stopMonitoringSignificantLocationChanges()
        self.dropDown.hide()
        self.manualContainerView.isHidden = false
        return true
    }
    func textFieldDidEndEditing(_ textField: UITextField) {
        self.searchForRide(textField: textField)
        print(textField.text!)
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        //        textField.resignFirstResponder()
        self.searchForRide(textField: textField)
        return true
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool
    {
        if string.containsEmoji {
            return false
        }
        self.city = ""
        self.state = ""
        self.country = ""
        self.lat = ""
        self.long = ""
        let currentText = ((textField.text ?? "") as NSString).replacingCharacters(in: range, with: string)
        self.handleLocationSearchInput(currentText)
        return true
    }
    func searchForRide(textField:UITextField)  {
        textField.resignFirstResponder()
    }
    
    private func handleLocationSearchInput(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        customSearchWorkItem?.cancel()
        guard trimmed.count >= 2 else {
            self.dropDown.hide()
            return
        }
        
        let isOption1 = (ADMIN_VIEW_MODEL.adminModel?.result.locationApiType ?? 1) == 1
        
        let work = DispatchWorkItem { [weak self] in
            self?.queryOwnLocationAPI(query: trimmed) { [weak self] items in
                guard let self = self else { return }
                let strongItems = items.filter { $0.isStrongMatch }
                if !strongItems.isEmpty {
                    self.showCustomSuggestions(strongItems)
                } else if isOption1 {
                    if !items.isEmpty {
                        self.showCustomSuggestions(items)
                    } else {
                        let localMatches = self.buildCountryItems().filter { $0.name.localizedCaseInsensitiveContains(trimmed) }
                        if !localMatches.isEmpty {
                            self.showCustomSuggestions(localMatches)
                        } else {
                            self.dropDown.hide()
                        }
                    }
                } else if GOOGLE_PLACES_SDK_INITIALIZED && trimmed.count > 12 {
                    // Option 2 fallback to Google Places ONLY when >12 chars and own API returned no strong match
                    self.fetcher?.sourceTextHasChanged(trimmed)
                } else if !items.isEmpty {
                    self.showCustomSuggestions(items)
                } else {
                    self.dropDown.hide()
                }
            }
        }
        customSearchWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: work)
    }
  }
  extension LocationViewController: CLLocationManagerDelegate, GMSMapViewDelegate, GMSAutocompleteViewControllerDelegate {
    func viewController(_ viewController: GMSAutocompleteViewController, didAutocompleteWith place: GMSPlace) {
        self.navigationController?.dismiss(animated: true, completion: nil)
    }
    func viewController(_ viewController: GMSAutocompleteViewController, didFailAutocompleteWithError error: Error) {
        print("your Auto Complete Error is \(error)")
    }
    func wasCancelled(_ viewController: GMSAutocompleteViewController) {
        self.navigationController?.dismiss(animated: true, completion: nil)
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let location = locations.last!
        if case .googleMaps = self.featureMode {
            let camera = GMSCameraPosition.camera(withLatitude: (location.coordinate.latitude), longitude: (location.coordinate.longitude), zoom: 16.0)
            self.mapView.animate(to: camera)
        }
        self.lat = "\(location.coordinate.latitude)"
        self.long = "\(location.coordinate.longitude)"
        // Set Current Location
        self.updateLocation(location.coordinate) { (resolvedLocation) in
            if self.viewType == "profile" && !self.city.isEmpty {
                self.searchTextField.text = "\(self.city), \(self.state), \(self.country)"
            } else if !resolvedLocation.isEmpty {
                self.searchTextField.text = resolvedLocation
            }
            
            // Only show mapView if in Google Maps mode
            switch self.featureMode {
            case .googleMaps:
                self.mapView.isHidden = false
                self.markerButton.isHidden = false
            case .staticImage, .adSense, .dummyMap:
                self.mapView.isHidden = true
                self.markerButton.isHidden = true
            }
            
            // Auto navigate back if triggered from currentLocation / NewLocationAct
            if self.shouldAutoNavigateBack {
                self.shouldAutoNavigateBack = false
                self.delegate?.locationAct(city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, long: self.long, location: self.searchTextField.text ?? "")
                self.navigationController?.popViewController(animated: true)
            }
        }
        
        self.locationManager.stopUpdatingLocation()
    }
    func updateLocation(_ coordinate: CLLocationCoordinate2D, location: @escaping (String) -> Void) {
        let isOption1 = (ADMIN_VIEW_MODEL.adminModel?.result.locationApiType ?? 1) == 1
        if isOption1 || !GOOGLE_PLACES_SDK_INITIALIZED {
            // Use Apple's native CLGeocoder ($0 Google billing)
            let clLoc = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
            CLGeocoder().reverseGeocodeLocation(clLoc) { placemarks, _ in
                var parts = [String]()
                if let pm = placemarks?.first {
                    self.city = pm.locality ?? pm.subLocality ?? ""
                    self.state = pm.administrativeArea ?? ""
                    self.country = pm.country ?? ""
                    self.countryCode = pm.isoCountryCode ?? ""
                    if !self.city.isEmpty { parts.append(self.city) }
                    if !self.state.isEmpty { parts.append(self.state) }
                    if !self.country.isEmpty { parts.append(self.country) }
                }
                location(parts.joined(separator: ", "))
            }
            return
        }
        
        let geocoder = GMSGeocoder()
        var locString = ""
        geocoder.reverseGeocodeCoordinate(coordinate) { response , error in
            if let address = response?.firstResult() {
                self.city = address.locality ?? ""
                self.state = address.administrativeArea ?? ""
                self.country = address.country ?? ""
                var parts = [String]()
                if !self.city.isEmpty { parts.append(self.city) }
                if !self.state.isEmpty { parts.append(self.state) }
                if !self.country.isEmpty { parts.append(self.country) }
                locString = parts.isEmpty ? (address.lines?.joined(separator: ", ") ?? "") : parts.joined(separator: ", ")
            }
            location(locString)
        }
    }
    
    func mapView(_ mapView: GMSMapView, willMove gesture: Bool) {
        guard case .googleMaps = self.featureMode else { return }
        if (gesture){
            DispatchQueue.main.asyncAfter(deadline: .now()+0.2) {
                let point = mapView.center
                let coordinates = mapView.projection.coordinate(for: CGPoint(x: point.x, y: point.y))
                
                self.lat = "\(coordinates.latitude)"
                self.long = "\(coordinates.longitude)"
                self.updateLocation(coordinates) { (location) in
                    self.searchTextField.text = location
                }
            }
        }
    }
    
    func getLocationFromAddr(_ location: String) {
        guard (ADMIN_VIEW_MODEL.adminModel?.result.locationApiType ?? 1) != 1 else {
            return
        }
        ADMIN_VIEW_MODEL.loadLocationData(address: location, onSuccess: { (result) in
            if result["status"].stringValue == "OK" {
                for addressDict in result["results",0,"address_components"].arrayValue {
                    let type = addressDict["types"].arrayValue
                    if type.contains("locality") {
                        self.city = addressDict["long_name"].stringValue
                    }
                    else if type.contains("administrative_area_level_1") {
                        self.state = addressDict["long_name"].stringValue
                    }
                    else if type.contains("country") {
                        self.country = addressDict["long_name"].stringValue
                    }
                }
                self.locationString = self.searchTextField.text!
                self.lat = result["results",0,"geometry","location","lat"].stringValue
                self.long = result["results",0,"geometry","location","lng"].stringValue
                let camera = GMSCameraPosition.camera(withLatitude: result["results",0,"geometry","location","lat"].doubleValue, longitude: result["results",0,"geometry","location","lng"].doubleValue, zoom: 16.0)
                
                // Only show mapView if in Google Maps mode
                switch self.featureMode {
                case .googleMaps:
                    self.mapView.isHidden = false
                    self.markerButton.isHidden = false
                    self.mapView.animate(to: camera)
                case .staticImage, .adSense, .dummyMap:
                    self.mapView.isHidden = true
                    self.markerButton.isHidden = true
                }
                
                self.setLocationButton.isUserInteractionEnabled = true
            }
        }) { (failure) in
        }
    }
    func reverseGeoCoding(location: String) {
        let geoCoder = CLGeocoder()
        geoCoder.geocodeAddressString(location) { (placemarks, error) in
            guard
                let placemarks = placemarks,
                placemarks.first?.location != nil
            else {
                // handle no location found
                return
            }
        }
    }
    func mapView(_ mapView: GMSMapView, didChange position: GMSCameraPosition) {
        
    }
  }
  //MARK: Location auto complete fetcher
  extension LocationViewController: GMSAutocompleteFetcherDelegate {
    
    func didFailAutocompleteWithError(_ error: Error) {
        print("Did Fail Auto Complete With Error :\(error.localizedDescription)")
        
    }
    
    func didAutocomplete(with predictions: [GMSAutocompletePrediction]) {
        self.activePredictions = predictions
        self.locationArray.removeAllObjects()
        for prediction in predictions {
            self.locationArray.add(prediction.attributedFullText.string)
        }
        self.dropDown.anchorView = self.searchView
        self.dropDown.bottomOffset = CGPoint(x: 0, y:(self.dropDown.anchorView?.plainView.bounds.height)!)
        self.dropDown.backgroundColor = .white
        self.dropDown.dataSource = self.locationArray as? [String] ?? []
        self.dropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            self.searchTextField.text = item
            self.searchTextField.resignFirstResponder()
            if index < self.activePredictions.count {
                self.fetchPlaceDetailsWithSessionToken(placeID: self.activePredictions[index].placeID, displayText: item)
            } else {
                self.getLocationFromAddr(item)
            }
        }
        self.dropDown.show()
    }
    
    /// Fetches only coordinate, addressComponents, and formattedAddress using the active session token
    /// so Google Places bills a single session and omits costly atmosphere/contact fields.
    private func fetchPlaceDetailsWithSessionToken(placeID: String, displayText: String) {
        guard let placesClient = self.placesClient else { return }
        let fields = GMSPlaceField(rawValue: GMSPlaceField.coordinate.rawValue | GMSPlaceField.addressComponents.rawValue | GMSPlaceField.formattedAddress.rawValue)
        placesClient.fetchPlace(fromPlaceID: placeID, placeFields: fields, sessionToken: self.session_token) { [weak self] place, error in
            guard let self = self else { return }
            // Rotate session token after Place Details completes
            self.session_token = GMSAutocompleteSessionToken()
            self.fetcher?.provide(self.session_token)
            guard let place = place, error == nil else {
                return
            }
            self.city = ""
            self.state = ""
            self.country = ""
            for component in place.addressComponents ?? [] {
                if component.types.contains("locality") {
                    self.city = component.name
                } else if component.types.contains("administrative_area_level_1") {
                    self.state = component.name
                } else if component.types.contains("country") {
                    self.country = component.name
                }
            }
            self.locationString = displayText
            self.lat = "\(place.coordinate.latitude)"
            self.long = "\(place.coordinate.longitude)"
            if case .googleMaps = self.featureMode {
                let camera = GMSCameraPosition.camera(withLatitude: place.coordinate.latitude, longitude: place.coordinate.longitude, zoom: 16.0)
                self.mapView.isHidden = false
                self.markerButton.isHidden = false
                self.mapView.animate(to: camera)
            }
            self.setLocationButton.isUserInteractionEnabled = true
        }
    }

  }

  // MARK: - Manual Hierarchical Selection (Country -> State -> District -> Place) & Custom IP API
  extension LocationViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
      
      private func setupManualSelectionView() {
          manualContainerView.translatesAutoresizingMaskIntoConstraints = false
          manualContainerView.backgroundColor = .white
          manualContainerView.layer.cornerRadius = 8
          manualContainerView.layer.borderWidth = 1
          manualContainerView.layer.borderColor = UIColor(white: 0.88, alpha: 1).cgColor
          
          // Show immediately in dummyMap mode; in staticImage/adSense modes show when user taps search
          if case .dummyMap = featureMode {
              manualContainerView.isHidden = false
          } else {
              manualContainerView.isHidden = true
          }
          
          manualBackButton.translatesAutoresizingMaskIntoConstraints = false
          manualBackButton.setTitle("< Back", for: .normal)
          manualBackButton.titleLabel?.font = UIFont(name: APP_FONT_SEMIBOLD, size: 13) ?? .systemFont(ofSize: 13, weight: .semibold)
          manualBackButton.setTitleColor(UIColor(named: "AppThemeColor") ?? .systemBlue, for: .normal)
          manualBackButton.isHidden = true
          manualBackButton.addTarget(self, action: #selector(manualBackTapped), for: .touchUpInside)
          
          manualHeaderLabel.translatesAutoresizingMaskIntoConstraints = false
          manualHeaderLabel.font = UIFont(name: APP_FONT_SEMIBOLD, size: 14) ?? .systemFont(ofSize: 14, weight: .semibold)
          manualHeaderLabel.textColor = UIColor(named: "AppTextColor") ?? .darkText
          manualHeaderLabel.text = "Select Country"
          
          let layout = UICollectionViewFlowLayout()
          layout.minimumInteritemSpacing = 8
          layout.minimumLineSpacing = 8
          layout.sectionInset = UIEdgeInsets(top: 8, left: 10, bottom: 10, right: 10)
          manualCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
          manualCollectionView.translatesAutoresizingMaskIntoConstraints = false
          manualCollectionView.backgroundColor = .white
          manualCollectionView.delegate = self
          manualCollectionView.dataSource = self
          manualCollectionView.register(ManualLocationGridCell.self, forCellWithReuseIdentifier: "ManualLocationGridCell")
          
          manualContainerView.addSubview(manualBackButton)
          manualContainerView.addSubview(manualHeaderLabel)
          manualContainerView.addSubview(manualCollectionView)
          self.view.insertSubview(manualContainerView, belowSubview: self.bottomView)
          
          let topAnchorTarget = self.searchView.bottomAnchor
          let bottomConstant: CGFloat
          if case .adSense = featureMode {
              bottomConstant = -78
          } else {
              bottomConstant = -10
          }
          
          NSLayoutConstraint.activate([
              manualContainerView.topAnchor.constraint(equalTo: topAnchorTarget, constant: 12),
              manualContainerView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 12),
              manualContainerView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -12),
              manualContainerView.bottomAnchor.constraint(lessThanOrEqualTo: self.bottomView.topAnchor, constant: bottomConstant),
              manualContainerView.heightAnchor.constraint(greaterThanOrEqualToConstant: 180),
              
              manualBackButton.topAnchor.constraint(equalTo: manualContainerView.topAnchor, constant: 10),
              manualBackButton.leadingAnchor.constraint(equalTo: manualContainerView.leadingAnchor, constant: 12),
              manualBackButton.heightAnchor.constraint(equalToConstant: 24),
              
              manualHeaderLabel.centerYAnchor.constraint(equalTo: manualBackButton.centerYAnchor),
              manualHeaderLabel.leadingAnchor.constraint(equalTo: manualBackButton.trailingAnchor, constant: 6),
              manualHeaderLabel.trailingAnchor.constraint(equalTo: manualContainerView.trailingAnchor, constant: -12),
              
              manualCollectionView.topAnchor.constraint(equalTo: manualBackButton.bottomAnchor, constant: 8),
              manualCollectionView.leadingAnchor.constraint(equalTo: manualContainerView.leadingAnchor),
              manualCollectionView.trailingAnchor.constraint(equalTo: manualContainerView.trailingAnchor),
              manualCollectionView.bottomAnchor.constraint(equalTo: manualContainerView.bottomAnchor)
          ])
          
          self.loadManualLevel(.country)
      }
      
      @objc private func manualBackTapped() {
          switch manualLevel {
          case .place:
              selectedManualDistrict = ""
              loadManualLevel(.district)
          case .district:
              selectedManualState = ""
              loadManualLevel(.state)
          case .state:
              selectedManualCountry = ""
              loadManualLevel(.country)
          case .country:
              break
          }
      }
      
      private func buildCountryItems() -> [ManualPlaceItem] {
          let managed = ADMIN_VIEW_MODEL.adminModel?.result.managedCountries ?? []
          if !managed.isEmpty {
              return managed.map { ManualPlaceItem(name: $0, lat: "", lon: "", country: $0, state: "", district: "", level: "country", formatted: $0, matchHow: "exact") }
          }
          let countries = ADMIN_VIEW_MODEL.productBeforeModel?.result.country ?? []
          return countries.compactMap { c in
              guard let name = c.countryName, !name.isEmpty else { return nil }
              return ManualPlaceItem(name: name, lat: "", lon: "", country: name, state: "", district: "", level: "country", formatted: name, matchHow: "exact")
          }
      }
      
      private func loadManualLevel(_ level: ManualLevel) {
          self.manualLevel = level
          self.manualBackButton.isHidden = (level == .country)
          switch level {
          case .country:
              manualHeaderLabel.text = "Select Country"
              manualItems = buildCountryItems()
              manualCollectionView.reloadData()
              if (ADMIN_VIEW_MODEL.adminModel?.result.managedCountries ?? []).isEmpty {
                  fetchOwnCountries { [weak self] remoteCountries in
                      guard let self = self, self.manualLevel == .country, !remoteCountries.isEmpty else { return }
                      self.manualItems = remoteCountries
                      self.manualCollectionView.reloadData()
                  }
              }
          case .state:
              manualHeaderLabel.text = selectedManualCountry
              fetchOwnStates(country: selectedManualCountry) { [weak self] items in
                  guard let self = self else { return }
                  if items.isEmpty {
                      self.applyManualSelection(locationText: self.selectedManualCountry, city: "", state: "", country: self.selectedManualCountry, lat: "", lon: "")
                  } else {
                      self.manualItems = items
                      self.manualCollectionView.reloadData()
                  }
              }
          case .district:
              manualHeaderLabel.text = "\(selectedManualState), \(selectedManualCountry)"
              fetchOwnCities(country: selectedManualCountry, state: selectedManualState) { [weak self] items in
                  guard let self = self else { return }
                  if items.isEmpty {
                      self.applyManualSelection(locationText: "\(self.selectedManualState), \(self.selectedManualCountry)", city: "", state: self.selectedManualState, country: self.selectedManualCountry, lat: "", lon: "")
                  } else {
                      self.manualItems = items
                      self.manualCollectionView.reloadData()
                  }
              }
          case .place:
              manualHeaderLabel.text = "\(selectedManualDistrict), \(selectedManualState)"
              fetchOwnLocalities(country: selectedManualCountry, state: selectedManualState, city: selectedManualDistrict) { [weak self] items in
                  guard let self = self else { return }
                  if items.isEmpty {
                      self.applyManualSelection(locationText: "\(self.selectedManualDistrict), \(self.selectedManualState), \(self.selectedManualCountry)", city: self.selectedManualDistrict, state: self.selectedManualState, country: self.selectedManualCountry, lat: "", lon: "")
                  } else {
                      self.manualItems = items
                      self.manualCollectionView.reloadData()
                  }
              }
          }
      }
      
      private func applyManualSelection(locationText: String, city: String, state: String, country: String, lat: String, lon: String) {
          self.city = city
          self.state = state
          self.country = country
          self.lat = lat
          self.long = lon
          self.locationString = locationText
          self.searchTextField.text = locationText
          self.searchTextField.resignFirstResponder()
          self.dropDown.hide()
          if lat.isEmpty || lon.isEmpty {
              CLGeocoder().geocodeAddressString(locationText) { [weak self] placemarks, _ in
                  if let coord = placemarks?.first?.location?.coordinate {
                      self?.lat = "\(coord.latitude)"
                      self?.long = "\(coord.longitude)"
                  }
              }
          }
      }
      
      private func showCustomSuggestions(_ items: [ManualPlaceItem]) {
          self.customSuggestions = items
          self.locationArray.removeAllObjects()
          for item in items {
              if !item.formatted.isEmpty {
                  self.locationArray.add(item.formatted)
              } else {
                  let label = [item.name, item.state, item.country].filter { !$0.isEmpty && $0 != item.name }
                  let display = label.isEmpty ? item.name : "\(item.name), \(label.joined(separator: ", "))"
                  self.locationArray.add(display)
              }
          }
          self.dropDown.anchorView = self.searchView
          self.dropDown.bottomOffset = CGPoint(x: 0, y:(self.dropDown.anchorView?.plainView.bounds.height ?? 45))
          self.dropDown.backgroundColor = .white
          self.dropDown.dataSource = self.locationArray as? [String] ?? []
          self.dropDown.selectionAction = { [weak self] (index: Int, display: String) in
              guard let self = self, index < self.customSuggestions.count else { return }
              let picked = self.customSuggestions[index]
              let levelLower = picked.level.lowercased()
              let resolvedCountry = picked.country.isEmpty ? (levelLower == "country" ? picked.name : "") : picked.country
              let resolvedState = picked.state.isEmpty ? (levelLower == "state" ? picked.name : "") : picked.state
              let resolvedCity: String
              if levelLower == "country" || levelLower == "state" {
                  resolvedCity = ""
              } else if !picked.district.isEmpty {
                  resolvedCity = picked.district
              } else {
                  resolvedCity = picked.name
              }
              self.applyManualSelection(locationText: display, city: resolvedCity, state: resolvedState, country: resolvedCountry.isEmpty ? picked.name : resolvedCountry, lat: picked.lat, lon: picked.lon)
          }
          self.dropDown.show()
      }

      private func queryOwnLocationAPI(query: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          let params: [String: Any] = ["query": query, "q": query]
          CallParsingFunction().postDataCall(subURl: LOC_SEARCH_URL, params: params, onSuccess: { response in
              let parsed = Self.parseGeoLocationJSON(rawObject: response.rawValue)
              if !parsed.isEmpty || CUSTOM_LOCATION_API_URL.isEmpty {
                  completion(parsed)
              } else {
                  self.queryCustomLocationAPI(query: query, completion: completion)
              }
          }) { _ in
              if !CUSTOM_LOCATION_API_URL.isEmpty {
                  self.queryCustomLocationAPI(query: query, completion: completion)
              } else {
                  completion([])
              }
          }
      }

      private func fetchOwnCountries(completion: @escaping ([ManualPlaceItem]) -> Void) {
          CallParsingFunction().postDataCall(subURl: LOC_COUNTRIES_URL, params: [:], onSuccess: { response in
              completion(Self.parseGeoLocationJSON(rawObject: response.rawValue))
          }) { _ in
              completion([])
          }
      }

      private func fetchOwnStates(country: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          CallParsingFunction().postDataCall(subURl: LOC_STATES_URL, params: ["country": country], onSuccess: { response in
              let items = Self.parseGeoLocationJSON(rawObject: response.rawValue)
              if !items.isEmpty {
                  completion(items)
              } else {
                  self.fetchCustomHierarchy(country: country, state: "", district: "", completion: completion)
              }
          }) { _ in
              self.fetchCustomHierarchy(country: country, state: "", district: "", completion: completion)
          }
      }

      private func fetchOwnCities(country: String, state: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          CallParsingFunction().postDataCall(subURl: LOC_CITIES_URL, params: ["country": country, "state": state], onSuccess: { response in
              let items = Self.parseGeoLocationJSON(rawObject: response.rawValue)
              if !items.isEmpty {
                  completion(items)
              } else {
                  self.fetchCustomHierarchy(country: country, state: state, district: "", completion: completion)
              }
          }) { _ in
              self.fetchCustomHierarchy(country: country, state: state, district: "", completion: completion)
          }
      }

      private func fetchOwnLocalities(country: String, state: String, city: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          if var components = URLComponents(string: LOC_CHILDREN_SITE_URL) {
              components.queryItems = [
                  URLQueryItem(name: "country", value: country),
                  URLQueryItem(name: "state", value: state),
                  URLQueryItem(name: "city", value: city),
                  URLQueryItem(name: "name", value: city),
                  URLQueryItem(name: "level", value: "city")
              ]
              if let url = components.url {
                  URLSession.shared.dataTask(with: url) { data, _, _ in
                      let items = Self.parseCustomLocationResponse(data: data)
                      DispatchQueue.main.async {
                          if !items.isEmpty {
                              completion(items)
                          } else {
                              self.fetchOwnChildrenPost(country: country, state: state, city: city, completion: completion)
                          }
                      }
                  }.resume()
                  return
              }
          }
          fetchOwnChildrenPost(country: country, state: state, city: city, completion: completion)
      }

      private func fetchOwnChildrenPost(country: String, state: String, city: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          let params: [String: Any] = ["country": country, "state": state, "city": city, "name": city, "level": "city"]
          CallParsingFunction().postDataCall(subURl: LOC_CHILDREN_URL, params: params, onSuccess: { response in
              let items = Self.parseGeoLocationJSON(rawObject: response.rawValue)
              if !items.isEmpty {
                  completion(items)
              } else {
                  self.fetchCustomHierarchy(country: country, state: state, district: city, completion: completion)
              }
          }) { _ in
              self.fetchCustomHierarchy(country: country, state: state, district: city, completion: completion)
          }
      }
      
      private func queryCustomLocationAPI(query: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          guard !CUSTOM_LOCATION_API_URL.isEmpty,
                let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                let url = URL(string: "\(CUSTOM_LOCATION_API_URL)?q=\(encoded)") else {
              completion([])
              return
          }
          URLSession.shared.dataTask(with: url) { data, _, _ in
              let parsed = Self.parseCustomLocationResponse(data: data)
              DispatchQueue.main.async { completion(parsed) }
          }.resume()
      }
      
      private func fetchCustomHierarchy(country: String, state: String, district: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          guard !CUSTOM_LOCATION_API_URL.isEmpty,
                var components = URLComponents(string: CUSTOM_LOCATION_API_URL) else {
              completion([])
              return
          }
          var queryItems = [URLQueryItem(name: "country", value: country)]
          if !state.isEmpty { queryItems.append(URLQueryItem(name: "state", value: state)) }
          if !district.isEmpty { queryItems.append(URLQueryItem(name: "district", value: district)) }
          components.queryItems = queryItems
          guard let url = components.url else { completion([]); return }
          URLSession.shared.dataTask(with: url) { data, _, _ in
              let parsed = Self.parseCustomLocationResponse(data: data)
              DispatchQueue.main.async { completion(parsed) }
          }.resume()
      }
      
      private static func parseCustomLocationResponse(data: Data?) -> [ManualPlaceItem] {
          guard let data = data,
                let raw = try? JSONSerialization.jsonObject(with: data) else {
              return []
          }
          return parseGeoLocationJSON(rawObject: raw)
      }

      private static func parseGeoLocationJSON(rawObject: Any) -> [ManualPlaceItem] {
          let array: [[String: Any]]
          if let list = rawObject as? [[String: Any]] {
              array = list
          } else if let dict = rawObject as? [String: Any],
                    let list = (dict["results"] ?? dict["result"] ?? dict["data"] ?? dict["countries"] ?? dict["states"] ?? dict["cities"] ?? dict["items"] ?? dict["predictions"]) as? [[String: Any]] {
              array = list
          } else {
              return []
          }
          return array.compactMap { entry in
              let name = (entry["name"] ?? entry["locality"] ?? entry["city"] ?? entry["place"] ?? entry["description"] ?? entry["district"] ?? entry["state"] ?? entry["country"]) as? String ?? ""
              let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
              guard !cleanName.isEmpty else { return nil }
              let latRaw = entry["lat"] ?? entry["latitude"]
              let lonRaw = entry["lon"] ?? entry["lng"] ?? entry["longitude"]
              let lat = latRaw != nil && !(latRaw is NSNull) ? "\(latRaw!)" : ""
              let lon = lonRaw != nil && !(lonRaw is NSNull) ? "\(lonRaw!)" : ""
              let country = (entry["country"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
              let state = (entry["state"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
              let district = (entry["city"] ?? entry["district"] ?? entry["locality"]) as? String ?? ""
              let level = (entry["level"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
              let formatted = (entry["formatted"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
              let matchHow = (entry["matchHow"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
              return ManualPlaceItem(name: cleanName, lat: lat, lon: lon, country: country, state: state, district: district.trimmingCharacters(in: .whitespacesAndNewlines), level: level, formatted: formatted, matchHow: matchHow)
          }
      }
      
      func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
          return manualItems.count
      }
      
      func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
          let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ManualLocationGridCell", for: indexPath) as! ManualLocationGridCell
          cell.titleLabel.text = manualItems[indexPath.item].name
          return cell
      }
      
      func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
          guard indexPath.item < manualItems.count else { return }
          let item = manualItems[indexPath.item]
          switch manualLevel {
          case .country:
              selectedManualCountry = item.name
              loadManualLevel(.state)
          case .state:
              selectedManualState = item.name
              loadManualLevel(.district)
          case .district:
              selectedManualDistrict = item.name
              loadManualLevel(.place)
          case .place:
              let fullText = [item.name, selectedManualDistrict, selectedManualState, selectedManualCountry].filter { !$0.isEmpty }.joined(separator: ", ")
              applyManualSelection(locationText: fullText, city: item.name, state: selectedManualState, country: selectedManualCountry, lat: item.lat, lon: item.lon)
          }
      }
      
      func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
          let width = max(120, (collectionView.bounds.width - 28) / 2)
          return CGSize(width: width, height: 38)
      }
  }

  private class ManualLocationGridCell: UICollectionViewCell {
      let titleLabel = UILabel()
      override init(frame: CGRect) {
          super.init(frame: frame)
          contentView.backgroundColor = .white
          contentView.layer.cornerRadius = 6
          contentView.layer.borderWidth = 1
          contentView.layer.borderColor = UIColor(white: 0.85, alpha: 1).cgColor
          titleLabel.translatesAutoresizingMaskIntoConstraints = false
          titleLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
          titleLabel.textColor = .darkText
          titleLabel.textAlignment = .center
          titleLabel.numberOfLines = 1
          contentView.addSubview(titleLabel)
          NSLayoutConstraint.activate([
              titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 6),
              titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6),
              titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
          ])
      }
      required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  }
