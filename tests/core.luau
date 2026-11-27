local E = require("../src/Hydra/Expression")
local L = require("../src/Hydra/Localization")
local B = require("../src/Hydra/MessageBus")
assert(E.evaluate("screenWidth()/2-10", {
    screenWidth = function()
        return 640
    end,
}) == 310)
assert(E.evaluate("2+3*4", {}) == 14)
assert(E.evaluate('"a".."b"', {}) == "ab")
assert(E.evaluate("unknown()", {}) == nil)
assert(L.hash("OPENING_SCREEN") == 1654767502)
local bus = B.new()
local count = 0
local listener = bus:listen("msg", function(v)
    count += v
end)
bus:SendQueued("msg", 4)
assert(count == 0)
bus:flush()
assert(count == 4)
listener.Disconnect()
bus:Send("msg", 10)
assert(count == 4)
print("Hydra pure-core checks passed")

assert(E.evaluate("not false and 2^3==8", {}) == true)
assert(E.evaluate("false and missing()", {}) == false)
assert(E.evaluate("true or missing()", {}) == true)
assert(E.evaluate("nil or 5", {}) == 5)
local T = require("../src/Hydra/TimerDispatch")
local t = T.new()
local fired = 0
t:add(1, function()
    fired += 1
end)
t:tick(0.5)
assert(fired == 0)
t:tick(0.5)
assert(fired == 1)
local S = require("../src/Hydra/StateMachine")
local s = S.new()
s:add("a", {
    enter = function()
        s:change("b")
    end,
})
s:add("b", {})
s:change("a")
assert(s.name == "b")
