//
//  BillingAndInvoiceViewController.swift
//  Joysale_Swift
//
//  Created by Antigravity on 24/11/25.
//  Copyright © 2025 Hitasoft. All rights reserved.
//

import UIKit

class BillingAndInvoiceViewController: UIViewController {

    var tableView: UITableView!
    var menuItems = [String]()
    let delegate = UIApplication.shared.delegate as! AppDelegate

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = getLanguage["sub_det"] ?? "Subscription and Invoice"
        self.navigationController?.customRightBarButtonView(title: "", fColor: "whitecolor", fontName: UIFont(name: APP_FONT_REGULAR, size: 17), imageName: "detail_back", isLeft: true, vc: self, transparantView: false)
        self.setupMenu()
        self.setupUI()
    }
    override func viewWillAppear(_ animated: Bool) {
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
    func setupMenu() {
        menuItems.append("my_ads_subcription")
        menuItems.append("my_promotion")
        menuItems.append("my_banner_history")
        menuItems.append("billing_address")
    }
    
    func setupUI() {
        tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = UIColor(named: "BackGroundColor") ?? .white
        tableView.tableFooterView = UIView()
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        self.view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
        ])
    }
}

extension BillingAndInvoiceViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return menuItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        cell.textLabel?.text = getLanguage[menuItems[indexPath.row]] ?? menuItems[indexPath.row].replacingOccurrences(of: "_", with: " ").capitalized
        cell.textLabel?.textColor = UIColor(named: "AppTextColor")
        cell.textLabel?.font = UIFont(name: APP_FONT_REGULAR, size: 15)
        cell.accessoryType = .disclosureIndicator
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let key = menuItems[indexPath.row]
        
        if key == "my_ads_subcription" {
            let pageObj = SubcriptionDetailPage()
            self.navigationController?.pushViewController(pageObj, animated: true)
        } else if key == "my_promotion" {
            let pageObj = MyPromotionViewController()
            self.navigationController?.pushViewController(pageObj, animated: true)
        } else if key == "my_banner_history" {
            let pageObj = BannerListViewController()
            self.navigationController?.pushViewController(pageObj, animated: true)
        } else if key == "billing_address" {
            let pageObj = BillingAddressViewController()
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 55
    }
}
