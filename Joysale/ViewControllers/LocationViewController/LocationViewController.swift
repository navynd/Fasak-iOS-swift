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
      let countryCode: String
      let state: String
      let district: String
      let level: String
      let formatted: String
      let matchHow: String
      let childrenCount: Int?

      init(name: String, lat: String = "", lon: String = "", country: String = "", countryCode: String = "", state: String = "", district: String = "", level: String = "", formatted: String = "", matchHow: String = "", childrenCount: Int? = nil) {
          self.name = name
          self.lat = lat
          self.lon = lon
          self.country = country
          self.countryCode = countryCode
          self.state = state
          self.district = district
          self.level = level
          self.formatted = formatted
          self.matchHow = matchHow
          self.childrenCount = childrenCount
      }

      /// True when the item can drill down further.
      /// If the API explicitly returned `children == 0` / `has_children == false`, returns false (no chevron).
      /// If omitted (`nil`), defaults to true so fallback responses stay navigable.
      var hasChildItems: Bool {
          guard let count = childrenCount else { return true }
          return count > 0
      }

      var isStrongMatch: Bool {
          let mh = matchHow.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
          return ["leading", "exact", "prefix", "phrase", "exact_phrase", "token", "startswith"].contains(mh)
      }

      var displayName: String {
          for candidate in [name, district, state, country] where !candidate.isEmpty {
              return candidate
          }
          return ""
      }

      var countryValue: String {
          return country.isEmpty ? displayName : country
      }

      var stateValue: String {
          return state.isEmpty ? displayName : state
      }

      var cityValue: String {
          return district.isEmpty ? displayName : district
      }

      func isRelevantMatch(for query: String) -> Bool {
          let mh = matchHow.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
          if mh == "fuzzy" || mh == "weak" || mh == "partial" {
              return false
          }
          if isStrongMatch {
              return true
          }
          let normalizedQuery = Self.normalizeSearchText(query)
          let haystack = Self.normalizeSearchText([formatted, name, district, state, country].filter { !$0.isEmpty }.joined(separator: " "))
          guard !normalizedQuery.isEmpty, !haystack.isEmpty else { return false }
          if haystack.contains(normalizedQuery) {
              return true
          }
          let primary = normalizedQuery.split(separator: " ").first.map(String.init) ?? normalizedQuery
          return primary.count >= 3 && (haystack.hasPrefix(primary) || haystack.contains(" " + primary))
      }

      private static func normalizeSearchText(_ value: String) -> String {
          let lower = value.lowercased()
          let replaced = lower.replacingOccurrences(of: "[^a-z0-9]+", with: " ", options: .regularExpression)
          return replaced.trimmingCharacters(in: .whitespacesAndNewlines)
              .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
      }
  }
  
  protocol customLocationDelegate {
    func locationAct(city: String, state: String, country: String, countryCode: String, lat: String, long: String, location: String)

  }
class LocationViewController: UIViewController, UITextFieldDelegate {
    @IBOutlet weak var markerButton: UIButton!
    @IBOutlet weak var currentLocationButton: UIButton!
    @IBOutlet weak var currentLocationView: UIView!
    @IBOutlet weak var mapView: UIView!
    private var googleMapView: GMSMapView?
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
    var session_token: GMSAutocompleteSessionToken?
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
    private var selectedManualCountryCode = ""
    private var selectedManualState = ""
    private var selectedManualDistrict = ""
    private var manualItems: [ManualPlaceItem] = []
    private var countriesCache: [ManualPlaceItem] = []
    private var statesCache: [ManualPlaceItem] = []
    private var citiesCache: [ManualPlaceItem] = []
    private var placesCache: [ManualPlaceItem] = []
    private var countriesFetched = false
    private var hierarchyRequestId = 0
    private var locationSearchRequestId = 0
    private var manualBackdropView = UIView()
    private var manualContainerView = UIView()
    private var manualCardShadowView = UIView()
    private var manualBreadcrumbView = UIView()
    private var manualBreadcrumbHeightConstraint: NSLayoutConstraint?
    private var manualBreadcrumbLabel = UILabel()
    private var manualBackButton = UIButton(type: .system)
    private var manualSectionHeaderView = UIView()
    private var manualSectionHeaderHeightConstraint: NSLayoutConstraint?
    private var manualSectionIconLabel = UILabel()
    private var manualSectionTitleLabel = UILabel()
    private var manualSpinner = UIActivityIndicatorView(style: .medium)
    private var manualEmptyLabel = UILabel()
    private var manualTableView = UITableView(frame: .zero, style: .plain)
    private var manualCardHeightConstraint: NSLayoutConstraint?
    private var customSearchWorkItem: DispatchWorkItem?
    private var customSuggestions: [ManualPlaceItem] = []
    private struct SearchLocationRow {
        let display: String
        let ownItem: ManualPlaceItem?
        let googlePlaceID: String?
    }
    private var searchResultRows: [SearchLocationRow] = []
    private var isShowingSearchResults = false
    private var searchClearButton: UIButton?
    private var recentLocations: [RecentLocationEntry] = []
    private static let recentLocationsDefaultsKey = "FASAK_RECENT_LOCATIONS_V1"
    private let maxRecentLocations = 3
    private let fasakGreyBackground = UIColor(red: 0.835, green: 0.847, blue: 0.863, alpha: 1.0) // #D5D8DC
    private let fasakBreadcrumbBg = UIColor(red: 0.957, green: 0.961, blue: 0.969, alpha: 1.0) // #F4F5F7
    private let fasakNavy = UIColor(red: 0.114, green: 0.216, blue: 0.278, alpha: 1.0) // #1D3747

    private struct RecentLocationEntry: Codable {
        let location: String
        let city: String
        let state: String
        let country: String
        let countryCode: String
        let lat: String
        let lon: String
    }
    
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
        self.loadRecentLocations()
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
        self.view.backgroundColor = .white

        // Style bottom bar buttons to match screenshot
        self.bottomView.backgroundColor = .white
        self.bottomView.layer.shadowColor = UIColor.black.cgColor
        self.bottomView.layer.shadowOpacity = 0.08
        self.bottomView.layer.shadowOffset = CGSize(width: 0, height: -2)
        self.bottomView.layer.shadowRadius = 4
        self.bottomView.layer.masksToBounds = false

        self.removeLocationButton.backgroundColor = .white
        self.removeLocationButton.layer.cornerRadius = 6
        self.removeLocationButton.layer.borderWidth = 1.2
        self.removeLocationButton.layer.borderColor = fasakNavy.cgColor
        self.removeLocationButton.setTitleColor(UIColor(red: 0.20, green: 0.20, blue: 0.20, alpha: 1.0), for: .normal)
        self.removeLocationButton.titleLabel?.font = UIFont(name: APP_FONT_SEMIBOLD, size: 15) ?? .systemFont(ofSize: 15, weight: .semibold)
        self.removeLocationButton.setTitle(getLanguage["remove_location"] ?? "Remove Location", for: .normal)

        self.setLocationButton.backgroundColor = fasakNavy
        self.setLocationButton.layer.cornerRadius = 6
        self.setLocationButton.setTitleColor(.white, for: .normal)
        self.setLocationButton.titleLabel?.font = UIFont(name: APP_FONT_SEMIBOLD, size: 15) ?? .systemFont(ofSize: 15, weight: .semibold)
        self.setLocationButton.setTitle(getLanguage["set_gps_location"] ?? "Set GPS location", for: .normal)

        if self.viewType == "chat" {
            self.setLocationButton.setTitle(getLanguage["share_your_location"] ?? "Share your location", for: .normal)
            self.removeLocationButton.isHidden = true
        } else if self.viewType == "profile" || self.viewType == "addProduct" {
            self.setLocationButton.setTitle(getLanguage["set_location"] ?? "Set Location", for: .normal)
            self.removeLocationButton.isHidden = true
        }

        // Match exact screenshot search bar: single white rounded card with small magnifying glass left,
        // editable UITextField with placeholder + grey clear (×) button while editing, and compact red pin inside right.
        self.searchView.backgroundColor = .white
        self.searchView.layer.cornerRadius = 12
        self.searchView.layer.shadowColor = UIColor.black.cgColor
        self.searchView.layer.shadowOffset = CGSize(width: 0, height: 2)
        self.searchView.layer.shadowOpacity = 0.12
        self.searchView.layer.shadowRadius = 6
        self.searchView.layer.masksToBounds = false
        self.NewlocationView.isHidden = true

        let placeholderText = getLanguage["search_location_placeholder"] ?? "Search the Location or Places or City"
        self.searchTextField.textColor = UIColor(named: "appblackcolor") ?? UIColor(red: 0.20, green: 0.20, blue: 0.20, alpha: 1.0)
        self.searchTextField.tintColor = UIColor(red: 0.0, green: 0.48, blue: 1.0, alpha: 1.0)
        self.searchTextField.font = UIFont(name: APP_FONT_REGULAR, size: 15) ?? .systemFont(ofSize: 15)
        self.searchTextField.placeholder = placeholderText
        self.searchTextField.attributedPlaceholder = NSAttributedString(
            string: placeholderText,
            attributes: [.foregroundColor: UIColor(red: 0.62, green: 0.62, blue: 0.62, alpha: 1.0)]
        )
        self.searchTextField.rightView = nil
        self.searchTextField.rightViewMode = .never
        self.searchTextField.clearButtonMode = .never
        self.searchTextField.addTarget(self, action: #selector(searchTextDidChange(_:)), for: .editingChanged)

        // Add clear (⊗) button (visible whenever text is non-empty, even after keyboard dismisses)
        // and compact 20×20 red teardrop pin inside the searchView stackView.
        if let stack = self.searchTextField.superview as? UIStackView {
            stack.spacing = 10
            if let searchIcon = stack.arrangedSubviews.first as? UIImageView {
                for c in searchIcon.constraints where c.firstAttribute == .width || c.firstAttribute == .height {
                    c.constant = 18
                }
            }
            if stack.arrangedSubviews.first(where: { $0.tag == 9100 }) == nil {
                let clearBtn = UIButton(type: .system)
                clearBtn.tag = 9100
                clearBtn.translatesAutoresizingMaskIntoConstraints = false
                if #available(iOS 13.0, *) {
                    let cfg = UIImage.SymbolConfiguration(pointSize: 16, weight: .regular)
                    clearBtn.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: cfg), for: .normal)
                } else {
                    clearBtn.setTitle("⊗", for: .normal)
                }
                clearBtn.tintColor = UIColor(red: 0.74, green: 0.74, blue: 0.76, alpha: 1.0)
                clearBtn.isHidden = true
                clearBtn.addTarget(self, action: #selector(clearSearchButtonTapped), for: .touchUpInside)
                NSLayoutConstraint.activate([
                    clearBtn.widthAnchor.constraint(equalToConstant: 20),
                    clearBtn.heightAnchor.constraint(equalToConstant: 20)
                ])
                stack.addArrangedSubview(clearBtn)
                self.searchClearButton = clearBtn
            }
            if stack.arrangedSubviews.first(where: { $0.tag == 9101 }) == nil {
                let pinBtn = UIButton(type: .custom)
                pinBtn.tag = 9101
                pinBtn.translatesAutoresizingMaskIntoConstraints = false
                pinBtn.imageView?.contentMode = .scaleAspectFit
                pinBtn.setImage(UIImage(named: "locationGreen")?.withRenderingMode(.alwaysOriginal), for: .normal)
                pinBtn.addTarget(self, action: #selector(NewLocationAct(_:)), for: .touchUpInside)
                NSLayoutConstraint.activate([
                    pinBtn.widthAnchor.constraint(equalToConstant: 20),
                    pinBtn.heightAnchor.constraint(equalToConstant: 20)
                ])
                stack.addArrangedSubview(pinBtn)
            }
        }

