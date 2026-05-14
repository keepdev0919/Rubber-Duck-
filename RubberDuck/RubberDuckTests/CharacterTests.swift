import Testing
import SwiftUI
@testable import RubberDuck

@Suite("Character")
struct CharacterTests {
    @Test func allCasesAreThreeAndOrdered() {
        #expect(Character.allCases == [.duck, .cat, .dog])
    }

    @Test func displayNamesAreKorean() {
        #expect(Character.duck.displayName == "말랑덕")
        #expect(Character.cat.displayName == "포포")
        #expect(Character.dog.displayName == "몽구")
    }

    @Test func assetNamesFollowConvention() {
        #expect(Character.duck.baseAsset == "duck-base")
        #expect(Character.duck.eyesClosedAsset == "duck-eyes-closed")
        #expect(Character.duck.mouthOpenAsset == "duck-mouth-open")
        #expect(Character.duck.menubarAsset == "duck-menubar")
    }

    @Test func rawValueIsLowercaseEnglish() {
        #expect(Character.duck.rawValue == "duck")
        #expect(Character.cat.rawValue == "cat")
        #expect(Character.dog.rawValue == "dog")
    }
}
