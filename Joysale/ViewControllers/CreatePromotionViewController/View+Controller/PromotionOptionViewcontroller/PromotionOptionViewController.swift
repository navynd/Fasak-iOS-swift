//
//  PromotionOptionViewController.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 22/07/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit
import Stripe
import NVActivityIndicatorView
import Toast_Swift

class PromotionOptionViewController: UIViewController {
    
    @IBOutlet weak var activityLoader: NVActivityIndicatorView!
    @IBOutlet weak var payButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    var viewModel = PromotionViewModel()
    var selectedTag: Int!
    let delegate = UIApplication.shared.delegate as! AppDelegate
    var itemID = ""
    var stripeModel = StripeDataModel()
    var paymentSheetFlowController: PaymentSheet.FlowController!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.addSubview(indicatorView)
        self.configUI()
        self.loadData()
        // Do any additional setup after loading the view.
    }
    override func viewDidLayoutSubviews() {
       
    }
    override func viewWillAppear(_ animated: Bool) {
        
    }
    func configUI() {
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.register(UINib(nibName: "PromotionOptionTableViewCell", bundle: nil), forCellReuseIdentifier: "PromotionOptionTableViewCell")
        self.tableView.register(UINib(nibName: "PromotionHeaderTableViewCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "PromotionHeaderTableViewCell")
        self.tableView.sectionHeaderHeight = UITableView.automaticDimension
        self.tableView.estimatedSectionHeaderHeight = 50
        self.tableView.sectionFooterHeight = UITableView.automaticDimension
        self.tableView.estimatedSectionFooterHeight = 50
        self.payButton.backgroundColor = UIColor(named: "AppThemeColor") ?? .white
        self.payButton.cornerMiniumRadius()
        self.payButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, title: "pay_and_promote")
    }
    func loadData() {
        self.activityLoader.startAnimating()
        self.view.isUserInteractionEnabled = false
        self.viewModel.getPromotionData(onSuccess: { (success) in
            self.tableView.reloadData()
            self.activityLoader.stopAnimating()
            self.view.isUserInteractionEnabled = true
        }) { (failure) in
            self.activityLoader.stopAnimating()
            self.view.isUserInteractionEnabled = true
        }
    }
    @IBAction func payButtonAct(_ sender: UIButton) {
        self.payButton.isUserInteractionEnabled = false
        var isValid = true
        if self.view.tag == 1 {
            var promotionID = "0"
            if let selectedCell = self.selectedTag, (self.viewModel.getPromotionModel?.result.otherPromotions.count ?? 0) > selectedCell {
                promotionID = "\(self.viewModel.getPromotionModel?.result.otherPromotions[selectedCell].id ?? 0)"
            }
            if promotionID == "0" {
                isValid = false
            }
        }
        if isValid {
            self.startSelectedPaymentFlow()
        }
        else {
            let alert = UIAlertController(title: nil, message: getLanguage["Please select the Promotion, you like to pay for"] ?? "", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
            self.payButton.isUserInteractionEnabled = true
            self.present(alert, animated: true, completion: nil)
        }
    }

    private func selectedPromotionParams() -> (id: String, price: String, currency: String) {
        let currency = (self.viewModel.getPromotionModel?.result.currencyCode ?? "").trimmingCharacters(in: .whitespaces)
        var promotionID = ""
        var price = "\(self.viewModel.getPromotionModel?.result.urgent ?? 0)"
        if self.view.tag == 1, let selectedCell = self.selectedTag,
           (self.viewModel.getPromotionModel?.result.otherPromotions.count ?? 0) > selectedCell {
            let promo = self.viewModel.getPromotionModel?.result.otherPromotions[selectedCell]
            promotionID = "\(promo?.id ?? 0)"
            price = promo?.price ?? "0"
        }
        return (promotionID, price, currency)
    }

    private func startSelectedPaymentFlow() {
        let paymentType = (ADMIN_VIEW_MODEL.adminModel?.result.adminPaymentType ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let selected = selectedPromotionParams()
        if paymentType == "razorpay" {
            self.presentRazorpayPromotion(promotionID: selected.id, price: selected.price, currency: selected.currency)
        } else if paymentType == "payumoney" || paymentType == "payu" {
            self.presentPayUPromotion(promotionID: selected.id, price: selected.price)
        } else {
            self.presentStripe()
        }
    }

    private func presentRazorpayPromotion(promotionID: String, price: String, currency: String) {
        let userId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
        self.activityLoader.startAnimating()
        self.viewModel.razorPromotionOrder(user_id: userId, item_id: self.itemID, promotion_id: promotionID, currency: currency, amount: price, onSuccess: { [weak self] success, orderId, message in
            guard let self = self else { return }
            self.activityLoader.stopAnimating()
            self.payButton.isUserInteractionEnabled = true
            guard success else {
                self.view.makeToast(message.isEmpty ? (getLanguage["somethingwrong"] ?? "Unable to create order") : message)
                return
            }
            let rzpKey = ADMIN_VIEW_MODEL.adminModel?.result.razorpaymentKey ?? ""
            GatewayCheckoutViewController.presentRazorpay(from: self, key: rzpKey, orderId: orderId, amount: price, currency: currency, description: "Promotion") { [weak self] paymentId, returnedOrderId, signature in
                guard let self = self else { return }
                self.activityLoader.startAnimating()
                self.view.isUserInteractionEnabled = false
                self.viewModel.requestRazorPaymentVerification(paymentSignature: signature, orderId: returnedOrderId, paymentId: paymentId, type: "promotion", itemId: self.itemID, promotionId: promotionID, onSuccess: { [weak self] ok, msg in
                    if ok {
                        self?.completePromotionFlow()
                    } else {
                        self?.finishPromotionWithFailure(msg.isEmpty ? (getLanguage["somethingwrong"] ?? "Payment verification failed") : msg)
                    }
                }) { [weak self] err in
                    self?.finishPromotionWithFailure(err)
                }
            } onCancelOrError: { [weak self] cancelled, msg in
                guard let self = self else { return }
                self.payButton.isUserInteractionEnabled = true
                if !cancelled || !msg.isEmpty {
                    self.view.makeToast(msg)
                }
            }
        }) { [weak self] err in
            self?.finishPromotionWithFailure(err)
        }
    }

    private func presentPayUPromotion(promotionID: String, price: String) {
        let userId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
        self.activityLoader.startAnimating()
        self.viewModel.getInvoiceNumber(user_id: userId, onSuccess: { [weak self] _, invoiceNo in
            guard let self = self else { return }
            self.activityLoader.stopAnimating()
            self.payButton.isUserInteractionEnabled = true
            GatewayCheckoutViewController.presentPayU(from: self, amount: price, productInfo: "Promotion", invoiceNo: invoiceNo) { [weak self] txnId, paidAmt in
                guard let self = self else { return }
                self.activityLoader.startAnimating()
                self.view.isUserInteractionEnabled = false
                self.viewModel.payuPromotion(user_id: userId, item_id: self.itemID, promotion_id: promotionID, txn_id: txnId, paid_amount: paidAmt, udf2: invoiceNo, onSuccess: { [weak self] ok, msg in
                    if ok {
                        self?.completePromotionFlow()
                    } else {
                        self?.finishPromotionWithFailure(msg.isEmpty ? (getLanguage["somethingwrong"] ?? "Payment verification failed") : msg)
                    }
                }) { [weak self] err in
                    self?.finishPromotionWithFailure(err)
                }
            } onCancelOrError: { [weak self] _, msg in
                guard let self = self else { return }
                self.payButton.isUserInteractionEnabled = true
                if !msg.isEmpty {
                    self.view.makeToast(msg)
                }
            }
        }) { [weak self] err in
            self?.finishPromotionWithFailure(err)
        }
    }
    @objc func presentStripe() {
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            UIView.appearance().semanticContentAttribute = .forceLeftToRight
        }
        let cSymbol = (self.viewModel.getPromotionModel?.result.currencyCode ?? "").trimmingCharacters(in: .whitespaces)
        var price = "\(self.viewModel.getPromotionModel?.result.urgent ?? 0)"
        if self.view.tag == 1 {
            if let selectedCell = self.selectedTag, (self.viewModel.getPromotionModel?.result.otherPromotions.count ?? 0) > selectedCell {
                price = "\(self.viewModel.getPromotionModel?.result.otherPromotions[selectedCell].price ?? "0")"
            }
        }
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
//                configuration.redir
                configuration.customer = .init(id: self.stripeModel.customer, ephemeralKeySecret: self.stripeModel.ephemeralKey)
                paymentSheet = PaymentSheet(paymentIntentClientSecret: self.stripeModel.paymentIntent, configuration: configuration)
                DispatchQueue.main.async {
                    self.payButton.isUserInteractionEnabled = true
                    let delegate = UIApplication.shared.delegate as! AppDelegate

                    paymentSheet?.present(from: delegate.navigationController) { paymentResult in
                      // MARK: Handle the payment result
                      switch paymentResult {
                      case .completed:
                          if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                              UIView.appearance().semanticContentAttribute = .forceRightToLeft
                          }
                        print("Your order is confirmed")
                        let token = self.stripeModel.paymentIntent.components(separatedBy: "_secret_")
                        DispatchQueue.main.async {
                            self.payAct(type: "stripe", token: token.first ?? "")
                        }
                      case .canceled:
                          if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                              UIView.appearance().semanticContentAttribute = .forceRightToLeft
                          }
                        print("Canceled!")
                          UIApplication.shared.keyWindow?.rootViewController?.view.makeToast(getLanguage["Payment_cancelled"])
                      case .failed(let error):
                          if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                              UIView.appearance().semanticContentAttribute = .forceRightToLeft
                          }
                        print("Payment failed: \n\(error.localizedDescription)")
                      }
                    }
                }
            }
            else {
                let alert = UIAlertController(title: nil, message: getLanguage["amount_too_small"] ?? "", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
                self.payButton.isUserInteractionEnabled = true
                self.present(alert, animated: true, completion: nil)
            }
        } onFailure: { (failure) in
            let alert = UIAlertController(title: nil, message: getLanguage["amount_too_small"] ?? "", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: getLanguage["ok"] ?? "", style: .cancel, handler: nil))
            self.payButton.isUserInteractionEnabled = true
            self.present(alert, animated: true, completion: nil)
        }

    }
}
extension PromotionOptionViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if self.view.tag == 0 {
            return 0
        }
        return self.viewModel.getPromotionModel?.result.otherPromotions.count ?? 0
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let cell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "PromotionHeaderTableViewCell") as! PromotionHeaderTableViewCell
        cell.loadFooterData(viewTag: self.view.tag)
        return cell
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let cell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "PromotionHeaderTableViewCell") as! PromotionHeaderTableViewCell
        cell.loadHeaderData(viewTag: self.view.tag)
        if self.view.tag == 0 {
            cell.priceLabel.text = self.viewModel.getPromotionModel?.result.formattedUrgent ?? ""
        }
        return cell
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PromotionOptionTableViewCell") as! PromotionOptionTableViewCell
        if let promotionData = self.viewModel.getPromotionModel?.result.otherPromotions[indexPath.row] {
            cell.loadData(promotionData: promotionData, index: indexPath.row)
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
        self.tableView.reloadData()
    }
}
extension PromotionOptionViewController: PaymentViewControllerDelegate {
    func paymentViewController(_ token: STPToken) {
        self.payAct(type: "stripe", token: "\(token)")
    }
    