        self.advertisingLabel.config(color: UIColor(named: "headercolor") ?? .black, font: UIFont(name: APP_FONT_REGULAR, size: 20), align: .center, text: "Advertise")
        advertisingLabel.numberOfLines = 2
        
        self.searchTextField.inputAccessoryView = nil
        self.searchTextField.returnKeyType = .default
        self.searchTextField.keyboardType = .default
        self.searchTextField.isUserInteractionEnabled = true
        
        self.setupFeatureView()
        self.setupManualSelectionView()
        self.setupAutocompleteIfAllowed()
        
        if !self.locationString.isEmpty && self.locationString.lowercased() != "worldwide" && self.locationString.lowercased() != CURRENT_LOCATION.lowercased() {
            self.searchTextField.text = self.locationString
        }
        self.updateClearButtonVisibility()
        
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
        self.adImageView.isHidden = true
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
        // Never instantiate or show live Google Maps unless explicit Google Maps mode + Option 2 + SDK initialized
        guard case .googleMaps = featureMode, GOOGLE_PLACES_SDK_INITIALIZED else {
            self.mapView.isHidden = true
            self.markerButton.isHidden = true
            return
        }
        let gMap = ensureGoogleMapView()
        self.mapView.isHidden = false
        self.markerButton.isHidden = true
        if checkLocationPermission() {
            self.currentLocationView.darkElevationEffect()
            gMap.isMyLocationEnabled = true
            gMap.delegate = self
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
    private func ensureGoogleMapView() -> GMSMapView {
        if let existing = googleMapView {
            return existing
        }
        let gMap = GMSMapView(frame: mapView.bounds)
        gMap.translatesAutoresizingMaskIntoConstraints = false
        gMap.delegate = self
        mapView.addSubview(gMap)
        NSLayoutConstraint.activate([
            gMap.topAnchor.constraint(equalTo: mapView.topAnchor),
            gMap.bottomAnchor.constraint(equalTo: mapView.bottomAnchor),
            gMap.leadingAnchor.constraint(equalTo: mapView.leadingAnchor),
            gMap.trailingAnchor.constraint(equalTo: mapView.trailingAnchor)
        ])
        googleMapView = gMap
        return gMap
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
                self.saveRecentLocation(location: trimmedText, city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, lon: self.long)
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
                        self.saveRecentLocation(location: trimmedText, city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, lon: self.long)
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
    
    private func updateClearButtonVisibility(for text: String? = nil) {
        let value = text ?? self.searchTextField.text ?? ""
        self.searchClearButton?.isHidden = value.isEmpty
    }

    @objc private func searchTextDidChange(_ textField: UITextField) {
        self.updateClearButtonVisibility(for: textField.text)
    }

    @objc private func clearSearchButtonTapped() {
        self.searchTextField.text = ""
        self.updateClearButtonVisibility(for: "")
        customSearchWorkItem?.cancel()
        locationSearchRequestId += 1
        self.city = ""
        self.state = ""
        self.country = ""
        self.lat = ""
        self.long = ""
        self.clearInlineSearchResults()
        self.showManualCard()
        self.searchTextField.becomeFirstResponder()
    }

    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if !hasClearedForEditing {
            hasClearedForEditing = true
            textField.text = ""
        }
        self.updateClearButtonVisibility(for: textField.text)
        if (ADMIN_VIEW_MODEL.adminModel?.result.locationApiType ?? 1) != 1, GOOGLE_PLACES_SDK_INITIALIZED {
            self.session_token = GMSAutocompleteSessionToken.init()
            self.fetcher?.provide(self.session_token)
        }
        self.locationManager.stopUpdatingLocation()
        locationManager.stopMonitoringSignificantLocationChanges()
        self.dropDown.hide()
        self.showManualCard()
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
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        customSearchWorkItem?.cancel()
        locationSearchRequestId += 1
        self.city = ""
        self.state = ""
        self.country = ""
        self.lat = ""
        self.long = ""
        self.clearInlineSearchResults()
        self.showManualCard()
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
        self.updateClearButtonVisibility(for: currentText)
        self.handleLocationSearchInput(currentText)
        return true
    }
    func searchForRide(textField:UITextField)  {
        textField.resignFirstResponder()
    }
    
    private func handleLocationSearchInput(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        customSearchWorkItem?.cancel()
        locationSearchRequestId += 1
        self.dropDown.hide()

        // Match screenshot ("Ha" = 2 chars shows Own API results immediately).
        // Clearing back below 2 chars restores Recent Locations + All Region (matching Android).
        guard trimmed.count >= 2 else {
            self.clearInlineSearchResults()
            return
        }

        let locationApiType = ADMIN_VIEW_MODEL.adminModel?.result.locationApiType ?? 1
        if locationApiType == 0 {
            self.clearInlineSearchResults()
            return
        }

        let isOption1 = (locationApiType == 1)
        let requestId = locationSearchRequestId
        self.showManualCard()
        self.isShowingSearchResults = true
        self.searchResultRows = []
        self.customSuggestions = []
        self.manualBreadcrumbView.isHidden = true
        self.manualBreadcrumbHeightConstraint?.constant = 0
        self.manualSectionHeaderView.isHidden = true
        self.manualSectionHeaderHeightConstraint?.constant = 0
        self.manualEmptyLabel.isHidden = true
        self.updateManualCardHeight()
        self.manualTableView.reloadData()
        self.setManualLoading(true)

        let work = DispatchWorkItem { [weak self] in
            self?.queryOwnLocationAPI(query: trimmed) { [weak self] items in
                guard let self = self, requestId == self.locationSearchRequestId else { return }
                let relevantItems = items.filter { $0.isRelevantMatch(for: trimmed) }
                if !relevantItems.isEmpty {
                    // Own API returned relevant results -> Google API is skipped (Android LocationHandlerUtils rule)
                    self.setManualLoading(false)
                    self.showInlineOwnSearchResults(relevantItems)
                } else if isOption1 {
                    // Option 1 (Own Data API only): NEVER call Google API
                    self.setManualLoading(false)
                    if !items.isEmpty {
                        self.showInlineOwnSearchResults(items)
                    } else {
                        let pool = self.countriesCache.isEmpty ? self.buildCountryItems() : self.countriesCache
                        let localMatches = pool.filter { $0.displayName.localizedCaseInsensitiveContains(trimmed) }
                        self.showInlineOwnSearchResults(localMatches)
                    }
                } else if trimmed.count >= 3 && GOOGLE_PLACES_SDK_INITIALIZED {
                    // Option 2 fallback: Google Places is called ONLY when query >= 3 chars AND Own API returned no relevant match
                    self.fetcher?.sourceTextHasChanged(trimmed)
                } else {
                    self.setManualLoading(false)
                    self.showInlineOwnSearchResults(items)
                }
            }
        }
        customSearchWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22, execute: work)
    }

    private func formatOwnSearchRowText(_ item: ManualPlaceItem) -> String {
        if !item.formatted.isEmpty {
            return item.formatted.replacingOccurrences(of: ",", with: ", ").replacingOccurrences(of: ",  ", with: ", ")
        }
        var seen = Set<String>()
        var parts: [String] = []
        for raw in [item.displayName, item.district, item.state, item.country] {
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            let key = trimmed.lowercased()
            if !seen.contains(key) {
                seen.insert(key)
                parts.append(trimmed)
            }
        }
        return parts.joined(separator: ", ")
    }

    private func showInlineOwnSearchResults(_ items: [ManualPlaceItem]) {
        var seen = Set<String>()
        var rows: [SearchLocationRow] = []
        for item in items {
            let display = formatOwnSearchRowText(item)
            let key = display.lowercased()
            guard !display.isEmpty, !seen.contains(key) else { continue }
            seen.insert(key)
            rows.append(SearchLocationRow(display: display, ownItem: item, googlePlaceID: nil))
        }
        self.customSuggestions = items
        self.searchResultRows = rows
        self.isShowingSearchResults = true
        self.manualBreadcrumbView.isHidden = true
        self.manualBreadcrumbHeightConstraint?.constant = 0
        self.manualSectionHeaderView.isHidden = true
        self.manualSectionHeaderHeightConstraint?.constant = 0
        self.manualEmptyLabel.isHidden = !rows.isEmpty
        self.updateManualCardHeight()
        self.manualTableView.reloadData()
        self.manualTableView.setContentOffset(.zero, animated: false)
    }

    private func clearInlineSearchResults() {
        self.isShowingSearchResults = false
        self.searchResultRows = []
        self.customSuggestions = []
        self.setManualLoading(false)
        let isCountryLevel = (manualLevel == .country)
        self.manualBreadcrumbView.isHidden = isCountryLevel
        self.manualBreadcrumbHeightConstraint?.constant = isCountryLevel ? 0 : 42
        self.manualSectionHeaderView.isHidden = isCountryLevel
        self.manualSectionHeaderHeightConstraint?.constant = isCountryLevel ? 0 : 48
        self.manualEmptyLabel.isHidden = !manualItems.isEmpty
        self.updateManualCardHeight()
        self.manualTableView.reloadData()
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
        if case .googleMaps = self.featureMode, GOOGLE_PLACES_SDK_INITIALIZED {
            let camera = GMSCameraPosition.camera(withLatitude: (location.coordinate.latitude), longitude: (location.coordinate.longitude), zoom: 16.0)
            self.ensureGoogleMapView().animate(to: camera)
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
                let savedText = self.searchTextField.text ?? ""
                self.saveRecentLocation(location: savedText, city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, lon: self.long)
                self.delegate?.locationAct(city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, long: self.long, location: savedText)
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
                    if GOOGLE_PLACES_SDK_INITIALIZED {
                        self.mapView.isHidden = false
                        self.markerButton.isHidden = false
                        self.ensureGoogleMapView().animate(to: camera)
                    } else {
                        self.mapView.isHidden = true
                        self.markerButton.isHidden = true
                    }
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
        self.setManualLoading(false)
        if self.isShowingSearchResults {
            self.showInlineOwnSearchResults([])
        }
    }
    
    func didAutocomplete(with predictions: [GMSAutocompletePrediction]) {
        // Only invoked in Option 2 fallback (query >= 3 chars AND Own API had no relevant match).
        // Render predictions inside the same floating card instead of DropDown popup.
        self.activePredictions = predictions
        self.setManualLoading(false)
        var seen = Set<String>()
        var rows: [SearchLocationRow] = []
        for prediction in predictions {
            let text = prediction.attributedFullText.string
            let key = text.lowercased()
            guard !text.isEmpty, !seen.contains(key) else { continue }
            seen.insert(key)
            rows.append(SearchLocationRow(display: text, ownItem: nil, googlePlaceID: prediction.placeID))
        }
        self.searchResultRows = rows
        self.isShowingSearchResults = true
        self.manualBreadcrumbView.isHidden = true
        self.manualBreadcrumbHeightConstraint?.constant = 0
        self.manualSectionHeaderView.isHidden = true
        self.manualSectionHeaderHeightConstraint?.constant = 0
        self.manualEmptyLabel.isHidden = !rows.isEmpty
        self.updateManualCardHeight()
        self.manualTableView.reloadData()
        self.manualTableView.setContentOffset(.zero, animated: false)
    }
    
    /// Fetches only coordinate, addressComponents, and formattedAddress using the active session token
    /// so Google Places bills a single session and omits costly atmosphere/contact fields.
    private func fetchPlaceDetailsWithSessionToken(placeID: String, displayText: String, finishOnSuccess: Bool = false) {
        guard let placesClient = self.placesClient else { return }
        if finishOnSuccess { setManualLoading(true) }
        let fields = GMSPlaceField(rawValue: GMSPlaceField.coordinate.rawValue | GMSPlaceField.addressComponents.rawValue | GMSPlaceField.formattedAddress.rawValue)
        placesClient.fetchPlace(fromPlaceID: placeID, placeFields: fields, sessionToken: self.session_token) { [weak self] place, error in
            guard let self = self else { return }
            if finishOnSuccess { self.setManualLoading(false) }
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
            if finishOnSuccess {
                self.saveRecentLocation(location: displayText, city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, lon: self.long)
                self.delegate?.locationAct(city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, long: self.long, location: displayText)
                self.navigationController?.popViewController(animated: true)
                return
            }
            if case .googleMaps = self.featureMode, GOOGLE_PLACES_SDK_INITIALIZED {
                let camera = GMSCameraPosition.camera(withLatitude: place.coordinate.latitude, longitude: place.coordinate.longitude, zoom: 16.0)
                self.mapView.isHidden = false
                self.markerButton.isHidden = false
                self.ensureGoogleMapView().animate(to: camera)
            }
            self.setLocationButton.isUserInteractionEnabled = true
        }
    }

  }

