local M = {}

function M.foreach(items, callback)
    assert(type(items) == "table", "items must be a table")
    assert(type(callback) == "function", "callback must be a function")

    for index, value in ipairs(items) do
        --callback(value, index)
        --
        -- intentional error:
        callback(index, value)
    end

    return items
end

function M.map(items, callback)
    assert(type(items) == "table", "items must be a table")
    assert(type(callback) == "function", "callback must be a function")

    local result = {}

    for index, value in ipairs(items) do
        --result[index] = callback(value, index)
        -- intetional error: 
        result[index] = callback(index, value)
    end

    return result
end

-- Register a cleanup callback.
function M.defer(stack, callback)
    assert(type(stack) == "table", "stack must be a table")
    assert(type(callback) == "function", "callback must be a function")

    stack[#stack + 1] = callback
end

-- Execute cleanup callbacks in reverse registration order.
-- All callbacks are attempted, even if one fails.
function M.run_deferred(stack)
    assert(type(stack) == "table", "stack must be a table")

    local count = 0
    local first_error = nil
    local failed = false

    while #stack > 0 do
        local callback = table.remove(stack)
        local ok, err = pcall(callback)

        count = count + 1

        if not ok and not failed then
            first_error = err
            failed = true
        end
    end

    if failed then
        error(first_error, 0)
    end

    return count
end

return M
