//
//  ChatViewController.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 11/06/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import SocketIO
import SwiftyJSON
import NVActivityIndicatorView
import ImageSlideshow
import MobileCoreServices
import Photos
import GoogleMobileAds

class ChatViewController: UIViewController {
    private var chatBannerView: GADBannerView?
    
    @IBOutlet weak var sendWholeView: UIView!
    @IBOutlet weak var smartReplyCollectionView: UICollectionView!
    @IBOutlet weak var textViewHeightConstant: NSLayoutConstraint!
    @IBOutlet weak var sendStackView: UIStackView!
    @IBOutlet weak var bottomLoader: NVActivityIndicatorView!
    @IBOutlet weak var blockLabel: UILabel!
    @IBOutlet weak var blockView: UIView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var stackViewBottomConst: NSLayoutConstraint!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var attachmentButton: UIButton!
    @IBOutlet weak var locationButton: UIButton!
    
    @IBOutlet weak var sendButton: UIButton!
    
    @IBOutlet weak var callView: UIView!
    @IBOutlet weak var callTitleLabel: UILabel!
    @IBOutlet weak var audioCallButton: UIButton!
    @IBOutlet weak var audioCallTextLabel: UILabel!
    @IBOutlet weak var videoCallButton: UIButton!
    @IBOutlet weak var videoCallTextLabel: UILabel!
    
    
    var viewModel = ChatViewModel()
    var itemDetails: ItemModel?
    var viewmodel = ProfileViewModel()
    
    // Audio Chat View
    var IS_AUDIO = false
    
    
    // Check chat From Itemdetails page or not
    var isFromItemDetails = false
    var chatId = ""
    var receiverId = ""
    var id = ""
    var userName = ""
    var isFound = true
    var imagePicker: ImagePicker!
    // Block & Block_by_me
    var block = false
    var blockedByMe = false
    var userstatus = ""
    
    
    // Pagination
    var isLoadingMore = false // flag
    private let refreshControl = UIRefreshControl()
    var chatModelArray = [ChildChatModel]()
    var msgModel = [MessageModel]()
    var resModel = [ChatListResultModel]()
    var offSet = 0
    var lastContentOffset: CGFloat = 0
    var socketIOClient: SocketIOClient!
    let delegate = UIApplication.shared.delegate as! AppDelegate
    var chatDetailDict = NSDictionary()
    var senderUsername = ""
    
    /*
     var blueToothFlag : Bool = false
     */
    
    //@IBOutlet weak var micButton: UIButton!
    var slideshowTransitioningDelegate: ZoomAnimatedTransitioningDelegate? = nil
    
    
    var item_name = ""
    var item_Img = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        self.TableViewLoadAnimation(0)
        self.view.addSubview(indicatorView)
        //        self.textView.textAlignment = .
        self.configUI()
        
