require("luacov")
local utils = require("src.some_code_for_logic")

function make_array(...)
    return { ... }
end

function make_defer_stack()
    return {}
end

describe("utils.foreach", function()
    it("calls callback for every element", function()
        local result = {}

        utils.foreach({ 1, 2, 3 }, function(value)
            result[#result + 1] = value * 2
        end)

        assert.are.same({ 2, 4, 6 }, result)
    end)

    it("passes the element index", function()
        local indices = {}

        utils.foreach({ "a", "b" }, function(_, index)
            indices[#indices + 1] = index
        end)

        assert.are.same({ 1, 2 }, indices)
    end)

    it("returns the original table", function()
        local items = { 1, 2 }

        assert.are.equal(items, utils.foreach(items, function() end))
    end)

    it("does nothing for an empty table", function()
        local called = false

        utils.foreach({}, function()
            called = true
        end)

        assert.is_false(called)
    end)

    it("rejects non-table input", function()
        assert.has_error(function()
            utils.foreach("hello", function() end)
        end, "items must be a table")
    end)

    it("rejects non-function callback", function()
        assert.has_error(function()
            utils.foreach({}, "invalid")
        end, "callback must be a function")
    end)
end)

describe("utils.map", function()
    it("transforms every element", function()
        local result = utils.map({ 1, 2, 3 }, function(x)
            return x * 2
        end)

        assert.are.same({ 2, 4, 6 }, result)
    end)

    it("passes the element index", function()
        local result = utils.map({ 10, 20 }, function(value, index)
            return value + index
        end)

        assert.are.same({ 11, 22 }, result)
    end)

    it("does not modify the original table", function()
        local items = { 1, 2, 3 }

        utils.map(items, function(x)
            return x * 10
        end)

        assert.are.same({ 1, 2, 3 }, items)
    end)

    it("returns an empty table for empty input", function()
        assert.are.same({}, utils.map({}, function(x) return x end))
    end)

    it("preserves element order", function()
        local result = utils.map({ 3, 1, 2 }, function(x)
            return x
        end)

        assert.are.same({ 3, 1, 2 }, result)
    end)

    it("rejects non-table input", function()
        assert.has_error(function()
            utils.map(nil, function() end)
        end, "items must be a table")
    end)

    it("rejects non-function callback", function()
        assert.has_error(function()
            utils.map({}, false)
        end, "callback must be a function")
    end)
end)

describe("utils.defer", function()
    it("executes callbacks in LIFO order", function()
        local stack = make_defer_stack()
        local result = {}

        utils.defer(stack, function() result[#result + 1] = 1 end)
        utils.defer(stack, function() result[#result + 1] = 2 end)
        utils.defer(stack, function() result[#result + 1] = 3 end)

        utils.run_deferred(stack)

        assert.are.same({ 3, 2, 1 }, result)
    end)

    it("executes every registered callback", function()
        local stack = make_defer_stack()
        local count = 0

        for _ = 1, 5 do
            utils.defer(stack, function()
                count = count + 1
            end)
        end

        assert.are.equal(5, utils.run_deferred(stack))
        assert.are.equal(5, count)
    end)

    it("does nothing for an empty stack", function()
        assert.are.equal(0, utils.run_deferred({}))
    end)

    it("empties the stack after execution", function()
        local stack = { function() end }

        utils.run_deferred(stack)

        assert.are.equal(0, #stack)
    end)

    it("rejects a non-table stack", function()
        assert.has_error(function()
            utils.defer(nil, function() end)
        end, "stack must be a table")
    end)

    it("rejects a non-function callback", function()
        assert.has_error(function()
            utils.defer({}, "invalid")
        end, "callback must be a function")
    end)

    it("continues executing callbacks after an error", function()
        local stack = {}
        local called = false

        utils.defer(stack, function()
            called = true
        end)

        utils.defer(stack, function()
            error("cleanup failed")
        end)

        assert.has_error(function()
            utils.run_deferred(stack)
        end, "cleanup failed")

        assert.is_true(called)
    end)

    it("calls a registered callback exactly once", function()
        local stack = {}
        local callback = spy.new(function() end)

        utils.defer(stack, callback)
        utils.run_deferred(stack)

        assert.spy(callback).was_called(1)
    end)

    it("does not call an unregistered callback", function()
        local callback = spy.new(function() end)

        utils.run_deferred({})

        assert.spy(callback).was_not_called()
    end)
end)
