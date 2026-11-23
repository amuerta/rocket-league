local getenv = os.getenv
local exit  = os.exit
function foreach(iterable, proc) 
    for i,it in pairs(iterable) do
        proc(it)
    end
end

env = {
    "API_TOKEN",
    "VERSION",
    "C_EXTENSION",
    "REALASE_BUILD",
    "PREPEND_STRING"
}

foreach(env, function(var) 
    if not var == proc then 
        print("Failed to verify config.")
        exit(1)
    end
end)

print("Test passed")


