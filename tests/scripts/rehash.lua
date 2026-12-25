-- A table whose map part has dead keys grows.
do
    for i = 1, 200 do
        local t = {}
        t.a = 1
        t.b = 2
        t.c = 3
        t.b = nil
        t.d = 4
        t.e = 5
        t.f = 6
        t.g = 7
        t.h = 8
        assert(t.a == 1 and t.b == nil and t.c == 3 and t.d == 4)
        assert(t.e == 5 and t.f == 6 and t.g == 7 and t.h == 8)
    end
end

-- The array part grows and takes keys from the map part, then the new key goes to the map part. The
-- slots that stay free depend on the hash seed of the table, so this needs many tables.
do
    for i = 1, 2000 do
        local t = {}
        t[21] = 1
        t.a16 = 1
        t.a7 = 1
        t.a19 = 1
        t[20] = 1
        t[4] = 1
        t.a1 = 1
        t[5] = 1
        t[1] = 1
        t[19] = 1
        t[16] = 1
        t[7] = 1
        t[9] = 1
        t[14] = 1
        t[10] = 1
        assert(t[21] == 1 and t.a16 == 1 and t.a7 == 1 and t.a19 == 1 and t.a1 == 1)
        assert(t[1] == 1 and t[10] == 1 and t[14] == 1 and t[2] == nil)
    end
end

-- Keys around the largest array index of a 32-bit and of a 64-bit target.
do
    for _, k in ipairs({ 2147483648, 3000000000, 4294967295, 4294967296, math.maxinteger }) do
        local t = {}
        t[k] = 1
        t[k - 1] = 2
        t[1] = 3
        assert(t[k] == 1 and t[k - 1] == 2 and t[1] == 3)
    end
end
