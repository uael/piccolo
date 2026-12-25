-- A tail call with fewer arguments than parameters, from a frame that is smaller than these.
do
    local function f(a, b, c, d, e, g, h, i, j, k)
        assert(a == nil and b == nil and k == nil)
        return "done"
    end
    local function call()
        return f()
    end
    assert(call() == "done")
end
