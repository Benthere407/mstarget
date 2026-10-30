--[[
mstarget: lets Multisend's [t] work with Shorthand loaded. An Ashita v4 addon; it also runs on CatsEyeXI's VanaCore
client, which loads Ashita addons.

Multisend turns [t] into the sender's target's server id, so the other characters get a line like
  /ma "Stone II" 16988193
CatsEye's Shorthand refuses actions by mob id, so this addon catches those lines, targets that entity, and runs the
line again with <t>.

The main character MUST be targeting the mob for the alts to act on it. Mobs CAN NOT be targeted by typing a mob id.

Only lines another addon or plugin ran (Multisend's) are rewritten, never one typed into the chat box. And on the
sending character, a typed or macro Multisend line ending in a mob id is not sent at all: the id has to come from [t],
a character that targeted the mob by hand. Load it on the main too for that check.

Not for claiming NMs: CatsEye's rules forbid that.

Load it on every character, the main included:
  /addon load mstarget
  /mstarget            on/off toggle (/mstarget on, /mstarget off)
  /mstarget debug      prints each line it rewrites
--]]

addon.name    = 'mstarget'
addon.author  = 'Benthere'
addon.version = '1.3'
addon.desc    = 'Turns Multisend [t] server-id targets into <t> so they work with Shorthand loaded.'
addon.link    = ''

-- The game's entity table: indexes run 0 to 2303. A larger number in a target is a server id.
local ENTITY_COUNT = 0x900

local enabled = true
local debug = false

-- The commands that take a target as their last word.
local ACTIONS = {
    ['/ma'] = true, ['/magic'] = true,
    ['/ja'] = true, ['/jobability'] = true, ['/pet'] = true,
    ['/ws'] = true, ['/weaponskill'] = true,
    ['/i'] = true, ['/item'] = true,
    ['/ra'] = true, ['/range'] = true, ['/shoot'] = true, ['/throw'] = true,
    ['/a'] = true, ['/attack'] = true,
    ['/ta'] = true, ['/target'] = true,
}

-- Multisend's commands, which forward the rest of the line to the other characters.
local MULTISEND = {
    ['/ms'] = true, ['/multisend'] = true,
    ['/mss'] = true, ['/mso'] = true, ['/msp'] = true, ['/msa'] = true, ['/mst'] = true, ['/msg'] = true,
}

-- The id we last rewrote and when. If <t> comes back to us as that same id (Shorthand turning it into an id again),
-- we let it through rather than going round in circles.
local last_id, last_time = nil, 0

-- The entity index with that server id, nil when the client doesn't know one.
local function find_index(id)
    local entity = AshitaCore:GetMemoryManager():GetEntity()
    for index = 1, ENTITY_COUNT - 1 do
        if entity:GetServerId(index) == id then
            return index
        end
    end
    return nil
end

ashita.events.register('command', 'mstarget_command', function (e)
    local line = e.command

    local word = line:match('^%s*(/%S+)')
    if word == nil then
        return
    end
    word = word:lower()

    if word == '/mstarget' then
        local arg = (line:match('^%s*/%S+%s+(%S+)') or ''):lower()
        if arg == 'debug' then
            debug = not debug
            print('mstarget: debug ' .. (debug and 'on' or 'off'))
        else
            if arg == 'on' then enabled = true elseif arg == 'off' then enabled = false else enabled = not enabled end
            print('mstarget: ' .. (enabled and 'on' or 'off'))
        end
        e.blocked = true
        return
    end

    -- A typed or macro Multisend line carrying a mob id would reach the other characters looking just like [t]'s:
    -- keep it from going out, so the id can only come from [t], the sender's real target. Always on, even when off.
    if MULTISEND[word] and not e.injected then
        local sent = line:gsub('%s*<wait%s*%d*>%s*$', '')
        local number = sent:match('%s(%d+)%s*$')
        if number ~= nil and tonumber(number) >= ENTITY_COUNT then
            print('mstarget: not sent. Use [t] to send your target, not a mob id.')
            e.blocked = true
        end
        return
    end

    -- Typed lines are the player's own: a typed mob id stays as the game and Shorthand treat it.
    if not enabled or not e.injected or not ACTIONS[word] then
        return
    end

    -- A trailing <waitN> can ride along from a macro line; drop it, the macro already waited.
    local body = line:gsub('%s*<wait%s*%d*>%s*$', '')
    local head, number = body:match('^(.-)%s+(%d+)%s*$')
    if number == nil then
        return
    end

    -- Small numbers are entity indexes, which Shorthand resolves itself; server ids are larger.
    local id = tonumber(number)
    if id == nil or id < ENTITY_COUNT then
        return
    end

    local now = os.clock()
    if id == last_id and now - last_time < 2 then
        return
    end

    e.blocked = true

    local index = find_index(id)
    if index == nil then
        print(('mstarget: %d is not in range here.'):format(id))
        return
    end

    AshitaCore:GetMemoryManager():GetTarget():SetTarget(index, false)

    last_id, last_time = id, now
    local rewritten = head .. ' <t>'
    if debug then
        print('mstarget: ' .. line .. '  ->  ' .. rewritten)
    end
    AshitaCore:GetChatManager():QueueCommand(1, rewritten)
end)
