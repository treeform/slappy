import ogg
import wav

proc decodeVorbis*(data: string): WavFile =
  ## Decodes a whole Ogg Vorbis file held in memory to 16-bit PCM.
  ## Raises ValueError when the data is damaged or has no audio.
  try:
    let decoder = newOgg(data)
    defer: decoder.close()
    let info = decoder.audioInfo
    if info.channels == 0:
      raise newException(ValueError, "The Ogg file has no Vorbis audio")
    result.channels = info.channels
    result.freq = info.sampleRate
    result.bits = 16
    var frame: MediaFrame
    while decoder.readFrame(frame):
      if frame.kind != Audio: continue
      let samples = frame.audio.pcm16
      if samples.len == 0: continue
      let at = result.data.len
      result.data.setLen(at + samples.len * sizeof(int16))
      copyMem(addr result.data[at], unsafeAddr samples[0],
        samples.len * sizeof(int16))
  except OggError as error:
    raise newException(ValueError, "Decoding Vorbis failed: " & error.msg)
  if result.data.len == 0:
    raise newException(ValueError, "The Ogg file has no audio samples")
  result.size = result.data.len

proc loadVorbis*(filePath: string): WavFile =
  ## Reads and decodes a whole ogg file.
  decodeVorbis(readFile(filePath))
