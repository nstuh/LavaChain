// Plaats en beweging van de cirkels op een vlak van 1920x1080.
function start(rustig) {
    return rustig
        ? [[1500,250,125],[1560,600,125],[960,870,125],[380,420,165],[960,450,235],[420,820,150],[1640,840,150],[960,900,120]].map(c => ({ x: c[0], y: c[1], r: c[2] }))
        : [[480,522,185],[1440,522,185],[660,860,125],[1260,860,125],[1260,190,125],[660,190,125],[960,522,205],[1700,190,125],[960,530,236],[400,200,118],[1500,860,118],[1400,530,170],[420,860,118]].map(c => ({ x: c[0], y: c[1], r: c[2] }))
}
function tussen(a, b) { return a + Math.random() * (b - a) }

// ------------------------------------------------------------------ de ketting
// Niets zweeft los. De grote cirkels vormen een ketting die langzaam kronkelt, met de
// randen in elkaar gehaakt. De kleinere rollen langs de buitenrand van die ketting en stappen over op de volgende
// cirkel waar twee elkaar raken.
// k = { rug: [i] op volgorde, hoek: [{ w, f }], los: { i: { j, h, s, v, V, rust } }, g: [0..1] aanwezigheid, sx, sy, t }
var GRIP = 0.97                                    // < 1: de randen haken iets in elkaar
// rug: vaste volgorde (de activiteit staat dan in het midden), of null voor de gewone opstelling
function ketting(rustig, n, rug) {
    const klok = rustig ? 4 : 6, rest = rug ? rug.slice() : (rustig ? [3, 5, 6] : [0, 1, 7]).sort(() => Math.random() - 0.5)
    if (!rug) rest.splice(Math.random() < 0.5 ? 1 : 2, 0, klok)
    const los = {}
    for (let i = 0; i < n; i++) if (rest.indexOf(i) < 0) los[i] = { j: -1, h: 0, s: Math.random() < 0.5 ? -1 : 1, v: 0, V: tussen(26, 44), rust: 0, kijk: 0, ver: 0 }
    const f0 = Math.random() * 6.28, m = rest.length - 1, kant = Math.random() < 0.5 ? -1 : 1
    // de vorm van de ketting verschilt per keer: slinger, boog, zigzag of trap
    const vorm = Math.floor(Math.random() * 4), buig = rest.map((_, q) => vorm === 1 ? kant * 0.62 * (q - (m - 1) / 2) : vorm === 2 ? kant * 0.5 * (q % 2 ? 1 : -1) : vorm === 3 ? kant * 0.26 : 0)
    return { vorm: vorm, buig: buig, rug: rest, losNr: Object.keys(los).map(Number), hoek: rest.map((_, q) => ({ w: 2 * Math.PI / tussen(55, 95), f: f0 + q * Math.PI + tussen(-0.7, 0.7) })), los: los, g: null, sx: null, sy: null, mx: 0, my: 0, t: 0 }
}
function glad(x) { x = Math.max(0, Math.min(1, x)); return x * x * (3 - 2 * x) }
function rugleg(p, k, o, dt) {
    const L = k.rug, x = [0], y = [0], straal = i => p[i].r * k.g[i]
    let vorige = null
    const richting = L.map((i, q) => k.buig[q] + (k.vorm ? 0.3 : 0.52) * Math.sin(k.hoek[q].w * k.t + k.hoek[q].f))
    for (let q = 0; q < L.length - 1; q++) {
        // een cirkel die er (bijna) niet is, knikt de ketting ook niet
        const g = k.g[L[q]], w = vorige === null ? richting[q] : vorige + (richting[q] - vorige) * g
        const d = (straal(L[q]) + straal(L[q + 1])) * GRIP
        x.push(x[q] + d * Math.cos(w)); y.push(y[q] + d * Math.sin(w)); vorige = w
    }
    // in het midden, maar altijd binnen het scherm en buiten het vrije vak
    let x0 = 1e9, x1 = -1e9, sx = 0, sy = 0, M = 0
    L.forEach((i, q) => { const m = straal(i) * straal(i); sx += m * x[q]; sy += m * y[q]; M += m; x0 = Math.min(x0, x[q] - straal(i) * 1.17); x1 = Math.max(x1, x[q] + straal(i) * 1.17) })
    let dx = 960 + 110 * Math.sin(k.t * 0.021) - (x0 + x1) / 2 + k.mx, dy = 530 + 26 * Math.sin(k.t * 0.034 + 1) - (M ? sy / M : 0) + k.my
    dx = Math.max(8 - x0, Math.min(1912 - x1, dx))
    let laag = -1e9, hoog = 1e9
    const v = o.vak
    L.forEach((i, q) => {
        if (k.g[i] < 0.02) return
        const m = straal(i) * 1.17, X = x[q] + dx, erin = glad((v[2] + m + 60 - X) / 160)
        const boven = 6 + (v[1] < 540 ? (v[3] - 6) * erin : 0), onder = 1034 - (v[1] > 540 ? (1034 - v[1]) * erin : 0)
        laag = Math.max(laag, boven + m - y[q]); hoog = Math.min(hoog, onder - m - y[q])
    })
    dy = laag > hoog ? (laag + hoog) / 2 : Math.max(laag, Math.min(hoog, dy))
    const a = k.sx === null ? 1 : 1 - Math.exp(-dt / 2.5)
    k.sx = (k.sx || 0) + (dx - (k.sx || 0)) * a; k.sy = (k.sy || 0) + (dy - (k.sy || 0)) * a
    L.forEach((i, q) => { p[i].x = x[q] + k.sx; p[i].y = y[q] + k.sy })
}
function effectief(p, k, i, j) { return (p[j].r * Math.min(1, k.g[j]) + p[i].r) * GRIP }
function opRand(p, k, i, j, h) { const R = effectief(p, k, i, j); return { j: j, h: h, x: p[j].x + R * Math.cos(h), y: p[j].y + R * Math.sin(h) } }
// zit hij in een andere schakel, dan ligt hij in de oksel van die twee; ga verder op de cirkel die de weg vrij heeft
function oksel(p, k, i, st, s) {
    for (let keer = 0; keer < 4; keer++) {
        let q = -1, diep = 0.05
        for (const j of k.rug) if (j !== st.j && k.g[j] > 0.05) {
            const e = effectief(p, k, i, j) - Math.hypot(st.x - p[j].x, st.y - p[j].y)
            if (e > diep) { diep = e; q = j }
        }
        if (q < 0) return st
        const a = p[st.j], b = p[q], Ra = effectief(p, k, i, st.j), Rb = effectief(p, k, i, q), dx = b.x - a.x, dy = b.y - a.y, d = Math.hypot(dx, dy) + 1e-6
        const l = (Ra * Ra - Rb * Rb + d * d) / (2 * d), hh = Ra * Ra - l * l
        if (hh <= 0) { st = opRand(p, k, i, q, Math.atan2(st.y - b.y, st.x - b.x)); continue }
        const w = Math.sqrt(hh), mx = a.x + l * dx / d, my = a.y + l * dy / d
        const c = [[mx - w * dy / d, my + w * dx / d], [mx + w * dy / d, my - w * dx / d]].sort((e, f) => Math.hypot(e[0] - st.x, e[1] - st.y) - Math.hypot(f[0] - st.x, f[1] - st.y))[0]
        const ha = Math.atan2(c[1] - a.y, c[0] - a.x), hb = Math.atan2(c[1] - b.y, c[0] - b.x), proef = opRand(p, k, i, st.j, ha + s * 0.02)
        const dicht = Math.hypot(proef.x - b.x, proef.y - b.y) < Rb
        st = dicht ? opRand(p, k, i, q, hb) : opRand(p, k, i, st.j, ha)
    }
    return st
}
function rol(p, k, i, st, s, px) {
    const n = Math.max(1, Math.ceil(px / 22))
    for (let q = 0; q < n; q++) st = oksel(p, k, i, opRand(p, k, i, st.j, st.h + s * px / n / effectief(p, k, i, st.j)), s)
    return st
}
function last(p, k, o, i, st) {                    // hoeveel zit deze plek in de weg (px); 0 = vrij
    const m = p[i].r * 1.13, v = o.vak
    let e = Math.max(0, m + 4 - st.x) + Math.max(0, st.x + m - 1916) + Math.max(0, m + 4 - st.y) + Math.max(0, st.y + m - 1036)
    const dx = st.x - Math.max(v[0], Math.min(v[2], st.x)), dy = st.y - Math.max(v[1], Math.min(v[3], st.y))
    e += Math.max(0, m - Math.hypot(dx, dy))
    for (const q of k.losNr) if (q !== i && k.g[q] > 0.05) e += Math.max(0, (p[i].r + p[q].r) * 1.03 - Math.hypot(st.x - p[q].x, st.y - p[q].y))
    return e
}
function naast(p, k, i, x, y) {                    // dichtstbijzijnde schakel
    let b = -1, bd = 1e9
    for (const j of k.rug) if (k.g[j] > 0.05) { const d = Math.hypot(x - p[j].x, y - p[j].y) - p[j].r * k.g[j]; if (d < bd) { bd = d; b = j } }
    return b
}
function plaatsLos(p, k, o, i) {                   // beste vrije plek langs de rand
    let best = null, bl = 1e9
    for (let q = 0; q < 90; q++) {
        const j = k.rug[Math.floor(Math.random() * k.rug.length)]
        if (k.g[j] < 0.5) continue
        const st = oksel(p, k, i, opRand(p, k, i, j, Math.random() * 6.2832), 1), e = last(p, k, o, i, st)
        if (e < bl) { bl = e; best = st }
        if (e === 0) break
    }
    return best
}
// een stap; geeft nieuwe plaatsen. o.wil[i] = moet deze cirkel in beeld zijn
function schakel(oud, k, dt, o) {
    const p = oud.map(c => ({ x: c.x, y: c.y, r: c.r, w: c.w || c.r })), begin = k.g === null
    if (begin) k.g = p.map((_, i) => o.wil[i] ? 1 : 0)
    k.t += dt
    for (let i = 0; i < o.n; i++) {
        const doel = o.wil[i] ? 1 : 0
        k.g[i] = doel > k.g[i] ? Math.min(1, k.g[i] + dt / 6) : o.er[i] > 0 ? k.g[i] : Math.max(0, k.g[i] - dt / 6)
        p[i].r += Math.max(-12 * dt, Math.min(12 * dt, p[i].w - p[i].r))
    }
    rugleg(p, k, o, dt)
    let mx = 0, my = 0                             // zit een kleintje klem tegen de rand, dan geeft de hele ketting mee
    for (const i of k.losNr) {
        const a = k.los[i]
        if (k.g[i] <= 0.05) { a.j = -1; continue }
        if (a.j < 0) { const st = plaatsLos(p, k, o, i); if (!st) continue; a.j = st.j; a.h = st.h; a.x = st.x; a.y = st.y; p[i].x = st.x; p[i].y = st.y; continue }
        if (k.g[a.j] <= 0.05) { const j = naast(p, k, i, oud[i].x, oud[i].y); if (j < 0) continue; a.j = j; a.h = Math.atan2(oud[i].y - p[j].y, oud[i].x - p[j].x) }
        let st = oksel(p, k, i, opRand(p, k, i, a.j, a.h), a.s)
        a.rust -= dt
        a.kijk -= dt                               // vooruitkijken is duur: 20 keer per seconde is genoeg
        if (a.kijk <= 0) { a.ver = last(p, k, o, i, rol(p, k, i, st, a.s, 46)); a.kijk = 0.05 }
        const nu = last(p, k, o, i, st), ver = a.ver
        if (ver > nu + 0.5 && a.rust <= 0) {
            const om = last(p, k, o, i, rol(p, k, i, st, -a.s, 46))
            if (om < ver) { a.s = -a.s; a.rust = 1.2; a.kijk = 0 } 
        }
        const m = p[i].r * 1.13, vk = o.vak, ux = st.x - Math.max(vk[0], Math.min(vk[2], st.x)), uy = st.y - Math.max(vk[1], Math.min(vk[3], st.y)), ud = Math.hypot(ux, uy), ue = Math.max(0, m + 14 - ud)
        mx += Math.max(0, m + 18 - st.x) - Math.max(0, st.x + m - 1902) + (ud > 1 ? ux / ud * ue : 0)
        my += Math.max(0, m + 18 - st.y) - Math.max(0, st.y + m - 1022) + (ud > 1 ? uy / ud * ue : 0)
        // klem aan beide kanten: even wachten; in de weg: iets sneller weg
        const wens = ver > nu + 0.5 && ver > 0 ? 0 : a.s * a.V * (nu > 1 ? 1.8 : 1)
        a.v += (wens - a.v) * (1 - Math.exp(-dt / 0.7))
        st = rol(p, k, i, st, a.v < 0 ? -1 : 1, Math.abs(a.v) * dt)
        a.j = st.j; a.h = st.h
        const z = 1 - Math.exp(-dt / 0.12)
        const ex = (st.x - oud[i].x) * z, ey = (st.y - oud[i].y) * z, el = Math.hypot(ex, ey), ef = el > 130 * dt ? 130 * dt / el : 1
        p[i].x = oud[i].x + ex * ef; p[i].y = oud[i].y + ey * ef
    }
    const af = Math.exp(-dt / 9), kl = c => Math.max(-260, Math.min(260, c))
    k.mx = kl(k.mx * af + mx * dt * 1.2); k.my = kl(k.my * af + my * dt * 1.2)
    return p
}
// raakpunten, voor de scharniertjes: [x, y, sterkte]; vaste volgorde, zodat ze zacht op- en uitgloeien
function knopen(p, k, er) {
    const uit = []
    const punt = (a, b, g) => { const dx = p[b].x - p[a].x, dy = p[b].y - p[a].y, d = Math.hypot(dx, dy) + 0.01, l = d * p[a].r / (p[a].r + p[b].r); uit.push([p[a].x + dx / d * l, p[a].y + dy / d * l, g]) }
    if (!k || !k.g) return uit
    const kracht = (a, b) => Math.min(er[a], er[b], k.g[a], k.g[b]) * glad(1.25 - Math.abs(Math.hypot(p[a].x - p[b].x, p[a].y - p[b].y) - (p[a].r + p[b].r) * GRIP) / 22)
    for (let q = 0; q < k.rug.length; q++) for (let z = q + 1; z < k.rug.length; z++) punt(k.rug[q], k.rug[z], kracht(k.rug[q], k.rug[z]))
    for (const i of k.losNr) for (const j of k.rug) punt(j, i, k.los[i].j < 0 ? 0 : kracht(j, +i))
    return uit
}
