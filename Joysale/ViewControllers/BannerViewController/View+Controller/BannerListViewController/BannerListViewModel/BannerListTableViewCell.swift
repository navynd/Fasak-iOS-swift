//
//  BannerListTableViewCell.swift
//  Joysale_Swift
//
//  Created by Hitasoft on 16/07/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit

class BannerListTableViewCell: UITableViewCell {

    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.statusLabel.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "")
        self.durationLabel.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 17), align: .left, text: "")
        self.dateLabel.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .left, text: "")
    }
    
    func loadData(_ result: AdHistoryModel) {
        let inputFormatter = Utility.cachedDateFormatter(format: "yyyy-MM-dd'T'HH:mm:ss.SSSZ", localeIdentifier: "en_US_POSIX")
        let outputFormatter = Utility.cachedDateFormatter(format: "MMM dd, YYYY")

        if let date = inputFormatter.date(from: (result.postedDate ?? "0")) {
            let postedDate = outputFormatter.string(from: date)
            self.dateLabel.text = (getLanguage["posted_on"] ?? "") + " \(postedDate)"
        }
        else {
            self.dateLabel.text = (getLanguage["posted_on"] ?? "")
        }

        if let startDate = inputFormatter.date(from: (result.startDate ?? "0")), let endDate = inputFormatter.date(from: (result.endDate ?? "0")) {
            let sDate = outputFormatter.string(from: startDate)
            let lDate = outputFormatter.string(from: endDate)
            self.durationLabel.text = "\(sDate) \(getLanguage["on"] ?? "") \(lDate)"
        }
        if result.approveStatus == "approved" {
            self.statusLabel.text = getLanguage["approved"] ?? ""
            self.statusLabel.textColor = UIColor(named: "green_color")
        }
        else if result.approveStatus == "Pending" {
            self.statusLabel.text = getLanguage["pending"] ?? ""
            self.statusLabel.textColor = UIColor(named: "bluecolor")
        }
        else {
            self.statusLabel.text = result.approveStatus
            self.statusLabel.textColor = UIColor(named: "redcolor")
        }
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