  // MARK: - Manual Hierarchical Selection (All Region: Country -> State -> District -> Place) & Custom IP API
  extension LocationViewController: UITableViewDataSource, UITableViewDelegate {

      private func setupManualSelectionView() {
          // Deactivate XIB required constraints linking searchView to hidden NewlocationView (`LNC-3f-GO0`) and old 15pt leading (`ZmU-Zq-nGC`)
          // so searchView, the region card, and the footer buttons all share exact symmetric 16pt left/right margins.
          for constraint in self.view.constraints {
              let touchesSearchLeading = (constraint.firstItem as? UIView === self.searchView && constraint.firstAttribute == .leading)
                  || (constraint.secondItem as? UIView === self.searchView && constraint.secondAttribute == .leading)
              let touchesHiddenPin = (constraint.firstItem as? UIView === self.NewlocationView && constraint.secondItem as? UIView === self.searchView)
                  || (constraint.firstItem as? UIView === self.searchView && constraint.secondItem as? UIView === self.NewlocationView)
              if touchesSearchLeading || touchesHiddenPin {
                  constraint.isActive = false
              }
          }
          // Equalize internal search bar horizontal padding: 14pt left (magnifying glass) == 14pt right (red pin)
          for constraint in self.searchView.constraints {
              if constraint.firstAttribute == .leading || constraint.secondAttribute == .leading
                  || constraint.firstAttribute == .trailing || constraint.secondAttribute == .trailing {
                  constraint.constant = 14
              }
          }
          // Align bottom footer buttons to the same 16pt left/right margins as searchView and the region card
          for constraint in self.bottomView.constraints {
              if constraint.firstAttribute == .leading || constraint.secondAttribute == .leading
                  || constraint.firstAttribute == .trailing || constraint.secondAttribute == .trailing {
                  constraint.constant = 16
              }
          }
          NSLayoutConstraint.activate([
              self.searchView.leadingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
              self.searchView.trailingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
              self.searchView.heightAnchor.constraint(equalToConstant: 48)
          ])

          // Dimmed grey backdrop behind the floating region card (visible only while card is open, matching old Fasak)
          manualBackdropView.translatesAutoresizingMaskIntoConstraints = false
          manualBackdropView.backgroundColor = UIColor.black.withAlphaComponent(0.18)
          manualBackdropView.isHidden = true
          manualBackdropView.alpha = 0
          let backdropTap = UITapGestureRecognizer(target: self, action: #selector(hideManualCard))
          manualBackdropView.addGestureRecognizer(backdropTap)
          self.view.insertSubview(manualBackdropView, belowSubview: self.searchView)
          NSLayoutConstraint.activate([
              manualBackdropView.topAnchor.constraint(equalTo: self.view.topAnchor),
              manualBackdropView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
              manualBackdropView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
              manualBackdropView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
          ])

          // Soft shadow wrapper around the rounded white card
          manualCardShadowView.translatesAutoresizingMaskIntoConstraints = false
          manualCardShadowView.backgroundColor = .clear
          manualCardShadowView.layer.shadowColor = UIColor.black.cgColor
          manualCardShadowView.layer.shadowOpacity = 0.12
          manualCardShadowView.layer.shadowOffset = CGSize(width: 0, height: 4)
          manualCardShadowView.layer.shadowRadius = 12
          manualCardShadowView.layer.masksToBounds = false

          manualContainerView.translatesAutoresizingMaskIntoConstraints = false
          manualContainerView.backgroundColor = .white
          manualContainerView.layer.cornerRadius = 16
          manualContainerView.clipsToBounds = true

          // Start hidden so Screenshot 1 shows the clean screen; opens when user taps search bar (Screenshot 2)
          manualCardShadowView.isHidden = true
          manualContainerView.isHidden = true

          // Row 1: Breadcrumb bar (soft grey #F4F5F7, hidden on Country level, visible on States/Cities/Localities)
          manualBreadcrumbView.translatesAutoresizingMaskIntoConstraints = false
          manualBreadcrumbView.backgroundColor = fasakBreadcrumbBg
          manualBreadcrumbView.clipsToBounds = true

          manualBackButton.translatesAutoresizingMaskIntoConstraints = false
          if #available(iOS 13.0, *) {
              let cfg = UIImage.SymbolConfiguration(pointSize: 13, weight: .bold)
              manualBackButton.setImage(UIImage(systemName: "chevron.left", withConfiguration: cfg), for: .normal)
          }
          manualBackButton.setTitle(" Back", for: .normal)
          manualBackButton.setTitleColor(fasakNavy, for: .normal)
          manualBackButton.tintColor = fasakNavy
          manualBackButton.titleLabel?.font = UIFont(name: APP_FONT_BOLD, size: 15) ?? .systemFont(ofSize: 15, weight: .bold)
          manualBackButton.contentEdgeInsets = UIEdgeInsets(top: 4, left: 0, bottom: 4, right: 4)
          manualBackButton.setContentHuggingPriority(.required, for: .horizontal)
          manualBackButton.setContentCompressionResistancePriority(.required, for: .horizontal)
          manualBackButton.addTarget(self, action: #selector(manualBackTapped), for: .touchUpInside)

          manualBreadcrumbLabel.translatesAutoresizingMaskIntoConstraints = false
          manualBreadcrumbLabel.font = UIFont(name: APP_FONT_SEMIBOLD, size: 14) ?? .systemFont(ofSize: 14, weight: .semibold)
          manualBreadcrumbLabel.textColor = UIColor(red: 0.24, green: 0.24, blue: 0.24, alpha: 1.0)
          manualBreadcrumbLabel.lineBreakMode = .byTruncatingTail
          manualBreadcrumbLabel.numberOfLines = 1

          let breadcrumbDivider = UIView()
          breadcrumbDivider.translatesAutoresizingMaskIntoConstraints = false
          breadcrumbDivider.backgroundColor = UIColor(red: 0.89, green: 0.90, blue: 0.92, alpha: 1.0)

          manualBreadcrumbView.addSubview(manualBackButton)
          manualBreadcrumbView.addSubview(manualBreadcrumbLabel)
          manualBreadcrumbView.addSubview(breadcrumbDivider)

          // Row 2: Fixed section header (used on States / Cities / Localities; on Country level headers scroll inside tableView with Recent Locations)
          let sectionHeaderView = manualSectionHeaderView
          sectionHeaderView.translatesAutoresizingMaskIntoConstraints = false
          sectionHeaderView.backgroundColor = .white
          sectionHeaderView.clipsToBounds = true

          manualSectionIconLabel.translatesAutoresizingMaskIntoConstraints = false
          manualSectionIconLabel.font = UIFont.systemFont(ofSize: 20)
          manualSectionIconLabel.textAlignment = .center
          manualSectionIconLabel.text = "🌐"

          manualSectionTitleLabel.translatesAutoresizingMaskIntoConstraints = false
          manualSectionTitleLabel.font = UIFont(name: APP_FONT_BOLD, size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
          manualSectionTitleLabel.textColor = UIColor(red: 0.20, green: 0.20, blue: 0.20, alpha: 1.0)
          manualSectionTitleLabel.text = getLanguage["all_region"] ?? "All Region"

          manualSpinner.translatesAutoresizingMaskIntoConstraints = false
          manualSpinner.hidesWhenStopped = true
          manualSpinner.color = fasakNavy

          let headerDivider = UIView()
          headerDivider.translatesAutoresizingMaskIntoConstraints = false
          headerDivider.backgroundColor = UIColor(red: 0.90, green: 0.91, blue: 0.92, alpha: 1.0)

          manualTableView.translatesAutoresizingMaskIntoConstraints = false
          manualTableView.backgroundColor = .white
          manualTableView.dataSource = self
          manualTableView.delegate = self
          manualTableView.separatorStyle = .singleLine
          manualTableView.separatorColor = UIColor(red: 0.90, green: 0.91, blue: 0.92, alpha: 1.0)
          manualTableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
          manualTableView.rowHeight = 52
          manualTableView.alwaysBounceVertical = true
          manualTableView.keyboardDismissMode = .onDrag
          manualTableView.tableFooterView = UIView()
          if #available(iOS 15.0, *) {
              manualTableView.sectionHeaderTopPadding = 0
          }
          manualTableView.register(ManualLocationRowCell.self, forCellReuseIdentifier: "ManualLocationRowCell")
          manualTableView.register(RecentLocationRowCell.self, forCellReuseIdentifier: "RecentLocationRowCell")
          manualTableView.register(SearchLocationResultCell.self, forCellReuseIdentifier: "SearchLocationResultCell")

          manualEmptyLabel.translatesAutoresizingMaskIntoConstraints = false
          manualEmptyLabel.font = UIFont(name: APP_FONT_REGULAR, size: 15) ?? .systemFont(ofSize: 15)
          manualEmptyLabel.textColor = UIColor(white: 0.50, alpha: 1.0)
          manualEmptyLabel.textAlignment = .center
          manualEmptyLabel.text = getLanguage["no_locations_found"] ?? "No locations found"
          manualEmptyLabel.isHidden = true

          sectionHeaderView.addSubview(manualSectionIconLabel)
          sectionHeaderView.addSubview(manualSectionTitleLabel)
          sectionHeaderView.addSubview(manualSpinner)
          sectionHeaderView.addSubview(headerDivider)

          manualContainerView.addSubview(manualBreadcrumbView)
          manualContainerView.addSubview(sectionHeaderView)
          manualContainerView.addSubview(manualTableView)
          manualContainerView.addSubview(manualEmptyLabel)
          manualCardShadowView.addSubview(manualContainerView)
          self.view.insertSubview(manualCardShadowView, aboveSubview: manualBackdropView)
          self.view.bringSubviewToFront(self.searchView)
          self.view.bringSubviewToFront(self.bottomView)

          let bottomConstant: CGFloat
          if case .adSense = featureMode {
              bottomConstant = -78
          } else {
              bottomConstant = -18
          }

          let preferredHeight = manualCardShadowView.heightAnchor.constraint(equalToConstant: 468)
          preferredHeight.priority = .defaultHigh
          self.manualCardHeightConstraint = preferredHeight

          let breadcrumbHeight = manualBreadcrumbView.heightAnchor.constraint(equalToConstant: 0)
          self.manualBreadcrumbHeightConstraint = breadcrumbHeight

          let sectionHeaderHeight = sectionHeaderView.heightAnchor.constraint(equalToConstant: 0)
          self.manualSectionHeaderHeightConstraint = sectionHeaderHeight

          NSLayoutConstraint.activate([
              manualCardShadowView.topAnchor.constraint(equalTo: self.searchView.bottomAnchor, constant: 14),
              manualCardShadowView.leadingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
              manualCardShadowView.trailingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
              manualCardShadowView.bottomAnchor.constraint(lessThanOrEqualTo: self.bottomView.topAnchor, constant: bottomConstant),
              preferredHeight,

              manualContainerView.topAnchor.constraint(equalTo: manualCardShadowView.topAnchor),
              manualContainerView.bottomAnchor.constraint(equalTo: manualCardShadowView.bottomAnchor),
              manualContainerView.leadingAnchor.constraint(equalTo: manualCardShadowView.leadingAnchor),
              manualContainerView.trailingAnchor.constraint(equalTo: manualCardShadowView.trailingAnchor),

              manualBreadcrumbView.topAnchor.constraint(equalTo: manualContainerView.topAnchor),
              manualBreadcrumbView.leadingAnchor.constraint(equalTo: manualContainerView.leadingAnchor),
              manualBreadcrumbView.trailingAnchor.constraint(equalTo: manualContainerView.trailingAnchor),
              breadcrumbHeight,

              manualBackButton.leadingAnchor.constraint(equalTo: manualBreadcrumbView.leadingAnchor, constant: 10),
              manualBackButton.centerYAnchor.constraint(equalTo: manualBreadcrumbView.centerYAnchor),

              manualBreadcrumbLabel.leadingAnchor.constraint(equalTo: manualBackButton.trailingAnchor, constant: 6),
              manualBreadcrumbLabel.centerYAnchor.constraint(equalTo: manualBreadcrumbView.centerYAnchor),
              manualBreadcrumbLabel.trailingAnchor.constraint(lessThanOrEqualTo: manualBreadcrumbView.trailingAnchor, constant: -12),

              breadcrumbDivider.leadingAnchor.constraint(equalTo: manualBreadcrumbView.leadingAnchor),
              breadcrumbDivider.trailingAnchor.constraint(equalTo: manualBreadcrumbView.trailingAnchor),
              breadcrumbDivider.bottomAnchor.constraint(equalTo: manualBreadcrumbView.bottomAnchor),
              breadcrumbDivider.heightAnchor.constraint(equalToConstant: 0.5),

              sectionHeaderView.topAnchor.constraint(equalTo: manualBreadcrumbView.bottomAnchor),
              sectionHeaderView.leadingAnchor.constraint(equalTo: manualContainerView.leadingAnchor),
              sectionHeaderView.trailingAnchor.constraint(equalTo: manualContainerView.trailingAnchor),
              sectionHeaderHeight,

              manualSectionIconLabel.leadingAnchor.constraint(equalTo: sectionHeaderView.leadingAnchor, constant: 14),
              manualSectionIconLabel.centerYAnchor.constraint(equalTo: sectionHeaderView.centerYAnchor),
              manualSectionIconLabel.widthAnchor.constraint(equalToConstant: 26),

              manualSectionTitleLabel.leadingAnchor.constraint(equalTo: manualSectionIconLabel.trailingAnchor, constant: 10),
              manualSectionTitleLabel.centerYAnchor.constraint(equalTo: sectionHeaderView.centerYAnchor),
              manualSectionTitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: manualSpinner.leadingAnchor, constant: -8),

              manualSpinner.trailingAnchor.constraint(equalTo: sectionHeaderView.trailingAnchor, constant: -16),
              manualSpinner.centerYAnchor.constraint(equalTo: sectionHeaderView.centerYAnchor),

              headerDivider.leadingAnchor.constraint(equalTo: sectionHeaderView.leadingAnchor, constant: 16),
              headerDivider.trailingAnchor.constraint(equalTo: sectionHeaderView.trailingAnchor, constant: -16),
              headerDivider.bottomAnchor.constraint(equalTo: sectionHeaderView.bottomAnchor),
              headerDivider.heightAnchor.constraint(equalToConstant: 0.5),

              manualTableView.topAnchor.constraint(equalTo: sectionHeaderView.bottomAnchor),
              manualTableView.leadingAnchor.constraint(equalTo: manualContainerView.leadingAnchor),
              manualTableView.trailingAnchor.constraint(equalTo: manualContainerView.trailingAnchor),
              manualTableView.bottomAnchor.constraint(equalTo: manualContainerView.bottomAnchor),

              manualEmptyLabel.centerXAnchor.constraint(equalTo: manualTableView.centerXAnchor),
              manualEmptyLabel.centerYAnchor.constraint(equalTo: manualTableView.centerYAnchor),
              manualEmptyLabel.leadingAnchor.constraint(greaterThanOrEqualTo: manualContainerView.leadingAnchor, constant: 16),
              manualEmptyLabel.trailingAnchor.constraint(lessThanOrEqualTo: manualContainerView.trailingAnchor, constant: -16)
          ])

          // Preload countries quietly so opening the card on tap is instant
          self.loadManualLevel(.country)
      }

