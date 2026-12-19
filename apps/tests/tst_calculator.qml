// SPDX-License-Identifier: GPL-3.0-or-later
// Unit tests for the calculator's parser (apps/calculator/Calculator.js):
// precedence, parentheses, unary signs, keypad unicode, honest errors and
// the display formatting. The parser is pure, so this needs no window.
import QtQuick
import QtTest
import "../calculator/Calculator.js" as Calc

Item {
    id: host
    width: 100
    height: 100

    TestCase {
        name: "Calculator"

        function test_basic() {
            const r = Calc.evaluate("1+2")
            verify(r.ok)
            compare(r.value, 3)
        }
        function test_precedence() {
            compare(Calc.evaluate("1+2*3").value, 7)
            compare(Calc.evaluate("(1+2)*3").value, 9)
            compare(Calc.evaluate("2*(3+4)").value, 14)
        }
        function test_signs() {
            compare(Calc.evaluate("-3+5").value, 2)
            compare(Calc.evaluate("2--3").value, 5)
            compare(Calc.evaluate("-(2+3)").value, -5)
        }
        function test_keypad_unicode() {
            // The keypad shows ÷ × −; the parser sees /, *, -.
            compare(Calc.evaluate("3×4÷2−1").value, 5)
        }
        function test_decimal() {
            compare(Calc.format(Calc.evaluate("0.1+0.2").value), "0.3")
            compare(Calc.format(Calc.evaluate("7/2").value), "3.5")
            compare(Calc.evaluate("3.14").value, 3.14)
        }
        function test_errors() {
            verify(!Calc.evaluate("").ok)
            verify(!Calc.evaluate("   ").ok)
            verify(!Calc.evaluate("1+").ok)
            verify(!Calc.evaluate("(1+2").ok)
            verify(!Calc.evaluate("1+)").ok)
            verify(!Calc.evaluate("5/0").ok)
            verify(!Calc.evaluate("a").ok)
            verify(!Calc.evaluate("1..2").ok)
            verify(!Calc.evaluate("3.").ok)
            verify(!Calc.evaluate("2 3").ok)
            verify(!Calc.evaluate("2^3").ok)
        }
        function test_format() {
            compare(Calc.format(3), "3")
            compare(Calc.format(-3), "-3")
            compare(Calc.format(0), "0")
            compare(Calc.format(2 / 3), "0.666666666667")
            compare(Calc.format(Number.NaN), "")
        }
        function test_length_guard() {
            let long = ""
            for (let i = 0; i < 40; i++) long += "123+"
            verify(!Calc.evaluate(long).ok)   // over 200 characters
        }
        function test_history_order_and_limit() {
            let history = Calc.addHistory([], "1+2", "3", 1)
            history = Calc.addHistory(history, "4+5", "9", 2)
            compare(history.length, 2)
            compare(history[0].expression, "4+5")
            compare(history[1].result, "3")
            for (let i = 0; i < 105; i++) history = Calc.addHistory(history, "1+1", "2", i + 3)
            compare(history.length, 100)
        }
    }
}
