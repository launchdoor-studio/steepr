import XCTest
import SwiftData
@testable import Steepr

final class Version160Tests: XCTestCase {
    private let suiteName = "steepr.analytics.tests"

    override func setUp() {
        super.setUp()
        Analytics.defaults = UserDefaults(suiteName: suiteName)!
        Analytics.defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        Analytics.defaults.removePersistentDomain(forName: suiteName)
        Analytics.defaults = .standard
        super.tearDown()
    }

    private func builtIn(_ name: String) throws -> Tea {
        try XCTUnwrap(Tea.builtIns.first { $0.name == name })
    }

    // MARK: Gyokuro

    func testGyokuroReSteepsAreShort() throws {
        let gyokuro = try builtIn("Gyokuro")
        XCTAssertEqual((1...4).map { gyokuro.steepSeconds(forInfusion: $0, proPurchased: true) }, [90, 30, 45, 60])
        XCTAssertEqual(gyokuro.steepSeconds(forInfusion: 20, proPurchased: true), 90)
        XCTAssertEqual(gyokuro.steepSeconds(forInfusion: 2, proPurchased: false), 90)
    }

    func testOtherReSteepsAreUnchanged() throws {
        let sencha = try builtIn("Sencha")
        XCTAssertEqual(sencha.steepSeconds(forInfusion: 2, proPurchased: true), sencha.steepSeconds + 15)
    }

    // MARK: GABA note

    private func gabaNote(afterUpgradingFrom note: String) throws -> String? {
        let container = SteeprModelContainer.make(inMemory: true)
        let context = ModelContext(container)
        var gaba = try builtIn("GABA Oolong")
        gaba.notes = note
        context.insert(PersistentTea(tea: gaba))
        try context.save()

        _ = TeaStore(modelContainer: container)
        return TeaStore(modelContainer: container).tea(with: gaba.id)?.notes
    }

    func testOldGabaNoteIsCorrectedAndSaved() throws {
        let note = try gabaNote(afterUpgradingFrom: "Oxygen-processed leaves give a fruity, rounded sweetness.")
        XCTAssertEqual(note, try builtIn("GABA Oolong").notes)
    }

    func testEditedGabaNoteIsKept() throws {
        XCTAssertEqual(try gabaNote(afterUpgradingFrom: "My favorite"), "My favorite")
    }

    // MARK: Ratio

    func testRatioUsesTheTeasRecipe() throws {
        let green = TeaRatio(tea: try builtIn("Green"))
        XCTAssertEqual(green.leafGrams(forMillilitres: 480, strength: .normal), 5, accuracy: 0.001)
        XCTAssertEqual(green.leafGrams(forMillilitres: 240, strength: .strong), 3, accuracy: 0.001)

        let gyokuro = TeaRatio(tea: try builtIn("Gyokuro"))
        XCTAssertEqual(gyokuro.leafGrams(forMillilitres: 150, strength: .normal), 5, accuracy: 0.001)
        XCTAssertEqual(green.teaspoons(forGrams: 0.1), 0.5)
    }

    // MARK: Analytics

    func testNothingIsBuiltWithoutConsent() {
        XCTAssertNil(Analytics.payload(for: .appOpened))
        Analytics.setConsent(.declined)
        XCTAssertNil(Analytics.payload(for: .appOpened))
    }

    func testEventsAreAnonymousAndIDResetsAfterOptingOut() throws {
        Analytics.setConsent(.allowed)
        let first = try XCTUnwrap(Analytics.payload(for: .appOpened))
        let second = try XCTUnwrap(Analytics.payload(for: .brewStarted))
        XCTAssertEqual(first["distinct_id"] as? String, second["distinct_id"] as? String)
        XCTAssertEqual((first["properties"] as? [String: Any])?["$process_person_profile"] as? Bool, false)

        Analytics.setConsent(.declined)
        Analytics.setConsent(.allowed)
        let third = try XCTUnwrap(Analytics.payload(for: .appOpened))
        XCTAssertNotEqual(first["distinct_id"] as? String, third["distinct_id"] as? String)
    }

    func testCustomTeaNamesAreNeverUsed() {
        let tea = Tea(name: "Grandma's secret", symbolName: "leaf", colorSlot: .green, steepSeconds: 60, temperatureCelsius: 80)
        XCTAssertEqual(Analytics.teaLabel(tea), "custom")
    }
}
