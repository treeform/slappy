## Decoding needs no audio device.
import
  std/math,
  slappy/[vorbis, wav]

proc sample(wav: WavFile, index: int): float =
  cast[ptr int16](unsafeAddr wav.data[index * 2])[].float

block:
  echo "ogg decodes to the recording it was made from"
  let
    source = loadWav("tests/data/xylophone-sweep.wav")
    decoded = loadVorbis("tests/data/xylophone-sweep.ogg")
  doAssert decoded.freq == source.freq
  doAssert decoded.channels == source.channels
  doAssert decoded.bits == 16
  doAssert decoded.size == decoded.data.len
  doAssert decoded.size == source.size
  var dot, a, b: float
  for i in 0 ..< decoded.data.len div 2:
    let (x, y) = (source.sample(i), decoded.sample(i))
    dot += x * y
    a += x * x
    b += y * y
  let match = dot / sqrt(a * b)
  echo "correlation ", match
  doAssert match > 0.95

block:
  echo "files and memory give the same samples"
  for name in ["robo", "ascension_short_by_ross_bugden"]:
    let path = "tests/data/" & name & ".ogg"
    let wav = loadVorbis(path)
    doAssert wav.data.len > 0
    doAssert wav.data == decodeVorbis(readFile(path)).data

block:
  echo "damaged files raise ValueError"
  let good = readFile("tests/data/robo.ogg")
  var flipped = good
  flipped[good.len div 2] = char(flipped[good.len div 2].ord xor 1)
  for data in ["", "OggS", "not an ogg file", good[0 ..< 100],
      good[0 ..< good.len div 2], good[1 .. ^1], flipped]:
    doAssertRaises(ValueError): discard decodeVorbis(data)
  doAssertRaises(IOError): discard loadVorbis("tests/data/missing.ogg")
