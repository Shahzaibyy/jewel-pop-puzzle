"""Jewelwise Play screenshots: 8 phone panels (1080x1920) on one flowing
crimson background with a gold ribbon through every panel. White headlines,
key words on a yellow marker in red ink. Real captures in raw/ (Pixel 8 emulator,
status bar cropped).

    ./render.sh        # builds index.html and cuts final/01..08.png

Rules: every feature shown exists in the game; no fake ratings, download
counts or "#1" claims.
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
W, H, N = 1080, 1920, 8
RED, GOLD = '#C8102E', '#FFC928'


def phone(img, w=600, rot=0, x=0, y=0):
    return (f'<div class="phone" style="width:{w}px;left:{x}px;top:{y}px;'
            f'transform:rotate({rot}deg)"><img src="raw/{img}.png"></div>')


def mark(word):
    """Yellow highlighter block with red ink."""
    return f'<span class="mk">{word}</span>'


def gold(word):
    return f'<span class="gd">{word}</span>'


def head(l1, l2, sub, top=120):
    return (f'<div class="head" style="top:{top}px"><h1>{l1}<br>{l2}</h1>'
            f'<p>{sub}</p></div>')


def pop(src, w, x, y, rot=0, cls=''):
    return (f'<img class="pop {cls}" src="assets/{src}" style="width:{w}px;left:{x}px;'
            f'top:{y}px;transform:rotate({rot}deg)">')


def tile(v, size, x, y, rot=0, color='#FFB703'):
    return (f'<div class="tile" style="width:{size}px;height:{size}px;left:{x}px;top:{y}px;'
            f'font-size:{size * (0.5 if v < 100 else 0.38 if v < 1000 else 0.3):.0f}px;'
            f'background:{color};transform:rotate({rot}deg)">{v}</div>')


def sticker(html, x, y, rot=0, cls=''):
    return (f'<div class="st {cls}" style="left:{x}px;top:{y}px;transform:rotate({rot}deg)">'
            f'{html}</div>')


CROWN = ('<svg class="crown" viewBox="0 0 300 200"><defs><linearGradient id="cg" x1="0" y1="0" x2="0" y2="1">'
         '<stop offset="0" stop-color="#FFE680"/><stop offset=".55" stop-color="#FFC21A"/>'
         '<stop offset="1" stop-color="#E08A00"/></linearGradient></defs>'
         '<path d="M30 170 L10 50 L85 110 L150 20 L215 110 L290 50 L270 170 Z" fill="url(#cg)" '
         'stroke="#7A3B00" stroke-width="8" stroke-linejoin="round"/>'
         '<rect x="30" y="160" width="240" height="30" rx="10" fill="url(#cg)" stroke="#7A3B00" stroke-width="8"/>'
         '<circle cx="150" cy="120" r="18" fill="#E0153A" stroke="#7A3B00" stroke-width="6"/>'
         '<circle cx="85" cy="135" r="12" fill="#1EC97A" stroke="#7A3B00" stroke-width="5"/>'
         '<circle cx="215" cy="135" r="12" fill="#2E8BFF" stroke="#7A3B00" stroke-width="5"/>'
         '<circle cx="10" cy="50" r="12" fill="#FFE680" stroke="#7A3B00" stroke-width="5"/>'
         '<circle cx="150" cy="20" r="14" fill="#FFE680" stroke="#7A3B00" stroke-width="5"/>'
         '<circle cx="290" cy="50" r="12" fill="#FFE680" stroke="#7A3B00" stroke-width="5"/></svg>')

SPARK = ('<svg viewBox="0 0 40 40"><path d="M20 0 C22 14 26 18 40 20 C26 22 22 26 20 40 '
         'C18 26 14 22 0 20 C14 18 18 14 20 0Z" fill="#FFE27A"/></svg>')


def sparks(points):
    return ''.join(f'<div class="spark" style="left:{x}px;top:{y}px;width:{s}px">{SPARK}</div>'
                   for x, y, s in points)


P, G = [], []

# 1 — Hero: the crowned gem, the one-line pitch, the best real number.
P.append(f"""
<div class="laurel">150 LEVELS • PLAY OFFLINE</div>
{head('SORT SMART,', mark('FEEL GENIUS'), 'The calm gem puzzle that sharpens your mind', top=240)}
<img class="king" src="assets/logo_fg.png" style="left:110px;top:700px;width:860px">
{pop('gem_ruby.png', 170, 40, 1180, -14, 'gem')}{pop('gem_sapphire.png', 150, 880, 900, 12, 'gem')}
{pop('gem_emerald.png', 140, 70, 820, 10, 'gem')}{pop('gem_topaz.png', 160, 860, 1350, -10, 'gem')}
{sticker('🧠 5-minute brain break', 300, 1620, -4, 'dark')}
{sparks([(90, 220, 60), (960, 250, 70), (980, 1250, 50), (60, 1500, 44)])}
""")

# 2 — Core loop with a live combo.
P.append(f"""
{head('SORT GEMS', mark('BY COLOR'), 'Tap a gem, it flies home. Chain them for combos!')}
{phone('heart_combo', 600, -5, 90, 560)}
{sticker('GREAT! x5', 120, 1480, -8, 'plus')}
{sticker('🔊 Voice cheers', 30, 1740, -3, 'dark')}
{sparks([(900, 780, 60), (640, 1180, 40)])}
""")
G.append(phone('star', 560, 9, W + 650, 700))

# 3 — Shapes.
P.append(f"""
{head('SHAPES THAT', mark('DAZZLE'), 'Hearts, stars, butterflies and pixel art boards')}
{phone('butterfly', 600, -4, 330, 600)}
{sparks([(160, 900, 60), (200, 1500, 44)])}
""")

# 4 — Tension, plan ahead.
P.append(f"""
{head('THINK AHEAD,', mark('BEAT THE PAR'), 'Every move counts — keep the tray from filling up')}
{phone('tension', 600, 4, 400, 560)}
{sticker('🧠 Plan every tap', 30, 1300, -6, 'plus')}
{sticker('🎯 Moves left', 60, 1560, 4, 'dark')}
""")

# 5 — 150 levels.
P.append(f"""
{head('150 LEVELS', mark('GET SMARTER'), 'From relaxing starts to true genius puzzles')}
{phone('map', 600, -4, 80, 560)}
{sticker('🎁 Star chests', 640, 1000, 6)}
{sticker('⭐ 3-star every level', 560, 1300, -4, 'dark')}
""")

# 6 — Collection.
P.append(f"""
{head('COLLECT ALL', mark('THE SHAPES'), 'Win special levels to fill your jewel collection')}
{phone('collection', 600, 4, 420, 580)}
{pop('gem_topaz.png', 170, 80, 980, -10, 'gem')}{pop('gem_ruby.png', 150, 160, 1260, 12, 'gem')}
""")

# 7 — Lucky boosts.
P.append(f"""
{head('SPIN FOR', mark('LUCKY BOOSTS'), 'Hints, magnets, extra slots — every spin wins')}
{phone('spin', 600, -4, 80, 580)}
{sparks([(900, 820, 60), (960, 1300, 44)])}
""")

# 8 — Offline + CTA.
P.append(f"""
{head('PLAY OFFLINE', mark('ANYTIME'), 'No Wi-Fi, no account. Perfect to pass the time')}
{phone('home', 600, 4, 400, 560)}
{sticker('✈️ Works offline', 40, 1000, -6, 'dark')}
<div class="cta" style="left:80px;top:1700px">💎 Become a sorting genius</div>
""")

ribbon = ('M -60 1450 C 400 1350, 700 1800, 1150 1650 S 1800 1250, 2250 1450 '
          'S 2950 1850, 3350 1600 S 4000 1250, 4400 1450 S 5050 1850, 5500 1620 '
          'S 6100 1300, 6550 1500 S 7200 1850, 7600 1640 S 8300 1350, 8700 1480')

html = f'''<!doctype html><html><head><meta charset="utf-8"><style>
@font-face {{ font-family: Lilita; src: url(assets/LilitaOne.ttf); }}
@font-face {{ font-family: Inter; src: url(assets/Inter-Medium.ttf); font-weight: 500; }}
@font-face {{ font-family: Inter; src: url(assets/Inter-SemiBold.ttf); font-weight: 600; }}
* {{ margin:0; box-sizing:border-box; }}
body {{ width:{W * N}px; height:{H}px; overflow:hidden; font-family:Inter; color:#fff;
  background: radial-gradient(1400px 1100px at 50% 35%, #E8263F 0%, {RED} 45%, #6E0018 100%); }}
.grid {{ position:absolute; inset:0; opacity:.07;
  background-image: linear-gradient(#fff 0 0), linear-gradient(#fff 0 0);
  background: repeating-linear-gradient(0deg, transparent 0 116px, #fff 116px 128px),
              repeating-linear-gradient(90deg, transparent 0 116px, #fff 116px 128px); }}
.rays {{ position:absolute; top:0; width:{W}px; height:{H}px; opacity:.16;
  background: repeating-conic-gradient(from 0deg at 50% 52%, #FFD24A 0 6deg, transparent 6deg 18deg);
  -webkit-mask-image: radial-gradient(circle at 50% 52%, #000 0, transparent 70%); }}
svg.ribbon {{ position:absolute; left:0; top:0; }}
.panel {{ position:absolute; top:0; width:{W}px; height:{H}px; overflow:hidden; }}
.head {{ position:absolute; left:40px; right:40px; text-align:center; }}
h1 {{ font-family:Lilita; font-weight:400; font-size:118px; line-height:1.08; letter-spacing:1px;
  text-shadow: 0 8px 0 #5A0012, 0 18px 40px rgba(60,0,10,.5); }}
.mk {{ display:inline-block; color:{RED}; background:linear-gradient(180deg, #FFE45C, {GOLD});
  padding:4px 34px 10px; border-radius:22px; transform:rotate(-2deg); margin-top:14px;
  text-shadow:none; box-shadow: 0 10px 0 #B36B00, 0 24px 50px rgba(60,0,10,.45); }}
.gd {{ color:{GOLD}; }}
.head p {{ font-size:40px; font-weight:600; color:#FFE3E6; margin-top:34px; line-height:1.3; }}
.phone {{ position:absolute; padding:16px; border-radius:76px; background:#14090C;
  box-shadow: 0 0 0 6px #FFC928, 0 50px 110px rgba(40,0,8,.6); }}
.phone img {{ display:block; width:100%; border-radius:60px; }}
.pop {{ position:absolute; filter:drop-shadow(0 30px 40px rgba(40,0,8,.55)); }}
.pop.card {{ border-radius:40px; border:8px solid {GOLD}; }}
.pop.glow {{ filter:drop-shadow(0 0 30px rgba(255,201,40,.8)) drop-shadow(0 30px 40px rgba(40,0,8,.6)); }}
.tile {{ position:absolute; border-radius:22%; display:flex; align-items:center; justify-content:center;
  font-family:Lilita; color:#fff; text-shadow:0 5px 0 rgba(0,0,0,.25);
  box-shadow: inset 0 -14px 0 rgba(0,0,0,.18), inset 0 10px 0 rgba(255,255,255,.35), 0 30px 50px rgba(40,0,8,.5); }}
.st {{ position:absolute; font-family:Lilita; font-size:52px; color:{RED}; background:#fff; padding:18px 36px;
  border-radius:60px; white-space:nowrap; box-shadow:0 10px 0 #E9B9C0, 0 26px 50px rgba(40,0,8,.45); }}
.st.dark {{ background:#2A0710; color:{GOLD}; box-shadow:0 10px 0 #000, 0 26px 50px rgba(40,0,8,.5); }}
.st.plus {{ background:{GOLD}; color:{RED}; font-size:72px; box-shadow:0 10px 0 #B36B00, 0 26px 50px rgba(40,0,8,.45); }}
.combo {{ position:absolute; font-family:Lilita; font-size:120px; color:{GOLD}; transform:rotate(-8deg);
  -webkit-text-stroke: 10px #7A0019; paint-order: stroke fill;
  text-shadow: 0 12px 0 #4A000F, 0 30px 60px rgba(0,0,0,.5); }}
.cta {{ position:absolute; font-family:Lilita; font-size:62px; color:{RED}; padding:28px 56px; border-radius:80px;
  background:linear-gradient(180deg, #FFE45C, {GOLD}); transform:rotate(-3deg);
  box-shadow:0 12px 0 #B36B00, 0 30px 60px rgba(40,0,8,.5); }}
.laurel {{ position:absolute; top:110px; left:0; right:0; text-align:center; font-family:Lilita; font-size:54px; color:{GOLD}; letter-spacing:2px; text-shadow:0 6px 0 #5A0012; }}
.pop.gem {{ filter:drop-shadow(0 20px 30px rgba(40,0,8,.6)); }}
.crownwrap {{ position:absolute; left:340px; top:90px; width:400px; transform:rotate(-6deg);
  filter: drop-shadow(0 0 50px rgba(255,210,60,.7)) drop-shadow(0 20px 20px rgba(60,0,10,.5)); }}
.crown {{ width:100%; display:block; }}
.king {{ position:absolute; left:110px; top:780px; width:860px; filter: drop-shadow(0 40px 60px rgba(40,0,8,.55)); }}
.spark {{ position:absolute; filter: drop-shadow(0 0 12px rgba(255,220,100,.9)); }}
.spark svg {{ width:100%; display:block; }}
</style></head><body>
<div class="grid"></div>
{''.join(f'<div class="rays" style="left:{i * W}px"></div>' for i in range(N))}
<svg class="ribbon" width="{W * N}" height="{H}" viewBox="0 0 {W * N} {H}">
  <path d="{ribbon}" fill="none" stroke="#7A0019" stroke-width="250" stroke-linecap="round" opacity=".55" transform="translate(0,40)"/>
  <path d="{ribbon}" fill="none" stroke="{GOLD}" stroke-width="210" stroke-linecap="round"/>
  <path d="{ribbon}" fill="none" stroke="#FFE680" stroke-width="40" stroke-linecap="round" opacity=".7" transform="translate(0,-60)"/>
</svg>
{''.join(f'<div class="panel" style="left:{i * W}px">{p}</div>' for i, p in enumerate(P))}
{''.join(G)}
</body></html>'''
open(os.path.join(HERE, 'index.html'), 'w').write(html)
print('ok')
