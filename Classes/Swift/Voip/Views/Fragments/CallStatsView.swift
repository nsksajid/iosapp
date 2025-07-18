///*
// * Copyright (c) 2010-2020 Belledonne Communications SARL.
// *
// * This file is part of linphone-iphone
// *
// * This program is free software: you can redistribute it and/or modify
// * it under the terms of the GNU General Public License as published by
// * the Free Software Foundation, either version 3 of the License, or
// * (at your option) any later version.
// *
// * This program is distributed in the hope that it will be useful,
// * but WITHOUT ANY WARRANTY; without even the implied warranty of
// * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// * GNU General Public License for more details.
// *
// * You should have received a copy of the GNU General Public License
// * along with this program. If not, see <http://www.gnu.org/licenses/>.
// */
//
//import Foundation
//import linphonesw
//
//@objc class CallStatsView: UIView {
//	
//	// Layout constants
//	let side_margins = 10.0
//	let margin_top = 25
//	let corner_radius = 20.0
//	let audio_video_margin = 13
//	
//	init(superView:UIView, callData:CallData, marginTop:CGFloat, above:UIView, onDismissAction : @escaping ()->Void) {
//		super.init(frame:.zero)
//        backgroundColor = VoipTheme.linphone_mainLight_color
//		layer.cornerRadius = corner_radius
//		clipsToBounds = true
//		superView.addSubview(self)
//		matchParentSideBorders(insetedByDx: side_margins).alignParentTop(withMargin: marginTop).alignAbove(view: above,withMargin: SharedLayoutConstants.buttons_bottom_margin).done()
//		
//		callData.callState.observe { state in
//			if (state == Call.State.End) {
//				onDismissAction()
//			}
//		}
//		
//		let hide = CallControlButton(buttonTheme: VoipTheme.voip_cancel_light, onClickAction: {
//			onDismissAction()
//		})
//		addSubview(hide)
//		hide.alignParentRight(withMargin: side_margins).alignParentTop(withMargin: side_margins).done()
//
//		
//		let model = CallStatisticsData(call: callData.call)
//		let encryptionTitle = StyledLabel(VoipTheme.call_stats_font_title1,NSLocalizedString("Encryption", comment: ""))
//		addSubview(encryptionTitle)
//		encryptionTitle.matchParentSideBorders().alignParentTop(withMargin: margin_top).done()
//		
//		let encryptionStats = StyledLabel(VoipTheme.call_stats_font)
//		
//		encryptionStats.numberOfLines = 0
//		addSubview(encryptionStats)
//		encryptionStats.matchParentSideBorders().alignUnder(view: encryptionTitle).done()
//		
//		
//		let audioTitle = StyledLabel(VoipTheme.call_stats_font_title1,NSLocalizedString("Audio", comment: ""))
//		addSubview(audioTitle)
//		audioTitle.alignUnder(view: encryptionStats, withMargin:audio_video_margin).matchParentSideBorders().done()
//
//		let audioStats = StyledLabel(VoipTheme.call_stats_font)
//		
//		audioStats.numberOfLines = 0
////        audioStats.backgroundColor = .white
//		addSubview(audioStats)
//		audioStats.matchParentSideBorders().alignUnder(view: audioTitle).done()
//		
//		let videoTitle = StyledLabel(VoipTheme.call_stats_font_title1,NSLocalizedString("Video", comment: ""))
//		addSubview(videoTitle)
//		videoTitle.alignUnder(view: audioStats, withMargin:audio_video_margin).matchParentSideBorders().done()
//		
//		let videoStats = StyledLabel(VoipTheme.call_stats_font)
//		
//		videoStats.numberOfLines = 0
//		addSubview(videoStats)
//		videoStats.matchParentSideBorders().alignUnder(view: videoTitle).done()
//		
//		model.isVideoEnabled.readCurrentAndObserve { (video) in
//			videoTitle.isHidden  = video != true
//			videoStats.isHidden  = video != true
//		}
//		
//		model.statsUpdated.readCurrentAndObserve { (updated) in
//			var stats = ""
//			model.audioStats.forEach {
//				stats += "\n\($0.getTypeTitle())\($0.value.value ?? "n/a")"
//			}
//			audioStats.text = stats
//            audioStats.font = UIFont.boldSystemFont(ofSize: 15)
//            audioStats.textColor = VoipTheme.linphone_main_color
//            
////            audioStats.textAlignment = .left
//			stats = ""
//			model.videoStats.forEach {
//				stats += "\n\($0.getTypeTitle())\($0.value.value ?? "n/a")"
//			}
//			videoStats.text = stats
//            videoStats.font = UIFont.boldSystemFont(ofSize: 15)
//            videoStats.textColor = VoipTheme.linphone_main_color
//			if let mediaEncryption = model.call.currentParams?.mediaEncryption {
//				stats = ""
//				switch (mediaEncryption) {
//				case MediaEncryption.None: stats += "\nNone"
//				case MediaEncryption.SRTP: stats += "\nSRTP"
//				case MediaEncryption.DTLS: stats += "\nDTLS"
//				case MediaEncryption.ZRTP:
//					if let callstats = model.call.audioStats {
//						stats += callstats.isZrtpKeyAgreementAlgoPostQuantum ? "\nPost Quantum ZRTP" : "\nZRTP"
//						stats += "\nCipher algorithm: \(callstats.zrtpCipherAlgo)"
//						stats += "\nKey agreement algorithm: \(callstats.zrtpKeyAgreementAlgo)"
//						stats += "\nHash algorithm: \(callstats.zrtpHashAlgo)"
//						stats += "\nAuth tag algorithm: \(callstats.zrtpAuthTagAlgo)"
//						stats += "\nSas algorithm: \(callstats.zrtpSasAlgo)"
//					}
//				}
//				encryptionStats.text = stats
//                encryptionStats.textColor = VoipTheme.primary_color
//			}
//		}
//				
//	}
//	
//	required init?(coder: NSCoder) {
//		super.init(coder: coder)
//	}
//	
//}
//
//
//

