import XCTest
@testable import Moneta

final class TransactionValidatorTests: XCTestCase {

    func testValidTransactionInputWithCommaDecimal() {
        let accountID = UUID()
        let outcome = TransactionValidator.validate(
            title: "  Blue Bottle Coffee  ",
            amountText: "14,75",
            accountID: accountID
        )

        XCTAssertTrue(outcome.result.isValid)
        XCTAssertEqual(outcome.parsedAmount, Decimal(string: "14.75"))
    }

    func testEmptyTitleAndInvalidAmountProduceErrors() {
        let outcome = TransactionValidator.validate(
            title: "   ",
            amountText: "-25",
            accountID: nil
        )

        XCTAssertFalse(outcome.result.isValid)
        XCTAssertNotNil(outcome.result.titleError)
        XCTAssertNotNil(outcome.result.amountError)
        XCTAssertNotNil(outcome.result.accountError)
        XCTAssertNil(outcome.parsedAmount)
    }

    func testZeroAmountIsRejected() {
        let outcome = TransactionValidator.validate(
            title: "Test",
            amountText: "0",
            accountID: UUID()
        )

        XCTAssertFalse(outcome.result.isValid)
        XCTAssertNotNil(outcome.result.amountError)
    }

    func testBudgetLimitValidation() {
        let valid = TransactionValidator.validateBudgetLimit("450.00")
        XCTAssertNil(valid.error)
        XCTAssertEqual(valid.parsedLimit, Decimal(450))

        let invalid = TransactionValidator.validateBudgetLimit("abc")
        XCTAssertNotNil(invalid.error)
        XCTAssertNil(invalid.parsedLimit)
    }
}
