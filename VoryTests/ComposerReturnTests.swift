import Foundation
import Testing
@testable import Vory

/// What Return does in the composer on the phone and the iPad (the Mac keeps its own field).
@Suite struct ComposerReturnTests {
    typealias R = ComposerReturnRule

    @Test func theOnScreenReturnAddsALineUnlessTheSettingMakesItSend() {
        #expect(R.action(hardware: false, shift: false, command: false, pickerOpen: false, returnSends: false) == .newline)
        #expect(R.action(hardware: false, shift: false, command: false, pickerOpen: false, returnSends: true) == .send)
    }

    @Test func aHardwareReturnSteersShiftReturnQueuesAndOptionReturnAddsALine() {
        for sends in [false, true] {
            // #816: Return puts words in front of the running turn; with none running the
            // steer falls through to a normal send (`steerThis` and `ChatSession.send` sort
            // that out — the rule only names where the words are aimed).
            #expect(R.action(hardware: true, shift: false, command: false, pickerOpen: false, returnSends: sends) == .steer)
            #expect(R.action(hardware: true, shift: true, command: false, pickerOpen: false, returnSends: sends) == .queue)
            // ⌘-Return sends like Return does, and Option-Return is the Mac's line break.
            #expect(R.action(hardware: true, shift: false, command: true, pickerOpen: false, returnSends: sends) == .steer)
            #expect(R.action(hardware: true, shift: false, command: false, pickerOpen: false, returnSends: sends, option: true) == .newline)
            // Shift-Return on the on-screen keyboard (an external one reporting as such) is a line, as ever.
            #expect(R.action(hardware: false, shift: true, command: false, pickerOpen: false, returnSends: sends) == .newline)
        }
    }

    @Test func aBareReturnWithAPickerOpenTakesTheItem() {
        for hardware in [false, true] {
            for sends in [false, true] {
                #expect(R.action(hardware: hardware, shift: false, command: false, pickerOpen: true, returnSends: sends) == .pick)
            }
        }
    }

    @Test func modifiedReturnsKeepTheirMeaningOverThePicker() {
        for sends in [false, true] {
            // Hardware: the chords answer over an open picker, and the item is not taken
            // (#816: `hardwareReturn` passes the picker's real state to the rule and does not
            // ask `onReturn` once a modifier says the writer meant a chord).
            #expect(R.action(hardware: true, shift: true, command: false, pickerOpen: true, returnSends: sends) == .queue)
            #expect(R.action(hardware: true, shift: false, command: true, pickerOpen: true, returnSends: sends) == .steer)
            #expect(R.action(hardware: true, shift: false, command: false, pickerOpen: true, returnSends: sends, option: true) == .newline)
            // On-screen: unchanged meanings, also over the picker.
            #expect(R.action(hardware: false, shift: true, command: false, pickerOpen: true, returnSends: sends) == .newline)
            #expect(R.action(hardware: false, shift: false, command: true, pickerOpen: true, returnSends: sends) == .send)
        }
    }

    @Test func steerIsForWordsAddressedToARunningTurn() {
        // A turn must be running, and a steer carries words only, so a staged attachment takes
        // the normal send path. (An edit's resend never asks: edit mode takes its own path.)
        #expect(R.steerThis(running: true, hasAttachments: false))
        #expect(!R.steerThis(running: false, hasAttachments: false))
        #expect(!R.steerThis(running: true, hasAttachments: true))
    }
}
