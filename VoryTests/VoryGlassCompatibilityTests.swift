import SwiftUI
import Testing
@testable import Vory

/// The glass compatibility boundary (`Shared/VoryGlass.swift`): one description of a control's glass,
/// built once and then either handed to the native Liquid Glass APIs (macOS and iOS 26) or drawn as
/// plain material and bordered controls on Sequoia. The Sequoia fallback only looks right when the
/// description carries the kind, the tint and the interactivity the control asked for, and when the
/// shared constants stay untouched by one control's tint — the bot's face, the composer and the
/// chat's header all draw from the same `regular` and `clear` glasses at once.
@MainActor
struct VoryGlassCompatibilityTests {
    @Test func theThreeKindsTellTheTwoSidesOfTheBoundaryWhatToDraw() {
        // native: Glass.regular / .clear / .identity; fallback: regular material / thin material / nothing.
        #expect(VoryGlass.regular.kind == .regular)
        #expect(VoryGlass.clear.kind == .clear)
        #expect(VoryGlass.identity.kind == .identity)
    }

    @Test func aSharedGlassCarriesNoTintAndIgnoresInputUntilTheControlAsks() {
        // The fallback fills plain material only while nothing else was asked for, and a glass that
        // does not respond to input must not turn into the interactive kind on its own.
        for glass in [VoryGlass.regular, .clear, .identity] {
            #expect(glass.color == nil)
            #expect(!glass.respondsToInput)
        }
    }

    @Test func tintSitsOnACopyAndLeavesTheSharedGlassAlone() {
        // The drop target on the dock tints `regular` while a file hovers; released, the same
        // `regular` must still be plain for every other control, and `tint(nil)` clears it.
        let tinted = VoryGlass.regular.tint(.red)
        #expect(tinted.color != nil)
        #expect(tinted.kind == .regular)
        #expect(VoryGlass.regular.color == nil)
        #expect(VoryGlass.clear.tint(.red).tint(nil).color == nil)
    }

    @Test func interactiveKeepsTheKindAndTheTintItWasGiven() {
        // The circles in the chat's header ask for `regular.interactive()`; a tinted interactive
        // glass (the morph bar's shape) must not lose either while the other is set.
        let circle = VoryGlass.regular.interactive()
        #expect(circle.respondsToInput)
        #expect(circle.kind == .regular)
        #expect(!VoryGlass.regular.respondsToInput)
        let tintedCircle = VoryGlass.clear.interactive().tint(.blue)
        #expect(tintedCircle.respondsToInput)
        #expect(tintedCircle.kind == .clear)
        #expect(tintedCircle.color != nil)
        #expect(VoryGlass.regular.interactive(false).respondsToInput == false)
    }
}