        /*
         self.detectHeadphonePlugged()
         NotificationCenter.default.addObserver(self, selector: #selector(detectHeadphonePlugged), name: AVAudioSession.routeChangeNotification, object: nil)
         */
    }
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    func changeIntoLTR() {
        //        self.sendWholeView.semanticContentAttribute = .forceLeftToRight
        //        self.sendStackView.semanticContentAttribute = .forceLeftToRight
        
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            self.sendWholeView.semanticContentAttribute = .forceRightToLeft
            self.sendStackView.semanticContentAttribute = .forceRightToLeft
        }else{
            self.sendWholeView.semanticContentAttribute = .forceLeftToRight
            self.sendStackView.semanticContentAttribute = .forceLeftToRight
        }
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.changeIntoLTR()
    }
    func configUI() {
        self.navigationController?.isNavigationBarHidden = false
        self.collectionView.isHidden = true
        self.smartReplyCollectionView.isHidden = true
        
        
        SocketIOManager.sharedInstance.connect(false)
        SocketIOManager.sharedInstance.delegate = self
        
        // Block Message View
        self.blockView.isHidden = true
        self.blockLabel.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, text: "")
        self.bottomLoader.isHidden = true
        ADMIN_VIEW_MODEL.profileModel = nil
        // Init imagePicker
        self.imagePicker = ImagePicker(presentationController: self , delegate: self)
        // self.sendView.cornerViewMiniumRadius()
        self.sendButton.cornerMiniumRadius()
        
        // Register Tableview Cell
        self.tableView.register(UINib(nibName: "ChatSubTableViewCell", bundle: nil), forCellReuseIdentifier: "ChatSubTableViewCell")
        self.tableView.register(UINib(nibName: "AudioTableViewCell", bundle: nil), forCellReuseIdentifier: "AudioTableViewCell")
        
        self.tableView.estimatedRowHeight = 70.0  //Give an approximation here
        self.tableView.rowHeight = UITableView.automaticDimension
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(sender:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(sender:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        // Add RefreshController
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: UIControl.Event.valueChanged) //new
        if #available(iOS 10.0, *) {
            self.tableView.refreshControl = refreshControl
        } else {
            self.tableView.addSubview(refreshControl)
        }
        self.sendButton.setImage(#imageLiteral(resourceName: "send_icon_24").imageFlippedForRightToLeftLayoutDirection(), for: .normal)
        
        self.callTitleLabel.config(color: UIColor(named: "AppTextColor") ?? .white, font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, text: "do you want to make a video or audio call")
        self.audioCallTextLabel.config(color: UIColor(named: "AppTextColor") ?? .white, font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, text: "video")
        self.videoCallTextLabel.config(color: UIColor(named: "AppTextColor") ?? .white, font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, text: "audio")
        self.callView.cornerViewMiniumRadius()
        self.callView.isHidden = true
        
        // Message TextView
        self.textView.config(color: UIColor(named: "ThirdryTextColor") ?? .white, font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "writemessage")
        self.isFound = true
        self.textView.addDoneButtonOnKeyboard()
        self.loadData()
        
        // Smart Reply
        self.smartReplyCollectionView.isHidden = true
        self.smartReplyCollectionView.register(UINib(nibName: "SmartReplyCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "SmartReplyCollectionViewCell")
        
        self.collectionView.register(UINib(nibName: "HomeFilterCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "HomeFilterCollectionViewCell")
        
        if let flowLayout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            flowLayout.estimatedItemSize = CGSize(width: 1, height: 1)
        }
        
        self.callView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.callViewAct)))
        self.loadChatBannerAd()
    }

    private func loadChatBannerAd() {
        let admin = ADMIN_VIEW_MODEL.adminModel?.result
        let enabled = ((admin?.adsenseEnable ?? 0) == 1 || (admin?.googleAds ?? "").lowercased() == "enable") && !BANNNER_ID.isEmpty
        guard enabled, let mainStack = self.sendWholeView.superview as? UIStackView else { return }

        let bannerContainer = UIView()
        bannerContainer.backgroundColor = .white
        bannerContainer.layer.borderColor = UIColor.lightGray.cgColor
        bannerContainer.layer.borderWidth = 1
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
        mainStack.addArrangedSubview(bannerContainer)
        bannerContainer.widthAnchor.constraint(equalTo: mainStack.widthAnchor).isActive = true
        banner.load(GADRequest())
        self.chatBannerView = banner
    }
    @objc func callViewAct() {
        self.callView.isHidden = true
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        CURRENT_CHAT = ""
        self.navigationItem.leftBarButtonItem = nil
        self.navigationItem.rightBarButtonItems = nil
        self.navigationItem.titleView = nil
    }
    
    override func viewWillAppear(_ animated: Bool) {
        SocketIOManager.sharedInstance.connect(false)
        self.navigationController?.isNavigationBarHidden = false
        self.callView.isHidden = true
        CURRENT_CHAT = (ADMIN_VIEW_MODEL.profileModel?.result.fullName ?? "")
    }
    @objc func keyboardWillShow(sender: NSNotification) {
        let info = sender.userInfo!
        let keyboardFrame: CGRect = (info[UIResponder.keyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        var newHeight = keyboardFrame.height
        if #available(iOS 11.0, *) {
            newHeight = keyboardFrame.height - view.safeAreaInsets.bottom + 10
        } else {
            newHeight = keyboardFrame.height + 10
        }
        self.stackViewBottomConst.constant = newHeight
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            if !self.refreshControl.isRefreshing {
                
                self.tableView.reloadData()
                
                self.changeIntoLTR()
                DispatchQueue.main.async {
                    if self.chatModelArray.count > 1 {
                        self.tableView.scrollToRow(at: IndexPath(row: (self.chatModelArray.count - 1), section: 0), at: .bottom, animated: false)
                        self.view.layoutIfNeeded()
                    }
                }
            }
            
        })
        print(self.stackViewBottomConst.constant)
        self.viewDidLayoutSubviews()
    }
    @objc func keyboardWillHide(sender: NSNotification) {
        self.stackViewBottomConst.constant = 10
        print(self.stackViewBottomConst.constant)
        DispatchQueue.main.async {
            
            self.tableView.reloadData()
            
            self.changeIntoLTR()
            if (self.chatModelArray.count - 1) > 0 {
                self.tableView.scrollToRow(at: IndexPath(row: (self.chatModelArray.count - 1), section: 0), at: .bottom, animated: false)
            }
        }
    }
    func NavigationBarButtonItem() {
        // Back Button in NavigationBar
        let button: UIButton = UIButton(type: UIButton.ButtonType.custom)
        //button.setImage(#imageLiteral(resourceName: "detail_back"), for: UIControl.State.normal)
        button.setImage(#imageLiteral(resourceName: "detail_back").imageFlippedForRightToLeftLayoutDirection(), for: UIControl.State.normal)
        button.tintColor = UIColor(named: "whitecolor")
        button.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
        button.tag = 0
        button.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: -6)
        }
        else {
            button.contentEdgeInsets = UIEdgeInsets(top: 0, left: -6, bottom: 0, right: 6)
        }
        
        button.addTarget(self, action: #selector(self.leftBarButtonAct(_:)), for: .touchUpInside)
        // User Image
        let button1: UIButton = UIButton(type: UIButton.ButtonType.custom)
        button1.contentMode = .scaleAspectFit
        button1.imageView?.contentMode = .scaleAspectFill
        button1.setImage(#imageLiteral(resourceName: "applogo"), for: .normal)
        let imageView = UIImageView(image: #imageLiteral(resourceName: "applogo"))
        button1.widthAnchor.constraint(equalToConstant: 35).isActive = true
        button1.heightAnchor.constraint(equalToConstant: 35).isActive = true
        imageView.sd_setImage(with: URL(string: item_Img), placeholderImage: #imageLiteral(resourceName: "applogo")) { (image, error, cache, url) in
            button1.setImage((image ?? #imageLiteral(resourceName: "applogo")), for: .normal)
        }
        button1.layer.cornerRadius = 17.5
        button1.clipsToBounds = true
        button1.tag = 1
        button1.addTarget(self, action: #selector(self.leftBarButtonAct(_:)), for: .touchUpInside)
        
        // User Name
        
        let button2: UIButton = UIButton(type: UIButton.ButtonType.custom)
        button2.titleLabel?.lineBreakMode = .byTruncatingTail
        button2.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 17) ?? UIFont.systemFont(ofSize: 14)
        button2.setTitle((item_name), for: .normal)
        CURRENT_CHAT = (ADMIN_VIEW_MODEL.profileModel?.result.fullName ?? "")
        button2.tag = 2
        button2.addTarget(self, action: #selector(self.leftBarButtonAct(_:)), for: .touchUpInside)
        
        button2.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
        // Add Left bar Button Items
        let stackview = UIStackView.init(arrangedSubviews: [button,button1, button2])
        //        stackview.distribution = .equalSpacing
        stackview.axis = .horizontal
        stackview.alignment = .center
        stackview.spacing = 10
        //stackview.semanticContentAttribute = .forceLeftToRight
        
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: stackview).withoutLiquidGlass()
    }
    func rightBarButtonItem() {
        // More Button
        let rbutton: UIButton = UIButton(type: UIButton.ButtonType.custom)
        rbutton.setImage(#imageLiteral(resourceName: "option"), for: UIControl.State.normal)
        rbutton.tintColor = UIColor(named: "whitecolor")
        rbutton.frame = CGRect(x: (self.view.frame.size.width - 30), y: 0, width: 12, height: 20)
        rbutton.tag = 0
        rbutton.imageEdgeInsets = UIEdgeInsets(top: 3, left: 3, bottom: 3, right: 3)
        //rbutton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: -6)
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            rbutton.contentEdgeInsets = UIEdgeInsets(top: 0, left: -6, bottom: 0, right: 6)
        }
        else {
            rbutton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: -6)
        }
        
        
        rbutton.addTarget(self, action: #selector(self.rightBarButtonTabbed), for: .touchUpInside)
        rbutton.imageView?.contentMode = .scaleAspectFit
        
        
        // Chat Translate ADDONS
        let rbutton3: UIButton = UIButton(type: UIButton.ButtonType.custom)
        rbutton3.setImage(#imageLiteral(resourceName: "carrier_call"), for: UIControl.State.normal)
        rbutton3.tintColor = UIColor(named: "whitecolor")
        rbutton3.frame = CGRect(x: (self.view.frame.size.width - 150), y: 0, width: 12, height: 20)
        rbutton3.tag = 3
        rbutton3.contentEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: -6)
        
        rbutton3.imageEdgeInsets = UIEdgeInsets(top: 3, left: 3, bottom: 3, right: 3)
        rbutton3.contentEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: -6)
        
        rbutton3.addTarget(self, action: #selector(self.rightBarButtonTabbed), for: .touchUpInside)
        if ((ADMIN_VIEW_MODEL.profileModel?.result.mobileNo ?? "") != "") && (ADMIN_VIEW_MODEL.profileModel?.result.showMobileNo ?? false) {
            self.navigationItem.rightBarButtonItems = [UIBarButtonItem(customView: rbutton).withoutLiquidGlass(), UIBarButtonItem(customView: rbutton3).withoutLiquidGlass()]
            
        }
        else {
            self.navigationItem.rightBarButtonItems = [UIBarButtonItem(customView: rbutton).withoutLiquidGlass()]
        }
        
    }
    func resizedImage(at image: UIImage, for size: CGSize) -> UIImage? {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { (context) in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
    
    @objc func rightBarButtonTabbed(_ sender: UIButton) {
        if sender.tag == 0 {
            // More Button Act
            var blockTitle = ""
            if (self.blockedByMe) {
                blockTitle = "unblock_user"
            }
            else {
                blockTitle = "block_user"
            }
            let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
            alert.addAction(UIAlertAction(title: getLanguage["safety_tips"] ?? "", style: .default, handler: { (UIAlertAction) in
                let pageObj = HelpViewController()
                pageObj.viewType = "safety_tips"
                self.navigationController?.pushViewController(pageObj, animated: true)
            }))
            
            if self.userstatus == "2" ||  self.userstatus == "0"{
                
            }else{
                if !(self.block) {
                    alert.addAction(UIAlertAction(title: getLanguage[blockTitle] ?? "", style: .default, handler: { (UIAlertAction) in
                        self.blockAct()
                    }))
                }
            }
            
            alert.addAction(UIAlertAction(title: getLanguage["cancel"] ?? "", style: .cancel, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }
        else if sender.tag == 1 {
            // MARK: Translation
            /*
             let pageObj = TranslateViewController()
             pageObj.refreshPage = { (_ refresh: Bool) in
             if refresh {
             self.tableView.reloadData()
             self.changeIntoLTR()
             }
             }
             self.navigationController?.pushViewController(pageObj, animated: true)
             
             */
        }
        else if sender.tag == 2{
            if !self.blockView.isHidden {
                
                if self.userstatus == "0" || self.userstatus == "2"{
                    let alert = UIAlertController(title: getLanguage["alert"] ?? "", message: self.blockLabel.text!, preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                }
                else{
                    let alert = UIAlertController(title: nil, message: getLanguage["chat_block_message"] ?? "", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                }
                
            }
            else {
                if self.callView.isHidden {
                    self.view.endEditing(true)
                    self.callView.isHidden = false
                }
                else {
                    self.view.endEditing(false)
                    self.callView.isHidden = true
                }
            }
            
        }
        else if sender.tag == 3 {
            // Call Button Act
            if (ADMIN_VIEW_MODEL.profileModel?.result.mobileNo ?? "") != "" && self.blockView.isHidden{
                
                if (self.block) {
                    let alert = UIAlertController(title: getLanguage["alert"] ?? "", message: self.blockLabel.text!, preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                }
                else {
                    if let callUrl = URL(string: "telprompt://+\(ADMIN_VIEW_MODEL.profileModel?.result.mobileNo ?? "")".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""), UIApplication.shared.canOpenURL(callUrl) {
                        UIApplication.shared.open(callUrl, options: [:], completionHandler: nil)
                    }
                    else {
                    }
                }
            }
            else {
                
                if !self.blockView.isHidden {
                    
                    if self.userstatus == "0" || self.userstatus == "2"{
                        let alert = UIAlertController(title: getLanguage["alert"] ?? "", message: self.blockLabel.text!, preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                        self.present(alert, animated: true, completion: nil)
                    }
                    else{
                        let alert = UIAlertController(title: nil, message: getLanguage["chat_block_message"] ?? "", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                        self.present(alert, animated: true, completion: nil)
                    }
                    
                    
                }
            }
        }
        
    }
    
    
    @IBAction func callButtonAct(_ sender: UIButton) {
        /*
         let random_id = Utility.shared.random()
         let pageobj = CallViewController()
         pageobj.receiverId =  self.receiverId
         pageobj.receiverName = (ADMIN_VIEW_MODEL.profileModel?.result.userName ?? "")
         pageobj.receiverImage = (ADMIN_VIEW_MODEL.profileModel?.result.userImg ?? "")
         pageobj.random_id = random_id
         pageobj.chatId = self.chatId
         pageobj.senderFlag = true
         pageobj.call_type = sender == videoCallButton ? "video" : "audio"
         pageobj.modalPresentationStyle = .fullScreen
         self.present(pageobj, animated: true, completion: nil)
         */
    }
    @objc func cancelButtonTapped(){
        self.callView.isHidden = true
    }
    func blockAct() {
        if (self.blockedByMe) {
            
            self.blockUnBlockAct(type: "unblock")
            
        }
        else {
            let alert = UIAlertController(title: nil, message: getLanguage["block_msg"] ?? "", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: getLanguage["block"] ?? "block", style: .default, handler: { (UIAlertAction) in
                
                self.blockUnBlockAct(type: "block")
                
            }))
            alert.addAction(UIAlertAction(title: getLanguage["cancel"] ?? "", style: .cancel, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }
    }
    
    /*
     @objc func detectHeadphonePlugged(){
     let outputs = AVAudioSession.sharedInstance().currentRoute.outputs
     print("route count \(outputs.count)")
     for output in outputs{
     print("HEADPHONE CHECK \(output.portType)")
     if output.portType == AVAudioSession.Port.bluetoothA2DP || output.portType == AVAudioSession.Port.bluetoothHFP || output.portType == AVAudioSession.Port.bluetoothLE || output.portType == AVAudioSession.Port.headphones{
     print("HEADPHONE ADDED")
     self.blueToothFlag = true
     }else
     {
     self.blueToothFlag = false
     print("HEADPHONE REMOVED")
     }
     }
     }
     */
    
    
    func blockUnBlockAct(type: String) {
        
        Utility.shared.startAnimation(viewController: self)
        self.viewModel.chatActionData(user_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), action_id: self.receiverId, action_value: type, onSuccess: { (success) in
            Utility.shared.stopAnimation(viewController: self)
            if (self.blockedByMe) {
                
                self.blockedByMe = false
                self.blockView.isHidden = true
                self.collectionView.isHidden = false
                self.sendWholeView.isHidden = false
                
            }
            else {
                // SocketIOManager.sharedInstance.disconnect()
                self.navigationController?.popViewController(animated: true)
            }
        }) { (failure) in
            Utility.shared.stopAnimation(viewController: self)
        }
    }
    @objc func leftBarButtonAct(_ sender: UIButton) {
        if sender.tag == 0 {
            // Back Button Act
            // SocketIOManager.sharedInstance.disconnect()
            self.navigationController?.popViewController(animated: true)
        }
        else {
            // User Image Act
            
            if self.userstatus == "2" || self.userstatus == "0"{
                
                let alert = UIAlertController(title: getLanguage["alert"] ?? "", message: self.blockLabel.text!, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                self.present(alert, animated: true, completion: nil)
            }else {
                
                let pageObj = ViewProfileViewController()
                pageObj.userId = self.receiverId
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
            /*
             if self.userstatus == "2" || self.userstatus == "0"{
             let alert = UIAlertController(title: getLanguage["alert"] ?? "", message: self.blockLabel.text!, preferredStyle: .alert)
             alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
             self.present(alert, animated: true, completion: nil)
             }else {
             let pageObj = ViewProfileViewController()
             pageObj.userId = self.receiverId
             pageObj.block = self.block
             pageObj.blockedByMe = self.blockedByMe
             self.navigationController?.pushViewController(pageObj, animated: true)
             }
             */
            
        }
    }
    func loadAdminProfileData() {
        
    }
    func loadData() {
        Utility.shared.startAnimation(viewController: self)
        
        self.viewModel.getChatData(
            sender_id:(UserDefaultModule.shared.getUserData()?.user_id ?? ""),
            receiver_id: self.receiverId,
            type: "normal",
            source_id: "\(self.itemDetails?.id ?? 0)",
            offset: "0", limit: "20",
            onSuccess: { (success) in
                
            if success {
                if self.offSet == 0 {
                    self.chatModelArray.removeAll()
                }
                self.chatModelArray = self.viewModel.chatModel?.chats ?? [ChildChatModel]()
                self.isFound = false
                // Sync header item title & thumbnail from latest "about" message if not passed on entry
                if let latestAbout = self.chatModelArray.last(where: { ($0.type ?? "").lowercased() == "about" }) {
                    if self.item_name.isEmpty, let title = latestAbout.itemTitle, !title.isEmpty {
                        self.item_name = title
                    }
                    if self.item_Img.isEmpty, let img = latestAbout.itemImage, !img.isEmpty {
                        self.item_Img = img
                    }
                }
                if self.item_name.isEmpty, let title = self.itemDetails?.itemTitle, !title.isEmpty {
                    self.item_name = title
                }
                if self.item_Img.isEmpty, let img = self.itemDetails?.photos.first?.itemImage, !img.isEmpty {
                    self.item_Img = img
                }
            }
                
            self.userstatus = self.viewModel.chatModel?.userstatus ?? ""
            
            self.block = self.viewModel.chatModel?.block ?? false
            self.blockedByMe = self.viewModel.chatModel?.blockedByMe ?? false
            self.updateBlockView()
                
            Utility.shared.stopAnimation(viewController: self)
            if self.offSet == 0 {
                self.isFound = false
            }
            self.tableView.reloadData()
            self.changeIntoLTR()
            DispatchQueue.main.async {
                if (self.chatModelArray.count - 1) > 0 {
                    self.tableView.scrollToRow(at: IndexPath(row: (self.chatModelArray.count - 1), section: 0), at: .bottom, animated: false)
                }
            }
        }, onFailure: { (failure) in
            Utility.shared.stopAnimation(viewController: self)
        })
        ADMIN_VIEW_MODEL.getProfileData(user_id: self.receiverId, user_name: "", profile_id: self.receiverId,type: "chat", onSuccess: { (success) in
            self.NavigationBarButtonItem()
            self.rightBarButtonItem()
            
            self.updateBlockView()
            self.senderUsername = (ADMIN_VIEW_MODEL.profileModel?.result.userName ?? "")
            
        }) { (failure) in
            Utility.shared.stopAnimation(viewController: self)
        }
        
     
    }
    func updateBlockView() {
        self.blockView.isHidden = true
        /*
         if (self.block || self.blockedByMe) {
         self.sendWholeView.isHidden = true
         self.collectionView.isHidden = true
         self.smartReplyCollectionView.isHidden = true
         self.blockView.isHidden = false
         self.blockLabel.text = (self.block) == true ? (getLanguage["other_block"] ?? "") : (getLanguage["youf_block"] ?? "")
         }
         else {
         self.collectionView.isHidden = false
         self.sendWholeView.isHidden = false
         DispatchQueue.main.async {
         self.collectionView.reloadData()
         }
         }
         */
        
        if self.block || self.blockedByMe || self.userstatus == "0" || self.userstatus == "2"{
            self.sendWholeView.isHidden = true
            self.collectionView.isHidden = true
            self.smartReplyCollectionView.isHidden = true
            self.blockView.isHidden = false
            
            if self.userstatus == "0"{
                self.blockLabel.text = getLanguage["Account deactivated by admin"] ?? ""
            }else if self.userstatus == "2"{
                self.blockLabel.text = getLanguage["Account deleted by user"] ?? ""
            }else {
                self.blockLabel.text = (self.block) == true ? (getLanguage["other_block"] ?? "") : (getLanguage["youf_block"] ?? "")
            }
            
        }
        else {
            self.collectionView.isHidden = false
            self.sendWholeView.isHidden = false
            DispatchQueue.main.async {
                self.collectionView.reloadData()
            }
        }
        
    }
    @IBAction func gifBtnAct(_ sender: UIButton) {
        
    }
    
    @IBAction func chatButtonAct(_ sender: UIButton) {
        if sender == attachmentButton {
            self.view.endEditing(true)
            let alertController = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
            if let action = self.imagePicker.action(for: .camera, title: getLanguage["Take photo"] ?? "") {
                alertController.addAction(action)
            }
            if let action = self.imagePicker.action(for: .photoLibrary, title: getLanguage["Photo library"] ?? "") {
                alertController.addAction(action)
            }
            
            alertController.addAction(UIAlertAction(title: getLanguage["cancel"] ?? "cancel", style: .cancel, handler: nil))
            self.present(alertController, animated: true, completion: nil)
        }
        else if sender == locationButton {
            
            let pageObj = LocationViewController()
            pageObj.delegate = self
            pageObj.viewType = "chat"
            self.navigationController?.pushViewController(pageObj, animated: true)
            
            // MARK: Mabbox Addon
            /*
             let pageObj = MapViewController()
             pageObj.delegate = self
             pageObj.viewType = "chat"
             self.navigationController?.pushViewController(pageObj, animated: true)
             */
        }
        else {
            if self.textView.tag != 0 && !self.textView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                let messageText = self.textView.text!
                let activeProductID = (self.itemDetails?.id ?? 0) != 0 ? "\(self.itemDetails?.id ?? 0)" : ""
                if let warningMessage = self.restrictedKeywordWarning(for: messageText) {
                    self.presentSafetyKeywordAlert(warningMessage: warningMessage) { [weak self] in
                        self?.sendChat(message: messageText, current_latitude: "", current_longitude: "", image_url: "", source_id: activeProductID, type: "normal", viewUrl: "", message_content: "1")
                    }
                } else {
                    self.sendChat(message: messageText, current_latitude: "", current_longitude: "", image_url: "", source_id: activeProductID, type: "normal", viewUrl: "", message_content: "1")
                }
            }
            else {
                let alert = UIAlertController(title: nil, message: getLanguage["type_your_message"] ?? "", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                self.present(alert, animated: true, completion: nil)
            }
        }
    }

    private func restrictedKeywordWarning(for message: String) -> String? {
        guard let rules = ADMIN_VIEW_MODEL.adminModel?.result.chatSecurity, !rules.isEmpty else { return nil }
        let lowered = message.lowercased()
        for rule in rules {
            let parts = rule.components(separatedBy: "__")
            let keyword = (parts.first ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !keyword.isEmpty else { continue }
            if lowered.contains(keyword) {
                let body = parts.dropFirst().joined(separator: "__").trimmingCharacters(in: .whitespacesAndNewlines)
                return body.isEmpty ? (getLanguage["safety_tips"] ?? "Please keep your conversation safe inside Fasak.") : body
            }
        }
        return nil
    }

    private func presentSafetyKeywordAlert(warningMessage: String, onContinue: @escaping () -> Void) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .left
        let attributedMsg = NSAttributedString(
            string: warningMessage,
            attributes: [
                .font: UIFont(name: APP_FONT_REGULAR, size: 14) ?? UIFont.systemFont(ofSize: 14),
                .paragraphStyle: paragraph
            ]
        )
        let alert = UIAlertController(title: getLanguage["alert"] ?? "Safety Alert", message: warningMessage, preferredStyle: .alert)
        alert.setValue(attributedMsg, forKey: "attributedMessage")
        alert.addAction(UIAlertAction(title: getLanguage["cancel"] ?? "Cancel", style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "Continue", style: .default, handler: { _ in
            onContinue()
        }))
        self.present(alert, animated: true, completion: nil)
    }
    
    func sendChat(message: String,  current_latitude: String, current_longitude: String, image_url: String, source_id: String, type: String, viewUrl: String, audioDuration: String = "", message_content: String = "1") {
        SocketIOManager.sharedInstance.messageTyping(message: "untype", senderId: (ADMIN_VIEW_MODEL.profileModel?.result.userName ?? ""), exchage_type: false)
        let timeStamp = Date().timeIntervalSince1970
        self.smartReplyCollectionView.isHidden = true
        self.textView.text = ""
        // self.textViewDidChange(self.textView)
        // self.textViewHeightConst.constant = 45
        // self.textViewHeightConst.priority = .defaultHigh
        let currentProductId = (!source_id.isEmpty && source_id != "0") ? source_id : ((self.itemDetails?.id ?? 0) != 0 ? "\(self.itemDetails?.id ?? 0)" : "")
        let previousProductId = self.chatModelArray.last?.itemId ?? ""
        let productChanged = !currentProductId.isEmpty && previousProductId != currentProductId
        var typeVal = type
        var finalSourceID = source_id
        if type == "normal" {
            if isFromItemDetails || productChanged {
                typeVal = "about"
                finalSourceID = currentProductId
            } else {
                typeVal = "normal"
            }
        }
        self.isFromItemDetails = false
        if productChanged {
            self.NavigationBarButtonItem()
        }
        let messageVal = MessageModel(chatTime: (Int(timeStamp)), imageName: image_url, message: message, userImage: ADMIN_VIEW_MODEL.profileModel?.result.userImg ?? "", userName: ADMIN_VIEW_MODEL.profileModel?.result.userName ?? "", uploadImage: image_url, latitude:current_latitude, longitude: current_longitude, uploadAudio:viewUrl, image_url: "")
        let chatModel = ChildChatModel(type: typeVal, receiver: (ADMIN_VIEW_MODEL.profileModel?.result.userName ?? ""), sender: (UserDefaultModule.shared.getUserData()?.userName ?? ""), message: messageVal, sourceID: finalSourceID, itemImage: self.itemDetails?.photos.first?.itemUrlMain350 ?? "", itemTitle: self.itemDetails?.itemTitle ?? "", audioDuration: audioDuration)
        self.chatModelArray.append(chatModel)
        
        self.tableView.reloadData()
        
        self.changeIntoLTR()
        DispatchQueue.main.async {
            SocketIOManager.sharedInstance.messageTyping(message: "untype", senderId: (ADMIN_VIEW_MODEL.profileModel?.result.userName ?? ""), exchage_type: false)
            if (self.chatModelArray.count - 1) > 0 {
                self.tableView.scrollToRow(at: IndexPath(row: (self.chatModelArray.count - 1), section: 0), at: .bottom, animated: false)
            }
        }
        
        SocketIOManager.sharedInstance.chatMessage(message: message, userImage: (ADMIN_VIEW_MODEL.profileModel?.result.userImg ?? ""), userName: (UserDefaultModule.shared.getUserData()?.userName ?? ""), type: typeVal, messageContent: message_content, lat: current_latitude, lon: current_longitude, view_url: image_url, offerId: "0", senderId: (ADMIN_VIEW_MODEL.profileModel?.result.userName ?? ""), exchage_type: false, chatTime: (Int(timeStamp)), audio_duration: audioDuration, chatURL: self.viewModel.chatModel?.chatUrl ?? "")
        
        self.viewModel.sendChatData(sender_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), chat_id: self.chatId, type: typeVal, message: message, source_id: finalSourceID, current_latitude: current_latitude, current_longitude: current_longitude, image_url: viewUrl, chat_type: "normal", timeStamp: (Int(timeStamp)), audio_url: image_url, created_date: "", audio_duration: audioDuration,onSuccess:{ (success) in
            if success {
            }
        }) { (failure) in
        }
        
    }
}
extension ChatViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.chatModelArray.count
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let chat = self.chatModelArray[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "ChatSubTableViewCell") as! ChatSubTableViewCell
        cell.semanticContentAttribute = .forceLeftToRight
        cell.languageButton.tag = indexPath.row
        cell.acceptButton.removeTarget(self, action: #selector(acceptButtonAct), for: .touchUpInside)
        cell.acceptButton.addTarget(self, action: #selector(acceptButtonAct), for: .touchUpInside)
        cell.declineButton.removeTarget(self, action: #selector(declineButtonAct(_:)), for: .touchUpInside)
        cell.declineButton.addTarget(self, action: #selector(declineButtonAct(_:)), for: .touchUpInside)
        cell.buyNowButton.removeTarget(self, action: #selector(buynowButtonAct), for: .touchUpInside)
        cell.buyNowButton.addTarget(self, action: #selector(buynowButtonAct), for: .touchUpInside)
        cell.acceptButton.tag = indexPath.row
        cell.declineButton.tag = indexPath.row
        cell.buyNowButton.tag = indexPath.row
        
        if self.chatModelArray.count > indexPath.row {
            let item = self.chatModelArray[indexPath.row]
            let prevItemId = indexPath.row > 0 ? (self.chatModelArray[indexPath.row - 1].itemId ?? "") : ""
            if item.type == "about" && !prevItemId.isEmpty && prevItemId == (item.itemId ?? "") {
                let copy = item
                copy.type = "normal"
                cell.loadData(chatModel: copy)
            } else {
                cell.loadData(chatModel: item)
            }
        }
        
        cell.listImageView.tag = indexPath.row
        cell.listImageView.isUserInteractionEnabled = true
        if (cell.listImageView.gestureRecognizers ?? []).isEmpty {
            cell.listImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.listImageAct(_:))))
        }
        cell.refreshChat = {
            self.tableView.beginUpdates()
            if self.chatModelArray.count > 1{
                self.chatModelArray[indexPath.row].message.message = cell.messageLabel.text!
            }
            self.tableView.endUpdates()
        }
        cell.languageButton.isHidden = true
        return cell
    }
    @objc func listImageAct(_ sender: UITapGestureRecognizer) {
        let chatModel = self.chatModelArray[sender.view?.tag ?? 0]
        Utility.shared.startAnimation(viewController: self)
        self.viewModel.searchItemData(item_id: "\(chatModel.itemId ?? "0")", user_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), onSuccess: { (success) in
            Utility.shared.stopAnimation(viewController: self)
            if success {
                if let itemModel = self.viewModel.itemModel?.result.items.first {
                    
                    if self.userstatus == "2"{
                        let alert = UIAlertController(title: getLanguage["alert"] ?? "", message: "Account deleted by user", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                        self.present(alert, animated: true, completion: nil)
                    }else if self.userstatus == "0"{
                        let alert = UIAlertController(title: getLanguage["alert"] ?? "", message: "Account deactivated by admin", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                        self.present(alert, animated: true, completion: nil)
                    }
                    else{
                        let pageObj = ItemDetailsViewController()
                        pageObj.itemDetails = itemModel
                        self.delegate.navigationController.pushViewController(pageObj, animated: true)
                    }
                    
                }
            }
            
        }) { (failure) in
            Utility.shared.stopAnimation(viewController: self)
        }
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if self.chatModelArray.count > indexPath.row {
            let chatModel = self.chatModelArray[indexPath.row]
            if chatModel.type == "share_location" {
                if let url = URL(string: "http://maps.google.com/?saddr=\(self.delegate.currentLocation?.location?.coordinate.latitude ?? 0),\(self.delegate.currentLocation?.location?.coordinate.longitude ?? 0)&daddr=\(chatModel.message.latitude ?? ""),\(chatModel.message.longitude ?? "")&directionsmode=driving&maptype=roadmap&key=\(GOOGLE_MANUAL_API_KEY)") {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
            }
            else if chatModel.type == "image" {
                let fullScreenController = FullScreenSlideshowViewController()
                var imageSource = [SDWebImageSource]()
                
                imageSource.append(SDWebImageSource(urlString: chatModel.message.uploadImage ?? "", placeholder: #imageLiteral(resourceName: "profilelogo"))!)
                fullScreenController.backgroundColor = UIColor(white: 0, alpha: 0.7)
                fullScreenController.closeButton.setImage(#imageLiteral(resourceName: "takeclose"), for: .normal)
                fullScreenController.closeButton.imageEdgeInsets = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
                fullScreenController.closeButton.tintColor = .black
                fullScreenController.inputs = imageSource
                fullScreenController.initialPage = indexPath.row
                
                fullScreenController.slideshow.currentPageChanged = { [weak self] page in
                    if let cell = tableView.cellForRow(at: indexPath) as? ChatSubTableViewCell, let imageView = cell.chatImageView {
                        self?.slideshowTransitioningDelegate?.referenceImageView = imageView
                    }
                }
                present(fullScreenController, animated: true, completion: nil)
            }
        }
    }
    
    @objc func buynowButtonAct(_ sender: UIButton) {
        let index = sender.tag
        let chatModel = chatModelArray[index]
        if self.blockView.isHidden {
            Utility.shared.startAnimation(viewController: self)
            self.viewModel.searchItemData(item_id: chatModel.itemId ?? "", user_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), onSuccess: { (success) in
                if success {
                    if let itemModel = self.viewModel.itemModel?.result.items.first {
                        if itemModel.itemApprove ?? "0" == "0" {
                            Utility.shared.stopAnimation(viewController: self)
                            let alert = UIAlertController(title: nil, message: getLanguage["successfully_postedadmin"] ?? "Listing posted. Waiting for approval.", preferredStyle: .alert)
                            alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                            self.present(alert, animated: true, completion: nil)
                        }
                        else {
                            if itemModel.itemStatus == "onsale" {
                                itemModel.formattedPrice = chatModel.formattedOfferPrice
                                itemModel.formattedTotalPrice = chatModel.formattedTotalOfferPrice
                                itemModel.formattedShippingCost = chatModel.formattedShippingPrice
                                self.itemDetails = itemModel
                                self.loadAddressData(chatModel: chatModel)
                            }
                            else {
                                Utility.shared.stopAnimation(viewController: self)
                                
                                let alert = UIAlertController(title: nil, message: getLanguage["product_has_been_soldout_unexpectedly"] ?? "", preferredStyle: .alert)
                                alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                                self.present(alert, animated: true, completion: nil)
                            }
                        }
                    }
                    
                }
            }) { (failure) in
                Utility.shared.stopAnimation(viewController: self)
            }
        }
    }
    func loadAddressData(chatModel: ChildChatModel) {
       /*
        let addressModel = AddressViewModel()
        addressModel.getShippingAddressAct(user_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), item_id: "\(self.itemDetails?.id ?? 0)", onSuccess: { (success) in
            Utility.shared.stopAnimation(viewController: self)
            if !success {
                let pageObj = AddressViewController()
                pageObj.itemDetails = self.itemDetails
                pageObj.viewType = 1
                pageObj.offerPayment = true
                pageObj.offerPrice = chatModel.offerPrice
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
            else {
                if addressModel.addressListModel?.result.count ?? 0 == 1 {
                    let pageObj = BuyNowViewController()
                    pageObj.addressDetails = addressModel.addressListModel?.result.first
                    pageObj.itemDetails = self.itemDetails
                    pageObj.offerPayment = true
                    pageObj.offerPrice = chatModel.offerPrice
                    self.navigationController?.pushViewController(pageObj, animated: true)
                }
                else {
                    let pageObj = AddressListViewController()
                    pageObj.isFromItemDetails = true
                    pageObj.itemDetails = self.itemDetails
                    pageObj.offerPayment = true
                    pageObj.offerPrice = chatModel.offerPrice
                    
                    self.navigationController?.pushViewController(pageObj, animated: true)
                }
            }
        }) { (failure) in
            Utility.shared.stopAnimation(viewController: self)
        }
        */
    }
    @objc func acceptButtonAct(_ sender: UIButton) {
        let index = sender.tag
        if self.blockView.isHidden {
            Utility.shared.startAnimation(viewController: self)
            self.viewModel.offerStatusData(sender_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), offer_id: "\(self.chatModelArray[index].offerId ?? 0)", status: "accept", chat_id: self.chatId, onSuccess: { (success) in
                Utility.shared.stopAnimation(viewController: self)
                self.loadData()
            }) { (failure) in
                Utility.shared.stopAnimation(viewController: self)
            }
        }
    }
    @objc func declineButtonAct(_ sender: UIButton) {
        let index = sender.tag
        if self.blockView.isHidden {
            Utility.shared.startAnimation(viewController: self)
            self.viewModel.offerStatusData(sender_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), offer_id: "\(self.chatModelArray[index].offerId ?? 0)", status: "decline", chat_id: self.chatId, onSuccess: { (success) in
                Utility.shared.stopAnimation(viewController: self)
                self.loadData()
            }) { (failure) in
                Utility.shared.stopAnimation(viewController: self)
            }
        }
    }
    func TableViewLoadAnimation(_ tag: Int) {
        self.scrollToBottom()
        if tag == 0 {
            self.bottomLoader.isHidden = true
            self.bottomLoader.stopAnimating()
        }
        else {
            self.bottomLoader.isHidden = false
            self.bottomLoader.startAnimating()
        }
    }
    func scrollToBottom(_ isFromLoadData: Bool = false) {
        DispatchQueue.main.async {
            if self.chatModelArray.count > 0 {
                let indexPath = IndexPath(
                    row: (self.chatModelArray.count-1),
                    section: 0)
                self.tableView.scrollToRow(at: indexPath, at: .bottom, animated: false)
                if isFromLoadData {
                    self.isFound = true
                }
            }
        }
    }
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        self.lastContentOffset = scrollView.contentOffset.y
    }
    
    @objc func refresh(_ sender:UIRefreshControl) {
        if !self.isLoadingMore  {
            self.isLoadingMore = true
            self.refreshControl.beginRefreshing()
            DispatchQueue.global(qos: .background).async {
                self.offSet = self.chatModelArray.count
                print("self.offSet\(self.offSet)")
                self.viewModel.getChatData(sender_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), receiver_id: self.receiverId, type: "normal", source_id: "\(self.itemDetails?.id ?? 0)", offset: "\(self.offSet)", limit: "20", onSuccess: { (success) in
                    if success {
                        if self.chatModelArray.count >= 20{
                            self.chatModelArray = ((self.viewModel.chatModel?.chats ?? [ChildChatModel]()) + self.chatModelArray)
                        }
                    }
                    self.refreshControl.endRefreshing()
                    
                    self.tableView.reloadData()
                    self.changeIntoLTR()
                    
                    if (self.viewModel.chatModel?.chats ?? [ChildChatModel]()).count > 0 {
                        self.tableView.scrollToRow(at: IndexPath(row: ((self.viewModel.chatModel?.chats ?? [ChildChatModel]()).count-1), section: 0), at: .top, animated: false)
                    }
                    DispatchQueue.main.async {
                        if (self.viewModel.chatModel?.chats ?? [ChildChatModel]()).count > 0 {
                            print("totalCount: \(self.chatModelArray.count) Perticular Count: \((self.viewModel.chatModel?.chats ?? [ChildChatModel]()).count)")
                            if (self.chatModelArray.count) > ((self.viewModel.chatModel?.chats ?? [ChildChatModel]()).count) {
                                self.tableView.scrollToRow(at: IndexPath(row: ((self.viewModel.chatModel?.chats ?? [ChildChatModel]()).count-1), section: 0), at: .top, animated: false)
                            }
                        }
                        self.isLoadingMore = false
                    }
                }, onFailure: { (failure) in
                    self.refreshControl.endRefreshing()
                })
            }
        }
    }
    
    
    /*
     func scrollViewDidScroll(_ scrollView: UIScrollView) {
     if scrollView == self.tableView && self.lastContentOffset > scrollView.contentOffset.y {
     let contentOffset = scrollView.contentOffset.y
     if contentOffset <= 50 && !self.isLoadingMore {
     self.isLoadingMore = true
     self.refreshControl.beginRefreshing()
     DispatchQueue.global(qos: .background).async {
     self.offSet = self.chatModelArray.count
     print("self.offSet\(self.offSet)")
     self.viewModel.getChatData(sender_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), receiver_id: self.receiverId, type: "normal", source_id: "\(self.itemDetails?.id ?? 0)", offset: "\(self.offSet)", limit: "20", onSuccess: { (success) in
     if success {
     if self.chatModelArray.count >= 20{
     self.chatModelArray = ((self.viewModel.chatModel?.chats ?? [ChildChatModel]()) + self.chatModelArray)
     }
     }
     self.refreshControl.endRefreshing()
     
     self.tableView.reloadData()
     self.changeIntoLTR()
     
     if (self.viewModel.chatModel?.chats ?? [ChildChatModel]()).count > 0 {
     self.tableView.scrollToRow(at: IndexPath(row: ((self.viewModel.chatModel?.chats ?? [ChildChatModel]()).count-1), section: 0), at: .top, animated: false)
     }
     DispatchQueue.main.async {
     if (self.viewModel.chatModel?.chats ?? [ChildChatModel]()).count > 0 {
     print("totalCount: \(self.chatModelArray.count) Perticular Count: \((self.viewModel.chatModel?.chats ?? [ChildChatModel]()).count)")
     if (self.chatModelArray.count) > ((self.viewModel.chatModel?.chats ?? [ChildChatModel]()).count) {
     self.tableView.scrollToRow(at: IndexPath(row: ((self.viewModel.chatModel?.chats ?? [ChildChatModel]()).count-1), section: 0), at: .top, animated: false)
     }
     }
     self.isLoadingMore = false
     }
     }, onFailure: { (failure) in
     self.refreshControl.endRefreshing()
     })
     }
     }
     }
     }
     */
}
extension ChatViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == self.collectionView {
            return (ADMIN_VIEW_MODEL.adminModel?.result.chatTemplate.count ?? 0)
        }
        else {
            return 0
        }
        
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        //        if collectionView == self.collectionView {
        guard let cell: HomeFilterCollectionViewCell = Bundle.main.loadNibNamed("HomeFilterCollectionViewCell", owner: self,options: nil)?.first as? HomeFilterCollectionViewCell else {
            return CGSize.zero
        }
        cell.filterLabel.text = getLanguage[(ADMIN_VIEW_MODEL.adminModel?.result.chatTemplate[indexPath.row].name ?? "")] ?? (ADMIN_VIEW_MODEL.adminModel?.result.chatTemplate[indexPath.row].name ?? "")
        cell.cancelButton.isHidden = true
        cell.setNeedsLayout()
        cell.layoutIfNeeded()
        let size: CGSize = cell.contentView.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
        return CGSize(width: size.width, height: 50)
        /*
         }
         else {
         guard let cell: SmartReplyCollectionViewCell = Bundle.main.loadNibNamed("SmartReplyCollectionViewCell", owner: self,options: nil)?.first as? SmartReplyCollectionViewCell else {
         return CGSize.zero
         }
         cell.smartReplyLabel.text = self.smartReplyArray[indexPath.row].text
         cell.setNeedsLayout()
         cell.layoutIfNeeded()
         let size: CGSize = cell.contentView.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
         return CGSize(width: size.width, height: 50)
         }
         */
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        //        if collectionView == self.collectionView {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeFilterCollectionViewCell", for: indexPath) as! HomeFilterCollectionViewCell
        //            cell.hightConst.constant = 45
        cell.shadowView.cornerViewMiniumRadius()
        cell.isFromChat = true
        cell.shadowView.backgroundColor = UIColor(named: "whitecolor")
        cell.filterLabel.textColor = UIColor(named: "AppThemeColor")
        cell.filterLabel.text = getLanguage[(ADMIN_VIEW_MODEL.adminModel?.result.chatTemplate[indexPath.row].name ?? "")] ?? (ADMIN_VIEW_MODEL.adminModel?.result.chatTemplate[indexPath.row].name ?? "")
        cell.cancelButton.isHidden = true
        return cell
        /*
         }
         else {
         let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SmartReplyCollectionViewCell", for: indexPath) as! SmartReplyCollectionViewCell
         cell.smartReplyLabel.text = self.smartReplyArray[indexPath.row].text
         return cell
         }
         */
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == self.collectionView {
            let templateKey = ADMIN_VIEW_MODEL.adminModel?.result.chatTemplate[indexPath.row].name ?? ""
            let templateText = getLanguage[templateKey] ?? templateKey
            let activeProductID = self.isFromItemDetails ? "\(self.itemDetails?.id ?? 0)" : ""
            if let warningMessage = self.restrictedKeywordWarning(for: templateText) {
                self.presentSafetyKeywordAlert(warningMessage: warningMessage) { [weak self] in
                    self?.sendChat(message: templateText, current_latitude: "", current_longitude: "", image_url: "", source_id: activeProductID, type: "normal", viewUrl: "", message_content: "1")
                }
            } else {
                self.sendChat(message: templateText, current_latitude: "", current_longitude: "", image_url: "", source_id: activeProductID, type: "normal", viewUrl: "", message_content: "1")
            }
        }
        else {
            /*
             self.sendChat(message: getLanguage[self.smartReplyArray[indexPath.row].text] ?? self.smartReplyArray[indexPath.row].text, current_latitude: "", current_longitude: "", image_url: "", source_id: self.isFromItemDetails ? "\(self.itemDetails?.id ?? 0)" : "", type: "normal", viewUrl: "", message_content:"1")
             */
        }
    }
}
extension ChatViewController: ImageDelegate {
    func didSelect(image: UIImage?) {
        self.navigationController?.isNavigationBarHidden = false
        
        if image != nil {
            DispatchQueue.main.async {
                if (self.chatModelArray.count - 1) > 0 {
                    self.tableView.scrollToRow(at: IndexPath(row: (self.chatModelArray.count - 1), section: 0), at: .bottom, animated: false)
                }
            }
            Utility.shared.startAnimation(viewController: self)
            CallParsingFunction().uploadImage(url: UPLOAD_IMAGE_URL, type: "chat", image: image, onSuccess: { (success) in
                Utility.shared.stopAnimation(viewController: self)
                DispatchQueue.main.async {
                    self.navigationController?.isNavigationBarHidden = false
                    self.sendChat(message: "", current_latitude: "", current_longitude: "", image_url: success["Image","View_url"].stringValue, source_id: "0", type: "image", viewUrl: success["Image","Name"].stringValue, message_content: "2")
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
//  extension ChatViewController: locationDelegate {
//     func locationAct(city: String, state: String, country: String,countryCode: String, lat: String, long: String, location: String) {
//          self.sendChat(message: "", current_latitude: lat, current_longitude: long, image_url: "", source_id: "", type: "share_location", viewUrl: "")
//      }
//  }
extension ChatViewController: customLocationDelegate{
    func locationAct(city: String, state: String, country: String, countryCode: String,lat: String, long: String, location: String){
        print("lat \(lat), long \(lat)")
        self.sendChat(message: "", current_latitude: lat, current_longitude: long, image_url: "", source_id: "", type: "share_location", viewUrl: "", message_content: "3")
    }
    
}
// Text View Delegate
extension ChatViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        SocketIOManager.sharedInstance.messageTyping(message: "type", senderId: (ADMIN_VIEW_MODEL.profileModel?.result.userName ?? ""), exchage_type: false)
        
        //         if textView.contentSize.height >= 100 {
        //             textView.isScrollEnabled = true
        //             self.textViewHeightConst.constant = textView.contentSize.height
        //             self.textViewHeightConst.priority = .defaultLow
        //         }
        //         else {
        //             textView.isScrollEnabled = false
        //             self.textViewHeightConst.constant = textView.contentSize.height
        //             self.textViewHeightConst.priority = .defaultLow
        //         }
        
        textViewAct(textView)
    }
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        //        if text.containsEmoji {
        //            return false
        //        }
        if textView.tag == 0 {
            textView.textColor = UIColor(named: "AppTextColor")
            textView.text = ""
            textView.tag = 1
        }
        if text == "\n" {
            if textView.text == "" {
                textView.resignFirstResponder()
                return false
            }
        }
        return true
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        textViewAct(textView)
    }
    func textViewDidEndEditing(_ textView: UITextView) {
        //        textViewAct(textView)
        textViewDidChange(textView)
        DispatchQueue.main.async {
            SocketIOManager.sharedInstance.messageTyping(message: "untype", senderId: (ADMIN_VIEW_MODEL.profileModel?.result.userName ?? ""), exchage_type: false)
        }
        if textView.text == "" {
            textView.text = getLanguage["writemessage"]
            textView.textColor = UIColor(named: "ThirdryTextColor")
            textView.tag = 0
            //            self.sendButton.isHidden = IS_AUDIO
        }
    }
    func textViewAct(_ textView: UITextView) {
        if textView.tag == 0 {
            textView.textColor = UIColor(named: "AppTextColor")
            textView.text = ""
            textView.tag = 1
        }
        else if textView.isFirstResponder{
            if textView.text.count > 0 && textView.tag == 1{
                self.sendButton.isHidden = false
            }
        }
        else {
            if textView.text == "" && textView.tag == 1{
                //                textView.text = getLanguage["writemessage"]
                textView.textColor = UIColor(named: "ThirdryTextColor")
                textView.tag = 0
                //                self.sendButton.isHidden = IS_AUDIO
            }
            else {
                self.sendButton.isHidden = false
                textView.textColor = UIColor(named: "AppTextColor")
            }
        }
    }
}
extension ChatViewController: SocketDelegate {
    
    func getSocketInfo(dict:JSON, type: String) {
        if !(self.blockedByMe){
            // Load Data From Socket
            if type == "message" && (dict["message","userName"].stringValue) == self.senderUsername {
                if (dict["message","type"].stringValue) == "offer" {
                    return
                }
                let messageVal = MessageModel(chatTime: (dict["message","chatTime"].intValue), imageName: (dict["message","userImage"].stringValue), message: (dict["message","message"].stringValue), userImage: (dict["message","userImage"].stringValue), userName: (dict["message","userName"].stringValue), uploadImage: (dict["message","view_url"].string ?? dict["message","item_image"].stringValue), latitude:(dict["message","lat"].stringValue), longitude: (dict["message","lon"].stringValue), uploadAudio:(dict["message","view_url"].string ?? dict["message","item_image"].stringValue), image_url: (dict["message","view_url"].string ?? dict["message","item_image"].stringValue))
                
                
                let socketItemTitle = !dict["message","item_title"].stringValue.isEmpty ? dict["message","item_title"].stringValue : dict["message","message"].stringValue
                let chatModel = ChildChatModel(type: (dict["message","type"].stringValue), receiver: (UserDefaultModule.shared.getUserData()?.userName ?? ""), sender: (ADMIN_VIEW_MODEL.profileModel?.result.userName ?? "") , message: messageVal, sourceID: (dict["message","source_id"].string ?? dict["message","offerId"].string ?? dict["message","offer_id"].stringValue), itemImage: (dict["message","view_url"].string ?? dict["message","item_image"].stringValue), itemTitle: socketItemTitle, audioDuration: (dict["message","audio_duration"].stringValue))
                self.chatModelArray.append(chatModel)
                self.tableView.reloadData()
                DispatchQueue.main.async {
                    if (self.chatModelArray.count - 1) > 0 {
                        self.tableView.scrollToRow(at: IndexPath(row: (self.chatModelArray.count - 1), section: 0), at: .bottom, animated: false)
                    }
                }
                
                
                
                //            self.chatModelArray.append(chatModel)
                
                
                
                self.tableView.reloadData()
                
                DispatchQueue.main.async {
                    if (self.chatModelArray.count - 1) > 0 {
                        self.tableView.scrollToRow(at: IndexPath(row: (self.chatModelArray.count - 1), section: 0), at: .bottom, animated: false)
                    }
                }
                
                
            }
            else {
                if dict["message"].stringValue == "type" && dict["receiver"].stringValue == self.senderUsername {
                    self.bottomLoader.isHidden = false
                    self.bottomLoader.startAnimating()
                }
                else {
                    self.bottomLoader.stopAnimating()
                    self.bottomLoader.isHidden = true
                }
            }
        }
    }
    
}
// Add Ons Extension
extension ChatViewController: JoyslaeAudioRecorderDelegate {
    func updateTimer(_ time: String) {
        //self.audioLabel.text = time
    }
}
