local themes = {}
for _, n in ipairs(THEME_NAMES) do table.insert(themes, require("Q." .. n)) end
local QuestionBank = require("Shared.QuestionBank")
local bank = QuestionBank.new(themes)
local Match = require("Server.Match")
local PlayerData = require("Server.PlayerData")
-- fake players
local function fakePlayer(id, name)
  local p = { UserId = id, DisplayName = name, LocaleId = "pt-br" }
  p.FindFirstChild = function() return { Wins = {}, Streak = {}, Coins = {} } end
  return p
end
local events = {}
for _, modeId in ipairs({ "duel", "duo", "table5", "battle", "practice", "ranked1", "ranked4" }) do
  local A, B = fakePlayer(1, "Ana"), fakePlayer(2, "Beto")
  PlayerData.load(A); PlayerData.load(B)
  local mode = require("Shared.Config").MODES[modeId]
  local n = mode.teams * mode.teamSize
  local parts = { { player = A, name = "Ana", isBot = false }, { player = B, name = "Beto", isBot = false } }
  for i = 3, n do table.insert(parts, { name = "Bot" .. i, isBot = true }) end
  if modeId == "practice" then table.remove(parts, 2) end
  for i, p in ipairs(parts) do p.team = ((i - 1) % mode.teams) + 1 end
  local m
  local counts = {}
  m = Match.new({ bank = bank, languageOf = function() return "pt" end, recentQuestions = { list = {}, set = {} },
    send = function(pl, ev, payload)
      counts[ev] = (counts[ev] or 0) + 1
      if ev == "question" and pl == A and payload.canAnswer then
        task.delay(1, function() m:submit(A, "cachorro") end)
      end
      if ev == "question" and pl == B and payload.canAnswer then
        task.delay(2, function() m:submit(B, "gato") end)
      end
      if ev == "finished" and pl == A then
        print(modeId, "rounds=" .. m.round, "winnerTeam=" .. tostring(payload.winnerTeam), "coinsA=" .. payload.coins)
      end
    end }, modeId, parts, { "general" })
  m:run()
  local s = {}
  for k, v in pairs(counts) do table.insert(s, k .. "=" .. v) end
  table.sort(s)
  print("  events:", table.concat(s, " "))
end
print("A data:", PlayerData.get({ UserId = 1 }).wins, PlayerData.get({ UserId = 1 }).coins, #PlayerData.get({ UserId = 1 }).seen)
