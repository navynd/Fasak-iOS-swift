 //
 //  ChatSubTableViewCell.swift
 //  Joysale_Swift
 //
 //  Created by Hitasoft on 01/07/20.
 //  Copyright © 2020 Hitasoft. All rights reserved.
 //

 import UIKit
 import GoogleMaps
 import GooglePlaces
// import MapboxStatic
// import Mapbox
import Combine
class ChatSubTableViewCell: UITableViewCell, UITextViewDelegate {

     @IBOutlet weak var gifImageView: UIImageView!
     @IBOutlet weak var languageButton: UIButton!
     @IBOutlet weak var buyNowButton: UIButton!
     @IBOutlet weak var acceptDeclineView: UIView!
     @IBOutlet weak var titleConst: NSLayoutConstraint!
     @IBOutlet weak var offerStatusLabel: UILabel!
     @IBOutlet weak var offerStatusStackView: UIStackView!
     @IBOutlet weak var widthConst: NSLayoutConstraint!
     @IBOutlet weak var offerImageView: UIImageView!
     @IBOutlet weak var declineButton: UIButton!
     @IBOutlet weak var acceptButton: UIButton!
     @IBOutlet weak var timeView: UIView!
     @IBOutlet weak var rightImageView: UIImageView!
     @IBOutlet weak var leftImageView: UIImageView!
     @IBOutlet weak var imageTimeLabel: UILabel!
     @IBOutlet weak var imageChatView: UIView!
     @IBOutlet weak var textStackView: UIStackView!
     @IBOutlet weak var chatImageView: UIImageView!
     @IBOutlet weak var timeLabel: UILabel!
     @IBOutlet weak var dateLabel: UILabel!
     @IBOutlet weak var messageLabel: UILabel!
     @IBOutlet weak var priceButton: UIButton!
     @IBOutlet weak var listImageView: UIImageView!
     @IBOutlet weak var titleLabel: UILabel!
     @IBOutlet weak var chatView: UIView!
     @IBOutlet weak var rightView: UIView!
     @IBOutlet weak var leftView: UIView!
     @IBOutlet weak var wholeStackView: UIStackView!
     
     @IBOutlet weak var AdIDLable: UILabel!
     
