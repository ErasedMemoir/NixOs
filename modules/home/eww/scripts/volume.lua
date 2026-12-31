-- Volume of the default output and microphone, a JSON line per change.
-- Not with wpctl: if a client quits while PipeWire lists the profiles of the
-- card, at login, the list stays empty and the card off.
Core.require_api("default-nodes", "mixer", function(default_nodes, mixer)
  mixer.scale = "cubic"

  local function get(class)
    local id = default_nodes:call("get-default-node", class)
    -- nil until there is a default device
    local node = mixer:call("get-volume", id)
    if not node then
      return 0, false
    end
    return math.floor(node.volume * 100 + 0.5), node.mute
  end

  local last
  local function show()
    local volume, muted = get("Audio/Sink")
    local mic, mic_muted = get("Audio/Source")
    local line = string.format(
      '{"volume": %d, "muted": %s, "mic": %d, "mic_muted": %s}',
      volume, muted, mic, mic_muted)
    if line ~= last then
      print(line)
      last = line
    end
  end

  default_nodes:connect("changed", show)
  mixer:connect("changed", show)
  show()
end)
