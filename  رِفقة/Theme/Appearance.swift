import SwiftUI
import UIKit

/// Makes the system controls (tab bar, segmented picker) follow the Kalima palette
/// instead of the default iOS grey/blue look.
enum Appearance {
    private static func ui(_ hex: UInt32, _ alpha: CGFloat = 1) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: alpha)
    }

    static func apply() {
        // Tab bar
        let bar = UITabBarAppearance()
        bar.configureWithOpaqueBackground()
        bar.backgroundColor = ui(0x16110E, 0.96)
        bar.shadowColor = ui(0xFFFFFF, 0.14)
        for item in [bar.stackedLayoutAppearance, bar.inlineLayoutAppearance, bar.compactInlineLayoutAppearance] {
            item.normal.iconColor = ui(0xA3B3B1)
            item.normal.titleTextAttributes = [.foregroundColor: ui(0xA3B3B1)]
            item.selected.iconColor = ui(0xD9AE97)
            item.selected.titleTextAttributes = [.foregroundColor: ui(0xD9AE97)]
        }
        UITabBar.appearance().standardAppearance = bar
        UITabBar.appearance().scrollEdgeAppearance = bar

        // Segmented picker (Journal filter, Word / Gesture switch)
        let seg = UISegmentedControl.appearance()
        seg.backgroundColor = ui(0x211915)
        seg.selectedSegmentTintColor = ui(0xD9AE97)
        seg.setTitleTextAttributes([.foregroundColor: ui(0xA3B3B1)], for: .normal)
        seg.setTitleTextAttributes([.foregroundColor: ui(0x16110E)], for: .selected)

        // Navigation bar inside sheets
        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = ui(0x16110E)
        nav.titleTextAttributes = [.foregroundColor: ui(0xF1F5F4)]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
    }
}
