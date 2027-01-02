function init()
  radioSongs = {}

  for _, song in pairs(root.collectables("sb_music")) do
    local path, duration = readSongData(song.icon)
    radioSongs[song.name] = {path = path, duration = duration} -- Duration is currently set to 2 for testing
  end

  message.setHandler("sb_radio:update", function(_, _, args)
    if not next(args.songList) then
      radioPlaylist = nil
      world.sendEntityMessage(player.id(), "stopAltMusic", 0.5)
    else
      local songData = {}
      for _, song in pairs(args.songList) do table.insert(songData, radioSongs[song]) end

      radioPlaylist = {
        shuffle = args.shuffle,
        songEpoch = os.clock(),
        songData = songData,
        currentSong = 0,
      }
    end
  end)
end

function update()
  if radioPlaylist then
    local d = radioPlaylist -- Just to make things legible
    if (d.currentSong == 0) or (os.clock() - d.songEpoch) > d.songData[d.currentSong].duration then
      d.songEpoch = os.clock()
      d.currentSong = (d.currentSong % #d.songData) + 1
      if d.shuffle and d.currentSong == 1 then shuffleList(d.songData) end

      world.sendEntityMessage(player.id(), "stopAltMusic")
      world.sendEntityMessage(player.id(), "playAltMusic", {d.songData[d.currentSong].path}, 1)
    end
    world.debugText(tostring(os.clock() - d.songEpoch) .. "|" .. tostring(d.songData[d.currentSong].duration), mcontroller.position(), "red")
  end
end

function uninit()
    if radioPlaylist then
        world.sendEntityMessage(player.id(), "stopAltMusic", 0.5)
    end
end

-- Returns the data packed into the song collectable's `icon` value
function readSongData(rawData)
    local split = rawData:find("|") or -1
    local path = rawData:sub(1, split - 1)
    local duration = tonumber(rawData:sub(split + 1, -1))
    return (path:sub(1, 1) == "/" and path or ("/music/%s.ogg"):format(path)), duration
end

-- Shuffles the table in-place
-- TODO: needs to make sure the first entry in this table isn't the same as the pre-shuffle last entry
function shuffleList(t)
	for i = #t, 2, -1 do
		local j = math.random(i)
		t[i], t[j] = t[j], t[i]
	end
end