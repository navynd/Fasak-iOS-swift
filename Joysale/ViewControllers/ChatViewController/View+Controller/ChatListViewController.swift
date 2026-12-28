 //
 //  ChatListViewController.swift
 //  Joysale_Swift
 //
 //  Created by Hitasoft on 29/06/20.
 //  Copyright © 2020 Hitasoft. All rights reserved.
 //

 import UIKit
 import GoogleMobileAds
 import WebKit

 class ChatListViewController: UIViewController {
     @IBOutlet weak var bannerView: UIView!
     @IBOutlet weak var noItemDesLabel: UILabel!
     @IBOutlet weak var noItemTitleLabel: UILabel!
     @IBOutlet weak var noItemStackView: UIStackView!

     @IBOutlet weak var tableView: UITableView!
     var viewModel = ChatViewModel()
     var offset = 0
     var isFound = true
     var chatListArray = [ChatListResultModel]()
     private let refreshControl = UIRefreshControl()
    var bannerView1: GADBannerView!
    var popupView: UIView?
    var hasShownPopup = false
    var popupCompletion: (() -> Void)?

     override func viewDidLoad() {
         super.viewDidLoad()
         self.view.addSubview(indicatorView)
         self.configUI()
         NotificationCenter.default.addObserver(self, selector: #selector(updateMsg), name: Notification.Name("updateMsg"), object: nil)
         // Do any additional setup after loading the view.
     }
     deinit {
         NotificationCenter.default.removeObserver(self)
     }
     override func viewWillAppear(_ animated: Bool) {
         
         CURRENT_CHAT = ""
         // Show popup only once per session
         if !hasShownPopup {
             showSafetyTipsPopup {
                 self.loadData()
                 self.loadBannerView()
             }
         } else {
             self.loadBannerView()
         }
     }
     override func viewDidAppear(_ animated: Bool) {
         super.viewDidAppear(animated)
         hasShownPopup = false
         // Ensure banner clears any iOS 26+ custom tab bar height difference on non-notch phones
         if #available(iOS 26.0, *), let tabBar = self.tabBarController?.tabBar {
             let extraHeight = max(0, 56 - tabBar.bounds.height)
             if extraHeight > 0 && self.additionalSafeAreaInsets.bottom != extraHeight {
                 self.additionalSafeAreaInsets.bottom = extraHeight
             }
         }
     }
     
     func configUI() {
         self.noItemStackView.isHidden = true
         self.noItemTitleLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 15), align: .center, text: "sorry")
         self.noItemDesLabel.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 14), align: .center, text: "nomessagefound")
         self.tableView.register(UINib(nibName: "ChatListTableViewCell", bundle: nil), forCellReuseIdentifier: "ChatListTableViewCell")
         self.tableView.sectionHeaderHeight = 0
         if #available(iOS 10.0, *) {
             self.tableView.refreshControl = refreshControl
         } else {
             self.tableView.addSubview(refreshControl)
         }
         self.refreshControl.addTarget(self, action: #selector(self.refreshAct), for: .valueChanged)
         Utility.shared.startAnimation(viewController: self)
        
        /****Addons**/
        self.loadBannerView()
     }
     
     @objc func updateMsg() {
         print("notification tapppedddd")
         self.loadData()
         }


    func loadBannerView() {
        let admin = ADMIN_VIEW_MODEL.adminModel?.result
        var adUnitID = BANNNER_ID
        #if DEBUG
        if adUnitID.isEmpty {
            adUnitID = "ca-app-pub-3940256099942544/6300978111"
        }
        #endif
        let adsEnabled = ((admin?.adsenseEnable ?? 0) == 1 || (admin?.googleAds ?? "").lowercased() == "enable")
        guard adsEnabled, !adUnitID.isEmpty else {
            self.bannerView1?.removeFromSuperview()
            self.bannerView1 = nil
            self.bannerView.isHidden = true
            return
        }

        // Reuse existing banner view when already mounted so viewWillAppear doesn't tear it down mid-load
        if let existing = self.bannerView1, existing.superview === self.bannerView {
            self.bannerView.isHidden = false
            existing.load(GADRequest())
            return
        }

        self.bannerView1?.removeFromSuperview()
        self.bannerView.backgroundColor = .white
        self.bannerView.layer.borderColor = UIColor.lightGray.cgColor
        self.bannerView.layer.borderWidth = 0.5
        self.bannerView.isHidden = false

        let banner = GADBannerView(adSize: GADAdSizeBanner)
        banner.translatesAutoresizingMaskIntoConstraints = false
        banner.adUnitID = adUnitID
        banner.rootViewController = self
        banner.delegate = self
        self.bannerView.addSubview(banner)
        NSLayoutConstraint.activate([
            banner.leadingAnchor.constraint(equalTo: self.bannerView.leadingAnchor),
            banner.trailingAnchor.constraint(equalTo: self.bannerView.trailingAnchor),
            banner.topAnchor.constraint(equalTo: self.bannerView.topAnchor),
            banner.bottomAnchor.constraint(equalTo: self.bannerView.bottomAnchor),
            banner.heightAnchor.constraint(equalToConstant: 50)
        ])
        self.bannerView.superview?.layoutIfNeeded()
        self.bannerView1 = banner
        banner.load(GADRequest())
    }
     @objc func refreshAct() {
         self.offset = 0
         self.isFound = true
         self.chatListArray.removeAll()
         self.tableView.reloadData()
         self.loadData()
     }
     override var preferredStatusBarStyle: UIStatusBarStyle {
           return .lightContent
     }
     func loadData() {
         
         if !indicatorView.isAnimating {
             self.refreshControl.beginRefreshing()
         }
         self.viewModel.getMessages(user_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), offset: "\(self.offset)", limit: "20", onSuccess: { (success) in
             Utility.shared.stopAnimation(viewController: self)
             if !success {
                 self.isFound = false
                 if self.chatListArray.count == 0 {
                     self.noItemStackView.isHidden = false
                 }
                 else {
                     self.noItemStackView.isHidden = true
                 }
             }
             else {
                 if self.offset == 0 {
                     self.chatListArray.removeAll()
                 }
                 if self.viewModel.chatListModel?.result != nil {
                     self.chatListArray += self.viewModel.chatListModel?.result ?? [ChatListResultModel]()
                 }
                 else {
                     self.isFound = false
                 }
                 if self.chatListArray.count == 0 {
                     self.noItemStackView.isHidden = false
                 }
                 else {
                     self.noItemStackView.isHidden = true
                 }
             }
             self.tableView.reloadData()
             self.refreshControl.endRefreshing()
         }) { (failure) in
             self.refreshControl.endRefreshing()
             Utility.shared.stopAnimation(viewController: self)
         }
     }
 }
 extension ChatListViewController: UITableViewDelegate, UITableViewDataSource {
     func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
         return 1
     }
     func numberOfSections(in tableView: UITableView) -> Int {
         return self.chatListArray.count
     }
     func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
         return 0
     }
     func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
         return 3
     }
     func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
         let cell = tableView.dequeueReusableCell(withIdentifier: "ChatListTableViewCell") as! ChatListTableViewCell
         cell.loadData(self.chatListArray[indexPath.section])
         if indexPath.row == (self.chatListArray.count - 1) && self.isFound && indexPath.row >= 20 {
             self.offset = self.chatListArray.count
             self.loadData()
         }
         
        
         
         
         return cell
     }
     
     func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
         let pageObj = ChatViewController()
         hasShownPopup = true
         pageObj.userName = "\(self.chatListArray[indexPath.section].userName ?? "")"
         pageObj.receiverId = "\(self.chatListArray[indexPath.section].userId ?? 0)"
         pageObj.chatId = "\(self.chatListArray[indexPath.section].chatId ?? 0)"
         pageObj.item_name = "\(self.chatListArray[indexPath.section].item_name ?? "")"
         pageObj.item_Img = ""
         self.navigationController?.pushViewController(pageObj, animated: true)
     }

 }
 
 // MARK: - Safety Tips Popup
 extension ChatListViewController {
     func showSafetyTipsPopup(completion: @escaping () -> Void) {
         let delegate = UIApplication.shared.delegate as! AppDelegate
         
         // Remove existing popup if any
         popupView?.removeFromSuperview()
         
         // 1. Create semi-transparent overlay
         popupView = UIView(frame: CGRect(x: 0, y: 0, width: CGFloat(delegate.windowWidth), height: CGFloat(delegate.windowHeight)))
         popupView?.backgroundColor = UIColor(red: CGFloat(0)/255.0, green: CGFloat(0)/255.0, blue: CGFloat(0)/255.0, alpha: 0.0) // Start transparent
         
         // Hide navigation bar and tab bar
         self.navigationController?.setNavigationBarHidden(true, animated: false)
         self.tabBarController?.tabBar.isHidden = true
         
         // Add to window to appear over tab bar
         if let window = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
             window.addSubview(popupView!)
         } else {
             self.view.addSubview(popupView!)
         }
         
         // 2. Create white card view
         let callView = UIView()
         callView.backgroundColor = .white
         callView.frame = CGRect(x: 10, y: CGFloat(delegate.windowHeight/2) - 240, width: CGFloat(delegate.windowWidth) - 20, height: 480)
         callView.layer.cornerRadius = 5.0
         callView.clipsToBounds = true
         callView.alpha = 0.0 // Start invisible
         callView.transform = CGAffineTransform(translationX: 0, y: 100) // Start below
         popupView?.addSubview(callView)
         
         // 3. Alert icon
         let alertImg = UIImageView(frame: CGRect(x: 15, y: 15, width: 25, height: 21))
         alertImg.image = UIImage(systemName: "exclamationmark.triangle.fill")
         alertImg.tintColor = UIColor(named: "AppRedcolur")
         callView.addSubview(alertImg)
         
         // 4. Header label
         let headerLbl = UILabel()
         let title = ADMIN_VIEW_MODEL.adminModel?.result.privacyContent?.title ?? "Safety Tips & by clicking ok you accept Terms and Condition"
         headerLbl.text = title
         headerLbl.textColor = UIColor(named: "AppRedcolur")
         headerLbl.numberOfLines = 0
         headerLbl.font = UIFont(name: APP_FONT_REGULAR, size: 16)
         headerLbl.frame = CGRect(x: 55, y: 0, width: callView.frame.size.width - 65, height: 55)
         callView.addSubview(headerLbl)
         
         // 5. Separator line
         let lineLbl = UILabel()
         lineLbl.backgroundColor = UIColor(named: "graycolor")
         lineLbl.frame = CGRect(x: 15, y: 55, width: callView.frame.size.width - 30, height: 1)
         callView.addSubview(lineLbl)
         
         // 6. WebView for content
         let webView = WKWebView()
         webView.frame = CGRect(x: 15, y: 60, width: callView.frame.size.width - 30, height: 370)
         webView.scrollView.bounces = false
         webView.scrollView.bouncesZoom = false
         
         // Load HTML content
         let content: String = ADMIN_VIEW_MODEL.adminModel?.result.privacyContent?.content ?? ""
         
         let htmlStr = """
         <div style="font-family: \(APP_FONT_REGULAR);text-align:justify;width:\(Int(delegate.windowWidth - 30));word-wrap:break-word; font-size: 19">\(content)</div>
         """
         
         let size = "<header><meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=0.87, minimum-scale=0.87, user-scalable=no'></header>"
         webView.loadHTMLString(size + htmlStr, baseURL: nil)
         callView.addSubview(webView)
         
         // 7. OK button
         let closeBtn = UIButton()
         closeBtn.frame = CGRect(x: 0, y: 440, width: callView.frame.size.width, height: 40)
         closeBtn.backgroundColor = UIColor(named: "AppRedcolur")
         closeBtn.clipsToBounds = true
         closeBtn.titleLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 16)
         closeBtn.setTitleColor(.white, for: .normal)
         closeBtn.setTitle("Ok continue to chat or call", for: .normal)
         closeBtn.addTarget(self, action: #selector(closeSafetyTipsPopup), for: .touchUpInside)
         callView.addSubview(closeBtn)
         
         // Store completion handler as property
         self.popupCompletion = completion
         
         // Animate popup appearance
         UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut, animations: {
             // Fade in overlay
             self.popupView?.backgroundColor = UIColor(red: CGFloat(0)/255.0, green: CGFloat(0)/255.0, blue: CGFloat(0)/255.0, alpha: 0.7)
             
             // Slide up and fade in card
             callView.alpha = 1.0
             callView.transform = .identity
         }, completion: nil)
     }
     
     @objc func closeSafetyTipsPopup(_ sender: UIButton) {
         print("closeSafetyTipsPopup called")
         
         // Animate popup dismissal
         UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseIn, animations: {
             // Fade out overlay
             self.popupView?.backgroundColor = UIColor(red: CGFloat(0)/255.0, green: CGFloat(0)/255.0, blue: CGFloat(0)/255.0, alpha: 0.0)
             
             // Slide down and fade out card
             if let callView = self.popupView?.subviews.first {
                 callView.alpha = 0.0
                 callView.transform = CGAffineTransform(translationX: 0, y: 100)
             }
         }, completion: { _ in
             self.popupView?.removeFromSuperview()
             self.popupView = nil
             self.navigationController?.setNavigationBarHidden(false, animated: false)
             self.tabBarController?.tabBar.isHidden = false
             
             // Execute completion handler
             print("About to call completion handler")
             if let completion = self.popupCompletion {
                 print("Calling completion handler")
                 completion()
                 self.popupCompletion = nil
             } else {
                 print("No completion handler found")
             }
         })
     }


 }
 
 // MARK: - GADBannerViewDelegate
 extension ChatListViewController: GADBannerViewDelegate{
    //banner view delegate
    func bannerViewDidReceiveAd(_ bannerView: GADBannerView) {
        self.bannerView.isHidden = false
        bannerView.isHidden = false
        print("CHAT BANNER LOADED")
    }
    func bannerView(_ bannerView: GADBannerView, didFailToReceiveAdWithError error: Error) {
        self.bannerView.isHidden = true
        print("CHAT BANNER ERROR \(error.localizedDescription)")
    }
}

