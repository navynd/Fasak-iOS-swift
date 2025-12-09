//
//  ReportPageViewModel.swift
//  Joysale
//
//  Created by Antigravity on 04/12/24.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

import Foundation

class ReportPageViewModel {
    
    var alertModel: SignupModel?
    
    // MARK: - Report Item
    public func reportItem(user_id: String, item_id: String, report_content: String, onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        
        let parameter: [String: Any] = [
            "user_id": user_id,
            "item_id": item_id,
            "report_content": report_content
        ]
        
        CallParsingFunction().postDataCall(subURl: REPORT_ITEM_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = SignupModel.init(fromJson: response)
            self.alertModel = rootClass
            success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
}
