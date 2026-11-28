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

local Pose = require("../src/Hydra/CompositionPose")
local comp = {
    layers = {
        { name = "child", order = 4, parentIndex = 9, keys = { position = { { 0, 0, 3, 4 } } } },
        {
            name = "parent",
            order = 9,
            keys = {
                position = { { 0, 0, 10, 20 } },
                opacity = {
                    { 0, 0, 50 },
                },
            },
        },
    },
}
local poses = Pose.resolve(comp, 0, { 2, 0, 0, 2, 5, 6 }, 80)
assert(poses[1].valid and poses[1].matrix[5] == 31 and poses[1].matrix[6] == 54)
assert(poses[1].opacity == 40)
comp = {
    layers = {
        { name = "a", order = 1, parentIndex = 2, keys = {} },
        { name = "b", order = 2, parentIndex = 1, keys = {} },
    },
}
poses = Pose.resolve(comp, 0)
assert(not poses[1].valid and not poses[2].valid)
print("Animation hierarchy tests passed")

local Picking = require("../src/Hydra/Picking")
assert(Picking.contains({ 0, 2, -2, 0, 100, 100 }, 94, 104, 0, 0, 10, 10))
assert(not Picking.contains({ 0, 2, -2, 0, 100, 100 }, 101, 104, 0, 0, 10, 10))
assert(Picking.contains({ -1, 0, 0, 1, 10, 0 }, 5, 5, 0, 0, 10, 10))
assert(not Picking.contains({ 0, 0, 0, 0, 0, 0 }, 0, 0, 0, 0, 10, 10))
assert(Picking.intersect({ 0, 0, 10, 10 }, { 5, 6, 12, 12 })[3] == 10)
assert(Picking.intersect({ 0, 0, 10, 10 }, { 10, 0, 15, 15 }) == nil)
print("Affine sprite picking tests passed")

local Resources = require("../src/Hydra/Resources")
local res = Resources.new({
    atlases = {
        ["xml_resources/sample.xml"] = { image = "art.pvr", cells = { tile = { w = 2, h = 3 } } },
    },
    images = { ["art.pvr"] = { w = 8, h = 8 } },
    menus = { ["menus/test.xml"] = { tag = "menu" } },
}, { ["art.png"] = 123 })
assert(res:cell("sample", "tile").w == 2)
assert(res:raw("art").h == 8)
assert(res:image("art.pvr") == "rbxassetid://123")
assert(res:menu("test").tag == "menu")
print("Resource name resolution tests passed")

local alpha = { width = 10, height = 2, rows = { "8103", "0000" } }
assert(Picking.alphaAt(alpha, 0, 0))
assert(Picking.alphaAt(alpha, 7, 0))
assert(Picking.alphaAt(alpha, 9, 0))
assert(not Picking.alphaAt(alpha, 1, 0))
assert(not Picking.alphaAt(alpha, 0, 1))
assert(not Picking.alphaAt(alpha, 10, 0))
assert(Picking.alphaAt(nil, 100, 100))
print("Pixel alpha mask tests passed")

