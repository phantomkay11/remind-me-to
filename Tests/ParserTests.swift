import XCTest
@testable import RemindMeTo

final class ParserTests: XCTestCase {
    let places = ["Home", "Work", "School", "Target", "Gym"]
    let cal = Calendar.current

    func p(_ s: String, people: [String] = []) -> Parsed { Parser.parse(s, places: places, people: people) }
    func hour(_ d: Date?) -> Int? { d.map { cal.component(.hour, from: $0) } }

    func testArriveAtSchool() {
        let r = p("Remind me to grab the permission slip when I get to school")
        XCTAssertEqual(r.what, "Grab the permission slip")
        XCTAssertEqual(r.place, "School")
        XCTAssertNil(r.due)
    }

    func testCallByTime() {
        let r = p("Call Dana by 4pm")
        XCTAssertEqual(r.what, "Call Dana")
        XCTAssertEqual(r.who, "Dana")
        XCTAssertEqual(hour(r.due), 16)
        XCTAssertGreaterThan(r.due!, .now)
    }

    func testPersonAndPlace() {
        let r = p("Ask Sam about the invoice when I get to work")
        XCTAssertEqual(r.what, "Ask Sam about the invoice")
        XCTAssertEqual(r.who, "Sam")
        XCTAssertEqual(r.place, "Work")
    }

    func testGetHome() {
        let r = p("buy milk when I get home")
        XCTAssertEqual(r.what, "Buy milk")
        XCTAssertEqual(r.place, "Home")
    }

    func testNextTimeImAt() {
        XCTAssertEqual(p("pick up batteries next time I'm at Target").place, "Target")
        XCTAssertEqual(p("pick up batteries next time I’m at Target").place, "Target")
    }

    func testTomorrowBeforeTo() {
        let r = p("remind me tomorrow to email Priya the deck")
        XCTAssertEqual(r.what, "Email Priya the deck")
        XCTAssertEqual(r.who, "Priya")
        let tomorrow = cal.date(byAdding: .day, value: 1, to: .now)!
        XCTAssertTrue(cal.isDate(r.due!, inSameDayAs: tomorrow))
    }

    func testPlainTodo() {
        XCTAssertEqual(p("drop off the dry cleaning"), Parsed(what: "Drop off the dry cleaning"))
    }

    func testWeekday() {
        let r = p("pay rent on Friday")
        XCTAssertEqual(r.what, "Pay rent")
        XCTAssertEqual(cal.component(.weekday, from: r.due!), 6)
        XCTAssertNil(r.who)
    }

    func testAtTheGym() {
        let r = p("stretch at the gym")
        XCTAssertEqual(r.what, "Stretch")
        XCTAssertEqual(r.place, "Gym")
    }

    func testLowercaseIsNotAName() {
        let r = p("call mom at 6pm")
        XCTAssertEqual(r.what, "Call mom")
        XCTAssertNil(r.who)
        XCTAssertEqual(hour(r.due), 18)
    }

    func testKnownPerson() {
        XCTAssertEqual(p("check in with alex", people: ["Alex"]).who, "Alex")
    }

    func testThank() {
        XCTAssertEqual(p("Thank Maria for the flowers").who, "Maria")
    }

    func testNumberIsNotAPlace() {
        XCTAssertNil(p("bring the cooler at 5").place)
    }

    func testCommaBeforePlace() {
        let r = p("Tell Chris the game moved, when I get to school")
        XCTAssertEqual(r.what, "Tell Chris the game moved")
        XCTAssertEqual(r.place, "School")
        XCTAssertEqual(r.who, "Chris")
    }

    func testRemindMeTo() {
        XCTAssertEqual(p("remind me to water the plants").what, "Water the plants")
    }

    func testSkipWords() {
        XCTAssertNil(p("call The bank").who)
    }

    func testArriveAt() {
        XCTAssertEqual(p("get gas when I arrive at work").place, "Work")
    }

    func testWith() {
        XCTAssertEqual(p("coffee with Lee").who, "Lee")
    }

    func testPastTimeMovesToTomorrow() {
        let r = p("call Kim at 12:01am")
        XCTAssertGreaterThan(r.due!, .now)
    }

    func testPlaceInsideAWordDoesNotCount() {
        XCTAssertNil(p("workout at Gymnasium").place)
    }

    func testPlaceIsNotAPerson() {
        XCTAssertNil(p("meet at Target").who)
    }

    func testEmpty() {
        XCTAssertEqual(p(""), Parsed())
    }
}
