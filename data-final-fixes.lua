
data.raw["item"]["aai-signal-receiver"].hidden = true
data.raw["recipe"]["aai-signal-receiver"].hidden = true
data.raw["item"]["aai-signal-sender"].hidden = true
data.raw["recipe"]["aai-signal-sender"].hidden = true
data.raw["roboport"]["aai-signal-receiver"].hidden = true
data.raw["roboport"]["aai-signal-sender"].hidden = true
data.raw["technology"]["aai-signal-transmission"] = nil
data.raw["space-platform-hub"]["space-platform-hub"].is_military_target = true

if data.raw["space-connection"]["fulgora-approach-1-solar-system-edge"] then data.raw["space-connection"]["fulgora-approach-1-solar-system-edge"] = nil end
if data.raw["space-connection"]["fulgora-approach-2-solar-system-edge"] then data.raw["space-connection"]["fulgora-approach-2-solar-system-edge"] = nil end
if data.raw["space-connection"]["solar-system-edge-fulgora-approach-1"] then data.raw["space-connection"]["solar-system-edge-fulgora-approach-1"] = nil end
if data.raw["space-connection"]["solar-system-edge-fulgora-approach-2"] then data.raw["space-connection"]["solar-system-edge-fulgora-approach-2"] = nil end