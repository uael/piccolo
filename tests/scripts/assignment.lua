-- All values of a statement are evaluated before its first assignment.

do
    local one, other = 1, 2
    one, other = other, one
    assert(one == 2 and other == 1)
end

do
    local x, y = 3, 4
    x, y = -y, x
    assert(x == -4 and y == 3)
    x, y = y, x + y
    assert(x == 3 and y == -1)
end

do
    local a, b, c = 1, 2, 3
    a, b, c = c, a, b
    assert(a == 3 and b == 1 and c == 2)
    a, b, c = b, c
    assert(a == 1 and b == 2 and c == nil)
    a, b = b, a, error == nil
    assert(a == 2 and b == 1)
end

-- With what a call or ... gives, and with too many values.
do
    local function two(...) return ... end
    local a, b, c = 1, 2, 3
    a, b, c = c, two(a, b)
    assert(a == 3 and b == 1 and c == 2)
    a, b, c = two(b, c, a)
    assert(a == 1 and b == 2 and c == 3)
    local function rotate(x, y, z, ...)
        x, y, z = ..., x, y
        return x, y, z
    end
    a, b, c = rotate(a, b, c, 9, 8)
    assert(a == 9 and b == 1 and c == 2)
    a, b = b, a, two(7, 7)
    assert(a == 1 and b == 9)
end

-- The table and the key of a target are evaluated first too.
do
    local i, a = 3, {}
    i, a[i] = i + 1, 20
    assert(i == 4 and a[3] == 20 and a[4] == nil)
    a[1], a[2] = 1, 2
    a[1], a[2] = a[2], a[1]
    assert(a[1] == 2 and a[2] == 1)
    local kept = a
    a, a.x = nil, 5
    assert(a == nil and kept.x == 5)
    local t = { next = { v = 1 } }
    local head = t
    t, t.next = t.next, nil
    assert(t.v == 1 and head.next == nil)
end

-- Upvalues and globals.
do
    local u, v = 1, 2
    local function swap() u, v = v, u end
    swap()
    assert(u == 2 and v == 1)
    g, h = 1, 2
    g, h = h, g
    assert(g == 2 and h == 1)
    u, g = g + 1, u + 2
    assert(u == 3 and g == 4)
end

-- A captured local keeps its value in the closures that hold it.
do
    local a, b = 1, 2
    local function get() return a, b end
    a, b = b, a
    local x, y = get()
    assert(x == 2 and y == 1)
end

-- A new local begins after its statement.
do
    local x = 1
    local x, y = 2, x
    assert(x == 2 and y == 1)
    local y, x, z = x, y
    assert(y == 2 and x == 1 and z == nil)
end
