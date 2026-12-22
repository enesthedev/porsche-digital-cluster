// Self-check for the warning queue / colour helpers in main.qml: pulls the real function bodies out of the
// QML and runs them against a stub.   node oem/test/warn_logic_check.js
const fs = require("fs"), assert = require("assert"), path = require("path")
const src = fs.readFileSync(path.join(__dirname, "../../main.qml"), "utf8")
function grab(name) {
    const i = src.indexOf("    function " + name + "(")
    assert(i >= 0, "missing " + name)
    let d = 0, j = src.indexOf("{", i)
    for (let k = j; ; k++) { if (src[k] === "{") d++; if (src[k] === "}" && --d === 0) return src.slice(i, k + 1).trim() }
}
const S = { warnSeen: {}, warnAcked: {}, warnQueue: [], warnCard: "", warnActive: "", gongs: 0,
            warnHold: { restart() {}, stop() {} }, chimeGong() { S.gongs++ }, chimeSync() {} }
const names = ["lum", "contrast", "onColor", "warnSticky", "warnUpdate", "warnNext", "warnAck", "warnAgain"]
const f = new Function("S", "with (S) { " + names.map(grab).join("\n") + "\n" + names.map(n => `S.${n} = ${n}`).join(";") + " }")
f(S)
const set = a => { S.warnActive = a; S.warnUpdate() }

set("a_engine,");                    assert.equal(S.warnCard, "a_engine"); assert.equal(S.gongs, 1, "new amber gongs once")
set("r_oil,a_engine,");              assert.equal(S.warnCard, "r_oil", "red preempts amber"); assert.equal(S.gongs, 2)
set("r_oil,n_hb,a_engine,");         assert.equal(S.warnCard, "r_oil"); assert.equal(S.gongs, 3, "new handbrake message gongs once"); assert.deepEqual(S.warnQueue, ["n_hb"])
S.warnNext();                        assert.equal(S.warnCard, "n_hb", "sticky messages take turns"); assert.deepEqual(S.warnQueue, ["r_oil"])
assert.equal(S.warnAck(), false);    assert.equal(S.warnCard, "n_hb", "handbrake while moving cannot be dismissed")
S.warnNext();                        assert.equal(S.warnCard, "r_oil")
assert.equal(S.warnAck(), true);     assert.equal(S.warnCard, "n_hb", "OK hides red, next one shows"); assert(S.warnAcked.r_oil)
S.warnAgain("r_oil", true);          assert.equal(S.warnCard, "r_oil", "returning red outranks the locked one"); assert.deepEqual(S.warnQueue, ["n_hb"]); assert.equal(S.gongs, 4)
set("r_oil,a_engine,");              assert.equal(S.warnCard, "r_oil"); assert.deepEqual(S.warnQueue, [], "handbrake released: its message is gone")
S.warnAck();                         assert.equal(S.warnCard, ""); assert.equal(S.warnAck(), false, "no message: OK opens the menu")
set("");                             assert.deepEqual(S.warnAcked, {}, "acks are forgotten when the fault clears")
set("r_oil,");                       assert.equal(S.warnCard, "r_oil", "fault returns: announced again"); assert.equal(S.gongs, 5)
set("");
set("n_belt,");                      assert.equal(S.warnCard, "n_belt", "belt message still shows"); assert.equal(S.gongs, 5, "seat belt is silent")
assert(!/wBelt/.test(grab("chimeSync")), "seat belt never starts the repeating chime")

// onColor: >= 4.5:1 on every background, including the awkward mid-tones
const col = h => ({ r: parseInt(h.slice(1, 3), 16) / 255, g: parseInt(h.slice(3, 5), 16) / 255, b: parseInt(h.slice(5, 7), 16) / 255 })
let worst = 99
for (let r = 0; r <= 255; r += 15) for (let g = 0; g <= 255; g += 15) for (let b = 0; b <= 255; b += 15) {
    const c = { r: r / 255, g: g / 255, b: b / 255 }
    worst = Math.min(worst, S.contrast(c, col(S.onColor(c))))
}
assert(worst >= 4.5, "onColor contrast " + worst)
console.log("ok  (worst onColor contrast " + worst.toFixed(2) + ":1)")
