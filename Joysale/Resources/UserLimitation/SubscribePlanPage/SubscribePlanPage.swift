//
//  SubscribePlanPage.swift
//  Joysale_Swift
//
//  Created by MAC pro 2.9Ghz on 09/12/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//
//beginRefreshing
import UIKit
import Stripe
import NVActivityIndicatorView
import Toast_Swift

class SubscribePlanPage: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var activityLoader: NVActivityIndicatorView!
    @IBOutlet weak var errorTitleLabel: UILabel!
    @IBOutlet weak var errorDescLabel: UILabel!
    @IBOutlet weak var noItemStackView: UIStackView!
    @IBOutlet weak var descTitleLabel: UILabel!
    @IBOutlet weak var subscribeNowBtn: UIButton!
    @IBOutlet weak var tableView: UITableView!
    
    var viewModel = PromotionViewModel()
    let delegate = UIApplication.shared.delegate as! AppDelegate
    var itemID = ""
    var type = ""
    private let refreshControl = UIRefreshControl()
    var selectedTag: Int!
    var getSubscriptionID: Subscription?
    var stripeModel = StripeDataModel()
    var from_page = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
       
        self.configUI()
        self.loadData()
     }
    /*
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
    }
     
     override func viewWillDisappear(_ animated: Bool) {
         self.navigationController?.isNavigationBarHidden = false
         NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
     }
    */
    
    override func viewWillAppear(_ animated: Bool) {
        self.setStatusBarBackgroundColor(color: UIColor(named: "AppThemeColor") ?? .black)
        self.navigationController?.isNavigationBarHidden = false
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
    }
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    func configUI() {
        

        self.navigationController?.customNavigationBarView(title: "choose-your_plan", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 20), vc: self)
        self.navigationController?.customRightBarButtonView(title: "", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 14), imageName: "detail_back", isLeft: true, vc: self, transparantView: false)
        
        
        self.errorTitleLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 15), align: .center, text: "sorry")
        self.errorDescLabel.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_BOLD, size: 14), align: .center, text: "noItem")
        self.descTitleLabel.config(color: UIColor(named: "AppTextColor") ?? .darkGray, font: UIFont(name: APP_FONT_REGULAR, size: 17), align: .center, text: "please_subscribe")
        self.subscribeNowBtn.backgroundColor = UIColor(named: "AppThemeColor") ?? .systemRed
        self.subscribeNowBtn.setTitleColor(UIColor(named: "whitecolor") ?? .white, for: .normal)
        self.subscribeNowBtn.config(color: UIColor(named: "whitecolor") ?? .white, font: UIFont(name: APP_FONT_BOLD, size: 15), align: .center, title: "subcribe_now")
        self.subscribeNowBtn.isHidden = false

         
        self.tableView.register(UINib(nibName: "PromotionOptionTableViewCell", bundle: nil), forCellReuseIdentifier: "PromotionOptionTableViewCell")
        self.tableView.register(UINib(nibName: "PromotionHeaderTableViewCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "PromotionHeaderTableViewCell")
        
        self.noItemStackView.isHidden = true
        if #available(iOS 10.0, *) {
            self.tableView.refreshControl = refreshControl
        } else {
            self.tableView.addSubview(refreshControl)
        }
        self.refreshControl.addTarget(self, action: #selector(self.refreshAct), for: .valueChanged)
        self.subscribeNowBtn.cornerMiniumRadius()
    }
    @objc func refreshAct() {
        self.loadData()
    }

    
    @objc func barButtonAction(_ notification: Notification) {
        if let isLeft = notification.userInfo?["isLeft"] as? Int, isLeft == 0 {
            if self.from_page == "camera" {
                self.delegate.initVC(initialView: TabbarController())
            } else {
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    
//    @objc func barButtonAction(_ notification: Notification) {
//        print(notification)
//        if self.from_page == "camera"{
//
//        if let isLeft = notification.userInfo?["isLeft"] as? Int {
//            print(isLeft)
//            let pageObj = HomeViewController()
////            pageObj.isTabBar = true
//            self.delegate.navigationController.pushViewController(pageObj, animated: true)
//        }
////            delegate.initVC(initialView: TabbarController())
//
//  //       }
//        }else{
//
//            if let isLeft = notification.userInfo?["isLeft"] as? Int {
//                print(isLeft)
//            self.navigationController?.popViewController(animated: true)
//
//             }
//        }
//    }
    func loadData() {
         Utility.shared.startAnimation(viewController: self)
        self.view.isUserInteractionEnabled = false
        self.viewModel.getSubcriptionData(onSuccess: { (success) in
            self.tableView.reloadData()
            print(self.getSubscriptionID ?? 0)
            DispatchQueue.main.asyncAfter(deadline: .now()+1){
               self.refreshControl.endRefreshing()
            }
            self.activityLoader.stopAnimating()
            self.view.isUserInteractionEnabled = true
            Utility.shared.stopAnimation(viewController: self)
         }) { (failure) in
            self.refreshControl.endRefreshing()
            self.activityLoader.stopAnimating()
            self.view.isUserInteractionEnabled = true
        }
    }
    @objc func presentStripe() {
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            UIView.appearance().semanticContentAttribute = .forceLeftToRight
        }
        let cSymbol = (self.viewModel.getSubcriptionModel?.result.currencyCode ?? "").trimmingCharacters(in: .whitespaces)
        var price = (self.viewModel.getSubcriptionModel?.result.subscriptions[self.selectedTag].subscription_price ?? "0")
        price = price.trimmingCharacters(in: .whitespaces)
        var paymentSheet: PaymentSheet?
        let viewModel = StripeDataViewModel()
        viewModel.getStripeDetails(amount: price, currency: cSymbol) { (success) in
            if viewModel.stripeModel?.status ?? false {
                guard let viewData = viewModel.stripeModel else {
                    return
                }
                self.stripeModel = viewData
                var configuration = PaymentSheet.Configuration()
                configuration.merchantDisplayName = APP_NAME
                configuration.customer = .init(id: self.stripeModel.customer, ephemeralKeySecret: self.stripeModel.ephemeralKey)
                paymentSheet = PaymentSheet(paymentIntentClientSecret: self.stripeModel.paymentIntent, configuration: configuration)
//                paymentSheet.
                DispatchQueue.main.async {
                    self.subscribeNowBtn.isUserInteractionEnabled = true
                    paymentSheet?.present(from: self) { paymentResult in
                      // MARK: Handle the payment result
                      switch paymentResult {
                      case .completed:
                          if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                              UIView.appearance().semanticContentAttribute = .forceRightToLeft
                          }
                        print("Your order is confirmed")
                        let token = self.stripeModel.paymentIntent.components(separatedBy: "_secret_")
                        self.payAct(type: "stripe", token: token.first ?? "")
                      case .canceled:
                          if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                              UIView.appearance().semanticContentAttribute = .forceRightToLeft
                          }
                          self.subscribeNowBtn.isUserInteractionEnabled = true
                        print("Canceled!")
                          UIApplication.shared.keyWindow?.rootViewController?.view.makeToast(getLanguage["Payment_cancelled"])
                      case .failed(let error):
                          if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                              UIView.appearance().semanticContentAttribute = .forceRightToLeft
                          }
                          self.subscribeNowBtn.isUserInteractionEnabled = true
                        print("Payment failed: \n\(error.localizedDescription)")
                      }
                    }
                }
            }
            else {
                self.subscribeNowBtn.isUserInteractionEnabled = true
                let alert = UIAlertController(title: nil, message: getLanguage["amount_too_small"] ?? "", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                self.present(alert, animated: true, completion: nil)
            }
        } onFailure: { (failure) in
            self.subscribeNowBtn.isUserInteractionEnabled = true
            let alert = UIAlertController(title: nil, message: getLanguage["amount_too_small"] ?? "", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }

    }
        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
 
            return self.viewModel.getSubcriptionModel?.result.subscriptions.count ?? 0
        }
        func numberOfSections(in tableView: UITableView) -> Int {
            
            return 1
        }
 
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PromotionOptionTableViewCell") as! PromotionOptionTableViewCell
        if let promotionData = self.viewModel.getSubcriptionModel?.result.subscriptions[indexPath.row] {
             cell.loadSubcribeData(promotionData1: promotionData, index: indexPath.row)
         }
        if let selectedCell = self.selectedTag, selectedCell == indexPath.row {
            cell.selectedView.isHidden = false
        }
        else {
            cell.selectedView.isHidden = true
        }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.selectedTag = indexPath.row
        if let promotionData = self.viewModel.getSubcriptionModel?.result.subscriptions[indexPath.row] {
            self.getSubscriptionID = promotionData
        }
        self.tableView.reloadData()
    }
        
     @IBAction func promoteBtnTapped(_ sender: UIButton) {
        self.subscribeNowBtn.isUserInteractionEnabled = false
        if self.selectedTag != nil{
            self.startSelectedPaymentFlow()
        } else {
            let alert = UIAlertController(title: nil, message: getLanguage["Choose_SubscriptionPlan"] ?? "", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
            self.subscribeNowBtn.isUserInteractionEnabled = true
            self.present(alert, animated: true, completion: nil)
        }
    }

    private func startSelectedPaymentFlow() {
        let paymentType = (ADMIN_VIEW_MODEL.adminModel?.result.adminPaymentType ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cSymbol = (self.viewModel.getSubcriptionModel?.result.currencyCode ?? "").trimmingCharacters(in: .whitespaces)
        let selectedSub = (self.selectedTag < (self.viewModel.getSubcriptionModel?.result.subscriptions.count ?? 0))
            ? self.viewModel.getSubcriptionModel?.result.subscriptions[self.selectedTag]
            : self.getSubscriptionID
        let price = (selectedSub?.subscription_price ?? "0").trimmingCharacters(in: .whitespaces)
        let subId = "\(self.getSubscriptionID?.id ?? selectedSub?.id ?? 0)"

        if paymentType == "razorpay" {
            self.presentRazorpaySubscription(subscriptionId: subId, price: price, currency: cSymbol)
        } else if paymentType == "payumoney" || paymentType == "payu" {
            self.presentPayUSubscription(subscriptionId: subId, price: price)
        } else {
            self.presentStripe()
        }
    }

    private func presentRazorpaySubscription(subscriptionId: String, price: String, currency: String) {
        let userId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
        Utility.shared.startAnimation(viewController: self)
        self.viewModel.razorSubscriptionOrder(user_id: userId, subscription_id: subscriptionId, currency: currency, amount: price, onSuccess: { [weak self] success, orderId, message in
            guard let self = self else { return }
            Utility.shared.stopAnimation(viewController: self)
            self.subscribeNowBtn.isUserInteractionEnabled = true
            guard success else {
                self.view.makeToast(message.isEmpty ? (getLanguage["somethingwrong"] ?? "Unable to create order") : message)
                return
            }
            let rzpKey = ADMIN_VIEW_MODEL.adminModel?.result.razorpaymentKey ?? ""
            GatewayCheckoutViewController.presentRazorpay(from: self, key: rzpKey, orderId: orderId, amount: price, currency: currency, description: "Subscription") { [weak self] paymentId, returnedOrderId, signature in
                guard let self = self else { return }
                Utility.shared.startAnimation(viewController: self)
                self.view.isUserInteractionEnabled = false
                self.viewModel.requestRazorPaymentVerification(paymentSignature: signature, orderId: returnedOrderId, paymentId: paymentId, type: "paypostplan", subscriptionId: subscriptionId, onSuccess: { [weak self] ok, msg in
                    if ok {
                        self?.completeSubscriptionFlow()
                    } else {
                        self?.finishSubscriptionWithFailure(msg)
                    }
                }) { [weak self] err in
                    self?.finishSubscriptionWithFailure(err)
                }
            } onCancelOrError: { [weak self] _, msg in
                guard let self = self else { return }
                self.subscribeNowBtn.isUserInteractionEnabled = true
                if !msg.isEmpty {
                    self.view.makeToast(msg)
                }
            }
        }) { [weak self] _ in
            guard let self = self else { return }
            Utility.shared.stopAnimation(viewController: self)
            self.subscribeNowBtn.isUserInteractionEnabled = true
        }
    }

    private func presentPayUSubscription(subscriptionId: String, price: String) {
        let userId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
        Utility.shared.startAnimation(viewController: self)
        self.viewModel.getInvoiceNumber(user_id: userId, onSuccess: { [weak self] _, invoiceNo in
            guard let self = self else { return }
            Utility.shared.stopAnimation(viewController: self)
            self.subscribeNowBtn.isUserInteractionEnabled = true
            GatewayCheckoutViewController.presentPayU(from: self, amount: price, productInfo: "Subscription", invoiceNo: invoiceNo) { [weak self] txnId, paidAmt in
                guard let self = self else { return }
                Utility.shared.startAnimation(viewController: self)
                self.view.isUserInteractionEnabled = false
                self.viewModel.payuSubscription(user_id: userId, subscription_id: subscriptionId, txn_id: txnId, paid_amount: paidAmt, udf2: invoiceNo, onSuccess: { [weak self] ok, msg in
                    if ok {
                        self?.completeSubscriptionFlow()
                    } else {
                        self?.finishSubscriptionWithFailure(msg)
                    }
                }) { [weak self] err in
                    self?.finishSubscriptionWithFailure(err)
                }
            } onCancelOrError: { [weak self] _, msg in
                guard let self = self else { return }
                self.subscribeNowBtn.isUserInteractionEnabled = true
                if !msg.isEmpty {
                    self.view.makeToast(msg)
                }
            }
        }) { [weak self] _ in
            guard let self = self else { return }
            Utility.shared.stopAnimation(viewController: self)
            self.subscribeNowBtn.isUserInteractionEnabled = true
        }
    }
 }
extension SubscribePlanPage: PaymentViewControllerDelegate {
    func paymentViewController(_ token: STPToken) {
        self.payAct(type: "stripe", token: "\(token)")
    }
    private func completeSubscriptionFlow() {
        self.activityLoader.stopAnimating()
        Utility.shared.stopAnimation(viewController: self)
        self.view.isUserInteractionEnabled = true
        self.subscribeNowBtn.isUserInteractionEnabled = true
        let rawMsg = self.viewModel.checkoutModel?.message ?? ""
        let alert = UIAlertController(title: getLanguage["alert"] ?? "", message: getLanguage[rawMsg] ?? rawMsg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: getLanguage["ok"], style: .cancel, handler: { _ in
            let pageObj = SubcriptionDetailPage()
            pageObj.isTabBar = true
            self.delegate.navigationController.pushViewController(pageObj, animated: true)
        }))
        self.present(alert, animated: true, completion: nil)
    }

    private func finishSubscriptionWithFailure(_ message: String = "") {
        Utility.shared.stopAnimation(viewController: self)
        self.activityLoader.stopAnimating()
        self.view.isUserInteractionEnabled = true
        self.subscribeNowBtn.isUserInteractionEnabled = true
        let alertMessage = message.isEmpty ? (getLanguage["somethingwrong"] ?? "Payment failed. Please try again.") : message
        let alert = UIAlertController(title: getLanguage["alert"] ?? "Alert", message: alertMessage, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "OK", style: .cancel, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }

    func payAct(type: String, token: String) {
        let cSymbol = (self.viewModel.getSubcriptionModel?.result.currencyCode ?? "").trimmingCharacters(in: .whitespaces)
        self.activityLoader.startAnimating()
        self.view.isUserInteractionEnabled = false

        Utility.shared.startAnimation(viewController: self)
        self.viewModel.subcriptionPayment(user_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), subscription_id: "\(self.getSubscriptionID?.id ?? 0)", pay_nonce: "\(token)", currency_code: cSymbol,type: type,  onSuccess: { [weak self] _ in
            self?.completeSubscriptionFlow()
        }) { [weak self] _ in
            self?.finishSubscriptionWithFailure()
        }
     }
}
