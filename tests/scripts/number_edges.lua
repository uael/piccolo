-- A text that is no number is an error, not a panic and not a number.
for _, s in ipairs({ "", "-", "+", "0x", "-0x", "x" }) do
    assert(math.tointeger(s) == nil)
    assert(not pcall(function() return s + 1 end))
    assert(not pcall(function() return s << 1 end))
    assert(not pcall(math.floor, s))
end
assert(math.tointeger("0") == 0)
assert(math.tointeger("-7") == -7)
assert(math.tointeger("0x10") == 16)
assert("0" + 1 == 1)

-- Shifts of any distance.
do
    local one, max, min = 1, math.maxinteger, math.mininteger
    assert(one << 63 == min and one << 64 == 0 and one << max == 0 and one << min == 0)
    assert(min >> 63 == 1 and min >> 64 == 0 and min >> max == 0 and min >> min == 0)
    assert(one << -1 == 0 and 2 << -1 == 1 and one >> -1 == 2 and one >> -64 == 0)
    assert(-1 >> 1 == max and -1 << 0 == -1 and -1 >> 0 == -1)
end

-- A loop stops where its index would overflow.
do
    local n = 0
    for i = math.maxinteger - 2, math.maxinteger do
        n = n + 1
    end
    assert(n == 3)
    for i = math.mininteger + 2, math.mininteger, -1 do
        n = n + 1
    end
    assert(n == 6)
    for i = math.mininteger, math.mininteger + 2 do
        n = n + 1
    end
    assert(n == 9)
    for i = math.maxinteger, math.maxinteger - 2, -1 do
        n = n + 1
    end
    assert(n == 12)
    for i = 1, math.maxinteger, math.maxinteger do
        n = n + 1
    end
    assert(n == 13)
end

assert(math.abs(math.mininteger) == math.mininteger)
assert(ipairs({})({}, math.maxinteger) == nil)

-- The same results where a pointer has 32 bits.
assert(string.sub("abc", 2, math.maxinteger) == "bc")
assert(string.sub("abc", 1 << 32) == "")
assert(string.sub("abc", math.mininteger, -2) == "ab")
assert(select("#", select((1 << 32) + 1, 1, 2, 3)) == 0)
assert(not pcall(select, -(1 << 32) - 1, 1, 2, 3))
