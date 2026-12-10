//
//  ScriptSnapshot+Model.swift
//  AFPExperimentLabStudent
//
//  APP ONLY: tick just the app target. Do NOT tick the widget target,
//  because the widget doesn't have PrescriptionModel.
//

import Foundation

extension ScriptSnapshot {
    /// Makes the widget copy of a prescription in the wallet.
    init(_ script: PrescriptionModel) {
        self.init(id: script.id,
                  nickname: script.nickname,
                  repeatsLeft: script.repeatsLeft,
                  repeatsTotal: script.repeatsTotal,
                  expiry: script.expiry,
                  colourName: String(describing: script.cardColour),
                  isRepeatReady: script.isRepeatReady)
    }
}