      private func showManualCard() {
          self.manualBackdropView.isHidden = false
          self.manualCardShadowView.isHidden = false
          self.manualContainerView.isHidden = false
          UIView.animate(withDuration: 0.2) {
              self.manualBackdropView.alpha = 1
          }
          if manualLevel == .country && manualItems.isEmpty {
              loadManualLevel(.country)
          }
      }

      @objc private func hideManualCard() {
          self.searchTextField.resignFirstResponder()
          self.dropDown.hide()
          UIView.animate(withDuration: 0.18, animations: {
              self.manualBackdropView.alpha = 0
          }) { _ in
              self.manualBackdropView.isHidden = true
              self.manualCardShadowView.isHidden = true
              self.manualContainerView.isHidden = true
          }
      }

      private func updateManualCardHeight() {
          if isShowingSearchResults {
              let rowCount = max(1, searchResultRows.count)
              manualCardHeightConstraint?.constant = min(CGFloat(rowCount) * 52 + 8, 520)
          } else if manualLevel == .country {
              let recentsH: CGFloat = recentLocations.isEmpty ? 0 : (40 + CGFloat(recentLocations.count) * 48)
              let countriesH: CGFloat = 44 + CGFloat(max(1, manualItems.count)) * 52
              manualCardHeightConstraint?.constant = min(recentsH + countriesH, 520)
          } else {
              let rowCount = max(1, manualItems.count)
              let desired = 42 + 48 + CGFloat(rowCount) * 52
              manualCardHeightConstraint?.constant = min(desired, 520)
          }
      }

      // MARK: - Recent Locations Persistence (max 3)
      private func loadRecentLocations() {
          guard let data = UserDefaults.standard.data(forKey: Self.recentLocationsDefaultsKey),
                let decoded = try? JSONDecoder().decode([RecentLocationEntry].self, from: data) else {
              recentLocations = []
              return
          }
          recentLocations = Array(decoded.prefix(maxRecentLocations))
      }

      private func saveRecentLocation(location: String, city: String, state: String, country: String, countryCode: String, lat: String, lon: String) {
          let trimmed = location.trimmingCharacters(in: .whitespacesAndNewlines)
          guard !trimmed.isEmpty, trimmed.lowercased() != "worldwide" else { return }
          var updated = recentLocations.filter { $0.location.caseInsensitiveCompare(trimmed) != .orderedSame }
          updated.insert(
              RecentLocationEntry(location: trimmed, city: city, state: state, country: country, countryCode: countryCode, lat: lat, lon: lon),
              at: 0
          )
          recentLocations = Array(updated.prefix(maxRecentLocations))
          if let data = try? JSONEncoder().encode(recentLocations) {
              UserDefaults.standard.set(data, forKey: Self.recentLocationsDefaultsKey)
          }
      }

      private func removeRecentLocation(at index: Int) {
          guard index >= 0 && index < recentLocations.count else { return }
          recentLocations.remove(at: index)
          if let data = try? JSONEncoder().encode(recentLocations) {
              UserDefaults.standard.set(data, forKey: Self.recentLocationsDefaultsKey)
          }
          updateManualCardHeight()
          manualTableView.reloadData()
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
              selectedManualCountryCode = ""
              loadManualLevel(.country)
          case .country:
              break
          }
      }

      private func buildCountryItems() -> [ManualPlaceItem] {
          let managed = ADMIN_VIEW_MODEL.adminModel?.result.managedCountries ?? []
          if !managed.isEmpty {
              return managed.map {
                  let iso = CountryFlagHelper.resolveIso2($0)
                  return ManualPlaceItem(name: $0, country: $0, countryCode: iso, level: "country", formatted: $0, matchHow: "exact")
              }
          }
          let countries = ADMIN_VIEW_MODEL.productBeforeModel?.result.country ?? []
          return countries.compactMap { c in
              guard let name = c.countryName, !name.isEmpty else { return nil }
              let iso = CountryFlagHelper.resolveIso2(c.countryCode ?? "").isEmpty ? CountryFlagHelper.resolveIso2(name) : CountryFlagHelper.resolveIso2(c.countryCode ?? "")
              return ManualPlaceItem(name: name, country: name, countryCode: iso, level: "country", formatted: name, matchHow: "exact")
          }
      }

      private func setManualLoading(_ loading: Bool) {
          DispatchQueue.main.async { [weak self] in
              guard let self = self else { return }
              if loading {
                  self.manualSpinner.startAnimating()
                  self.manualEmptyLabel.isHidden = true
              } else {
                  self.manualSpinner.stopAnimating()
                  let isEmpty = self.isShowingSearchResults ? self.searchResultRows.isEmpty : self.manualItems.isEmpty
                  self.manualEmptyLabel.isHidden = !isEmpty
              }
          }
      }

      private func buildHierarchyStringParams() -> [String: String] {
          var map: [String: String] = [:]
          if let userId = UserDefaultModule.shared.getUserData()?.user_id, !userId.isEmpty {
              map["user_id"] = userId
          }
          return map
      }

      private func buildHierarchyParams() -> [String: Any] {
          var map: [String: Any] = [:]
          if let userId = UserDefaultModule.shared.getUserData()?.user_id, !userId.isEmpty {
              map["user_id"] = userId
          }
          return map
      }

      private func fillCountryCodes(_ items: [ManualPlaceItem]) -> [ManualPlaceItem] {
          return items.map { item in
              var code = CountryFlagHelper.resolveIso2(item.countryCode)
              if code.isEmpty { code = CountryFlagHelper.resolveIso2(item.country) }
              if code.isEmpty { code = CountryFlagHelper.resolveIso2(item.displayName) }
              if code == item.countryCode { return item }
              return ManualPlaceItem(name: item.name, lat: item.lat, lon: item.lon, country: item.country, countryCode: code, state: item.state, district: item.district, level: item.level, formatted: item.formatted, matchHow: item.matchHow, childrenCount: item.childrenCount)
          }
      }

      private func isIndiaHierarchy() -> Bool {
          let code = selectedManualCountryCode.isEmpty
              ? CountryFlagHelper.resolveIso2(selectedManualCountry)
              : CountryFlagHelper.resolveIso2(selectedManualCountryCode)
          return code.lowercased() == "in"
      }

      private func retainItemsForSelectedCountry(_ items: [ManualPlaceItem]) -> [ManualPlaceItem] {
          guard !items.isEmpty, !selectedManualCountry.isEmpty else { return items }
          let selectedCode = selectedManualCountryCode.isEmpty
              ? CountryFlagHelper.resolveIso2(selectedManualCountry)
              : CountryFlagHelper.resolveIso2(selectedManualCountryCode)
          return items.filter { item in
              var itemCode = CountryFlagHelper.resolveIso2(item.countryCode)
              if itemCode.isEmpty { itemCode = CountryFlagHelper.resolveIso2(item.country) }
              if !itemCode.isEmpty && !selectedCode.isEmpty && itemCode.lowercased() != selectedCode.lowercased() {
                  return false
              }
              if itemCode.isEmpty && !item.country.isEmpty && item.country.caseInsensitiveCompare(selectedManualCountry) != .orderedSame {
                  return false
              }
              return true
          }
      }

