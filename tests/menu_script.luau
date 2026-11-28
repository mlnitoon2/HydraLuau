local MenuScript = require("./_MenuScriptCLI")
local env = {
    sum = 0,
    call = function(a, b)
        return a + b
    end,
}
local unsupported = MenuScript.run(
    [=[
    -- comment
    for i = 0, 4, 1 do
        if i == 2 then
            sum = sum + call(
                i,
                10
            )
        elseif i > 2 then
            sum = sum + i
        end
    end
    --[[ comment
    sum = 999
    ]]
    sum = sum + 1; sum = sum + 1
]=],
    env
)
assert(#unsupported == 0, table.concat(unsupported, ", "))
assert(env.sum == 21)
local skipped = MenuScript.run("while true do\nlocal unused = 999\nend", env)
assert(#skipped == 1 and env.sum == 21)
local bounded = MenuScript.run("for i = 1, 10000 do\nsum = 0\nend", env)
assert(#bounded > 0 and env.sum == 21)
print("Menu scripting tests passed")

local splitCondition = { value = 0 }
assert(#MenuScript.run("if true\nthen\nvalue = 7\nend", splitCondition) == 0)
assert(splitCondition.value == 7)

local first = { value = 0 }
local second = { value = 10 }
assert(#MenuScript.run("value = value + 1", first) == 0 and first.value == 1)
assert(#MenuScript.run("value = value + 1", second) == 0 and second.value == 11)

local multipleEnvs = { value = 6 }
assert(#MenuScript.run("value = value + 1", multipleEnvs) == 0 and multipleEnvs.value == 7)

local globals = {}
assert(#MenuScript.run("local temporary\n temporary = 9\n saved = temporary", {}, globals) == 0)
assert(globals.saved == 9 and globals.temporary == nil)
local env = { result = 0 }
assert(#MenuScript.run("result = saved + 1", env, globals) == 0 and env.result == 10)
print("Persistent menu global and local scope tests passed")

local loop = { sum = 0, outer = 10 }
assert(#MenuScript.run(
    [=[
local i=0
while i<5 do
    local outer=i
    sum=sum+outer
    i=i+1
end
sum=sum+outer
]=],
    loop
) == 0)
assert(loop.sum == 20)
local scope = { result = 0 }
assert(
    #MenuScript.run("local x=3\nif true then\nlocal x=7\nresult=x\nend\nresult=result+x", scope)
        == 0
)
assert(scope.result == 10)
print("While and block-local scope tests passed")

local blocks = { result = 0 }
assert(#MenuScript.run(
    [=[
local x = 5
do
    local x = 9
    result = x
end
repeat
    local previous = x
    x = x - 1
until previous == 2
result = result + x
]=],
    blocks
) == 0)
assert(blocks.result == 10)
assert(#MenuScript.run("repeat\nlocal x = 1\nuntil false", {}) == 1)
print("Native block and repeat-until scope tests passed")

local values = {
    sum = 0,
    capture = function(v)
        assert(v == "native")
    end,
}
local unsupported = MenuScript.run(
    [=[
local items = { 2, 3, 5; named = 7 }
for i, value in ipairs(items) do
    sum = sum + value
end
for key, value in pairs({ a = 4, b = 6 }) do
    sum = sum + value
end
capture "native"
]=],
    values
)
assert(#unsupported == 0, table.concat(unsupported, ", "))
assert(values.sum == 20)
print("Table constructors, generic iteration and string-call syntax passed")
