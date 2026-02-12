//
//  LockInWidgetsBundle.swift
//  LockInWidgets
//
//  Created by Logan Kinajil-Moran on 01/02/2026.
//

import WidgetKit
import SwiftUI

@main
struct LockInWidgetsBundle: WidgetBundle {
    var body: some Widget {
        LockInWidgets()
        LockInWidgetsControl()
        TimerLiveActivity()
    }
}
