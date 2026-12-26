// Overgangen tussen twee opstellingen van de cirkels. Per wissel wordt er een gekozen die bij de activiteit past en
// die niet net geweest is. x loopt van 0 naar 1; begin en eind kloppen altijd precies.
var MX = 960, MY = 530
var DUUR = { vortex: 4.8, kring: 5.2, golf: 3.8, schakels: 4.2, boog: 3.4, nova: 4.4, carrousel: 5.0, spiegel: 4.4, waaier: 4.6, acht: 5.2, stuiter: 4.0, zwerm: 4.8 }
var SPREIDING = { schakels: 0.45, golf: 0.35, vortex: 0.18, kring: 0.12, nova: 0.15, carrousel: 0.06, spiegel: 0.3, waaier: 0.4, acht: 0.3, stuiter: 0.5, zwerm: 0.2 }
var BIJ = { spel: ["vortex", "nova", "carrousel", "waaier"], update: ["kring", "carrousel", "acht", "schakels"], scan: ["kring", "spiegel", "acht"], muziek: ["golf", "acht", "stuiter", "zwerm"],
            ai: ["schakels", "zwerm", "spiegel", "nova"], druk: ["vortex", "stuiter", "kring"], laden: ["waaier", "stuiter", "golf"], app: ["boog", "schakels", "spiegel", "waaier", "zwerm"] }