local EffectClock = require("../src/Hydra/EffectClock")
local state = {}
assert(not EffectClock.sound(state, 0, 1, 2, false))
assert(EffectClock.sound(state, 1, 1, 2, false))
assert(not EffectClock.sound(state, 1.5, 1, 2, false))
assert(not EffectClock.sound(state, 2, 1, 2, false))
assert(not EffectClock.sound(state, 1, 1, 2, true))
assert(not EffectClock.sound(state, 1.5, 1, 2, false))
assert(EffectClock.sound(state, 1, 1, 2, false))
assert(EffectClock.particle(4, 1, -1, true))
assert(not EffectClock.particle(2, 1, 2, true))
local clipped = res:clipCell({ x = 20, y = 30, w = 10, h = 10, ox = 2, oy = 3 }, 5, 5, 4, 6)
assert(
    clipped.x == 23 and clipped.y == 32 and clipped.w == 4 and clipped.h == 6 and clipped.ox == 5
)
assert(res:clipCell({ x = 0, y = 0, w = 4, h = 4 }, 5, 0, 1, 1) == nil)
assert(#Pose.draws({ name = "empty", layers = {} }, nil, 0) == 0)
print("Native effect interval and sprite clipping tests passed")

local Variable = require("../src/Hydra/Variable")
local v = Variable.new(nil)
assert(not v:IsSet())
v:SetInt(-2.9)
assert(v:IsSet() and v:GetInt() == -2)
v:Set(nil)
assert(not v:IsSet())
print("Variable presence and integer conversion tests passed")

local layer = {
    name = "transform",
    order = 0,
    keys = {
        position = { { 1, 0, 2, 4 }, { 2, 0, 6, 8 } },
        scale = { { 0, 1, 50, 100 } },
        rotation = { { 0, 1, 30 } },
        opacity = { { 0, 1, 60 } },
    },
}
local pose = Pose.evaluate(layer, 1.5)
assert(
    pose.x == 4 and pose.y == 6 and pose.scaleX == 50 and pose.rotation == 30 and pose.opacity == 60
)
assert(Pose.evaluate(layer, 0).x == 2)
assert(Pose.evaluate(layer, 0 / 0).x == 0)
assert(Pose.loopTime(5.5, 2, 0.25) == 1.75)
assert(res:raw("art.pvr", { x = 7, y = 0, w = 2, h = 1 }) == nil)
assert(res:raw("art.pvr", { x = -1, y = 0, w = 1, h = 1 }) == nil)
local draws = Pose.draws({
    name = "effects",
    layers = {
        { name = "marker", order = 1, type = 1, path = "gfx/fx/particle_fire.png", keys = {} },
        { name = "nested", order = 0, type = 2, keys = {} },
    },
}, nil, 0)
assert(#draws == 0)
print("Native transform properties, loop clock and raw crop checks passed")

local indexed = { first = { name = "first", index = 2 }, last = { name = "last", index = 0 } }
assert(Pose.findComposition(indexed, 0) == indexed.last)
assert(Pose.findComposition(indexed, 2) == indexed.first)
assert(Pose.findComposition(indexed, "first") == indexed.first)
assert(Pose.findComposition(indexed, 1) == nil)
assert(Pose.findComposition(indexed, -1) == nil)
local seek = EffectClock.seek(1.5, 1, 2)
assert(not EffectClock.sound(seek, 1.6, 1, 2, false))
seek = EffectClock.seek(0.5, 1, 2)
assert(EffectClock.sound(seek, 1, 1, 2, false))
assert(not EffectClock.sound(seek, 1.1, 1, 2, false))
print("Serialized animation IDs and sound seek semantics passed")

-- A callback failure or a transition cycle must not permanently lock dispatch.
local recovery = S.new()
recovery:add("broken", {
    enter = function()
        error("intentional test failure")
    end,
})
recovery:add("healthy", {})
assert(not pcall(function()
    recovery:change("broken")
end))
assert(not recovery.changing and recovery.pending == nil)
recovery:change("healthy")
assert(recovery.name == "healthy")
recovery:add("cycle", {
    enter = function()
        recovery:change("cycle")
    end,
})
assert(not pcall(function()
    recovery:change("cycle")
end))
recovery:change("healthy")
assert(recovery.name == "healthy")
assert(res:raw("art.pvr", { x = 0, y = 0, w = 0.1, h = 1 }) == nil)
print("Transition recovery and subpixel crop checks passed")

local ParticleRNG = require("../src/Hydra/ParticleRNG")
local nativeRng = ParticleRNG.new(5489)
for _, expected in
    { 3632069920, 2409321902, 495570916, 3831249409, 304629479, 468433745, 90695438, 3398058373 }
do
    assert(nativeRng:next() == expected)
end
print("ARM particle RNG sequence passed")

local Swipe = require("../src/Hydra/Swipe")
local swipe = Swipe.new({ direction = 0, momentum = 1 })
swipe:setScrollSize(100)
assert(swipe:start("finger", 100))
swipe:drag("finger", 80)
assert(swipe.offset == -20 and swipe.moved)
swipe:tick(0.1)
assert(swipe:finish("finger", false))
swipe:tick(0.1)
assert(swipe.offset == -40)
swipe:setScrollOffset(-200)
assert(swipe.offset == -100 and swipe.velocity == 0)
swipe.properties.scrollTarget = 0
swipe:tick(0.1)
assert(swipe.offset == 0 and swipe.properties.scrollTarget == nil)
print("Native swipe drag, bounds, momentum and target passed")

local animatedAtlas = Resources.new({
    atlases = {
        ["xml_resources/anim.xml"] = {
            cells = { flame_10 = {}, flame_2 = {}, flame_1 = {}, flame_bad = {}, flame = {} },
        },
    },
})
local frames = animatedAtlas:animationFrames("anim", "flame")
assert(
    #frames == 3 and frames[1] == "flame_1" and frames[2] == "flame_2" and frames[3] == "flame_10"
)
assert(animatedAtlas:animationFrames("anim", "flame") == frames)
print("Native sprite animation frame sorting passed")

local Mixer = require("../src/Hydra/PCMMixer")
local mixer = Mixer.new(1000)
local sample = { channels = 1, sampleRate = 1000, samples = { 0, 1, -1 } }
local voice = mixer:play(sample, false, 1, 1)
mixer:setPitch(voice, 0.5)
local ended = 0
mixer:onVoiceFinished(voice, function(id)
    assert(id == voice)
    ended += 1
end)
local pcm = mixer:mix(3)
assert(pcm[1] == 0 and pcm[2] == 0 and pcm[3] == 0 and pcm[4] == 0.5 and pcm[6] == 1)
mixer:pauseAll(true)
assert(mixer:mix(2)[2] == 0 and mixer:playing(voice))
mixer:pauseAll(false)
mixer:mix(3)
assert(ended == 1 and not mixer:playing(voice))
local loop = mixer:play(sample, true, 1, -1)
mixer:setMasterVolume(0.5)
local output = mixer:mix(5)
assert(output[3] == 0.5 and output[4] == 0 and output[9] == 0.5 and mixer:playing(loop))
print("Native reference PCM mixing passed")

local wav = require("../src/Hydra/WAV")
local b = buffer.create(48)
buffer.writestring(b, 0, "RIFF")
buffer.writeu32(b, 4, 40)
buffer.writestring(b, 8, "WAVEfmt ")
buffer.writeu32(b, 16, 16)
buffer.writeu16(b, 20, 1)
buffer.writeu16(b, 22, 1)
buffer.writeu32(b, 24, 8000)
buffer.writeu32(b, 28, 16000)
buffer.writeu16(b, 32, 2)
buffer.writeu16(b, 34, 16)
buffer.writestring(b, 36, "data")
buffer.writeu32(b, 40, 4)
buffer.writei16(b, 44, -32768)
buffer.writei16(b, 46, 16384)
local decoded = wav.parse(b)
assert(decoded.channels == 1 and decoded.sampleRate == 8000 and #decoded.samples == 2)
assert(decoded.samples[1] == -1 and decoded.samples[2] == 0.5)
buffer.writeu32(b, 40, 8)
assert(not pcall(wav.parse, b))
assert(E.evaluate("0xFF + 1", {}) == 256)
print("RIFF PCM decoding and hexadecimal literals passed")

local mixedAtlas = Resources.new(
    {
        atlases = {
            ["xml_resources/test.xml"] = {
                cells = { fire_02 = {}, fire1 = {}, fire_10 = {}, fire003 = {} },
            },
        },
    },
    { ["audio/sfx/click.wav"] = 123, ["gfx/test.png"] = 456 }
)
local ordered = mixedAtlas:animationFrames("test", "fire")
assert(table.concat(ordered, ",") == "fire1,fire_02,fire003,fire_10")
assert(#mixedAtlas:animationFrames(nil, "fire") == 0)
assert(mixedAtlas:image("audio/sfx/click") == "rbxassetid://123")
assert(mixedAtlas:image("gfx/test") == "rbxassetid://456")
print("Native frame number and extensionless resource alias tests passed")
