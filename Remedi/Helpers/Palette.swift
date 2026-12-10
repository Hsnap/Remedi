//
//  Palette.swift
//
//  SHARED FILE: tick BOTH the app target and the widget target in Target Membership.
//  Every colour from the design lead's catalog, by name. The colours live in the app's Assets.xcassets.
//  Assets.xcassets must also be ticked for BOTH targets, because the widget looks colours up in its own bundle.
//

import SwiftUI

enum Palette {
    static let archiveBorder = Color("ArchiveBorder")
    static let archiveTint = Color("ArchiveTint")
    static let archivedCard = Color("ArchivedCard")
    static let backgroundGrouped = Color("BackgroundGrouped")
    static let backgroundWallet = Color("BackgroundWallet")
    static let cardBlue = Color("CardBlue")
    static let cardCoral = Color("CardCoral")
    static let cardDefault = Color("CardDefault")
    static let cardInput = Color("CardInput")
    static let cardLavender = Color("CardLavender")
    static let cardLime = Color("CardLime")
    static let cardPeach = Color("CardPeach")
    static let cardText = Color("CardText")
    static let cardYellow = Color("CardYellow")
    static let destructivePink = Color("DestructivePink")
    static let destructiveRed = Color("DestructiveRed")
    static let expiryBorder = Color("ExpiryBorder")
    static let expiryText = Color("ExpiryText")
    static let legacyCrimson = Color("LegacyCrimson")
    static let legacyPillGreen = Color("LegacyPillGreen")
    static let legacyPillGreenText = Color("LegacyPillGreenText")
    static let legacyPillOrange = Color("LegacyPillOrange")
    static let legacyPillOrangeText = Color("LegacyPillOrangeText")
    static let legacyPillRed = Color("LegacyPillRed")
    static let legacyPillRedText = Color("LegacyPillRedText")
    static let legacySuccess = Color("LegacySuccess")
    static let remediTeal = Color("RemediTeal")
    static let repeatBlue = Color("RepeatBlue")
    static let restoreMint = Color("RestoreMint")
    static let selectedTab = Color("SelectedTab")
    static let separatorLine = Color("SeparatorLine")
    static let separatorStrong = Color("SeparatorStrong")
    static let signInBorder = Color("SignInBorder")
    static let successGreen = Color("SuccessGreen")
    static let successGreenCompact = Color("SuccessGreenCompact")
    static let surface = Color("Surface")
    static let textBrand = Color("TextBrand")
    static let textHeading = Color("TextHeading")
    static let textMetadata = Color("TextMetadata")
    static let textOnboarding = Color("TextOnboarding")
    static let textPrimary = Color("TextPrimary")
    static let textSecondary = Color("TextSecondary")
    static let textSupporting = Color("TextSupporting")
    static let textTimestamp = Color("TextTimestamp")
    static let unselectedTab = Color("UnselectedTab")
    static let unselectedTabAlternate = Color("UnselectedTabAlternate")
    static let urgentRed = Color("UrgentRed")
}