    private func completePromotionFlow() {
        self.activityLoader.stopAnimating()
        self.view.isUserInteractionEnabled = true
        self.payButton.isUserInteractionEnabled = true
        let rawMsg = self.viewModel.checkoutModel?.message ?? ""
        let alert = UIAlertController(title: getLanguage["alert"] ?? "", message: getLanguage[rawMsg] ?? rawMsg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: getLanguage["ok"], style: .cancel, handler: { _ in
            let pageObj = ViewProfileViewController()
            pageObj.userId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
            pageObj.isTabBar = true
            ADD_EDIT_ITEM_MODEL = AddEditViewModel()
            self.delegate.navigationController.pushViewController(pageObj, animated: true)
        }))
        self.present(alert, animated: true, completion: nil)
    }

    private func finishPromotionWithFailure(_ error: String) {
        self.activityLoader.stopAnimating()
        self.view.isUserInteractionEnabled = true
        self.payButton.isUserInteractionEnabled = true
        if !error.isEmpty {
            self.view.makeToast(error)
        }
    }

    func payAct(type: String, token: String) {
        let cSymbol = (self.viewModel.getPromotionModel?.result.currencyCode ?? "").trimmingCharacters(in: .whitespaces)
        var promotionID = "0"
        if self.view.tag == 1 {
            if let selectedCell = self.selectedTag, (self.viewModel.getPromotionModel?.result.otherPromotions.count ?? 0) > selectedCell {
                promotionID = "\(self.viewModel.getPromotionModel?.result.otherPromotions[selectedCell].id ?? 0)"
            }
        }
        self.activityLoader.startAnimating()
        self.view.isUserInteractionEnabled = false
        self.viewModel.processingPayment(user_id: (UserDefaultModule.shared.getUserData()?.user_id ?? ""), item_id: self.itemID, promotion_id: promotionID, currency_code: cSymbol, pay_nonce: "\(token)", payment_type: type, onSuccess: { [weak self] _ in
            self?.completePromotionFlow()
        }) { [weak self] err in
            self?.finishPromotionWithFailure(err)
        }
        
    }
}
