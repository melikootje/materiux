// SPDX-License-Identifier: GPL-3.0-or-later
// The calculator's arithmetic parser: a hand-written recursive-descent
// parser over +, -, *, / and parentheses, no eval anywhere. evaluate()
// returns { ok: true, value } or { ok: false, error }; format() turns a
// value into the text shown (integers exact, floats 12 significant digits).
// normalize() maps the keypad's display characters (× ÷ −) to the parser's.
.pragma library

function err(m) { return { ok: false, error: m } }

function normalize(s) {
    return String(s)
        .replace(/×/g, "*")
        .replace(/÷/g, "/")
        .replace(/−/g, "-")
}

// Returns null on an unknown character; numbers are single '.' separated.
function tokenize(s) {
    const out = []
    let i = 0
    while (i < s.length) {
        const c = s.charAt(i)
        if (c === " ") { i++; continue }
        if ((c >= "0" && c <= "9") || c === ".") {
            let j = i
            while (j < s.length && s.charAt(j) >= "0" && s.charAt(j) <= "9") j++
            let dot = -1
            if (j < s.length && s.charAt(j) === ".") {
                dot = j
                j++
                while (j < s.length && s.charAt(j) >= "0" && s.charAt(j) <= "9") j++
            }
            const t = s.substring(i, j)
            if (dot >= 0 && (j - dot === 1 || t === ".")) return null   // "3." or "."
            if (dot >= 0 && j < s.length && s.charAt(j) === ".") return null  // "1.5.5"
            out.push(Number(t))
            i = j
            continue
        }
        if (c === "+" || c === "-" || c === "*" || c === "/" || c === "(" || c === ")") {
            out.push(c)
            i++
            continue
        }
        return null
    }
    return out
}

// st = { pos }: the shared cursor. Each parser returns { ok, value } or
// { ok: false, error }; on ok, st.pos sits after the consumed tokens.
function pFactor(ts, st) {
    if (st.pos >= ts.length) return err("Expected a number")
    const t = ts[st.pos]
    if (typeof t === "number") { st.pos++; return { ok: true, value: t } }
    if (t === "-") {
        st.pos++
        const r = pFactor(ts, st)
        if (!r.ok) return r
        return { ok: true, value: -r.value }
    }
    if (t === "+") {
        st.pos++
        const r = pFactor(ts, st)
        if (!r.ok) return r
        return r
    }
    if (t === "(") {
        st.pos++
        const r = pExpr(ts, st)
        if (!r.ok) return r
        if (st.pos >= ts.length || ts[st.pos] !== ")") return err("Missing )")
        st.pos++
        return r
    }
    return err("Expected a number")
}

function pTerm(ts, st) {
    let left = pFactor(ts, st)
    if (!left.ok) return left
    while (st.pos < ts.length) {
        const t = ts[st.pos]
        if (t !== "*" && t !== "/") break
        st.pos++
        const right = pFactor(ts, st)
        if (!right.ok) return right
        if (t === "/" && right.value === 0) return err("Division by zero")
        left = { ok: true, value: t === "*" ? left.value * right.value : left.value / right.value }
    }
    return left
}

function pExpr(ts, st) {
    let left = pTerm(ts, st)
    if (!left.ok) return left
    while (st.pos < ts.length) {
        const t = ts[st.pos]
        if (t !== "+" && t !== "-") break
        st.pos++
        const right = pTerm(ts, st)
        if (!right.ok) return right
        left = { ok: true, value: t === "+" ? left.value + right.value : left.value - right.value }
    }
    return left
}

function evaluate(expr) {
    const s = normalize(expr)
    if (s.length > 200) return err("Too long")
    if (s.replace(/ /g, "") === "") return err("Nothing entered")
    const ts = tokenize(s)
    if (ts === null) return err("Unexpected character")
    if (ts.length === 0) return err("Nothing entered")
    const st = { pos: 0 }
    const r = pExpr(ts, st)
    if (!r.ok) return r
    if (st.pos !== ts.length) return err("Incomplete expression")
    if (!isFinite(r.value)) return err("Out of range")
    return r
}

function format(v) {
    if (typeof v !== "number" || !isFinite(v)) return ""
    const r = Math.round(v)
    if (Math.abs(v - r) < 1e-9 && Math.abs(v) < 1e15) return String(r)
    // 12 significant digits, so 0.1+0.2 reads as 0.3, not 0.30000000000000004.
    return String(Number(v.toPrecision(12)))
}

function addHistory(history, expression, result, timestamp) {
    const item = { expression: String(expression), result: String(result), timestamp: timestamp }
    return [item].concat(history || []).slice(0, 100)
}