function kies(modus, geweest) {
    const alle = BIJ[modus] || Object.keys(DUUR), vers = alle.filter(e => geweest.indexOf(e) < 0)
    const uit = vers.length ? vers : alle.filter(e => e !== geweest[geweest.length - 1])
    return uit[Math.floor(Math.random() * uit.length)]
}
function klem(x) { return Math.max(0, Math.min(1, x)) }
function zacht(x) { x = klem(x); return x * x * (3 - 2 * x) }
function mix(a, b, z) { return a + (b - a) * z }
function toeval(n) { const x = Math.sin(n * 127.1) * 43758.5453; return x - Math.floor(x) }
// van[i] mag null zijn: die cirkel is nieuw en komt op zijn eigen plek (of uit de wervel) tevoorschijn
// kant = 1 of -1 (spiegelt de beweging), zaad = willekeurig getal per wissel
function stand(soort, van, naar, x, volgorde, kant, zaad) {
    kant = kant || 1; zaad = zaad || 1
    const n = volgorde.length, uit = naar.slice(), spreiding = SPREIDING[soort] || 0.25, midden = soort === "vortex" || soort === "nova"
    for (let q = 0; q < n; q++) {
        const i = volgorde[q], b = naar[i], a = van[i] || (midden ? { x: MX, y: MY, r: b.r * 0.3 } : b)
        const beurt = soort === "golf" ? klem(kant > 0 ? b.x / 1920 : 1 - b.x / 1920) : q / Math.max(1, n - 1)
        const u = klem(x * (1 + spreiding) - spreiding * beurt), z = zacht(u), s = Math.sin(Math.PI * z), T = 2 * Math.PI * z
        const px = mix(a.x, b.x, z), py = mix(a.y, b.y, z), pr = mix(a.r, b.r, z), h = toeval(zaad + i * 3.7)
        if (soort === "schakels") {                    // schakel voor schakel, om en om boven- en onderlangs
            const dx = b.x - a.x, dy = b.y - a.y, k = 0.22 * kant * s * (q % 2 ? 1 : -1)
            uit[i] = { x: px - dy * k, y: py + dx * k, r: pr * (1 + 0.06 * s) }
        } else if (soort === "golf") {                 // deining over het scherm die uitveert
            const v = 1 - Math.pow(1 - u, 3) * Math.cos(7 * u)
            uit[i] = { x: px, y: py + 46 * Math.sin(2 * Math.PI * u) * (1 - u), r: mix(a.r, b.r, v) }
        } else if (soort === "carrousel" || soort === "spiegel") {      // draaien in de diepte, om een staande of liggende as
            const staand = soort === "carrousel", c = Math.cos(T), d = Math.sin(T) * kant, l = staand ? px - MX : py - MY, p = 1 / (1 + d * l / (staand ? 1900 : 1100))
            const ex = staand ? MX + (l * c) * p : MX + (px - MX) * p, ey = staand ? MY + (py - MY) * p + 60 * s * d : MY + l * c * p
            uit[i] = { x: ex, y: ey, r: pr * p * (1 - 0.18 * s) }
        } else if (soort === "waaier") {               // samen naar een punt aan de rand en als een waaier weer open
            const qx = MX + (b.x - MX) * 0.12, qy = MY + kant * 330, k = s * s
            uit[i] = { x: mix(px, qx, k * 0.9), y: mix(py, qy, k * 0.9), r: pr * (1 - 0.45 * k) }
        } else if (soort === "acht") {                 // elke cirkel beschrijft een liggende acht
            const m = Math.min(1, s * 1.4)
            uit[i] = { x: mix(px, MX + 520 * kant * Math.sin(T + h * 0.9), 0.62 * m * s), y: mix(py, MY + 230 * Math.sin(2 * T + h * 1.8), 0.62 * m * s), r: pr * (1 - 0.25 * s) }
        } else if (soort === "stuiter") {              // optillen, laten vallen en na-veren
            const op = zacht(u / 0.42), val = klem((u - 0.42) / 0.58), hoogte = op * (val > 0 ? Math.exp(-4.2 * val) * Math.abs(Math.cos(2.5 * Math.PI * val)) * (1 - val) : 1)
            uit[i] = { x: px, y: py - kant * 190 * hoogte, r: pr * (1 - 0.1 * op * (1 - val)) }
        } else if (soort === "zwerm") {                // ieder zijn eigen kronkelpad, als een zwerm
            const g = h * 6.28, g2 = toeval(zaad + i * 9.1) * 6.28
            uit[i] = { x: px + s * (170 * Math.cos(g + T) + 70 * Math.sin(g2 + 2 * T)), y: py + s * (130 * Math.sin(g + T * kant) + 50 * Math.cos(g2 + 2 * T)), r: pr * (1 - 0.22 * s) }
        } else {                                       // om het midden heen
            const la = Math.hypot(a.x - MX, a.y - MY), lb = Math.hypot(b.x - MX, b.y - MY)
            const ha = la < 40 ? Math.atan2(b.y - MY, b.x - MX) : Math.atan2(a.y - MY, a.x - MX)
            const hb = lb < 40 ? ha : Math.atan2(b.y - MY, b.x - MX)
            let v = hb - ha; while (v > Math.PI) v -= 2 * Math.PI; while (v < -Math.PI) v += 2 * Math.PI
            let l = mix(la, lb, z), r = pr
            if (soort === "vortex") { v += kant * 2 * Math.PI; l *= 1 - 0.7 * s * s; r *= 1 - 0.4 * s * s }      // de tijdwervel in en er weer uit
            else if (soort === "nova") {               // samentrekken en uit elkaar spatten
                const in_ = Math.pow(Math.sin(Math.PI * klem(z / 0.5)), 2) * (z < 0.5 ? 1 : 0), op = Math.pow(Math.sin(Math.PI * klem((z - 0.5) / 0.5)), 2) * (z > 0.5 ? 1 : 0)
                l = l * (1 - 0.75 * in_) + 170 * op; r *= 1 - 0.45 * in_ + 0.05 * op; v += kant * 0.5 * Math.PI * 2 * 0
            }
            else if (soort === "kring") { if (v * kant < 0) v += kant * 2 * Math.PI; v += v * kant < 0.6 ? kant * 2 * Math.PI : 0; l = mix(l, Math.max(l, q === 0 ? 0 : 330), s * 0.8) }
            // vlak bij het midden klopt de hoek niet precies; dat verschil loopt mee weg
            const fx = (a.x - MX - la * Math.cos(ha)) * (1 - z) + (b.x - MX - lb * Math.cos(ha + v)) * z, fy = (a.y - MY - la * Math.sin(ha)) * (1 - z) + (b.y - MY - lb * Math.sin(ha + v)) * z
            uit[i] = { x: MX + l * Math.cos(ha + v * z) + fx, y: MY + l * Math.sin(ha + v * z) * (soort === "kring" ? 1 - 0.3 * s : 1) + fy, r: r }
        }
    }
    // onderweg niet buiten het scherm; aan begin en eind verandert dit niets
    const s = Math.sin(Math.PI * klem(x)), g = Math.min(1, s * 4)
    for (const i of volgorde) { const c = uit[i], m = Math.min(c.r * 1.12, 300); uit[i] = { x: mix(c.x, Math.max(m, Math.min(1920 - m, c.x)), g), y: mix(c.y, Math.max(m, Math.min(1040 - m, c.y)), g), r: c.r } }
    return uit
}