     @IBOutlet weak var messageTextView: UITextView!
     var refreshChat: (() -> Void)?
     var viewModel: ChatListModel?
     override func awakeFromNib() {
         super.awakeFromNib()
         // Initialization code
         let tap = UITapGestureRecognizer(target: self, action: #selector(didTapTextView(_:)))
            messageTextView.addGestureRecognizer(tap)
     }
     @objc func didTapTextView(_ recognizer: UITapGestureRecognizer) {
         let location = recognizer.location(in: messageTextView)
         guard let position = messageTextView.closestPosition(to: location),
               let range = messageTextView.tokenizer.rangeEnclosingPosition(position, with: .word, inDirection: UITextDirection.layout(.left))
         else { return }

         let tappedWord = messageTextView.text(in: range) ?? ""
         
         // Check if it’s a phone number
         if tappedWord.range(of: "\\+?\\d{7,15}", options: .regularExpression) != nil {
             print("Tapped phone number: \(tappedWord)")

             if let phoneURL = URL(string: "tel://\(tappedWord)") {
                 UIApplication.shared.open(phoneURL)
             }
         }
     }
     func configUI() {
         
         self.titleConst.priority = .defaultLow
         self.acceptDeclineView.isHidden = true
         self.titleLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "")
         self.AdIDLable.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "")
         self.offerStatusLabel.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "")
         
         self.messageLabel.config(color: UIColor(named: "SecondaryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "")
         messageTextView.config(color: UIColor(named: "SecondaryTextColor") ?? .black, font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .left, text: "")
         self.priceButton.config(color: UIColor(named: "NameColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, title: "")
         self.buyNowButton.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, title: "instantbuy")
         self.buyNowButton.isHidden = true
         self.buyNowButton.cornerMiniumRadius()
         self.buyNowButton.backgroundColor = UIColor(named: "NameColor")

         self.chatImageView.cornerViewMiniumRadius()
         self.priceButton.cornerMiniumRadius()
         self.priceButton.backgroundColor = UIColor(named: "whitecolor")
         self.listImageView.cornerViewMiniumRadius()
         self.dateLabel.config(color: UIColor(named: "ThirdryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 13), align: .right, text: "")
         self.timeLabel.config(color: UIColor(named: "ThirdryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 13), align: .left, text: "")
         self.imageTimeLabel.config(color: UIColor(named: "whitecolor"), font: UIFont(name: APP_FONT_REGULAR, size: 13), align: .left, text: "")
         self.acceptButton.config(color: UIColor(named: "NameColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, title: "accept")
         self.declineButton.config(color: UIColor(named: "AppTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 15), align: .center, title: "decline")

         self.chatView.cornerViewMiniumRadius()
         self.imageChatView.cornerViewMiniumRadius()
         self.offerStatusStackView.isHidden = true
         self.imageChatView.isHidden = true
         //         self.languageButton.isHidden = false
         self.chatImageView.contentMode = .scaleAspectFill
         self.languageButton.config(color: UIColor(named: "AppThemeColor"), font: UIFont(name: APP_FONT_REGULAR, size: 14), align: .right, title: "")
         self.languageButton.setImage(#imageLiteral(resourceName: "chat_translate-3"), for: .normal)
     }
     func loadOfferValue() {
         if self.offerStatusLabel.text?.contains("\(getLanguage["about"] ?? "")") ?? false {
             self.offerStatusLabel.textColor = UIColor.red
             let attributedText = NSMutableAttributedString.getAttributedString(fromString: self.offerStatusLabel.text!)
             attributedText.apply(color: UIColor(named: "AppTextColor") ?? .white, subString: "\(getLanguage["about"] ?? "")")
             self.offerStatusLabel.attributedText = attributedText
         }
         if self.messageLabel.text?.contains("Hello - I'm interested. My phone number is") ?? false{
             self.messageLabel.font = UIFont(name: APP_FONT_SEMIBOLD, size: 13)
             self.messageLabel.textColor = UIColor(named: "ChatNameColor") ?? .red
             let attributedText = NSMutableAttributedString.getAttributedString(fromString: self.messageLabel.text!)
             attributedText.apply(color: UIColor(named: "AppTextColor") ?? .white, subString: "Hello - I'm interested. My phone number is")
             self.messageLabel.attributedText = attributedText
         }
     }
     
     func loadData(chatModel: ChildChatModel) {
         self.configUI()
         self.gifImageView.isHidden = true
         self.leftView.isHidden = true
         self.rightView.isHidden = true
         self.languageButton.isHidden = true
         self.titleLabel.isHidden = true
         self.dateLabel.isHidden = false
         self.timeView.isHidden = true
         self.priceButton.isHidden = true
         self.listImageView.isHidden = true
         self.imageChatView.isHidden = true
         self.chatView.isHidden = false
         self.textStackView.isHidden = false
    
         self.messageLabel.text = chatModel.message.message
         // --- start replacement ---
         let message = chatModel.message.message ?? ""
         let attributedString = NSMutableAttributedString(string: message)

         // paragraph style (line + paragraph spacing)
         let paragraphStyle = NSMutableParagraphStyle()
         paragraphStyle.lineSpacing = 3
         paragraphStyle.paragraphSpacing = 3
         paragraphStyle.alignment = .left

         // safe base font & color (fallbacks)
         let baseFont: UIFont
         if let f = UIFont(name: APP_FONT_REGULAR, size: 15) {
             baseFont = f
         } else {
             baseFont = UIFont.systemFont(ofSize: 15)
             print("⚠️ APP_FONT_REGULAR not found, using system font")
         }

         let baseColor = UIColor(named: "AppTextColor") ?? .label

         attributedString.addAttributes([
             .font: baseFont,
             .foregroundColor: baseColor,
             .paragraphStyle: paragraphStyle
         ], range: NSRange(location: 0, length: attributedString.length))

         // phone pattern — more flexible (handles +, spaces, dashes, parentheses)
         let phonePattern = "(?:\\+?\\d[\\d\\s\\-()]{5,}\\d)"
         let regex = try? NSRegularExpression(pattern: phonePattern, options: [])
         if let matches = regex?.matches(in: message, range: NSRange(message.startIndex..., in: message)) {
             for match in matches {
                 // color & bold for phone
                 let phoneColor = UIColor(named: "ChatNameColor") ?? .systemBlue
                 let phoneFont = UIFont(name: APP_FONT_SEMIBOLD, size: 15) ?? UIFont.boldSystemFont(ofSize: 15)
                 attributedString.addAttributes([
                     .foregroundColor: phoneColor,
                     .font: phoneFont
                 ], range: match.range)
             }
         }

         // apply to textView
         messageTextView.attributedText = attributedString
         messageTextView.isEditable = false
         messageTextView.isScrollEnabled = false
         messageTextView.dataDetectorTypes = [] // we handle detection ourselves
         messageTextView.textContainerInset = .zero
         messageTextView.textContainer.lineFragmentPadding = 0
         messageTextView.backgroundColor = .clear

         // allow selection so our tokenizer/layout mapping works reliably
         messageTextView.isSelectable = true
         messageTextView.delegate = self
         // --- end replacement ---

         if chatModel.message.message.contains("Hello - I'm interested. My phone number is"){
             messageLabel.isHidden = true
             messageTextView.isHidden = false
         }else{
             messageLabel.isHidden = false
             messageTextView.isHidden = true
         }
                  
         loadOfferValue()
         self.timeLabel.text = Utility.shared.timeStampWithDateFormat(timeStamp: "\(chatModel.message.chatTime ?? 0)", dateFormat: "hh:mm a")
         self.imageTimeLabel.text = self.timeLabel.text!
         self.listImageView.sd_cancelCurrentImageLoad()
         self.listImageView.image = nil
         if let imgUrlStr = chatModel.itemImage, !imgUrlStr.isEmpty, let url = URL(string: imgUrlStr) {
             self.listImageView.sd_setImage(with: url, placeholderImage: #imageLiteral(resourceName: "applogo")) { (image, error, cache, url) in
                 if error != nil {
                     self.listImageView.image = #imageLiteral(resourceName: "applogo")
                 }
             }
         } else {
             self.listImageView.image = #imageLiteral(resourceName: "applogo")
         }
         if self.widthConst != nil {
             self.widthConst.isActive = true
             self.widthConst.constant = 0
         }
         self.titleConst.priority = .defaultLow
         if chatModel.type == "normal" || chatModel.type == ""{
             self.dateLabel.text = self.timeLabel.text!
         }
         if chatModel.type == "about" {
             if self.widthConst != nil {
                 self.widthConst.isActive = false
                
             }
             self.dateLabel.config(color: UIColor(named: "ThirdryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 13), align: .left, text: "")
             self.timeView.isHidden = false
             self.dateLabel.text = Utility.shared.timeStampWithDateFormat(timeStamp: "\(chatModel.message.chatTime ?? 0)", dateFormat: "MMM dd, YYYY")
             self.offerStatusLabel.text = ""
             self.offerStatusLabel.text = "\(getLanguage["about"] ?? "") \(chatModel.itemTitle ?? "")"
             self.AdIDLable.text = "\(getLanguage["ADDidTitle"] ?? "") : \(chatModel.itemId ?? "")"
             loadOfferValue()
             self.listImageView.isHidden = false
             self.titleLabel.isHidden = true
             self.offerStatusStackView.isHidden = false
             self.offerImageView.isHidden = true
            self.wholeStackView.alignment = .fill
         }
         else if chatModel.type == "offer" {
             self.offerStatusLabel.attributedText = nil
             self.titleConst.priority = .defaultHigh
             self.titleLabel.isHidden = false
             self.dateLabel.text = Utility.shared.timeStampWithDateFormat(timeStamp: "\(chatModel.message.chatTime ?? 0)", dateFormat: "MMM dd, YYYY")
             self.listImageView.isHidden = false
             self.priceButton.isHidden = false
             self.priceButton.titleLabel?.font = UIFont(name: APP_FONT_BOLD, size: 15)
             self.priceButton.setTitleColor(UIColor(named: "ChatNameColor"), for: .normal)
             self.priceButton.setTitle("\(chatModel.offerCurrency ?? "")\(chatModel.offerPrice ?? "")", for: .normal)
             self.titleLabel.text = "\(getLanguage["send_offer_req"] ?? "") \(chatModel.itemTitle ?? "")"
             self.AdIDLable.text = "\(getLanguage["ADDidTitle"] ?? "") : \(chatModel.itemId ?? "")"

             if chatModel.offerType == "sendreceive" {
//                 self.titleLabel.textColor = UIColor(named: "whitecolor")
//                 self.messageLabel.textColor = UIColor(named: "whitecolor")
//                 self.dateLabel.textColor = UIColor(named: "whitecolor")
//                 self.AdIDLable.textColor = UIColor(named: "whitecolor")

                 if chatModel.receiver == (UserDefaultModule.shared.getUserData()?.userName ?? "") && chatModel.offerStatus != 1 && chatModel.offerStatus != 2{
                     self.acceptDeclineView.isHidden = false
                 }
             }
             else if chatModel.offerType == "accept" && chatModel.offerStatus == 1 {
                 self.offerImageView.image = #imageLiteral(resourceName: "tick-green")
                 self.offerImageView.isHidden = false
                 self.AdIDLable.isHidden = true
                 self.offerStatusLabel.textColor = UIColor(named: "ChatNameColor")
                 self.offerStatusLabel.text = getLanguage["offer_accepted"]
                 if chatModel.sender == (UserDefaultModule.shared.getUserData()?.userName ?? "") && chatModel.instantBuy == 1 && chatModel.buynowStatus == 0 && BUYNOW_MODEL_FLAG {
                     self.dateLabel.config(color: UIColor(named: "ThirdryTextColor"), font: UIFont(name: APP_FONT_REGULAR, size: 13), align: .left, text: "")
                     self.dateLabel.text = self.timeLabel.text!
                     self.buyNowButton.isHidden = false
                 }
             }
             else if chatModel.offerType == "decline" && chatModel.offerStatus == 2 {
                 self.offerImageView.image = #imageLiteral(resourceName: "Redclose")
                 self.offerStatusLabel.text = getLanguage["offer_declined"]
             }
         }
         else if chatModel.type == "gif" {
//             self.dateLabel.text = self.timeLabel.text!
             self.dateLabel.isHidden = true
             self.imageChatView.isHidden = true
             self.gifImageView.isHidden = false
             self.chatView.isHidden = true
            self.gifImageView.contentMode = .scaleAspectFill
             self.gifImageView.sd_setImage(with: URL(string: chatModel.message.uploadImage ?? "")) { (image, error, cache, url) in
                 if error != nil {
                     self.gifImageView.image = #imageLiteral(resourceName: "applogo")
                 }
             }
         }
         else if chatModel.type == "image" {
            self.chatImageView.contentMode = .scaleAspectFill
             self.dateLabel.text = self.timeLabel.text!
             self.imageChatView.isHidden = false
             self.chatView.isHidden = true
            var imageURL = (chatModel.message.uploadImage ?? "")
            if !(chatModel.message.uploadImage ?? "").contains("http") {
                imageURL = CHAT_IMAGE_URL+imageURL
            }
             self.chatImageView.sd_setImage(with: URL(string: imageURL)) { (image, error, cache, url) in
                 if error != nil {
                     self.chatImageView.image = #imageLiteral(resourceName: "applogo")
                 }
             }
         }
         else if chatModel.type == "share_location" {
            self.dateLabel.text = self.timeLabel.text!
            self.imageChatView.isHidden = false
            self.chatView.isHidden = true
            let lat =  chatModel.message.latitude ?? ""
            let lon =  chatModel.message.longitude ?? ""
            
            /*
            let cameras = SnapshotCamera(
                lookingAtCenter: CLLocationCoordinate2D(latitude: CLLocationDegrees(lat) ?? 0, longitude: CLLocationDegrees(lon) ?? 0), zoomLevel: 12)
            
            let optioned = SnapshotOptions(styleURL: MGLStyle.streetsStyleURL, camera: cameras, size: CGSize(width: self.chatImageView.frame.width, height: self.chatImageView.frame.height))
            let markerOverlay = Marker(
                coordinate: CLLocationCoordinate2D(latitude: CLLocationDegrees(lat) ?? 0, longitude: CLLocationDegrees(lon) ?? 0),
                size: .medium,
                iconName: "cafe"
            )
            optioned.overlays = [markerOverlay]
            
            let snapshots = Snapshot(options: optioned, accessToken: MAPBOXACCESSTOKEN)
            chatImageView.image = snapshots.image
             */
  
            let url = "https://maps.google.com/maps/api/staticmap?markers=color:red|\(chatModel.message.latitude ?? ""),\(chatModel.message.longitude ?? "")" + "&zoom=15&size=\(Int(self.chatImageView.frame.width))x\(Int(self.chatImageView.frame.height))&maptype=roadmap&key=\(GOOGLE_API_KEY)&sensor=false.jpg"
            print("mapURL \(url)")
            let urlString = url.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            self.chatImageView.sd_setImage(with: URL(string: urlString)) { (image, error, cache, url) in
                if error != nil {
                    self.chatImageView.image = #imageLiteral(resourceName: "applogo")
                }
            }
   
            self.chatImageView.contentMode = .scaleToFill
         }
         
         if chatModel.type == "offer" {
             self.chatView.backgroundColor = UIColor(named: "declineColor")
             self.rightImageView.tintColor = UIColor(named: "declineColor")
             self.imageChatView.backgroundColor = UIColor(named: "declineColor")
             self.leftImageView.tintColor = UIColor(named: "declineColor")
             if (chatModel.offerStatus == 1 && chatModel.offerType == "accept") || (chatModel.offerStatus == 2 && chatModel.offerType == "decline"){
                 if self.widthConst != nil {
                     self.widthConst.isActive = true
                     self.widthConst.constant = -50
                 }
                 
                 self.titleLabel.isHidden = true
                 self.leftImageView.tintColor = UIColor(named: "whitecolor")
                 self.chatView.backgroundColor = UIColor(named: "whitecolor")
                 self.imageChatView.backgroundColor = UIColor(named: "whitecolor")
                 self.wholeStackView.alignment = .center
                 self.offerStatusStackView.isHidden = false
                 self.priceButton.isHidden = true
                 self.messageLabel.text = (self.priceButton.currentTitle ?? "")
             }
             else if chatModel.sender == (UserDefaultModule.shared.getUserData()?.userName ?? "") {
                 self.wholeStackView.alignment = .trailing
                 self.rightView.isHidden = false
                self.languageButton.isHidden = true
             }
             else {
                 self.wholeStackView.alignment = .leading
                 self.leftView.isHidden = false
                 self.languageButton.isHidden = false
             }
         }
         else if chatModel.sender == (UserDefaultModule.shared.getUserData()?.userName ?? "") && chatModel.type != "about" {
             self.wholeStackView.alignment = .trailing
             self.rightView.isHidden = false
            self.languageButton.isHidden = true
              self.chatView.backgroundColor = UIColor(named: "declineColor")
             self.rightImageView.tintColor = UIColor(named: "declineColor")
             self.imageChatView.backgroundColor = UIColor(named: "declineColor")
         }
         else if chatModel.type != "about" {
             self.leftView.isHidden = false
             self.leftImageView.tintColor = UIColor(named: "whitecolor")
            self.languageButton.isHidden = false
             self.chatView.backgroundColor = UIColor(named: "whitecolor")
             self.imageChatView.backgroundColor = UIColor(named: "whitecolor")
             self.wholeStackView.alignment = .leading
         }
         else if chatModel.sender != (UserDefaultModule.shared.getUserData()?.userName ?? "") && chatModel.type == "about" {
            self.languageButton.isHidden = false
            self.chatView.backgroundColor = UIColor(named: "whitecolor")
            self.wholeStackView.alignment = .fill
         }
         else {
             self.chatView.backgroundColor = UIColor(named: "whitecolor")
             self.wholeStackView.alignment = .fill
         }
         if chatModel.type == "gif" {
             self.leftImageView.tintColor = .clear
             self.rightImageView.tintColor = .clear
             self.imageChatView.backgroundColor = .clear
         }
     }
    
    @IBAction func languageButtonAct(_ sender: UIButton) {
        /*
        print("ChatTranslationTapped")
        SwiftGoogleTranslate.shared.translate(msg: self.messageLabel.text ?? "", callback: { translatedTxt in
            DispatchQueue.main.async {
                print("instanttranslatedtext \(translatedTxt)")
                self.messageLabel.text = translatedTxt
                self.refreshChat!()
            }
        })
         */
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
         super.setSelected(selected, animated: animated)

         // Configure the view for the selected state
     }
 }

