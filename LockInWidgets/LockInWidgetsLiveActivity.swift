//
//  LockInWidgetsLiveActivity.swift
//  LockInWidgets
//
//  Created by Logan Kinajil-Moran on 01/02/2026.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct LockInWidgetsAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct LockInWidgetsLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: LockInWidgetsAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension LockInWidgetsAttributes {
    fileprivate static var preview: LockInWidgetsAttributes {
        LockInWidgetsAttributes(name: "World")
    }
}

extension LockInWidgetsAttributes.ContentState {
    fileprivate static var smiley: LockInWidgetsAttributes.ContentState {
        LockInWidgetsAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: LockInWidgetsAttributes.ContentState {
         LockInWidgetsAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: LockInWidgetsAttributes.preview) {
   LockInWidgetsLiveActivity()
} contentStates: {
    LockInWidgetsAttributes.ContentState.smiley
    LockInWidgetsAttributes.ContentState.starEyes
}