      private func buildSelectedCityItem() -> ManualPlaceItem {
          return ManualPlaceItem(
              name: selectedManualDistrict,
              country: selectedManualCountry,
              countryCode: selectedManualCountryCode,
              state: selectedManualState,
              district: selectedManualDistrict,
              level: "city",
              formatted: [selectedManualDistrict, selectedManualState, selectedManualCountry].filter { !$0.isEmpty }.joined(separator: ", "),
              matchHow: "exact"
          )
      }

      private func prependSelectedCityIfMissing(_ items: [ManualPlaceItem]) -> [ManualPlaceItem] {
          guard !selectedManualDistrict.isEmpty else { return items }
          let cityKey = selectedManualDistrict.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
          if items.contains(where: { $0.displayName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == cityKey }) {
              return items
          }
          return [buildSelectedCityItem()] + items
      }

      private func normalizePlaceItems(_ items: [ManualPlaceItem]) -> [ManualPlaceItem] {
          return items.map { item in
              let cityVal = item.district.isEmpty ? selectedManualDistrict : item.district
              let stateVal = item.state.isEmpty ? selectedManualState : item.state
              let countryVal = item.country.isEmpty ? selectedManualCountry : item.country
              let codeVal = item.countryCode.isEmpty ? selectedManualCountryCode : item.countryCode
              var levelVal = item.level.trimmingCharacters(in: .whitespacesAndNewlines)
              if levelVal.isEmpty || levelVal.lowercased() == "locality" {
                  levelVal = "place"
              }
              if levelVal.lowercased() == "city" && item.displayName.caseInsensitiveCompare(selectedManualDistrict) != .orderedSame {
                  levelVal = "place"
              }
              return ManualPlaceItem(name: item.name, lat: item.lat, lon: item.lon, country: countryVal, countryCode: codeVal, state: stateVal, district: cityVal, level: levelVal, formatted: item.formatted, matchHow: item.matchHow, childrenCount: item.childrenCount)
          }
      }

      private func loadManualLevel(_ level: ManualLevel) {
          self.hierarchyRequestId += 1
          let reqId = self.hierarchyRequestId
          self.manualLevel = level
          let isCountryLevel = (level == .country)
          self.manualBreadcrumbView.isHidden = isCountryLevel
          self.manualBreadcrumbHeightConstraint?.constant = isCountryLevel ? 0 : 42
          self.manualSectionHeaderView.isHidden = isCountryLevel
          self.manualSectionHeaderHeightConstraint?.constant = isCountryLevel ? 0 : 48
          self.manualEmptyLabel.isHidden = true

          switch level {
          case .country:
              manualSectionIconLabel.text = "🌐"
              manualSectionTitleLabel.text = getLanguage["all_region"] ?? "All Region"
              manualBreadcrumbLabel.text = ""

              if countriesFetched && !countriesCache.isEmpty {
                  manualItems = countriesCache
                  updateManualCardHeight()
                  manualTableView.reloadData()
                  setManualLoading(false)
                  return
              }

              // Show cached managed_countries / beforeAdd immediately for zero-flicker UI
              let initialCountries = fillCountryCodes(buildCountryItems())
              manualItems = initialCountries
              updateManualCardHeight()
              manualTableView.reloadData()

              // Fetch live countries (POST countries -> GET countries -> POST productbeforeadd, matching Android)
              setManualLoading(initialCountries.isEmpty)
              fetchOwnCountries { [weak self] remoteCountries in
                  guard let self = self, reqId == self.hierarchyRequestId else { return }
                  self.countriesFetched = true
                  let normalized = self.fillCountryCodes(remoteCountries)
                  if !normalized.isEmpty {
                      self.countriesCache = normalized
                  }
                  if self.manualLevel == .country && !normalized.isEmpty {
                      self.manualItems = normalized
                      self.updateManualCardHeight()
                      self.manualTableView.reloadData()
                  }
                  self.setManualLoading(false)
              }

          case .state:
              let flag = CountryFlagHelper.flagEmoji(for: selectedManualCountryCode.isEmpty ? selectedManualCountry : selectedManualCountryCode)
              manualBreadcrumbLabel.text = flag.isEmpty ? selectedManualCountry : "\(flag)  \(selectedManualCountry)"
              manualSectionIconLabel.text = "📍"
              manualSectionTitleLabel.text = getLanguage["states"] ?? "States"
              if !statesCache.isEmpty {
                  manualItems = statesCache
                  updateManualCardHeight()
                  manualTableView.reloadData()
                  setManualLoading(false)
                  return
              }
              manualItems = []
              updateManualCardHeight()
              manualTableView.reloadData()
              setManualLoading(true)
              fetchOwnStates(country: selectedManualCountry, countryCode: selectedManualCountryCode) { [weak self] items in
                  guard let self = self, reqId == self.hierarchyRequestId, self.manualLevel == .state else { return }
                  let filtered = self.retainItemsForSelectedCountry(items)
                  self.statesCache = filtered
                  self.manualItems = filtered
                  self.updateManualCardHeight()
                  self.manualTableView.reloadData()
                  self.manualTableView.setContentOffset(.zero, animated: false)
                  self.setManualLoading(false)
              }

          case .district:
              manualBreadcrumbLabel.text = "\(selectedManualCountry) > \(selectedManualState)"
              manualSectionIconLabel.text = "🌐"
              manualSectionTitleLabel.text = getLanguage["cities"] ?? "Cities"
              if !citiesCache.isEmpty {
                  manualItems = citiesCache
                  updateManualCardHeight()
                  manualTableView.reloadData()
                  setManualLoading(false)
                  return
              }
              manualItems = []
              updateManualCardHeight()
              manualTableView.reloadData()
              setManualLoading(true)
              fetchOwnCities(country: selectedManualCountry, countryCode: selectedManualCountryCode, state: selectedManualState) { [weak self] items in
                  guard let self = self, reqId == self.hierarchyRequestId, self.manualLevel == .district else { return }
                  let filtered = self.retainItemsForSelectedCountry(items)
                  self.citiesCache = filtered
                  self.manualItems = filtered
                  self.updateManualCardHeight()
                  self.manualTableView.reloadData()
                  self.manualTableView.setContentOffset(.zero, animated: false)
                  self.setManualLoading(false)
              }

          case .place:
              manualBreadcrumbLabel.text = "\(selectedManualCountry) > \(selectedManualState) > \(selectedManualDistrict)"
              manualSectionIconLabel.text = "📍"
              manualSectionTitleLabel.text = getLanguage["localities"] ?? "Localities"
              manualItems = []
              updateManualCardHeight()
              manualTableView.reloadData()
              setManualLoading(true)
              fetchOwnLocalities(country: selectedManualCountry, countryCode: selectedManualCountryCode, state: selectedManualState, city: selectedManualDistrict) { [weak self] items in
                  guard let self = self, reqId == self.hierarchyRequestId, self.manualLevel == .place else { return }
                  let filtered = self.retainItemsForSelectedCountry(items)
                  let normalized = self.normalizePlaceItems(filtered)
                  self.placesCache = normalized
                  if normalized.isEmpty {
                      // Old Fasak behavior: if a city has no localities, immediately select that city and return Home
                      self.setManualLoading(false)
                      let fullText = [self.selectedManualDistrict, self.selectedManualState, self.selectedManualCountry].filter { !$0.isEmpty }.joined(separator: ", ")
                      self.selectAndFinish(locationText: fullText, city: self.selectedManualDistrict, state: self.selectedManualState, country: self.selectedManualCountry, lat: "", lon: "")
                      return
                  }
                  self.manualItems = normalized
                  self.updateManualCardHeight()
                  self.manualTableView.reloadData()
                  self.manualTableView.setContentOffset(.zero, animated: false)
                  self.setManualLoading(false)
              }
          }
      }