/*
 * Copyright (c) 2010-2020 Belledonne Communications SARL.
 *
 * This file is part of linphone-iphone
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <http://www.gnu.org/licenses/>.
 */
import Foundation
import linphonesw
import UIKit

// MARK: - Data Model
struct CallStatItem {
  let category: String
  let key: String
  let value: String
}

@objc class CallStatsView: UIView, UITableViewDelegate, UITableViewDataSource {
    
    private let tableView = UITableView()
    private var stats: [CallStatItem] = []
    
    init(superView: UIView, callData: CallData, marginTop: CGFloat, above: UIView, onDismissAction: @escaping () -> Void) {
        super.init(frame: .zero)
        
        // View setup
        backgroundColor = VoipTheme.linphone_mainLight_color
        layer.cornerRadius = 20
        clipsToBounds = true
        superView.addSubview(self)
        
        matchParentSideBorders(insetedByDx: 10.0)
            .alignParentTop(withMargin: marginTop)
            .alignAbove(view: above, withMargin: SharedLayoutConstants.buttons_bottom_margin)
            .done()
        
        accessibilityIdentifier = "call_stats_view"
        accessibilityViewIsModal = true
        
        // Close button
        let hide = CallControlButton(buttonTheme: VoipTheme.voip_cancel_light, onClickAction: {
            onDismissAction()
        })
        addSubview(hide)
        hide.alignParentRight(withMargin: 10.0).alignParentTop(withMargin: 10.0).done()
        hide.accessibilityIdentifier = "call_stats_view_hide"
        hide.accessibilityLabel = "Hide"
        
        // TableView setup
        tableView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: hide.bottomAnchor, constant: 10),
            tableView.leadingAnchor.constraint(equalTo: leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "StatCell")
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        
        // Observers
        let model = CallStatisticsData(call: callData.call)
        
        model.isVideoEnabled.readCurrentAndObserve { [weak self] videoEnabled in
            self?.updateStats(from: model, videoEnabled: videoEnabled == true)
        }
        
        model.statsUpdated.readCurrentAndObserve { [weak self] _ in
            let videoEnabled = model.isVideoEnabled.value == true
            self?.updateStats(from: model, videoEnabled: videoEnabled)
        }
        
