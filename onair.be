# @name    On Air
# @desc    Neon "ON AIR" sign with animated colors for each Word and the Border.
# @author  LordOfTheSnow
# @version 1.0.0
# @display 52x16
# @config  on_anim    select "ON animation"      default=Static options=Static,Pulse,Fade,Rainbow group="ON" help="Fade = back and forth between main and second color"
# @config  on_c1      color  "ON color"          default=#F0F4FF group="ON"
# @config  on_c2      color  "ON second color"   default=#4080FF group="ON" help="Used by Fade"
# @config  air_anim   select "AIR animation"     default=Static options=Static,Pulse,Fade,Rainbow group="AIR" help="Fade = back and forth between main and second color"
# @config  air_c1     color  "AIR color"         default=#FF1E50 group="AIR"
# @config  air_c2     color  "AIR second color"  default=#FF00C8 group="AIR" help="Used by Fade"
# @config  b_anim     select "Border animation"  default=Pulse options=Static,Pulse,StaticGradient,RunningGradient,Rainbow group="Border"
# @config  core_c     color  "Core color"        default=#B4F0FF group="Border" help="Inner ring. Used by Static and Pulse"
# @config  glow_c     color  "Glow color"        default=#1E46FF group="Border" help="Outer ring. Used by Static and Pulse; gradients use a dimmed Core color"
# @config  grad1      color  "Gradient color 1"  default=#B4F0FF group="Border"
# @config  grad2      color  "Gradient color 2"  default=#1E46FF group="Border"
# @config  grad3      color  "Gradient color 3"  default=#8C28FF group="Border"
# @config  bg         color  "Background color"  default=#000000
# @config  speed      slider "Animation speed"   default=50 min=1 max=100
# @config  switch_on  bool   "Switch-on effect"  default=true help="Neon flicker when the sign appears"

import math

# Letters, 10 rows tall. "#" = lit pixel.
var GLYPH_O = [
  "..####..",
  ".#....#.",
  "#......#",
  "#......#",
  "#......#",
  "#......#",
  "#......#",
  "#......#",
  ".#....#.",
  "..####.."]
var GLYPH_N = [
  "#.....#",
  "##....#",
  "##....#",
  "#.#...#",
  "#..#..#",
  "#..#..#",
  "#...#.#",
  "#....##",
  "#....##",
  "#.....#"]
var GLYPH_A = [
  "...#...",
  "..#.#..",
  "..#.#..",
  ".#...#.",
  ".#...#.",
  ".#...#.",
  "#######",
  "#.....#",
  "#.....#",
  "#.....#"]
var GLYPH_I = [
  "#", "#", "#", "#", "#", "#", "#", "#", "#", "#"]
var GLYPH_R = [
  "#####.",
  "#....#",
  "#....#",
  "#....#",
  "#####.",
  "#..#..",
  "#...#.",
  "#...#.",
  "#....#",
  "#....#"]

