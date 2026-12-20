//
//  PromotionViewModel.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 20/07/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import Foundation
import UIKit
import WebKit
import CommonCrypto

class PromotionViewModel {
    
    var premiumModel: PromotionModel?
    var getPromotionModel: GetPromotionModel?
    var getSubcriptionModel: GetSubcribtionModel?
    var checkoutModel: SignupModel?
    var itemPromotionResultModel: ItemPromotionModel?

    public func myPromotionData(user_id: String,type: String, onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = ["user_id":user_id, "type":type, "lang_type": DEFAULT_LANGUAGE_CODE]
    
        CallParsingFunction().postDataCall(subURl: MY_PROMOTIONS_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = PromotionModel.init(fromJson: response)
            self.premiumModel = rootClass
            success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    
    public func getPromotionData( onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = ["lang_type": DEFAULT_LANGUAGE_CODE]
    
        CallParsingFunction().postDataCall(subURl: GET_PROMOTION_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = GetPromotionModel.init(fromJson: response)
            self.getPromotionModel = rootClass
            success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    public func getSubcriptionData( onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = ["lang_type": DEFAULT_LANGUAGE_CODE, "user_id": UserDefaultModule.shared.getUserData()?.user_id ?? ""]
    
        CallParsingFunction().postDataCall(subURl: get_subcribe_plan, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = GetSubcribtionModel.init(fromJson: response)
            self.getSubcriptionModel = rootClass
             success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    
    public  func subcriptionPayment(user_id: String,subscription_id: String,pay_nonce: String, currency_code: String,type: String, onSuccess success:@escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = ["user_id": user_id, "lang_type": DEFAULT_LANGUAGE_CODE,"subscription_id":subscription_id,  "pay_nonce": pay_nonce, "currency_code": currency_code, "payment_type": type]
        CallParsingFunction().postDataCall(subURl: Subcription_PAYMENT, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = SignupModel.init(fromJson: response)
            self.checkoutModel = rootClass
            success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    
    public func processingPayment(user_id: String,item_id: String,promotion_id: String, currency_code: String, pay_nonce: String, payment_type: String, onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = ["user_id": user_id, "lang_type": DEFAULT_LANGUAGE_CODE, "item_id": item_id, "promotion_id":promotion_id, "currency_code": currency_code, "pay_nonce": pay_nonce, "payment_type": payment_type]
        CallParsingFunction().postDataCall(subURl: PROCESSING_PAYMENT_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = SignupModel.init(fromJson: response)
            self.checkoutModel = rootClass
            success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    
    public func checkPromotionData(item_id: String, onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = ["item_id":item_id, "lang_type": DEFAULT_LANGUAGE_CODE]
    
        CallParsingFunction().postDataCall(subURl: CHECK_PROMOTION_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = ItemPromotionModel.init(fromJson: response)
            self.itemPromotionResultModel = rootClass
            success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }

    public func getInvoiceNumber(user_id: String, onSuccess success: @escaping (Bool, String) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = ["user_id": user_id]
        CallParsingFunction().postDataCall(subURl: GET_INVOICE_NUMBER_URL, params: parameter, onSuccess: { (response) in
            let status = response["status"].boolValue || response["status"].stringValue.lowercased() == "true"
            let invoice = response["message"].stringValue
            success(status, invoice)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }

    public func razorPromotionOrder(user_id: String, item_id: String, promotion_id: String, currency: String, amount: String, onSuccess success: @escaping (Bool, String, String) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = [
            "user_id": user_id,
            "item_id": item_id,
            "promotion_id": promotion_id,
            "currency": currency,
            "type": "promotion",
            "amount": amount
        ]
        CallParsingFunction().postDataCall(subURl: RAZOR_PROMOTION_URL, params: parameter, onSuccess: { (response) in
            let status = response["status"].boolValue || response["status"].stringValue.lowercased() == "true"
            let orderId = response["order_id"].stringValue
            let message = response["message"].stringValue
            success(status && !orderId.isEmpty, orderId, message)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }

    public func razorSubscriptionOrder(user_id: String, subscription_id: String, currency: String, amount: String, onSuccess success: @escaping (Bool, String, String) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = [
            "user_id": user_id,
            "subscription_id": subscription_id,
            "currency": currency,
            "type": "paypostplan",
            "amount": amount
        ]
        CallParsingFunction().postDataCall(subURl: RAZOR_SUBSCRIPTION_URL, params: parameter, onSuccess: { (response) in
            let status = response["status"].boolValue || response["status"].stringValue.lowercased() == "true"
            let orderId = response["order_id"].stringValue
            let message = response["message"].stringValue
            success(status && !orderId.isEmpty, orderId, message)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }

    public func requestRazorPaymentVerification(paymentSignature: String, orderId: String, paymentId: String, type: String, itemId: String = "", promotionId: String = "", subscriptionId: String = "", onSuccess success: @escaping (Bool, String) -> Void, onFailure failure: @escaping (String) -> Void) {
        let userId = UserDefaultModule.shared.getUserData()?.user_id ?? ""
        var parameter: [String: Any] = [
            "user_id": userId,
            "payment_signature": paymentSignature,
            "order_id": orderId,
            "payment_id": paymentId,
            "type": type
        ]
        if !itemId.isEmpty { parameter["item_id"] = itemId }
        if !promotionId.isEmpty { parameter["promotion_id"] = promotionId }
        if !subscriptionId.isEmpty { parameter["subscription_id"] = subscriptionId }
        CallParsingFunction().postDataCall(subURl: REQUEST_PAYMENT_URL, params: parameter, onSuccess: { (response) in
            let rootClass = SignupModel.init(fromJson: response)
            self.checkoutModel = rootClass
            let status = (rootClass.status ?? false) || response["status"].stringValue.lowercased() == "true"
            let msg = response["message"].stringValue
            success(status, msg)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }

    public func payuPromotion(user_id: String, item_id: String, promotion_id: String, txn_id: String, paid_amount: String, udf2: String, onSuccess success: @escaping (Bool, String) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = [
            "user_id": user_id,
            "item_id": item_id,
            "promotion_id": promotion_id,
            "txn_id": txn_id,
            "paid_amount": paid_amount,
            "udf2": udf2
        ]
        CallParsingFunction().postDataCall(subURl: PAYU_PROMOTION_URL, params: parameter, onSuccess: { (response) in
            let rootClass = SignupModel.init(fromJson: response)
            self.checkoutModel = rootClass
            let status = (rootClass.status ?? false) || response["status"].stringValue.lowercased() == "true"
            success(status, response["message"].stringValue)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }

    public func payuSubscription(user_id: String, subscription_id: String, txn_id: String, paid_amount: String, udf2: String, onSuccess success: @escaping (Bool, String) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = [
            "user_id": user_id,
            "subscription_id": subscription_id,
            "txn_id": txn_id,
            "paid_amount": paid_amount,
            "udf2": udf2
        ]
        CallParsingFunction().postDataCall(subURl: PAYU_SUBSCRIPTION_URL, params: parameter, onSuccess: { (response) in
            let rootClass = SignupModel.init(fromJson: response)
            self.checkoutModel = rootClass
            let status = (rootClass.status ?? false) || response["status"].stringValue.lowercased() == "true"
            success(status, response["message"].stringValue)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
}

/// Shared WKWebView checkout controller for Razorpay Standard Checkout and PayUMoney Form POST.
final class GatewayCheckoutViewController: UIViewController, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {

    enum Gateway {
        case razorpay(key: String, orderId: String, amountPaise: Int, currency: String, description: String)
        case payu(amount: String, productInfo: String, invoiceNo: String, udf1: String)
    }

    private let gateway: Gateway
    private var webView: WKWebView!
    private let spinner = UIActivityIndicatorView(style: .medium)
    private var didFinish = false

    private var onRazorpaySuccess: ((_ paymentId: String, _ orderId: String, _ signature: String) -> Void)?
    private var onPayUSuccess: ((_ txnId: String, _ amount: String) -> Void)?
    private var onFailureOrCancel: ((_ cancelled: Bool, _ message: String) -> Void)?

    private var activePayUTxnId = ""
    private var activePayUAmount = ""
    private var activePayUSurl = "https://cbjs.payu.in/sdk/success"
    private var activePayUFurl = "https://cbjs.payu.in/sdk/failure"

    static func presentRazorpay(
        from presenter: UIViewController,
        key: String,
        orderId: String,
        amount: String,
        currency: String,
        description: String,
        onSuccess: @escaping (_ paymentId: String, _ orderId: String, _ signature: String) -> Void,
        onCancelOrError: @escaping (_ cancelled: Bool, _ message: String) -> Void
    ) {
        let numeric = Double(amount.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
        let paise = max(Int(round(numeric * 100)), 100)
        let vc = GatewayCheckoutViewController(gateway: .razorpay(
            key: key,
            orderId: orderId,
            amountPaise: paise,
            currency: currency.isEmpty ? "INR" : currency,
            description: description
        ))
        vc.onRazorpaySuccess = onSuccess
        vc.onFailureOrCancel = onCancelOrError
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .fullScreen
        presenter.present(nav, animated: true)
    }

    static func presentPayU(
        from presenter: UIViewController,
        amount: String,
        productInfo: String,
        invoiceNo: String,
        udf1: String = "",
        onSuccess: @escaping (_ txnId: String, _ amount: String) -> Void,
        onCancelOrError: @escaping (_ cancelled: Bool, _ message: String) -> Void
    ) {
        let cleanAmt = amount.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
        let formattedAmt = String(format: "%.2f", Double(cleanAmt) ?? 0)
        let vc = GatewayCheckoutViewController(gateway: .payu(
            amount: formattedAmt,
            productInfo: productInfo,
            invoiceNo: invoiceNo,
            udf1: udf1.isEmpty ? "Fasak" : udf1
        ))
        vc.onPayUSuccess = onSuccess
        vc.onFailureOrCancel = onCancelOrError
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .fullScreen
        presenter.present(nav, animated: true)
    }

    private init(gateway: Gateway) {
        self.gateway = gateway
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: getLanguage["cancel"] ?? "Cancel",
            style: .plain,
            target: self,
            action: #selector(cancelTapped)
        ).withoutLiquidGlass()

        let config = WKWebViewConfiguration()
        config.userContentController.add(self, name: "razorpayBridge")
        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)

        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.hidesWhenStopped = true
        view.addSubview(spinner)

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        switch gateway {
        case .razorpay(let key, let orderId, let amountPaise, let currency, let description):
            title = "Razorpay"
            loadRazorpayCheckout(key: key, orderId: orderId, amountPaise: amountPaise, currency: currency, description: description)
        case .payu(let amount, let productInfo, let invoiceNo, let udf1):
            title = "PayU"
            loadPayUCheckout(amount: amount, productInfo: productInfo, invoiceNo: invoiceNo, udf1: udf1)
        }
    }

    deinit {
        webView?.configuration.userContentController.removeScriptMessageHandler(forName: "razorpayBridge")
    }

    @objc private func cancelTapped() {
        guard !didFinish else { return }
        didFinish = true
        dismiss(animated: true) { [weak self] in
            self?.onFailureOrCancel?(true, getLanguage["Payment_cancelled"] ?? "Payment cancelled")
        }
    }

    private func completeSuccessRazorpay(paymentId: String, orderId: String, signature: String) {
        guard !didFinish else { return }
        didFinish = true
        dismiss(animated: true) { [weak self] in
            self?.onRazorpaySuccess?(paymentId, orderId, signature)
        }
    }

    private func completeSuccessPayU() {
        guard !didFinish else { return }
        didFinish = true
        let txn = activePayUTxnId
        let amt = activePayUAmount
        dismiss(animated: true) { [weak self] in
            self?.onPayUSuccess?(txn, amt)
        }
    }

    private func completeError(_ message: String) {
        guard !didFinish else { return }
        didFinish = true
        dismiss(animated: true) { [weak self] in
            self?.onFailureOrCancel?(false, message)
        }
    }

    private func loadRazorpayCheckout(key: String, orderId: String, amountPaise: Int, currency: String, description: String) {
        let user = UserDefaultModule.shared.getUserData()
        let admin = ADMIN_VIEW_MODEL.adminModel?.result
        let resolvedKey = !key.isEmpty ? key : (admin?.razorpaymentKey ?? "")
        let profilePhone = (ADMIN_VIEW_MODEL.profileModel?.result.mobileNo ?? "").filter { $0.isNumber || $0 == "+" }
        let contact = !profilePhone.isEmpty ? profilePhone : (admin?.defaultPhonenumber ?? "")
        let email = user?.email ?? ""
        let name = user?.fullName ?? APP_NAME

        let payload: [String: Any] = [
            "key": resolvedKey,
            "amount": amountPaise,
            "currency": currency,
            "name": APP_NAME,
            "description": description,
            "order_id": orderId,
            "prefill": [
                "name": name,
                "email": email,
                "contact": contact
            ]
        ]
        guard let jsonData = try? JSONSerialization.data(withJSONObject: payload),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            completeError("Unable to initialize Razorpay checkout")
            return
        }

        let html = """
        <!doctype html>
        <html>
        <head>
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <script src="https://checkout.razorpay.com/v1/checkout.js"></script>
        </head>
        <body style="font-family:-apple-system,sans-serif;display:flex;align-items:center;justify-content:center;height:100vh;margin:0;background:#ffffff;">
          <p style="color:#444;font-size:15px;">Opening Razorpay Checkout...</p>
          <script>
            (function() {
              var opts = \(jsonString);
              opts.handler = function(resp) {
                window.webkit.messageHandlers.razorpayBridge.postMessage({
                  status: 'success',
                  payment_id: resp.razorpay_payment_id || '',
                  order_id: resp.razorpay_order_id || opts.order_id || '',
                  signature: resp.razorpay_signature || ''
                });
              };
              opts.modal = {
                ondismiss: function() {
                  window.webkit.messageHandlers.razorpayBridge.postMessage({ status: 'cancel' });
                }
              };
              function launch() {
                if (typeof Razorpay === 'undefined') {
                  window.webkit.messageHandlers.razorpayBridge.postMessage({ status: 'error', message: 'Razorpay failed to load' });
                  return;
                }
                var rzp = new Razorpay(opts);
                rzp.on('payment.failed', function(err) {
                  var msg = (err && err.error && err.error.description) ? err.error.description : 'Payment failed';
                  window.webkit.messageHandlers.razorpayBridge.postMessage({ status: 'error', message: msg });
                });
                rzp.open();
              }
              window.onload = launch;
            })();
          </script>
        </body>
        </html>
        """
        spinner.startAnimating()
        webView.loadHTMLString(html, baseURL: URL(string: "https://checkout.razorpay.com"))
    }

    private func loadPayUCheckout(amount: String, productInfo: String, invoiceNo: String, udf1: String) {
        let admin = ADMIN_VIEW_MODEL.adminModel?.result
        let merchantKey = admin?.payuMerchantKey ?? ""
        let isLive = (admin?.payuMode ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "live" ||
                     (admin?.payuMode ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "production"
        let merchantSalt: String
        if isLive {
            merchantSalt = !(admin?.payuMerchantSalt.isEmpty ?? true) ? (admin?.payuMerchantSalt ?? "") : (admin?.payuMerchantSaltV2 ?? "")
        } else {
            merchantSalt = !(admin?.payuMerchantSaltV2.isEmpty ?? true) ? (admin?.payuMerchantSaltV2 ?? "") : (admin?.payuMerchantSalt ?? "")
        }
        guard !merchantKey.isEmpty, !merchantSalt.isEmpty else {
            completeError("PayU credentials are not configured")
            return
        }
        let user = UserDefaultModule.shared.getUserData()
        let firstName = (user?.fullName ?? user?.userName ?? "User").replacingOccurrences(of: "|", with: " ")
        let email = (user?.email ?? "user@fasak.com").replacingOccurrences(of: "|", with: "")
        let profilePhone = (ADMIN_VIEW_MODEL.profileModel?.result.mobileNo ?? "").filter { $0.isNumber || $0 == "+" }
        let phone = (!profilePhone.isEmpty ? profilePhone : (admin?.defaultPhonenumber ?? "9876543210")).filter { $0.isNumber || $0 == "+" }
        let surl = !(admin?.iosSurl.isEmpty ?? true) ? (admin?.iosSurl ?? "https://cbjs.payu.in/sdk/success") : "https://cbjs.payu.in/sdk/success"
        let furl = !(admin?.iosFurl.isEmpty ?? true) ? (admin?.iosFurl ?? "https://cbjs.payu.in/sdk/failure") : "https://cbjs.payu.in/sdk/failure"
        let txnid = "fsk_payu_txn\(Int(Date().timeIntervalSince1970 * 1000))"

        activePayUTxnId = txnid
        activePayUAmount = amount
        activePayUSurl = surl
        activePayUFurl = furl

        let cleanProduct = productInfo.replacingOccurrences(of: "|", with: " ")
        let cleanUdf1 = udf1.replacingOccurrences(of: "|", with: " ")
        let cleanUdf2 = (user?.user_id ?? "").replacingOccurrences(of: "|", with: "")
        let cleanUdf3 = invoiceNo.replacingOccurrences(of: "|", with: "")
        let cleanUdf4 = (ADMIN_VIEW_MODEL.profileModel?.result.state ?? "").replacingOccurrences(of: "|", with: " ")
        let cleanUdf5 = ""
        let hashInput = "\(merchantKey)|\(txnid)|\(amount)|\(cleanProduct)|\(firstName)|\(email)|\(cleanUdf1)|\(cleanUdf2)|\(cleanUdf3)|\(cleanUdf4)|\(cleanUdf5)||||||\(merchantSalt)"
        let hash = sha512Hex(hashInput)

        let endpoint = isLive ? "https://secure.payu.in/_payment" : "https://test.payu.in/_payment"

        let fields: [(String, String)] = [
            ("key", merchantKey),
            ("txnid", txnid),
            ("amount", amount),
            ("productinfo", cleanProduct),
            ("firstname", firstName),
            ("email", email),
            ("phone", phone),
            ("surl", surl),
            ("furl", furl),
            ("udf1", cleanUdf1),
            ("udf2", cleanUdf2),
            ("udf3", cleanUdf3),
            ("udf4", cleanUdf4),
            ("udf5", cleanUdf5),
            ("hash", hash)
        ]

        let hiddenInputs = fields.map { pair in
            let escapedKey = xmlEscaped(pair.0)
            let escapedVal = xmlEscaped(pair.1)
            return "<input type=\"hidden\" name=\"\(escapedKey)\" value=\"\(escapedVal)\" />"
        }.joined(separator: "\n")

        let html = """
        <!doctype html>
        <html>
        <body onload="document.forms['payuForm'].submit();" style="font-family:-apple-system,sans-serif;display:flex;align-items:center;justify-content:center;height:100vh;margin:0;">
          <p style="color:#444;font-size:15px;">Redirecting to PayU...</p>
          <form name="payuForm" method="POST" action="\(endpoint)">
            \(hiddenInputs)
          </form>
        </body>
        </html>
        """
        spinner.startAnimating()
        webView.loadHTMLString(html, baseURL: URL(string: endpoint))
    }

    private func xmlEscaped(_ value: String) -> String {
        return value
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
    }

    private func sha512Hex(_ string: String) -> String {
        guard let data = string.data(using: .utf8) else { return "" }
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA512_DIGEST_LENGTH))
        data.withUnsafeBytes { bytes in
            _ = CC_SHA512(bytes.baseAddress, CC_LONG(data.count), &digest)
        }
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "razorpayBridge", let body = message.body as? [String: Any] else { return }
        let status = body["status"] as? String ?? ""
        if status == "success" {
            let pid = body["payment_id"] as? String ?? ""
            let oid = body["order_id"] as? String ?? ""
            let sig = body["signature"] as? String ?? ""
            completeSuccessRazorpay(paymentId: pid, orderId: oid, signature: sig)
        } else if status == "cancel" {
            cancelTapped()
        } else {
            let msg = body["message"] as? String ?? "Payment failed"
            completeError(msg)
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        spinner.stopAnimating()
        guard case .payu = gateway, let urlStr = webView.url?.absoluteString.lowercased() else { return }
        if urlStr.hasPrefix(activePayUSurl.lowercased()) || urlStr.contains("/sdk/success") {
            completeSuccessPayU()
        } else if urlStr.hasPrefix(activePayUFurl.lowercased()) || urlStr.contains("/sdk/failure") {
            completeError(getLanguage["Payment_cancelled"] ?? "Payment failed or cancelled")
        }
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
            webView.load(URLRequest(url: url))
        }
        return nil
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let url = navigationAction.request.url, let scheme = url.scheme?.lowercased(),
           ["upi", "tez", "phonepe", "paytmmp", "credpay", "bhim"].contains(scheme) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        spinner.stopAnimating()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        spinner.stopAnimating()
        let nsError = error as NSError
        if nsError.code != NSURLErrorCancelled {
            completeError(error.localizedDescription)
        }
    }
}
