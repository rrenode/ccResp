local speakers = { peripheral.find("speaker") }

if #speakers == 0 then
    error("No speakers attached. You need to connect a speaker to this computer. If this is an Advanced Noisy Pocket Computer, then this is a bug, and you should try restarting your Minecraft game.", 0)
end

local speaker = speakers[1]

local decoder = require("cc.audio.dfpwm").make_decoder()

local api = "https://ipod-2to6magyna-uc.a.run.app/"

write("YouTube URL: ")
local url = read()

local id = url:match("[?&]v=([%w_-]+)")
    or url:match("youtu%.be/([%w_-]+)")
    or url:match("shorts/([%w_-]+)")
    or url:match("^([%w_-]+)$")

assert(id and #id == 11, "Invalid YouTube URL")

print("Fetching audio...")

local response = assert(http.get(
    api .. "?v=2&id=" .. textutils.urlEncode(id),
    nil,
    true
))

print("Playing...")

while true do
    local chunk = response.read(16 * 1024)

    if not chunk then break end

    local buffer = decoder(chunk)

    while not speaker.playAudio(buffer) do
        os.pullEvent("speaker_audio_empty")
    end
end

response.close()
print("Finished.")