      private func applyManualSelection(locationText: String, city: String, state: String, country: String, lat: String, lon: String) {
          self.city = city
          self.state = state
          self.country = country
          self.countryCode = CountryFlagHelper.resolveIso2(selectedManualCountryCode.isEmpty ? country : selectedManualCountryCode).uppercased()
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
          self.dropDown.bottomOffset = CGPoint(x: 0, y: (self.dropDown.anchorView?.plainView.bounds.height ?? 45))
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
              self.selectedManualCountryCode = picked.countryCode
              self.applyManualSelection(locationText: display, city: resolvedCity, state: resolvedState, country: resolvedCountry.isEmpty ? picked.name : resolvedCountry, lat: picked.lat, lon: picked.lon)
          }
          self.dropDown.show()
      }

      private func getLocationJSON(subURL: String, params: [String: String], completion: @escaping ([ManualPlaceItem]) -> Void) {
          guard var components = URLComponents(string: SITE_URL + subURL) else {
              completion([])
              return
          }
          var queryItems = params.map { URLQueryItem(name: $0.key, value: $0.value) }
          for (k, v) in REST_AUTH {
              queryItems.append(URLQueryItem(name: k, value: v))
          }
          components.queryItems = queryItems
          guard let url = components.url else {
              completion([])
              return
          }
          URLSession.shared.dataTask(with: url) { data, _, _ in
              let parsed = Self.parseCustomLocationResponse(data: data)
              DispatchQueue.main.async { completion(parsed) }
          }.resume()
      }

      private func queryOwnLocationAPI(query: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          var params = buildHierarchyParams()
          params["query"] = query
          params["q"] = query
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
          let params = buildHierarchyParams()
          let getParams = buildHierarchyStringParams()
          CallParsingFunction().postDataCall(subURl: LOC_COUNTRIES_URL, params: params, onSuccess: { response in
              let items = Self.parseGeoLocationJSON(rawObject: response.rawValue)
              if !items.isEmpty {
                  completion(items)
              } else {
                  self.getLocationJSON(subURL: LOC_COUNTRIES_URL, params: getParams) { getItems in
                      if !getItems.isEmpty {
                          completion(getItems)
                      } else {
                          self.fetchCountriesFromBeforeAdd(completion: completion)
                      }
                  }
              }
          }) { _ in
              self.getLocationJSON(subURL: LOC_COUNTRIES_URL, params: getParams) { getItems in
                  if !getItems.isEmpty {
                      completion(getItems)
                  } else {
                      self.fetchCountriesFromBeforeAdd(completion: completion)
                  }
              }
          }
      }

      /// Android fallback: `POST productbeforeadd` when `POST/GET countries` return empty.
      private func fetchCountriesFromBeforeAdd(completion: @escaping ([ManualPlaceItem]) -> Void) {
          var params = buildHierarchyParams()
          params["lang_type"] = DEFAULT_LANGUAGE_CODE
          CallParsingFunction().postDataCall(subURl: PRODUCT_BEFORE_ADD_URL, params: params, onSuccess: { response in
              let items = Self.parseGeoLocationJSON(rawObject: response.rawValue)
              completion(items)
          }) { _ in
              completion([])
          }
      }

      private func fetchOwnStates(country: String, countryCode: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          var params = buildHierarchyParams()
          params["country"] = country
          params["country_name"] = country
          var getParams = buildHierarchyStringParams()
          getParams["country"] = country
          getParams["country_name"] = country
          if !countryCode.isEmpty {
              params["country_code"] = countryCode
              getParams["country_code"] = countryCode
          }
          let handleEmpty: () -> Void = { [weak self] in
              guard let self = self else { completion([]); return }
              if self.isIndiaHierarchy() {
                  self.fetchIndiaStateListFallback(country: country, countryCode: countryCode, completion: completion)
              } else {
                  self.fetchCustomHierarchy(country: country, state: "", district: "", completion: completion)
              }
          }
          CallParsingFunction().postDataCall(subURl: LOC_STATES_URL, params: params, onSuccess: { response in
              let items = Self.parseGeoLocationJSON(rawObject: response.rawValue)
              if !items.isEmpty {
                  completion(items)
              } else {
                  self.getLocationJSON(subURL: LOC_STATES_URL, params: getParams) { getItems in
                      if !getItems.isEmpty {
                          completion(getItems)
                      } else {
                          handleEmpty()
                      }
                  }
              }
          }) { _ in
              self.getLocationJSON(subURL: LOC_STATES_URL, params: getParams) { getItems in
                  if !getItems.isEmpty {
                      completion(getItems)
                  } else {
                      handleEmpty()
                  }
              }
          }
      }

      /// Android fallback for India: `POST statelist` when `POST/GET states` return empty.
      private func fetchIndiaStateListFallback(country: String, countryCode: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          var params = buildHierarchyParams()
          params["country"] = country
          params["country_name"] = country
          if !countryCode.isEmpty {
              params["country_code"] = countryCode
          }
          CallParsingFunction().postDataCall(subURl: STATE_LIST_URL, params: params, onSuccess: { response in
              let rawStates = response["result"].arrayValue.map { $0.stringValue.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
              let mapped = rawStates.map {
                  ManualPlaceItem(name: $0, country: country, countryCode: countryCode, state: $0, level: "state", formatted: $0, matchHow: "exact")
              }
              if !mapped.isEmpty {
                  completion(mapped)
              } else {
                  self.fetchCustomHierarchy(country: country, state: "", district: "", completion: completion)
              }
          }) { _ in
              self.fetchCustomHierarchy(country: country, state: "", district: "", completion: completion)
          }
      }

      private func fetchOwnCities(country: String, countryCode: String, state: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          var params = buildHierarchyParams()
          params["country"] = country
          params["state"] = state
          params["country_name"] = country
          params["state_name"] = state
          var getParams = buildHierarchyStringParams()
          getParams["country"] = country
          getParams["state"] = state
          getParams["country_name"] = country
          getParams["state_name"] = state
          if !countryCode.isEmpty {
              params["country_code"] = countryCode
              getParams["country_code"] = countryCode
          }
          let fallbackToSearch: () -> Void = { [weak self] in
              guard let self = self else { completion([]); return }
              var searchParams = params
              searchParams["query"] = state
              searchParams["q"] = state
              CallParsingFunction().postDataCall(subURl: LOC_SEARCH_URL, params: searchParams, onSuccess: { searchResp in
                  let searchItems = Self.parseGeoLocationJSON(rawObject: searchResp.rawValue)
                  if !searchItems.isEmpty {
                      completion(searchItems)
                  } else {
                      self.fetchCustomHierarchy(country: country, state: state, district: "", completion: completion)
                  }
              }) { _ in
                  self.fetchCustomHierarchy(country: country, state: state, district: "", completion: completion)
              }
          }
          CallParsingFunction().postDataCall(subURl: LOC_CITIES_URL, params: params, onSuccess: { response in
              let items = Self.parseGeoLocationJSON(rawObject: response.rawValue)
              if !items.isEmpty {
                  completion(items)
              } else {
                  self.getLocationJSON(subURL: LOC_CITIES_URL, params: getParams) { getItems in
                      if !getItems.isEmpty {
                          completion(getItems)
                      } else {
                          fallbackToSearch()
                      }
                  }
              }
          }) { _ in
              self.getLocationJSON(subURL: LOC_CITIES_URL, params: getParams) { getItems in
                  if !getItems.isEmpty {
                      completion(getItems)
                  } else {
                      fallbackToSearch()
                  }
              }
          }
      }

      private func buildChildrenParams(country: String, countryCode: String, state: String, city: String) -> [String: String] {
          var map = buildHierarchyStringParams()
          map["country"] = country
          map["state"] = state
          map["city"] = city
          map["name"] = city
          map["level"] = "city"
          map["parent[level]"] = "city"
          map["parent[name]"] = city
          map["parent[country]"] = country
          map["parent[state]"] = state
          map["parent[city]"] = city
          map["country_name"] = country
          map["state_name"] = state
          if !countryCode.isEmpty {
              map["country_code"] = countryCode
          }
          return map
      }

      private func fetchOwnLocalities(country: String, countryCode: String, state: String, city: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          let strParams = buildChildrenParams(country: country, countryCode: countryCode, state: state, city: city)
          if var components = URLComponents(string: LOC_CHILDREN_SITE_URL) {
              var queryItems = strParams.map { URLQueryItem(name: $0.key, value: $0.value) }
              for (k, v) in REST_AUTH {
                  queryItems.append(URLQueryItem(name: k, value: v))
              }
              components.queryItems = queryItems
              if let url = components.url {
                  URLSession.shared.dataTask(with: url) { data, _, _ in
                      let items = Self.parseCustomLocationResponse(data: data)
                      DispatchQueue.main.async {
                          if !items.isEmpty {
                              completion(items)
                          } else {
                              self.fetchOwnChildrenPost(strParams: strParams, country: country, state: state, city: city, completion: completion)
                          }
                      }
                  }.resume()
                  return
              }
          }
          fetchOwnChildrenPost(strParams: strParams, country: country, state: state, city: city, completion: completion)
      }

      private func fetchOwnChildrenPost(strParams: [String: String], country: String, state: String, city: String, completion: @escaping ([ManualPlaceItem]) -> Void) {
          let params: [String: Any] = strParams
          CallParsingFunction().postDataCall(subURl: LOC_CHILDREN_URL, params: params, onSuccess: { response in
              let items = Self.parseGeoLocationJSON(rawObject: response.rawValue)
              if !items.isEmpty {
                  completion(items)
              } else {
                  self.getLocationJSON(subURL: LOC_CHILDREN_URL, params: strParams) { getItems in
                      if !getItems.isEmpty {
                          completion(getItems)
                      } else {
                          self.fetchCustomHierarchy(country: country, state: state, district: city, completion: completion)
                      }
                  }
              }
          }) { _ in
              self.getLocationJSON(subURL: LOC_CHILDREN_URL, params: strParams) { getItems in
                  if !getItems.isEmpty {
                      completion(getItems)
                  } else {
                      self.fetchCustomHierarchy(country: country, state: state, district: city, completion: completion)
                  }
              }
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

      private static func pickString(_ entry: [String: Any], keys: [String]) -> String {
          for key in keys {
              if let raw = entry[key] as? String {
                  let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                  if !trimmed.isEmpty && trimmed.lowercased() != "null" {
                      return trimmed
                  }
              }
          }
          return ""
      }

      private static func parseChildrenCountValue(_ entry: [String: Any]) -> Int? {
          for key in ["children", "children_count", "child_count"] {
              if let num = entry[key] as? Int { return num }
              if let num = entry[key] as? NSNumber { return num.intValue }
              if let str = entry[key] as? String, let parsed = Int(str.trimmingCharacters(in: .whitespacesAndNewlines)) {
                  return parsed
              }
          }
          for key in ["has_children", "hasChildren"] {
              if let flag = entry[key] as? Bool { return flag ? 1 : 0 }
              if let num = entry[key] as? Int { return num > 0 ? 1 : 0 }
              if let str = entry[key] as? String {
                  let lower = str.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                  if lower == "true" || lower == "1" { return 1 }
                  if lower == "false" || lower == "0" { return 0 }
              }
          }
          return nil
      }

      private static func parseGeoLocationJSON(rawObject: Any) -> [ManualPlaceItem] {
          let array: [[String: Any]]
          if let list = rawObject as? [[String: Any]] {
              array = list
          } else if let dict = rawObject as? [String: Any],
                    let list = (dict["results"] ?? dict["result"] ?? dict["data"] ?? dict["countries"] ?? dict["states"] ?? dict["cities"] ?? dict["items"] ?? dict["predictions"]) as? [[String: Any]] {
              array = list
          } else if let dict = rawObject as? [String: Any],
                    let resultObj = dict["result"] as? [String: Any],
                    let nested = (resultObj["country"] ?? resultObj["countries"] ?? resultObj["results"]) as? [[String: Any]] {
              array = nested
          } else if let dict = rawObject as? [String: Any],
                    let stringList = (dict["results"] ?? dict["result"] ?? dict["data"] ?? dict["countries"] ?? dict["states"] ?? dict["cities"]) as? [String] {
              return stringList.compactMap { raw in
                  let clean = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                  guard !clean.isEmpty, clean.lowercased() != "null" else { return nil }
                  return ManualPlaceItem(name: clean, country: clean, countryCode: CountryFlagHelper.resolveIso2(clean))
              }
          } else {
              return []
          }
          return array.compactMap { entry in
              // Android skips placeholder country entries with country_id == "0"
              if let idVal = entry["country_id"] as? String, idVal.trimmingCharacters(in: .whitespacesAndNewlines) == "0" {
                  return nil
              }
              if let idNum = entry["country_id"] as? Int, idNum == 0 {
                  return nil
              }
              let cleanName = pickString(entry, keys: ["name", "country_name", "state_name", "city_name", "locality", "title", "label", "place", "description", "district", "state", "country", "formatted"])
              guard !cleanName.isEmpty else { return nil }
              let latRaw = entry["lat"] ?? entry["latitude"]
              let lonRaw = entry["lon"] ?? entry["lng"] ?? entry["longitude"]
              let lat = latRaw != nil && !(latRaw is NSNull) ? "\(latRaw!)" : ""
              let lon = lonRaw != nil && !(lonRaw is NSNull) ? "\(lonRaw!)" : ""
              let country = pickString(entry, keys: ["country", "country_name"])
              let rawCode = pickString(entry, keys: ["country_code", "countryCode", "iso", "iso2", "code"])
              let resolvedCode = !rawCode.isEmpty ? CountryFlagHelper.resolveIso2(rawCode) : CountryFlagHelper.resolveIso2(country.isEmpty ? cleanName : country)
              let state = pickString(entry, keys: ["state", "state_name"])
              let district = pickString(entry, keys: ["city", "city_name", "district", "locality"])
              let level = pickString(entry, keys: ["level"])
              let formatted = pickString(entry, keys: ["formatted"])
              let matchHow = pickString(entry, keys: ["matchHow", "match_how", "match"])
              let childrenCount = parseChildrenCountValue(entry)
              return ManualPlaceItem(name: cleanName, lat: lat, lon: lon, country: country, countryCode: resolvedCode, state: state, district: district, level: level, formatted: formatted, matchHow: matchHow, childrenCount: childrenCount)
          }
      }

      // MARK: - UITableViewDataSource / UITableViewDelegate
      func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
          self.view.endEditing(true)
          self.searchTextField.resignFirstResponder()
      }

      private var showsRecentSection: Bool {
          return !isShowingSearchResults && manualLevel == .country && !recentLocations.isEmpty
      }

      func numberOfSections(in tableView: UITableView) -> Int {
          if isShowingSearchResults { return 1 }
          return showsRecentSection ? 2 : 1
      }

      func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
          if isShowingSearchResults {
              return searchResultRows.count
          }
          if showsRecentSection && section == 0 {
              return recentLocations.count
          }
          return manualItems.count
      }

      func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
          if isShowingSearchResults { return 0 }
          guard manualLevel == .country else { return 0 }
          if showsRecentSection && section == 0 {
              return 40
          }
          return 44
      }

      func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
          if showsRecentSection && indexPath.section == 0 {
              return 48
          }
          return 52
      }

      func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
          if isShowingSearchResults { return nil }
          guard manualLevel == .country else { return nil }
          let header = UIView()
          header.backgroundColor = .white

          let iconLabel = UILabel()
          iconLabel.translatesAutoresizingMaskIntoConstraints = false
          iconLabel.font = UIFont.systemFont(ofSize: 18)
          iconLabel.textAlignment = .center

          let titleLabel = UILabel()
          titleLabel.translatesAutoresizingMaskIntoConstraints = false
          titleLabel.textColor = UIColor(red: 0.20, green: 0.20, blue: 0.20, alpha: 1.0)

          if showsRecentSection && section == 0 {
              iconLabel.text = "🕒"
              titleLabel.font = UIFont(name: APP_FONT_BOLD, size: 15) ?? .systemFont(ofSize: 15, weight: .bold)
              titleLabel.text = getLanguage["recent_locations"] ?? "Recent Locations"
          } else {
              iconLabel.text = "🌐"
              titleLabel.font = UIFont(name: APP_FONT_BOLD, size: 16) ?? .systemFont(ofSize: 16, weight: .bold)
              titleLabel.text = getLanguage["all_region"] ?? "All Region"
          }

          header.addSubview(iconLabel)
          header.addSubview(titleLabel)
          NSLayoutConstraint.activate([
              iconLabel.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 16),
              iconLabel.centerYAnchor.constraint(equalTo: header.centerYAnchor),
              iconLabel.widthAnchor.constraint(equalToConstant: 24),
              titleLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 8),
              titleLabel.centerYAnchor.constraint(equalTo: header.centerYAnchor),
              titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: header.trailingAnchor, constant: -16)
          ])
          return header
      }

      func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
          if isShowingSearchResults {
              let cell = tableView.dequeueReusableCell(withIdentifier: "SearchLocationResultCell", for: indexPath) as! SearchLocationResultCell
              guard indexPath.row < searchResultRows.count else {
                  cell.configure(title: "")
                  return cell
              }
              cell.configure(title: searchResultRows[indexPath.row].display)
              return cell
          }
          if showsRecentSection && indexPath.section == 0 {
              let cell = tableView.dequeueReusableCell(withIdentifier: "RecentLocationRowCell", for: indexPath) as! RecentLocationRowCell
              guard indexPath.row < recentLocations.count else {
                  cell.configure(title: "", onDelete: {})
                  return cell
              }
              let entry = recentLocations[indexPath.row]
              cell.configure(title: entry.location) { [weak self] in
                  self?.removeRecentLocation(at: indexPath.row)
              }
              return cell
          }
          let cell = tableView.dequeueReusableCell(withIdentifier: "ManualLocationRowCell", for: indexPath) as! ManualLocationRowCell
          guard indexPath.row < manualItems.count else {
              cell.configure(title: "", flagEmoji: "", isCountry: false, showChevron: false)
              return cell
          }
          let item = manualItems[indexPath.row]
          let isCountry = (manualLevel == .country)
          let showChevron: Bool
          switch manualLevel {
          case .country, .state:
              showChevron = true
          case .district:
              showChevron = item.hasChildItems
          case .place:
              showChevron = false
          }
          let flag = isCountry ? CountryFlagHelper.flagEmoji(for: item.countryCode.isEmpty ? item.name : item.countryCode) : ""
          cell.configure(title: item.displayName, flagEmoji: flag, isCountry: isCountry, showChevron: showChevron)
          return cell
      }

      func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
          tableView.deselectRow(at: indexPath, animated: true)
          if isShowingSearchResults {
              guard indexPath.row < searchResultRows.count else { return }
              let row = searchResultRows[indexPath.row]
              self.searchTextField.text = row.display
              self.searchTextField.resignFirstResponder()
              if let placeID = row.googlePlaceID {
                  self.fetchPlaceDetailsWithSessionToken(placeID: placeID, displayText: row.display, finishOnSuccess: true)
                  return
              }
              if let picked = row.ownItem {
                  let levelLower = picked.level.lowercased()
                  let resolvedCountry = picked.country.isEmpty ? (levelLower == "country" ? picked.name : "") : picked.country
                  let resolvedState = picked.state.isEmpty ? (levelLower == "state" ? picked.name : "") : picked.state
                  let resolvedCity: String
                  if levelLower == "country" || levelLower == "state" {
                      resolvedCity = ""
                  } else if !picked.district.isEmpty {
                      resolvedCity = picked.district
                  } else {
                      resolvedCity = picked.displayName
                  }
                  self.selectedManualCountryCode = picked.countryCode
                  self.selectAndFinish(
                      locationText: row.display,
                      city: resolvedCity,
                      state: resolvedState,
                      country: resolvedCountry.isEmpty ? picked.displayName : resolvedCountry,
                      lat: picked.lat,
                      lon: picked.lon
                  )
              }
              return
          }
          if showsRecentSection && indexPath.section == 0 {
              guard indexPath.row < recentLocations.count else { return }
              let entry = recentLocations[indexPath.row]
              self.selectedManualCountryCode = entry.countryCode
              self.selectAndFinish(locationText: entry.location, city: entry.city, state: entry.state, country: entry.country, lat: entry.lat, lon: entry.lon)
              return
          }
          guard indexPath.row < manualItems.count else { return }
          // Dismiss keyboard when drilling into States / Cities / Localities (matches old Fasak Screenshots 3-5)
          self.searchTextField.resignFirstResponder()
          let item = manualItems[indexPath.row]
          switch manualLevel {
          case .country:
              selectedManualCountry = item.countryValue
              selectedManualCountryCode = item.countryCode.isEmpty ? CountryFlagHelper.resolveIso2(selectedManualCountry) : item.countryCode
              selectedManualState = ""
              selectedManualDistrict = ""
              statesCache.removeAll()
              citiesCache.removeAll()
              placesCache.removeAll()
              loadManualLevel(.state)
          case .state:
              selectedManualState = item.stateValue
              selectedManualDistrict = ""
              citiesCache.removeAll()
              placesCache.removeAll()
              loadManualLevel(.district)
          case .district:
              if !item.hasChildItems {
                  // Leaf city with no localities (e.g. Bakultala / Diglipur in Screenshot 4): select immediately & pop Home
                  let cityName = item.cityValue
                  let stateName = item.state.isEmpty ? selectedManualState : item.state
                  let countryName = item.country.isEmpty ? selectedManualCountry : item.country
                  let fullText = [cityName, stateName, countryName].filter { !$0.isEmpty }.joined(separator: ", ")
                  selectAndFinish(locationText: fullText, city: cityName, state: stateName, country: countryName, lat: item.lat, lon: item.lon)
                  return
              }
              selectedManualDistrict = item.cityValue
              placesCache.removeAll()
              loadManualLevel(.place)
          case .place:
              applyHierarchyCitySelection(item)
          }
      }

      /// Selects the picked location and immediately navigates back to Home (matching old Fasak Screenshot 6).
      private func selectAndFinish(locationText: String, city: String, state: String, country: String, lat: String, lon: String) {
          self.city = city
          self.state = state
          self.country = country
          self.countryCode = CountryFlagHelper.resolveIso2(selectedManualCountryCode.isEmpty ? country : selectedManualCountryCode).uppercased()
          self.locationString = locationText
          self.searchTextField.text = locationText
          self.searchTextField.resignFirstResponder()
          self.dropDown.hide()

          let hasCoords = !lat.isEmpty && !lon.isEmpty && lat != "0" && lon != "0" && lat != "0.0" && lon != "0.0"
          if hasCoords {
              self.lat = lat
              self.long = lon
              self.saveRecentLocation(location: locationText, city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, lon: self.long)
              self.delegate?.locationAct(city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, long: self.long, location: locationText)
              self.navigationController?.popViewController(animated: true)
              return
          }

          setManualLoading(true)
          CLGeocoder().geocodeAddressString(locationText) { [weak self] placemarks, _ in
              guard let self = self else { return }
              self.setManualLoading(false)
              if let coord = placemarks?.first?.location?.coordinate {
                  self.lat = "\(coord.latitude)"
                  self.long = "\(coord.longitude)"
              } else {
                  self.lat = ""
                  self.long = ""
              }
              self.saveRecentLocation(location: locationText, city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, lon: self.long)
              self.delegate?.locationAct(city: self.city, state: self.state, country: self.country, countryCode: self.countryCode, lat: self.lat, long: self.long, location: locationText)
              self.navigationController?.popViewController(animated: true)
          }
      }

      /// Mirror of Android `LocationActivity.applyHierarchyCitySelection`:
      /// immediately selects the locality (or city) and pops back to Home without duplicating city name.
      private func applyHierarchyCitySelection(_ item: ManualPlaceItem) {
          let levelLower = item.level.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
          let isPlace = (levelLower == "place" || levelLower == "locality")
          let resolvedState = item.state.isEmpty ? selectedManualState : item.state
          let resolvedCountry = item.country.isEmpty ? selectedManualCountry : item.country
          let resolvedCity = (isPlace && !selectedManualDistrict.isEmpty) ? selectedManualDistrict : item.cityValue
          let areaName = isPlace ? item.displayName : ""

          var parts: [String] = []
          if isPlace && !areaName.isEmpty {
              parts.append(areaName)
          }
          if !resolvedCity.isEmpty && (parts.isEmpty || resolvedCity.caseInsensitiveCompare(areaName) != .orderedSame) {
              parts.append(resolvedCity)
          }
          if !resolvedState.isEmpty { parts.append(resolvedState) }
          if !resolvedCountry.isEmpty { parts.append(resolvedCountry) }
          let fullText = parts.isEmpty ? item.displayName : parts.joined(separator: ", ")

          selectAndFinish(locationText: fullText, city: resolvedCity, state: resolvedState, country: resolvedCountry, lat: item.lat, lon: item.lon)
      }
  }

  /// Port of Android `CountryFlagUtils.java` to resolve ISO-2 codes and render crisp native flag emojis.
  private enum CountryFlagHelper {
      private static let aliases: [String: String] = [
          "usa": "us", "united states": "us", "united states of america": "us",
          "uk": "gb", "united kingdom": "gb", "great britain": "gb", "england": "gb",
          "uae": "ae", "united arab emirates": "ae",
          "russia": "ru", "russian federation": "ru",
          "south korea": "kr", "korea, republic of": "kr", "korea, south": "kr",
          "north korea": "kp", "korea, democratic people's republic of": "kp",
          "vietnam": "vn", "viet nam": "vn",
          "laos": "la", "lao people's democratic republic": "la",
          "syria": "sy", "syrian arab republic": "sy",
          "iran": "ir", "iran, islamic republic of": "ir",
          "tanzania": "tz", "tanzania, united republic of": "tz",
          "bolivia": "bo", "bolivia, plurinational state of": "bo",
          "venezuela": "ve", "venezuela, bolivarian republic of": "ve",
          "moldova": "md", "moldova, republic of": "md",
          "macedonia": "mk", "north macedonia": "mk",
          "czech republic": "cz", "czechia": "cz",
          "ivory coast": "ci", "cote d'ivoire": "ci", "côte d'ivoire": "ci",
          "cape verde": "cv", "cabo verde": "cv", "swaziland": "sz", "eswatini": "sz",
          "east timor": "tl", "timor-leste": "tl", "burma": "mm", "myanmar": "mm",
          "brunei": "bn", "brunei darussalam": "bn",
          "palestine": "ps", "palestinian territory": "ps", "occupied palestinian territory": "ps",
          "taiwan": "tw", "taiwan, province of china": "tw",
          "hong kong": "hk", "macau": "mo", "macao": "mo", "kosovo": "xk",
          "vatican": "va", "vatican city": "va", "holy see": "va",
          "the bahamas": "bs", "bahamas": "bs", "the gambia": "gm", "gambia": "gm",
          "congo": "cg", "republic of the congo": "cg", "congo-brazzaville": "cg",
          "democratic republic of the congo": "cd", "congo, the democratic republic of the": "cd", "drc": "cd",
          "netherlands": "nl", "the netherlands": "nl", "holland": "nl",
          "micronesia": "fm", "federated states of micronesia": "fm",
          "saint kitts and nevis": "kn", "st. kitts and nevis": "kn",
          "saint lucia": "lc", "st. lucia": "lc",
          "saint vincent and the grenadines": "vc", "st. vincent and the grenadines": "vc",
          "antigua and barbuda": "ag", "trinidad and tobago": "tt",
          "bosnia and herzegovina": "ba",
          "sao tome and principe": "st", "são tomé and príncipe": "st"
      ]

      private static let isoByEnglishName: [String: String] = {
          var map = [String: String]()
          let locale = Locale(identifier: "en_US")
          for code in Locale.isoRegionCodes {
              if let name = locale.localizedString(forRegionCode: code)?.lowercased() {
                  map[name] = code.lowercased()
              }
          }
          return map
      }()

      static func resolveIso2(_ raw: String) -> String {
          let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
          guard !trimmed.isEmpty else { return "" }
          if trimmed.count == 2 && trimmed.allSatisfy({ $0.isLetter }) {
              return trimmed.lowercased()
          }
          let normalized = trimmed.lowercased().replacingOccurrences(of: "’", with: "'").replacingOccurrences(of: "`", with: "'")
          if let alias = aliases[normalized] {
              return alias
          }
          if let matched = isoByEnglishName[normalized] {
              return matched
          }
          return ""
      }

      static func flagEmoji(for nameOrCode: String) -> String {
          let iso2 = resolveIso2(nameOrCode).uppercased()
          guard iso2.count == 2 else { return "" }
          let base: UInt32 = 127397
          var scalars = String.UnicodeScalarView()
          for scalar in iso2.unicodeScalars {
              guard let flagScalar = UnicodeScalar(base + scalar.value) else { return "" }
              scalars.append(flagScalar)
          }
          return String(scalars)
      }
  }

  private final class ManualLocationRowCell: UITableViewCell {
      private let flagLabel = UILabel()
      private let pinIconView = UIImageView()
      private let titleLabel = UILabel()
      private let chevronView = UIImageView()

      override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
          super.init(style: style, reuseIdentifier: reuseIdentifier)
          backgroundColor = .white
          contentView.backgroundColor = .white
          selectionStyle = .default

          flagLabel.translatesAutoresizingMaskIntoConstraints = false
          flagLabel.font = UIFont.systemFont(ofSize: 22)
          flagLabel.textAlignment = .center

          pinIconView.translatesAutoresizingMaskIntoConstraints = false
          pinIconView.image = Self.makeOutlinePushpinImage()
          pinIconView.contentMode = .scaleAspectFit

          titleLabel.translatesAutoresizingMaskIntoConstraints = false
          titleLabel.font = UIFont(name: APP_FONT_REGULAR, size: 16) ?? UIFont.systemFont(ofSize: 16, weight: .regular)
          titleLabel.textColor = UIColor(red: 0.22, green: 0.22, blue: 0.22, alpha: 1.0)
          titleLabel.numberOfLines = 1

          chevronView.translatesAutoresizingMaskIntoConstraints = false
          if #available(iOS 13.0, *) {
              let cfg = UIImage.SymbolConfiguration(pointSize: 13, weight: .semibold)
              chevronView.image = UIImage(systemName: "chevron.right", withConfiguration: cfg)
          }
          chevronView.tintColor = UIColor(white: 0.72, alpha: 1.0)
          chevronView.contentMode = .scaleAspectFit

          contentView.addSubview(flagLabel)
          contentView.addSubview(pinIconView)
          contentView.addSubview(titleLabel)
          contentView.addSubview(chevronView)

          NSLayoutConstraint.activate([
              flagLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
              flagLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
              flagLabel.widthAnchor.constraint(equalToConstant: 26),

              pinIconView.centerXAnchor.constraint(equalTo: flagLabel.centerXAnchor),
              pinIconView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
              pinIconView.widthAnchor.constraint(equalToConstant: 18),
              pinIconView.heightAnchor.constraint(equalToConstant: 18),

              titleLabel.leadingAnchor.constraint(equalTo: flagLabel.trailingAnchor, constant: 12),
              titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
              titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: chevronView.leadingAnchor, constant: -10),

              chevronView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
              chevronView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
              chevronView.widthAnchor.constraint(equalToConstant: 12),
              chevronView.heightAnchor.constraint(equalToConstant: 16)
          ])
      }

      required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

      /// Crisp thin round-head pushpin matching old Fasak iOS States / Cities / Localities rows.
      private static let pushpinImage: UIImage = {
          let size = CGSize(width: 18, height: 22)
          let renderer = UIGraphicsImageRenderer(size: size)
          return renderer.image { ctx in
              let cg = ctx.cgContext
              cg.setStrokeColor(UIColor(red: 0.30, green: 0.30, blue: 0.30, alpha: 1.0).cgColor)
              cg.setLineWidth(1.4)
              cg.setLineCap(.round)
              // Round pin head
              let headRect = CGRect(x: 5.5, y: 1.5, width: 7, height: 7)
              cg.strokeEllipse(in: headRect)
              // Vertical stem
              cg.move(to: CGPoint(x: 9, y: 8.5))
              cg.addLine(to: CGPoint(x: 9, y: 20))
              cg.strokePath()
          }
      }()

      private static func makeOutlinePushpinImage() -> UIImage {
          return pushpinImage
      }

      func configure(title: String, flagEmoji: String, isCountry: Bool, showChevron: Bool) {
          titleLabel.text = title
          if isCountry && !flagEmoji.isEmpty {
              flagLabel.text = flagEmoji
              flagLabel.isHidden = false
              pinIconView.isHidden = true
          } else {
              flagLabel.text = nil
              flagLabel.isHidden = true
              pinIconView.isHidden = false
          }
          chevronView.isHidden = !showChevron
      }
  }

  private final class RecentLocationRowCell: UITableViewCell {
      private let historyIconView = UIImageView()
      private let titleLabel = UILabel()
      private let deleteButton = UIButton(type: .system)
      private var onDelete: (() -> Void)?

      override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
          super.init(style: style, reuseIdentifier: reuseIdentifier)
          backgroundColor = .white
          contentView.backgroundColor = .white
          selectionStyle = .default

          historyIconView.translatesAutoresizingMaskIntoConstraints = false
          if #available(iOS 13.0, *) {
              let cfg = UIImage.SymbolConfiguration(pointSize: 17, weight: .regular)
              historyIconView.image = UIImage(systemName: "clock.arrow.circlepath", withConfiguration: cfg)
          } else {
              historyIconView.image = UIImage(named: "clock")?.withRenderingMode(.alwaysTemplate)
          }
          historyIconView.tintColor = UIColor(red: 0.25, green: 0.25, blue: 0.25, alpha: 1.0)
          historyIconView.contentMode = .scaleAspectFit

          titleLabel.translatesAutoresizingMaskIntoConstraints = false
          titleLabel.font = UIFont(name: APP_FONT_REGULAR, size: 15) ?? UIFont.systemFont(ofSize: 15, weight: .regular)
          titleLabel.textColor = UIColor(red: 0.20, green: 0.20, blue: 0.20, alpha: 1.0)
          titleLabel.lineBreakMode = .byTruncatingTail
          titleLabel.numberOfLines = 1

          deleteButton.translatesAutoresizingMaskIntoConstraints = false
          if #available(iOS 13.0, *) {
              let cfg = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
              deleteButton.setImage(UIImage(systemName: "xmark", withConfiguration: cfg), for: .normal)
          } else {
              deleteButton.setTitle("×", for: .normal)
          }
          deleteButton.tintColor = UIColor(white: 0.45, alpha: 1.0)
          deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)

          contentView.addSubview(historyIconView)
          contentView.addSubview(titleLabel)
          contentView.addSubview(deleteButton)

          NSLayoutConstraint.activate([
              historyIconView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
              historyIconView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
              historyIconView.widthAnchor.constraint(equalToConstant: 22),
              historyIconView.heightAnchor.constraint(equalToConstant: 22),

              titleLabel.leadingAnchor.constraint(equalTo: historyIconView.trailingAnchor, constant: 12),
              titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
              titleLabel.trailingAnchor.constraint(equalTo: deleteButton.leadingAnchor, constant: -8),

              deleteButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
              deleteButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
              deleteButton.widthAnchor.constraint(equalToConstant: 32),
              deleteButton.heightAnchor.constraint(equalToConstant: 32)
          ])
      }

      required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

      func configure(title: String, onDelete: @escaping () -> Void) {
          titleLabel.text = title
          self.onDelete = onDelete
      }

      @objc private func deleteTapped() {
          onDelete?()
      }
  }

  /// Inline search result cell matching old Fasak screenshot: solid red circle badge with crisp white pin + address text.
  private final class SearchLocationResultCell: UITableViewCell {
      private let badgeView = UIView()
      private let pinImageView = UIImageView()
      private let titleLabel = UILabel()

      override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
          super.init(style: style, reuseIdentifier: reuseIdentifier)
          backgroundColor = .white
          contentView.backgroundColor = .white
          selectionStyle = .default

          badgeView.translatesAutoresizingMaskIntoConstraints = false
          badgeView.backgroundColor = UIColor(red: 0.99, green: 0.19, blue: 0.19, alpha: 1.0)
          badgeView.layer.cornerRadius = 13
          badgeView.clipsToBounds = true

          pinImageView.translatesAutoresizingMaskIntoConstraints = false
          pinImageView.image = Self.whitePushpinImage
          pinImageView.contentMode = .scaleAspectFit

          titleLabel.translatesAutoresizingMaskIntoConstraints = false
          titleLabel.font = UIFont(name: APP_FONT_REGULAR, size: 15) ?? UIFont.systemFont(ofSize: 15, weight: .regular)
          titleLabel.textColor = UIColor(red: 0.22, green: 0.22, blue: 0.22, alpha: 1.0)
          titleLabel.lineBreakMode = .byTruncatingTail
          titleLabel.numberOfLines = 1

          badgeView.addSubview(pinImageView)
          contentView.addSubview(badgeView)
          contentView.addSubview(titleLabel)

          NSLayoutConstraint.activate([
              badgeView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
              badgeView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
              badgeView.widthAnchor.constraint(equalToConstant: 26),
              badgeView.heightAnchor.constraint(equalToConstant: 26),

              pinImageView.centerXAnchor.constraint(equalTo: badgeView.centerXAnchor),
              pinImageView.centerYAnchor.constraint(equalTo: badgeView.centerYAnchor),
              pinImageView.widthAnchor.constraint(equalToConstant: 14),
              pinImageView.heightAnchor.constraint(equalToConstant: 16),

              titleLabel.leadingAnchor.constraint(equalTo: badgeView.trailingAnchor, constant: 14),
              titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
              titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
          ])
      }

      required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

      private static let whitePushpinImage: UIImage = {
          let size = CGSize(width: 14, height: 18)
          let renderer = UIGraphicsImageRenderer(size: size)
          return renderer.image { ctx in
              let cg = ctx.cgContext
              cg.setStrokeColor(UIColor.white.cgColor)
              cg.setLineWidth(1.5)
              cg.setLineCap(.round)
              cg.strokeEllipse(in: CGRect(x: 4.0, y: 1.5, width: 6.0, height: 6.0))
              cg.move(to: CGPoint(x: 7.0, y: 7.5))
              cg.addLine(to: CGPoint(x: 7.0, y: 16.5))
              cg.strokePath()
          }
      }()

      func configure(title: String) {
          titleLabel.text = title
      }
  }