        callData.callState.observe { state in
            if state == Call.State.End {
                onDismissAction()
            }
        }
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    // MARK: - Update Stats
    private func updateStats(from model: CallStatisticsData, videoEnabled: Bool) {
        stats.removeAll()
        
        stats.append(CallStatItem(category: "", key: "Encryption", value: ""))
        
        // Encryption
        if let mediaEncryption = model.call.currentParams?.mediaEncryption {
            switch mediaEncryption {
            case .None:
                stats.append(CallStatItem(category: "Encryption", key: "", value: "None"))
            case .SRTP:
                stats.append(CallStatItem(category: "Encryption", key: "", value: "SRTP"))
            case .DTLS:
                stats.append(CallStatItem(category: "Encryption", key: "", value: "DTLS"))
            case .ZRTP:
                if let callStats = model.call.audioStats {
                    let isPostQuantum = callStats.isZrtpKeyAgreementAlgoPostQuantum
                    stats.append(CallStatItem(category: "Encryption", key: "Type", value: isPostQuantum ? "Post Quantum ZRTP" : "ZRTP"))
                    stats.append(CallStatItem(category: "Encryption", key: "Cipher", value: callStats.zrtpCipherAlgo))
                    stats.append(CallStatItem(category: "Encryption", key: "Key Agreement", value: callStats.zrtpKeyAgreementAlgo))
                    stats.append(CallStatItem(category: "Encryption", key: "Hash", value: callStats.zrtpHashAlgo))
                    stats.append(CallStatItem(category: "Encryption", key: "Auth Tag", value: callStats.zrtpAuthTagAlgo))
                    stats.append(CallStatItem(category: "Encryption", key: "SAS", value: callStats.zrtpSasAlgo))
                }
            @unknown default:
                break
            }
        }
        
        if !model.audioStats.isEmpty{
            stats.append(CallStatItem(category: "Audio", key: "Audio", value: ""))
        }
        
        // Audio Stats
        for stat in model.audioStats {
            let value = stat.value.value ?? "n/a"
            stats.append(CallStatItem(category: "Audio", key: stat.getTypeTitle(), value: value))
        }
        
        var isVideo = 1
        if videoEnabled {
            if !model.videoStats.isEmpty{
                for stat in model.videoStats {
                    let value = stat.value.value ?? "n/a"
                    if value == "n/a"{
                        isVideo = 2
                    }else{
                        isVideo = 3
                    }
                }
            }
        }
        
        if isVideo == 3{
            stats.append(CallStatItem(category: "Video", key: "Video", value: ""))
        }
        
        // Video Stats (only if enabled)
        if videoEnabled {
            for stat in model.videoStats {
                let value = stat.value.value ?? "n/a"
                if value == "n/a"{
                    
                }else{
                    stats.append(CallStatItem(category: "Video", key: stat.getTypeTitle(), value: value))
                }
            }
        }
        
        tableView.reloadData()
    }
    
    // MARK: - Table View DataSource
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return stats.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension // Increase as needed to add space
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let stat = stats[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "StatCell", for: indexPath)
        
        // Clear background for spacing effect
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        
        // Add a custom background view with padding and styling
        let containerView = UIView()
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 18
        containerView.layer.masksToBounds = true
        
        let label = UILabel()
        if stat.key == "Encryption" {
            label.text = "\(stat.key)"
        }else if stat.category == "Encryption" {
            label.text = "\(stat.key)\(stat.value)"
        }else if stat.key == "Audio" ||  stat.key == "Video"{
            label.text = "\(stat.category)"
        }else{
            label.text = "\(stat.key): \(stat.value)"
        }
        label.textColor = VoipTheme.linphone_main_color
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.font = UIFont.boldSystemFont(ofSize: 15)

        containerView.addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 10),
            label.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -10),
            label.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            label.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10)
        ])
        
        // Remove previous content and add our custom view
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }
        containerView.translatesAutoresizingMaskIntoConstraints = false
        cell.contentView.addSubview(containerView)
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 5),
            containerView.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -5),
            containerView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 10),
            containerView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -10)
        ])
        
        return cell
    }
    
}