class OnAir
  # pixel lists, flat: x, y, x, y, ...  (glow: x, y, core index, ...)
  var on_px, air_px, core_px, glow_px
  var grad, cols
  # settings
  var on_anim, on_c1, on_c2, air_anim, air_c1, air_c2
  var b_anim, core_c, glow_c, bg, period, switch_on
  # per Animation Frame values
  var start, pulse, fade, hue
  # Switch-on timing (ms): lit while an odd number of these times has passed
  var win_border, win_on, win_air

  def init()
    self.on_anim  = store.get("on_anim", "Static")
    self.on_c1    = store.get("on_c1", 0xF0F4FF)
    self.on_c2    = store.get("on_c2", 0x4080FF)
    self.air_anim = store.get("air_anim", "Static")
    self.air_c1   = store.get("air_c1", 0xFF1E50)
    self.air_c2   = store.get("air_c2", 0xFF00C8)
    self.b_anim   = store.get("b_anim", "Pulse")
    self.core_c   = store.get("core_c", 0xB4F0FF)
    self.glow_c   = store.get("glow_c", 0x1E46FF)
    self.bg       = store.get("bg", 0x000000)
    self.switch_on = store.get("switch_on", true)
    var speed = clamp(num(store.get("speed", 50), 50), 1, 100)
    self.period = 6000 - speed * 50      # one Pulse / Fade cycle in ms

    # Words: "ON" at x 6..22, "AIR" at x 28..45, rows 3..12
    self.on_px = []
    self.add_glyph(self.on_px, GLYPH_O, 6, 3)
    self.add_glyph(self.on_px, GLYPH_N, 16, 3)
    self.air_px = []
    self.add_glyph(self.air_px, GLYPH_A, 28, 3)
    self.add_glyph(self.air_px, GLYPH_I, 37, 3)
    self.add_glyph(self.air_px, GLYPH_R, 40, 3)

    self.build_border()

    # gradient around the Border: 1 -> 2 -> 3 -> back to 1
    var stops = [store.get("grad1", 0xB4F0FF), store.get("grad2", 0x1E46FF),
                 store.get("grad3", 0x8C28FF)]
    stops.push(stops[0])
    self.grad = []
    self.cols = []
    for i: 0 .. 119
      var pos = i * 3 * 256 / 120
      self.grad.push(self.mix(stops[pos / 256], stops[pos / 256 + 1], pos % 256))
      self.cols.push(0)
    end

    self.win_border = [0, 60, 140, 200, 280, 330, 420]
    self.win_on     = [500, 540, 620, 660, 760]
    self.win_air    = [650, 700, 780, 810, 900]
    self.start = now_ms()
    self.pulse = 256
    self.fade = 0
    self.hue = 0
  end

  def add_glyph(lst, rows, x0, y0)
    var y = y0
    for r: rows
      for x: 0 .. size(r) - 1
        if r[x] == "#"
          lst.push(x0 + x)
          lst.push(y)
        end
      end
      y += 1
    end
  end

  # Core: 120 pixels clockwise from the top-left, rounded corners.
  # Glow: one ring further out; each Glow pixel remembers the nearest Core index.
  def build_border()
    var c = []
    var g = []
    var i = 0
    for x: 2 .. 49                    # top
      c.push(x)  c.push(1)
      g.push(x)  g.push(0)  g.push(i)
      i += 1
    end
    g.push(50)  g.push(1)  g.push(i - 1)
    for y: 2 .. 13                    # right
      c.push(50)  c.push(y)
      g.push(51)  g.push(y)  g.push(i)
      i += 1
    end
    g.push(50)  g.push(14)  g.push(i - 1)
    for k: 0 .. 47                    # bottom, right to left
      c.push(49 - k)  c.push(14)
      g.push(49 - k)  g.push(15)  g.push(i)
      i += 1
    end
    g.push(1)  g.push(14)  g.push(i - 1)
    for k: 0 .. 11                    # left, bottom to top
      c.push(1)  c.push(13 - k)
      g.push(0)  g.push(13 - k)  g.push(i)
      i += 1
    end
    g.push(1)  g.push(1)  g.push(0)
    self.core_px = c
    self.glow_px = g
  end

  # f: 0..256 brightness
  def scale(c, f)
    var r = (((c >> 16) & 0xFF) * f) >> 8
    var gg = (((c >> 8) & 0xFF) * f) >> 8
    var b = ((c & 0xFF) * f) >> 8
    return (r << 16) | (gg << 8) | b
  end

  # f: 0..256, 0 = a, 256 = b
  def mix(a, b, f)
    var ar = (a >> 16) & 0xFF
    var ag = (a >> 8) & 0xFF
    var ab = a & 0xFF
    var r = ar + (((b >> 16) & 0xFF) - ar) * f / 256
    var gg = ag + (((b >> 8) & 0xFF) - ag) * f / 256
    var bb = ab + ((b & 0xFF) - ab) * f / 256
    return (r << 16) | (gg << 8) | bb
  end

  def lit(win, t)
    var n = 0
    for w: win
      if t >= w  n += 1  end
    end
    return (n % 2) == 1
  end

  def on_show()
    self.start = now_ms()
  end

  def draw()
    var t = now_ms() - self.start
    clear(self.bg)

    var p = self.period
    var ph = (t % p) * 2.0 * math.pi / p
    self.pulse = int(180 + 76 * math.sin(ph))     # 104..256 (about 40%..100%)
    self.fade = int(128 - 128 * math.cos(ph))     # 0..256
    var p2 = p * 2
    self.hue = (t % p2) * 360 / p2

    var ignite = self.switch_on && t < 1000
    if !ignite || self.lit(self.win_border, t)
      self.draw_border(t % p2, p2)
    end
    if !ignite || self.lit(self.win_on, t)
      self.draw_word(self.on_px, self.on_anim, self.on_c1, self.on_c2)
    end
    if !ignite || self.lit(self.win_air, t)
      self.draw_word(self.air_px, self.air_anim, self.air_c1, self.air_c2)
    end
  end

  def draw_word(px, anim, c1, c2)
    var n = px.size()
    var k = 0
    if anim == "Rainbow"
      while k < n
        pixel(px[k], px[k + 1], hsv((self.hue + 720 - px[k] * 4) % 360, 100, 100))
        k += 2
      end
      return
    end
    var col = c1
    if anim == "Pulse"
      col = self.scale(c1, self.pulse)
    elif anim == "Fade"
      col = self.mix(c1, c2, self.fade)
    end
    while k < n
      pixel(px[k], px[k + 1], col)
      k += 2
    end
  end

  # tp: time inside the current double period, p2: double period (ms)
  def draw_border(tp, p2)
    var a = self.b_anim
    var c = self.core_px
    var g = self.glow_px
    var nc = c.size()
    var ng = g.size()
    var k = 0
    if a == "Static" || a == "Pulse"
      var cc = self.core_c
      var gc = self.glow_c
      if a == "Pulse"
        cc = self.scale(cc, self.pulse)
        gc = self.scale(gc, self.pulse)
      end
      while k < ng
        pixel(g[k], g[k + 1], gc)
        k += 3
      end
      k = 0
      while k < nc
        pixel(c[k], c[k + 1], cc)
        k += 2
      end
      return
    end

    var cols = self.cols
    if a == "Rainbow"
      for i: 0 .. 119
        cols[i] = hsv((self.hue + 360 - i * 3) % 360, 100, 100)
      end
    else
      var o = 0
      if a == "RunningGradient"
        o = tp * 120 / p2
      end
      for i: 0 .. 119
        cols[i] = self.grad[(i + 120 - o) % 120]
      end
    end
    while k < ng
      pixel(g[k], g[k + 1], self.scale(cols[g[k + 2]], 77))
      k += 3
    end
    k = 0
    while k < nc
      pixel(c[k], c[k + 1], cols[k / 2])
      k += 2
    end
  end
end

return OnAir()
