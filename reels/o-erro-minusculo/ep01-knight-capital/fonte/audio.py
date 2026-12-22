"""Trilha e efeitos sintetizados (sem direitos autorais de terceiros). Uso: python3 audio.py saida.wav"""
import sys, wave, numpy as np
SR, DUR = 48000, 42
n = SR * DUR
rng = np.random.default_rng(1)
L, Rr = np.zeros(n), np.zeros(n)
def add(s, t, v=1.0, pan=0.0):
    i = int(t * SR); s = s[: n - i] * v
    L[i:i+len(s)] += s * np.sqrt((1-pan)/2); Rr[i:i+len(s)] += s * np.sqrt((1+pan)/2)
def T(d): return np.arange(int(d*SR)) / SR
def noise(d, lo, hi):
    m = int(d*SR); f = np.fft.rfft(rng.standard_normal(m)); fr = np.fft.rfftfreq(m, 1/SR)
    f[(fr < lo) | (fr > hi)] = 0; x = np.fft.irfft(f, m); return x / np.abs(x).max()
def boom(d=1.2):
    t = T(d); return np.sin(2*np.pi*(42*t + 9*(1-np.exp(-t*14)))) * np.exp(-t*4) + .25*noise(d, 80, 1800)*np.exp(-t*30)
def tick(f): t = T(.06); return (np.sin(2*np.pi*f*t) + .5*noise(.06, 2000, 9000)) * np.exp(-t*90)
def click(): t = T(.14); return np.sin(2*np.pi*740*t)*np.exp(-t*45) + .6*noise(.14, 900, 6000)*np.exp(-t*80)
def ping(f): t = T(.3); return np.sin(2*np.pi*f*t) * np.exp(-t*18)
def swish(d=.3): t = T(d); return noise(d, 700, 7000) * np.sin(np.pi*t/d)**2
def riser(d, a, b):
    t = T(d); k = t/d; ph = 2*np.pi*np.cumsum(a*(b/a)**k)/SR
    return (.5*np.sin(ph) + .25*np.sin(2*ph) + .5*noise(d, 400, 5000)*k) * k**1.6 * np.minimum(1, (d-t)/.02)
# base grave contínua: ciclos inteiros em 42 s, então o loop não estala
t = T(DUR)
for f, v in ((55, .10), (55.5, .10), (82.5, .05), (110, .03)):
    s = v*np.sin(2*np.pi*f*t)*(.75+.25*np.sin(2*np.pi*t/6)); L += s; Rr += s
# relógio: 2 batidas/s; silencia quando o servidor é esquecido e no 'ninguém agiu'
for k in range(DUR*2):
    x = k/2
    if 17.6 <= x < 18.5 or 22.4 <= x < 24 or x >= 39.7: continue
    add(tick(1900 if k % 2 else 1400), x, .16)
add(riser(2.2, 110, 660), .05, .28); add(boom(), 2.25, .8)
for x in (4, 5.4): add(boom(.6), x, .5); add(swish(), x+.5, .4)
add(boom(1.4), 6.85, .35)
for i in range(7): add(swish(.18), 9.5+i*.07, .14, (-1)**i*.4); add(click(), 15.5+i*.3, .38, -.3+i*.1)
for i in range(8): add(ping(620+i*50), 14+i*.16, .16)
e = T(.75); add(np.sign(np.sin(2*np.pi*98*e))*np.exp(-e*5)*.5 + np.sin(2*np.pi*49*e)*np.exp(-e*4), 17.7, .4)
add(boom(), 18.5, .5)
u = np.linspace(0, 1, 2000); w = np.where(u < .5, 8*u**4, 1-(-2*u+2)**4/2)
for j in range(97): add(ping(1180 + 220*(j % 3)), 19.6 + 2.2*np.interp((j+1)/97, w, u), .11, rng.uniform(-.7, .7))
bell = T(1.6); add(sum(np.sin(2*np.pi*f*bell)*a for f, a in ((523, 1), (1047, .6), (1571, .4), (2093, .2)))*np.exp(-bell*3), 24, .22); add(boom(), 24, .4)
for x in (25.2, 25.6, 26.0): add(np.sign(np.sin(2*np.pi*196*T(.16)))*np.exp(-T(.16)*8), x, .13)
for i in range(340): add(click(), 27.5+4.6*(i/340)**.5, .09+.08*i/340, rng.uniform(-.8, .8))
add(riser(4.6, 70, 420), 27.85, .32); add(boom(1.6), 32.5, .9)
add(boom(1.6), 35, .8)
for i in range(8): add(click(), 36.4+i*.06, .22)
add(boom(1.0), 37, .35)
add(riser(2.0, 90, 720)[::-1]*.9, 39.8, .3)   # rebobina
x = np.stack([L, Rr], 1); x = np.tanh(x*1.15); x *= .5/np.abs(x).max()  # folga para a voz
with wave.open(sys.argv[1], 'wb') as f:
    f.setnchannels(2); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x*32767).astype('<i2').tobytes())
