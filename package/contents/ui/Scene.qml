import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "zwerf.js" as Zwerf
import "overgang.js" as Overgang

Item {
    id: s
    readonly property Item s_: s          // zelfde ding, voor onderdelen die zelf een eigenschap 's' hebben
    property bool rustig: false
    property int rust: 0                 // 0 = vloeiend, 1 = één tik per seconde, 2 = stil
    property string foto: ""
    property int donker: 45
    property bool test: false
    property var d: null                 // laatste gegevens (Data.qml)
    property bool groet: true            // begroeting bij het starten (rustige versie)
    property bool fahrenheit: false

    // ---------------------------------------------------------- tijd en beweging
    property real t: 0
    // Pauze: bij een game (of als beelden haperen) komt alles zacht tot stilstand; schokken maakt misselijk.
    property real tempo: 0               // 1 = gewone snelheid, 0 = stil
    property bool hapert: false
    property real haper: 0; property real haperTot: 0
    // Het console-scherm ligt naast de game: dat gaat niet op pauze maar beweegt heel langzaam, op halve beeldsnelheid.
    readonly property bool traag: !rustig && (rust === 1 || !!spel)
    readonly property bool pauze: rustig ? rust > 0 || !!spel || hapert : rust > 1 || (hapert && over >= 1)
    readonly property bool loopt: rust < 2 && (!pauze || tempo > 0 || nadruk > 0 || over < 1 || intro < 8)
    property real intro: 0               // seconden sinds het begin van het tekenen
    property real vorig: 0
    property date nu: new Date()         // verspringt een keer per seconde
    property real dag: 0                 // seconden sinds middernacht, vloeiend
    property real vlot: 0; property real per: 12; property real seconden: 0; property real zone: 0
    property real briefingId: -1
    property real bt: -1                 // tijd binnen de briefing, -1 = geen
    readonly property bool briefing: bt >= 0
    property var lijst: []                // bladen van de briefing: [nummer, seconden]
    readonly property real briefingDuur: { let x = 3.4; for (const b of lijst) x += b[1]; return x }
    property real nadruk: 0               // 0 = gewoon, 1 = briefing in het midden en de rest aan de zijkant
    // ---------------------------------------------------------- wat er op de pc gebeurt (main.qml vult dit)
    property var apps: []                 // [{id, naam, icoon}]
    property var actief: null             // {id, naam, icoon, sinds, nu}
    property var muziek: null             // {titel, artiest, hoes, duur, positie, op}
    property var appIcoon: ({})
    property string gestart: ""; property real gestartOp: -100
    readonly property var spel: d ? d.spel || null : null
    readonly property var ai: d ? d.ai || null : null
    readonly property bool aiBezig: !!ai && ai.bezig === true
    readonly property string stemming: spel ? "spel" : aiBezig ? "ai" : ""
    function duur(sec) {
        const m = Math.floor(Math.max(0, sec) / 60)
        return m < 1 ? "just started" : m < 60 ? "for " + m + " min" : "for " + Math.floor(m / 60) + " h " + String(m % 60).padStart(2, "0")
    }
    // ---------------------------------------------------------- console: de activiteit van dit moment groot in beeld
    // 8 = activiteit, 9 = weer, 11 = programma op de voorgrond
    readonly property var vormen: ({
        spel: { rug: [1, 8, 0], los: [6, 9, 10, 2] }, ai: { rug: [1, 8, 11], los: [6, 0, 2] },
        druk: { rug: [0, 8, 6], los: [1, 2, 4] }, laden: { rug: [3, 8, 6], los: [4, 0, 1] },
        muziek: { rug: [6, 8, 9], los: [0, 1, 2] }, app: { rug: [1, 8, 0], los: [6, 2, 3, 4] } })
    property string modus: ""              // "" = gewone opstelling
    property string wens: ""; property real wensOp: 0; property real modusOp: 0
    property string kaartModus: ""         // wat er in de grote cirkel staat; wisselt halverwege de overgang
    property var kaart: ({})
    property real kaartZicht: 1
    property real focA1: 0; property real focA2: 0; property real ffoc: 0
    property real over: 1                  // voortgang van de overgang, 1 = klaar
    property string effect: "boog"
    property var van: []; property var volgorde: []
    function wat() {
        if (spel) return "spel"
        if (!d) return ""
        if (aiBezig) return "ai"
        if (d.cpu && d.cpu.pct > (modus === "druk" ? 45 : 70)) return "druk"
        if (d.net && d.net.down > (modus === "laden" ? 2e6 : 6e6)) return "laden"
        if (muziek) return "muziek"
        return actief && actief.nu ? "app" : ""
    }
    // pas wisselen als iets even aanhoudt, anders springt het scherm bij elk kort piekje om
    function kiesModus() {
        if (rustig) return
        const w = wat(), n = Date.now() / 1000
        if (w !== wens) { wens = w; wensOp = n }
        if (w === modus || over < 1) return
        const snel = w === "spel"
        const nodig = w === "" || w === "app" ? (modus === "" || modus === "app" ? 20 : 6) : { spel: 0, ai: 2, druk: 15, laden: 10, muziek: 4 }[w]
        if (n - wensOp < nodig) return
        if (!snel && n - modusOp < 15) return
        wissel(w)
    }
    function wissel(w) {
        van = toon.map((c, i) => er[i] > 0.05 ? { x: c.x, y: c.y, r: c.r } : null)
        effect = Overgang.kies(w === "" ? "" : w, geweest); geweest = geweest.concat([effect]).slice(-5)
        kant = Math.random() < 0.5 ? -1 : 1; zaadje = Math.random() * 100; ringZaad = Math.floor(Math.random() * 60); zwAan = false; golfOp = -100
        wijzen = wijzen.map((x, i) => er[i] > 0 && er[i] < 1 || i === evWie && t - evStart < 3.4 ? x : Math.floor(Math.random() * 6))
        modus = w; modusOp = Date.now() / 1000
        if (w !== "" && kaartModus === "") { kaartModus = w }
        ververs()
        const vorm = vormen[w], rug = vorm ? (kant > 0 ? vorm.rug : vorm.rug.slice().reverse()) : null
        wil = wensen()
        ketting = Zwerf.ketting(rustig, aantal, rug)
        plaats = plaats.map((c, i) => { const r = maat(i); return { x: c.x, y: c.y, r: r, w: r } })
        plaats = Zwerf.schakel(plaats, ketting, 0.001, { n: aantal, vak: vrijVak, wil: wil, er: wil.map(x => x ? 1 : 0) })
        const eerst = vorm ? [8].concat(vorm.rug.filter(i => i !== 8), vorm.los) : ketting.rug.slice()
        for (let i = 0; i < aantal; i++) if (eerst.indexOf(i) < 0) eerst.push(i)
        volgorde = eerst
        ombouwen = volgorde.filter(i => i < aantal)
        maatTot = t + tussen(28, 45); over = 0
    }
    // ---------------------------------------------------------- afwisseling
    readonly property var vrijVak: rustig ? [0, 0, 790, 118] : [0, 916, 262, 1080]
    property var geweest: []; property int kant: 1; property real zaadje: 1; property int ringZaad: 0
    property var gedaantes: Array.from({ length: 13 }, () => Math.floor(Math.random() * 9973))      // ontwerp per cirkel
    property var wijzen: Array.from({ length: 13 }, () => Math.floor(Math.random() * 6))            // hoe hij uit elkaar valt
    property var ombouwen: []             // krijgen tijdens deze overgang om de beurt een nieuw ontwerp
    property bool zwAan: false; property real zwOp: 0; property real golfOp: -100; property real golfX: 0
    function nieuw(i) { const n = gedaantes.slice(); n[i] = Math.floor(Math.random() * 9973); gedaantes = n }
    function zwaaiVan(wie) { return zwAan ? 360 * zacht((t - zwOp - wie * 0.16) / 2.6) : 0 }
    // in rust gebeurt er om de zoveel tijd iets, en steeds iets anders
    function gebeurtenis() {
        const k = Math.random(); evVolgende = t + 11 + Math.random() * 10
        if (k < 0.24 && Date.now() / 1000 - modusOp > 60) { wissel(modus); return }              // de hele ketting legt zich opnieuw
        if (k < 0.42) { golfOp = t; golfX = Math.random() < 0.5 ? 0 : 1920; return }             // een rimpeling door alle cirkels
        if (k < 0.58) { zwOp = t; zwAan = true; return }                                         // alle sloten draaien door
        let n = Math.floor(Math.random() * aantal)                                               // een cirkel valt uit elkaar en komt anders terug
        for (let q = 0; q < aantal && (n === evWie || er[n] < 0.9); q++) n = (n + 1) % aantal
        const wz = wijzen.slice(); wz[n] = (wz[n] + 1 + Math.floor(Math.random() * 5)) % 6; wijzen = wz
        evWie = n; evStart = t; evKeer++; ombouwOp = t + 1
    }
    property real ombouwOp: -1
    function wensen() {
        if (rustig) return [!!weer, !!weer, !!weer, !!weer, true, !!actief, !!muziek, false, false, false, false, false, false]
        const uit = new Array(13).fill(false), vorm = vormen[modus]
        if (!vorm) { for (let i = 0; i < 7; i++) uit[i] = true; uit[7] = !!ai; return uit }
        for (const i of vorm.rug.concat(vorm.los)) uit[i] = i === 9 ? !!weer : i === 10 ? false : i === 11 ? !!actief : true
        return uit
    }
    // inhoud van de grote cirkel; is de activiteit net voorbij, dan blijft de laatste stand staan tot hij weg is
    function ververs() {
        const m = kaartModus, n = nu.getTime() / 1000, sinds = x => duur(n - x)
        let k = null
        if (m === "spel" && spel) k = { kop: "NOW PLAYING", groot: spel.naam, maat: spel.naam.length > 22 ? 27 : 34, beeld: spel.beeld || "", icoon: spel.beeld ? "" : actief && actief.nu ? actief.icoon : "applications-games", r1: sinds(spel.sinds), r2: d.gpu ? "graphics card " + Math.round(d.gpu.pct) + "%" : "", a1: d.gpu ? d.gpu.pct / 100 : 0, a2: d.cpu ? d.cpu.pct / 100 : 0 }
        else if (m === "ai" && ai) k = { kop: "LOCAL AI", groot: aiBezig ? "Thinking" : "Ready", maat: 54, beeld: "", icoon: "", r1: ai.model, r2: ai.vram > 0 ? getal(ai.vram) + " GB video memory" : "", a1: d.gpu ? klem(ai.vram / d.gpu.vram_tot) : 0, a2: d.gpu ? d.gpu.pct / 100 : 0 }
        else if (m === "druk" && d && d.cpu) { const p = d.procs && d.procs[0]; k = { kop: "WORKING HARD", groot: p ? p.naam : "Processor", maat: p && p.naam.length > 16 ? 28 : 38, beeld: "", icoon: "", r1: p ? getal(p.pct.toFixed(0)) + "% of the processor" : "", r2: cpuRegel, a1: d.cpu.pct / 100, a2: -1 } }
        else if (m === "laden" && d && d.net) k = { kop: "DOWNLOADING", groot: snelheid(d.net.down), maat: 56, beeld: "", icoon: "", r1: actief && actief.nu ? actief.naam : "", r2: d.schijven[0].vrij > 0 ? schijfRuimte(d.schijven[0].vrij) : "", a1: logschaal(d.net.down, 1.25e8), a2: -1 }
        else if (m === "muziek" && muziek) k = { kop: "LISTENING TO", groot: muziek.titel, maat: muziek.titel.length > 24 ? 25 : 32, beeld: muziek.hoes || "", icoon: muziek.hoes ? "" : "audio-x-generic", r1: muziek.artiest, r2: "", a1: muziek.duur > 0 ? klem((muziek.positie + n - muziek.op) / muziek.duur) : 0, a2: -1 }
        else if (m === "app" && actief) k = { kop: actief.nu ? "WORKING IN" : "LAST USED", groot: actief.naam, maat: 38, beeld: "", icoon: actief.icoon, r1: sinds(actief.sinds), r2: "", a1: ((n - actief.sinds) / 3600) % 1, a2: -1 }
        if (k) kaart = k
    }
    onDChanged: { kiesModus(); ververs() }
    onNuChanged: ververs()
    onActiefChanged: ververs()
    ListModel { id: appModel }
    onAppsChanged: {
        const wil = {}, ic = {}
        for (const a of apps) { wil[a.id] = a; ic[a.id] = a.icoon }
        for (const k in appIcoon) if (!(k in ic)) ic[k] = appIcoon[k]
        appIcoon = ic
        const had = {}
        for (let i = 0; i < appModel.count; i++) { const a = appModel.get(i).appId; had[a] = true; appModel.setProperty(i, "weg", !(a in wil)) }
        const eerste = appModel.count === 0
        for (const a of apps) if (!(a.id in had)) { appModel.append({ appId: a.id, weg: false }); if (!eerste) { gestart = a.id; gestartOp = t } }
    }
    function ruimApp(id) { for (let i = 0; i < appModel.count; i++) if (appModel.get(i).appId === id && appModel.get(i).weg) { appModel.remove(i); return } }

    // vloeiende waarden
    property var kern: new Array(16).fill(0)
    property matrix4x4 kernM
    property real cpu: 0; property real cput: 0; property real gpu: 0; property real gput: 0; property real vram: 0
    property real mem: 0; property real swap: 0; property real down: 0; property real up: 0; property real io: 0
    property real schijf1: 0; property real schijf2: 0; property real upd: 0
    property real fcpu: 0; property real fgpu: 0; property real fnet: 0; property real fmem: 0; property real fio: 0; property real fupd: 0

    function logschaal(b, top) { return Math.min(1, Math.log(1 + b / 2e4) / Math.log(1 + top / 2e4)) }
    function symbool(i) { return i + "-symbolic" }
    function klem(x) { return Math.max(0, Math.min(1, x)) }
    function zacht(x) { x = klem(x); return x * x * (3 - 2 * x) }
    property int evWie: -1; property int evKeer: 0; property real evStart: -10; property real evVolgende: 9
    // 0 = in elkaar, 1 = uit elkaar
    function uitVan(wie, na) { return uitRuw(wie, na) * tempo }      // bij pauze landen losse delen eerst
    function uitRuw(wie, na) {
        let u = 1 - klem((intro - na) / 2.4)
        if (wie === evWie) { const e = t - evStart; if (e < 3.4) u = Math.max(u, e < 1.1 ? e / 1.1 : e < 1.7 ? 1 : 1 - (e - 1.7) / 1.6) }
        if (wie >= 0) u = Math.max(u, 1 - er[wie])
        return klem(u)
    }
    // ---------------------------------------------------------- zwerven (zie zwerf.js)
    // rustig: 0-2 dagen, 3 weer, 4 klok, 5 bezig met, 6 muziek.  console: 0-5 meters, 6 klok, 7 lokale modellen
    readonly property int klokNr: rustig ? 4 : 6
    readonly property int aantal: rustig ? 8 : 13
    property var plaats: Zwerf.start(rustig)
    property var toon: plaats             // waar ze nu echt staan, ook tijdens de briefing
    property var er: [1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0]          // 0 = weg, 1 = in beeld
    property var erin: [true, true, true, true, true, true, true, true, false, false, false, false, false]
    property var druk: new Array(13).fill(false)
    readonly property var zij: [[1500,180,108],[1770,275,108],[1620,520,108],[285,800,155],[275,365,185],[1770,770,112],[1500,862,112],[560,915,92]]
    function tussen(a, b) { return a + Math.random() * (b - a) }
    function maat(i) {
        if (rustig) return i < 3 ? tussen(106, 120) : i === 3 ? tussen(146, 170) : i === 4 ? tussen(192, 222) : i === 7 ? tussen(116, 128) : tussen(134, 152)
        const vorm = vormen[modus]
        if (vorm) return i === 8 ? tussen(228, 242) : i === 11 ? tussen(176, 186) : vorm.rug.indexOf(i) >= 0 ? tussen(152, 168) : i === 6 ? tussen(130, 140) : tussen(112, 122)
        if (i === 6) return tussen(162, 192)
        const rug = i < 2 || i === 7                       // schakel van de ketting, of een kleintje dat erlangs rolt
        return druk[i] ? (rug ? tussen(180, 194) : tussen(142, 150)) : rug ? tussen(136, 164) : tussen(110, 124)
    }
    // wat belangrijk is wordt groot; met speling zodat het niet heen en weer springt
    function weeg() {
        if (rustig || !d || !d.cpu) return
        const v = druk, h = (i, x, aan, uit_) => x > (v[i] ? uit_ : aan)
        const n = [h(0, cpu, 0.4, 0.25), h(1, gpu, 0.55, 0.4), h(2, mem, 0.85, 0.78), h(3, Math.max(d.net.down, d.net.up), 4e6, 1.5e6),
                   h(4, d.io.lees + d.io.schrijf, 1.5e8, 5e7), false, false, aiBezig, false, false, false, false, false]
        if (n.some((x, i) => x !== v[i])) { druk = n; plaats = plaats.map((c, i) => n[i] === v[i] || modus !== "" ? c : Object.assign({}, c, { w: maat(i) })) }
    }
    property var wil: erin
    function aanwezig(dt) {
        if (d) wil = wensen()
        let n = er
        for (let i = 0; i < aantal; i++) {
            const doel = wil[i] && (!ketting || !ketting.g || ketting.g[i] > 0.7) && (over > 0.3 || er[i] > 0.05) ? 1 : 0        // eerst maakt de ketting plaats
            if (n[i] !== doel) { if (n === er) n = er.slice(); n[i] = doel > n[i] ? Math.min(1, n[i] + dt / 2.2) : Math.max(0, n[i] - dt / 1.8) }
        }
        if (n !== er) er = n
    }
    // een ketting van in elkaar gehaakte cirkels; de kleinere rollen erlangs (zie zwerf.js)
    property var ketting: null
    property real maatTot: 0
    property var knopen: []
    function zwerf(dt) {
        if (briefing || nadruk > 0) return
        if (!ketting) ketting = Zwerf.ketting(rustig, aantal)
        if (t > maatTot) { maatTot = t + tussen(28, 45); plaats = plaats.map((c, i) => Object.assign({}, c, { w: maat(i) })) }
        const o = { n: aantal, vak: vrijVak, wil: wil, er: er }
        let p = plaats
        const n = Math.max(1, Math.ceil(dt / 0.05))
        for (let k = 0; k < n; k++) p = Zwerf.schakel(p, ketting, dt / n, o)
        plaats = p
        knopen = Zwerf.knopen(p, ketting, er)
    }
    // tijdens de briefing draait alles met een boog om het midden naar de zijkant, daarna weer terug
    function plaatsen() {
        if (over < 1) {
            const n = Overgang.stand(effect, van, plaats, over, volgorde, kant, zaadje)
            // wat verdwijnt blijft op zijn plek hangen en valt daar uit elkaar
            for (let i = 0; i < aantal; i++) if (!wil[i] && van[i]) n[i] = van[i]
            toon = n
            return
        }
        const g = t - golfOp
        if (nadruk <= 0 && g >= 0 && g < 4.2) {
            toon = plaats.map(c => { const u = klem((g - Math.abs(c.x - golfX) / 1920 * 2.4) / 1.7), b = Math.sin(Math.PI * u) * Math.sin(Math.PI * u); return { x: c.x, y: c.y - 16 * b, r: c.r * (1 + 0.09 * b) } })
            return
        }
        if (nadruk <= 0 || !rustig) { if (toon !== plaats) toon = plaats; return }
        const z = zacht(nadruk), n = []
        for (let i = 0; i < aantal; i++) {
            const a = plaats[i], b = zij[i], h1 = Math.atan2(a.y - 500, a.x - 960), h2 = Math.atan2(b[1] - 500, b[0] - 960)
            const l1 = Math.hypot(a.x - 960, a.y - 500), l2 = Math.hypot(b[0] - 960, b[1] - 500)
            let v = h2 - h1; while (v > Math.PI) v -= 2 * Math.PI; while (v < -Math.PI) v += 2 * Math.PI
            const h = h1 + v * z, l = l1 + (l2 - l1) * z
            n.push({ x: 960 + l * Math.cos(h), y: 500 + l * Math.sin(h), r: a.r + (b[2] - a.r) * z })
        }
        toon = n
    }
    function zichtNa(sec) { return zacht((intro - sec) / 2.4) }
    function snelheid(b) {
        if (b >= 1e6) return (b / 1e6).toFixed(b >= 1e7 ? 0 : 1) + " MB/s"
        return Math.round(b / 1e3) + " kB/s"
    }
    function getal(x) { return x === null || x === undefined ? "–" : String(x) }
    function schijfRuimte(gb) { return gb >= 1000 ? (gb / 1000).toFixed(1) + " TB free" : gb + " GB free" }
    readonly property string cpuRegel: { const c = d ? d.cpu : null, l = []; if (c && c.temp) l.push(c.temp + " °C"); if (c && c.ghz) l.push(getal(c.ghz) + " GHz"); return l.join("  ·  ") }
    function aan(sec) { const u = Math.floor(sec / 3600); return u >= 24 ? Math.floor(u / 24) + "d " + u % 24 + "h" : u + "h " + String(Math.floor(sec / 60) % 60).padStart(2, "0") + "m" }

    function tik() {
        // Tijd per beeld: niet de losse meting (hele milliseconden, dus schokkerig), maar het gemiddelde
        // schermritme, dat zachtjes gelijk blijft lopen met de echte klok.
        const n = Date.now(), ruw = n - vorig
        vorig = n
        let ms = ruw
        if (loopt && ruw < 120 && Math.abs(n - vlot) < 200) {
            if (ruw < 1.8 * per + 2) { per += (ruw - per) * 0.02; ms = per } else ms = Math.round(ruw / per) * per
            ms = Math.max(0, ms + (n - vlot - ms) * 0.04)
            vlot += ms
        } else vlot = n
        // tijd voor de cijfers (dt) en voor de beweging (db): gemiste beelden worden nooit met een sprong ingehaald
        const dt = Math.min(1.2, ms / 1000), stap = Math.min(dt, 2 * per / 1000)
        if (loopt && intro > 8 && over >= 1 && (traag || tempo > 0.5)) {
            haper = haper * Math.exp(-ruw / 1500) + (ruw > (traag ? 130 : Math.max(2.5 * per, 35)) ? 1 : 0)
            if (haper > 3) { haper = 0; hapert = true; haperTot = n + 20000 }
        }
        if (hapert && n > haperTot) hapert = false
        const tdoel = pauze ? 0 : traag && over >= 1 ? 0.33 : 1
        tempo = tempo > tdoel ? Math.max(tdoel, tempo - stap / 1.3) : Math.min(tdoel, tempo + stap / 2.5)
        if (over < 1) over = Math.min(1, over + stap / (Overgang.DUUR[effect] || 3.4))
        while (ombouwen.length && over > 0.62 - 0.5 * ombouwen.length / aantal) { nieuw(ombouwen[0]); ombouwen = ombouwen.slice(1) }
        if (ombouwOp > 0 && t > ombouwOp) { ombouwOp = -1; nieuw(evWie) }
        if (zwAan && t - zwOp > 5) zwAan = false
        if (kaartModus !== modus && modus !== "") {        // andere activiteit: tekst eerst weg, dan de nieuwe erin
            kaartZicht = Math.max(0, kaartZicht - stap / 0.8)
            if (kaartZicht === 0) { kaartModus = modus; ververs() }
        } else kaartZicht = Math.min(1, kaartZicht + stap / 0.8)
        if (modus === "" && kaartModus !== "" && er[8] < 0.01) kaartModus = ""
        const db = stap * zacht(tempo)
        if (pauze) bt = -1
        if (Math.floor(n / 1000) !== seconden) { seconden = Math.floor(n / 1000); nu = new Date(n); zone = nu.getTimezoneOffset() * 60 }
        if (loopt || nu.getSeconds() < 2) dag = (vlot / 1000 - zone) % 86400      // in pauze alleen per minuut
        t += db
        if (intro < 60) intro = Math.min(60, intro + (loopt ? stap : dt))      // daarna hoeft er niets meer mee te rekenen
        if (bt >= 0 && over >= 1) { bt += dt; if (bt > briefingDuur) bt = -1 }
        const nd = briefing && over >= 1 && bt < briefingDuur - 1.2 ? 1 : 0
        nadruk = nd > nadruk ? Math.min(1, nadruk + dt / 2.2) : Math.max(0, nadruk - dt / 2.2)
        if (t > evStart + 3.4 && intro > 6 && !briefing && nadruk <= 0 && !traag && !pauze && over >= 1 && !zwAan && t > golfOp + 4.2 && t > evVolgende) gebeurtenis()
        if (db > 0) { weeg(); aanwezig(stap); zwerf(db) }
        plaatsen()
        if (rustig) return
        if (!d || !d.cpu) return
        const k = 1 - Math.exp(-dt * 3.2), kl = 1
        const naar = (oud, doel) => oud + ((doel || 0) * kl - oud) * k
        cpu = naar(cpu, d.cpu.pct / 100)
        cput = naar(cput, d.cpu.temp / 100)
        const m = kern
        for (let i = 0; i < 16; i++) m[i] = naar(m[i], (d.cpu.kernen[i] || 0) / 100)
        // GLSL leest kolommen; matrix4x4 krijgt rijen
        kernM = Qt.matrix4x4(m[0], m[4], m[8], m[12], m[1], m[5], m[9], m[13], m[2], m[6], m[10], m[14], m[3], m[7], m[11], m[15])
        if (d.gpu) { gpu = naar(gpu, d.gpu.pct / 100); gput = naar(gput, d.gpu.temp / 100); vram = naar(vram, d.gpu.vram_pct / 100) }
        mem = naar(mem, d.mem.pct / 100); swap = naar(swap, d.mem.swap / 100)
        down = naar(down, logschaal(d.net.down, 1.25e8)); up = naar(up, logschaal(d.net.up, 1.25e8))
        io = naar(io, logschaal(d.io.lees + d.io.schrijf, 3e9))
        schijf1 = naar(schijf1, d.schijven.length > 0 ? d.schijven[0].pct / 100 : 0)
        schijf2 = naar(schijf2, d.schijven.length > 1 ? d.schijven[1].pct / 100 : 0)
        upd = naar(upd, (d.uptime / 86400) % 1)
        fcpu += db * (0.8 + 4 * cpu); fgpu += db * (0.8 + 4 * gpu); fmem += db * (0.8 + mem)
        fnet += db * (0.8 + 4 * Math.max(down, up)); fio += db * (0.8 + 4 * io)
        fupd += db * 0.8
        focA1 = naar(focA1, kaart.a1); focA2 = kaart.a2 < 0 ? -1 : naar(Math.max(0, focA2), kaart.a2)
        ffoc += db * (modus === "ai" ? 3 : modus === "spel" ? 1 + 2 * gpu : modus === "muziek" ? 1.6 : 1)
    }
    // Elk scherm loopt op zijn eigen ritme (165 en 60 Hz). Qt's eigen animatieklok doet dat niet zodra er meer
    // vensters zijn: die tikt dan vast 62,5 keer per seconde. Daarom: beeld getoond -> volgende beeld aanvragen,
    // en vlak voor het tekenen de beweging bijwerken.
    readonly property var venster: s.Window.window
    Connections {
        target: s.venster; enabled: s.loopt
        // naast een game slaat hij elk tweede beeld over; niets veranderd = niets te tekenen
        function onAfterAnimating() { if (!(s.traag && s.over >= 1 && Date.now() - s.vorig < 27)) s.tik() }
        function onFrameSwapped() { if (s.loopt) { if (s.traag && s.over >= 1) adem.restart(); else s.venster.update() } }
    }
    Timer { id: adem; interval: 21; onTriggered: if (s.venster) s.venster.update() }        // naast een game: ongeveer 30 beelden per seconde
    Timer {     // aanzwengelen als het stilviel (net zichtbaar geworden, scherm aan)
        interval: 700; running: s.loopt; repeat: true; triggeredOnStart: true
        onTriggered: if (s.venster && Date.now() - s.vorig > 500) s.venster.update()
    }
    Timer { interval: 2000; running: s.rust < 2 && !s.loopt; repeat: true; triggeredOnStart: true; onTriggered: s.tik() }

    // ---------------------------------------------------------- begroeting (rustige versie), een keer per start
    // bladen: 0 groet, 1 weer, 4 pc
    property bool gegroet: false
    function startBriefing(bladen) { lijst = bladen; bt = 0 }
    Timer {
        interval: 9000; repeat: true; running: s.rustig && s.groet && !s.gegroet && !s.test && s.rust === 0
        onTriggered: if (s.d && !s.pauze) { s.gegroet = true; s.startBriefing(s.weer ? [[0, 5], [1, 6], [4, 6]] : [[0, 5], [4, 6]]) }
    }
    Component.onCompleted: { vorig = Date.now(); erin = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12].map(i => i < (rustig ? 5 : 7)); er = erin.map(x => x ? 1 : 0); plaats = plaats.map((c, i) => Object.assign({}, c, { r: maat(i) })); zwerf(0.001); toon = plaats }
    // nooit half getekend blijven staan als het bureaublad bedekt raakt
    onRustChanged: { if (rust === 2) tempo = 0; if (rust > 0) { intro = Math.max(intro, 60); bt = -1; tik() } }

    readonly property var nl: Qt.locale("en_GB")
    readonly property bool twaalf: /a/i.test(Qt.locale().timeFormat(Locale.ShortFormat))      // 12- of 24-uursklok, zoals het systeem
    readonly property string klokTekst: Qt.formatTime(nu, twaalf ? "h:mm AP" : "HH:mm").replace(/ [AP]M$/i, "")
    readonly property string datumTekst: nl.toString(nu, "dddd d MMMM")
    readonly property var weer: d && d.weer ? d.weer : null
    property bool blauw: false
    readonly property color basis: blauw ? "#cfeeff" : "#ff9d2e"
    // de kleur schuift langzaam mee: rood bij een game, groen als een model denkt
    property color wit: stemming === "spel" ? "#ff5436" : stemming === "ai" ? "#2fd6a8" : basis
    property color cyaan: stemming === "spel" ? "#ffb48c" : stemming === "ai" ? "#b4ffe0" : blauw ? "#35d6f4" : "#ffd27a"
    Behavior on wit { ColorAnimation { duration: 2600 } }
    Behavior on cyaan { ColorAnimation { duration: 2600 } }
    readonly property color letters: blauw ? "#eaf8ff" : "#fff4e0"
    readonly property color bezig: blauw ? "#ffb347" : "#5fdcff"
    function warmteKleur(temp, amber, rood) {
        return temp >= rood ? "#ff4a3d" : temp >= amber ? (blauw ? "#ffb347" : "#ff7038") : cyaan
    }

    // ---------------------------------------------------------- achtergrond (één keer getekend)
    Rectangle { anchors.fill: parent; color: "#020812" }
    // echte opname, heel langzaam zwevend; een nieuwe foto schuift er zacht overheen
    readonly property var dagfoto: foto === "daily" && d && d.kosmos ? d.kosmos : null
    readonly property string fotoBron: dagfoto && !dagfotoMis ? dagfoto.bestand
        : String(Qt.resolvedUrl("../images/ruimte/" + (foto && foto !== "daily" ? foto : rustig ? "kliffen" : "tarantula") + ".jpg"))
    property bool dagfotoMis: false      // geen internet: meegeleverde foto, en later nog eens proberen
    onDagfotoChanged: dagfotoMis = false
    Timer { interval: 600000; running: s.dagfotoMis; onTriggered: s.dagfotoMis = false }
    function fotoFout(bron) { if (dagfoto && String(bron) === dagfoto.bestand) dagfotoMis = true }
    property bool fotoB: false
    onFotoBronChanged: if (fotoBron) { const v = fotoB ? fotoEen : fotoTwee; if (v.source == fotoBron) fotoB = !fotoB; else v.source = fotoBron }
    component Sterren: Image {
        property bool voor
        width: parent.width * 1.05; height: parent.height * 1.05
        x: -parent.width * 0.025 * (1 + Math.sin(s.t * 0.021)); y: -parent.height * 0.025 * (1 + Math.cos(s.t * 0.017))
        fillMode: Image.PreserveAspectCrop; asynchronous: true; smooth: true; sourceSize: Qt.size(Math.ceil(width * Screen.devicePixelRatio), Math.ceil(height * Screen.devicePixelRatio))
        opacity: voor ? 1 - s.donker / 100 : 0; visible: opacity > 0.003      // donkerder maken zonder extra laag over het hele scherm
        Behavior on opacity { NumberAnimation { duration: 5000; easing.type: Easing.InOutQuad } }
        onOpacityChanged: if (opacity === 0 && !voor) source = ""
    }
    Sterren { id: fotoEen; voor: !s.fotoB; onStatusChanged: if (status === Image.Error) s.fotoFout(source); else if (status === Image.Ready && s.fotoB && source == s.fotoBron) s.fotoB = false }
    Sterren { id: fotoTwee; voor: s.fotoB; onStatusChanged: if (status === Image.Error) s.fotoFout(source); else if (status === Image.Ready && !s.fotoB && source == s.fotoBron) s.fotoB = true }
    Image {     // console: tijdens een game schuift het beeld van die game over de sterren
        property string bron: ""
        readonly property string wil: !s.rustig && s.modus === "spel" && s.spel ? s.spel.breed || "" : ""
        onWilChanged: if (wil) bron = wil
        width: parent.width * 1.05; height: parent.height * 1.05
        x: -parent.width * 0.025 * (1 + Math.sin(s.t * 0.021)); y: -parent.height * 0.025 * (1 + Math.cos(s.t * 0.017))
        source: bron; fillMode: Image.PreserveAspectCrop; asynchronous: true; smooth: true
        sourceSize: Qt.size(Math.ceil(width * Screen.devicePixelRatio), Math.ceil(height * Screen.devicePixelRatio))
        onOpacityChanged: if (opacity === 0 && !wil) bron = ""
        opacity: wil && status === Image.Ready ? 0.62 * (1 - s.donker / 100) : 0; visible: opacity > 0.003
        Behavior on opacity { NumberAnimation { duration: 3200; easing.type: Easing.InOutQuad } }
    }
    ShaderEffect {
        anchors.fill: parent
        property real t: s.t % 100000
        property real zicht: 1
        property real maat: 1
        property color kleur: s.wit
        property color accent: s.cyaan
        property size vlakte: Qt.size(width, height)
        fragmentShader: Qt.resolvedUrl("../shaders/hemel.qsb")
    }
    component Achterring: ShaderEffect {
        id: ar
        property real groot: 0; property real maat: 380 * podium.scale * (groot ? 1.55 : 1); property real vak: 2 * (maat * 1.12 + 30)
        property real zicht: 1; property color kleur: s.wit; property color accent: s.cyaan
        property real zaad: 0; property real wis: 1; readonly property int doel: s.ringZaad
        onDoelChanged: ruil.restart()
        SequentialAnimation {
            id: ruil
            NumberAnimation { target: ar; property: "wis"; to: 0; duration: 1500 }
            ScriptAction { script: ar.zaad = ar.doel }
            NumberAnimation { target: ar; property: "wis"; to: 1; duration: 2500 }
        }
        width: vak; height: vak; anchors.centerIn: parent; opacity: s.zichtNa(0) * wis
        layer.enabled: true; layer.smooth: true
        fragmentShader: Qt.resolvedUrl("../shaders/woord.qsb")
    }
    Achterring { rotation: -s.t * 0.045 * 180 / Math.PI % 360 }
    Achterring { groot: 1; rotation: s.t * 0.03 * 180 / Math.PI % 360 }

    // ---------------------------------------------------------- podium 1920x1080, geschaald
    Item {
        id: podium
        width: 1920; height: 1080
        anchors.centerIn: parent
        scale: Math.min(parent.width / 1920, parent.height / 1080)

        Item {
            id: console_
            anchors.fill: parent
            visible: !s.rustig

            component W: Wijzer {
                property int wie
                readonly property var pl: s.toon[wie] || ({ x: 0, y: 0, r: 1 })
                readonly property real r: pl.r
                visible: s.er[wie] > 0.01
                cx: pl.x; cy: pl.y; scale: r / straal
                kleur: s.wit; accent: s.cyaan; tekst: s.letters
                gedaante: s.gedaantes[wie]; wijze: s.wijzen[wie]; zwaai: s.zwaaiVan(wie)
                uit: s.uitVan(wie, 0.3 + wie * 0.28); keer: s.evWie === wie ? s.evKeer : 0
                zicht: s.zichtNa(1.2 + wie * 0.28); kern_: s.er[wie]; vaag: s.er[wie] < 1 ? 1 : 0.45
            }
            W {
                id: wCpu; wie: 0; zaad: 2; straal: 222; shader: "kernen"; fase: s.fcpu; a1: s.cpu; a2: s.cput; kern: s.kernM; letter: 72
                titel: "PROCESSOR"; groot: Math.round(s.cpu * 100); eenheid: "%"
                sub: s.cpuRegel
                accent: s.warmteKleur(s.cput * 100, 82, 90)
            }
            W {
                id: wGpu; wie: 1; zaad: 4; straal: 218; fase: s.fgpu; a1: s.gpu; a2: s.vram; letter: 72
                titel: "GRAPHICS"; groot: s.d && !s.d.gpu ? "–" : Math.round(s.gpu * 100); eenheid: s.d && !s.d.gpu ? "" : "%"
                sub: !s.d ? "" : !s.d.gpu ? "no data" : [s.d.gpu.temp > 0 ? s.d.gpu.temp + " °C" : "", s.d.gpu.watt > 0 ? s.d.gpu.watt + " W" : ""].filter(x => x).join("  ·  ")
                sub2: s.d && s.d.gpu ? s.getal(s.d.gpu.vram) + " / " + s.d.gpu.vram_tot + " GB" : ""
                accent: s.warmteKleur(s.gput * 100, 78, 86)
            }
            W {
                id: wMem; wie: 2; zaad: 3; straal: 130; fase: s.fmem; a1: s.mem; a2: s.swap; letter: 46
                titel: "MEMORY"; groot: Math.round(s.mem * 100); eenheid: "%"
                sub: s.d && s.d.mem ? s.getal(s.d.mem.gb) + " / " + s.d.mem.tot + " GB" : ""
                accent: s.mem > 0.92 ? "#ff4a3d" : s.cyaan
            }
            W {
                id: wNet; wie: 3; zaad: 5; straal: 130; fase: s.fnet; a1: s.down; a2: s.up; letter: 25
                titel: "NETWORK"; groot: s.d && s.d.net ? "↓ " + s.snelheid(s.d.net.down) : "–"
                sub: s.d && s.d.net ? "↑ " + s.snelheid(s.d.net.up) : ""
            }
            W {
                id: wSchijf; wie: 4; zaad: 6; straal: 132; fase: s.fio; a1: s.schijf1; a2: s.schijf2; letter: 25
                titel: "DISKS"; groot: s.d && s.d.io ? s.snelheid(s.d.io.lees + s.d.io.schrijf) : "–"
                sub: s.d && s.d.schijven && s.d.schijven[0] && s.d.schijven[0].vrij > 0 ? s.schijfRuimte(s.d.schijven[0].vrij) : ""
                accent: Math.max(s.schijf1, s.schijf2) > 0.93 ? "#ff4a3d" : s.cyaan
            }
            W {
                wie: 5; zaad: 7; straal: 130; fase: s.fupd; a1: s.upd; letter: 36
                titel: "UPTIME"; groot: s.d ? s.aan(s.d.uptime) : "–"
                sub: s.d ? (s.d.os.length > 18 ? s.d.os.slice(0, 17) + "…" : s.d.os) : ""
            }
            W {
                id: wAi; wie: 7; zaad: 8; straal: 140; letter: 30
                fase: s.t * (s.aiBezig ? 4 : 0.8) % 100000
                a1: s.ai && s.d.gpu ? s.klem(s.ai.vram / s.d.gpu.vram_tot) : 0
                readonly property string st: s.ai ? s.ai.status : "uit"
                titel: "LOCAL AI"
                groot: s.aiBezig ? "Thinking" : st === "geladen" ? "Ready" : st === "rust" ? "Asleep" : "Off"
                sub: !s.ai ? "" : s.ai.model ? (s.ai.model.length > 19 ? s.ai.model.slice(0, 18) + "…" : s.ai.model) : "Ollama"
                sub2: !s.ai ? "" : s.ai.vram > 0 ? s.getal(s.ai.vram) + " GB video memory" : ""
            }
            // drukste programma's, zoals in btop
            Rectangle { x: 48; y: 916; width: 214; height: 77; radius: 14; color: "#020812"; opacity: 0.5 * s.zichtNa(2.4) }
            Column {
                x: 60; y: 924; width: 190; spacing: 3; opacity: s.zichtNa(2.4)
                Repeater {
                    model: 3        // vast aantal: anders wordt de lijst elke seconde opnieuw opgebouwd
                    Item {
                        id: pr
                        required property int index
                        readonly property var p: s.d && s.d.procs && s.d.procs[index] || null
                        width: 190; height: 18; visible: !!p
                        Tekst { anchors.horizontalCenter: undefined; width: 138; elide: Text.ElideRight; horizontalAlignment: Text.AlignLeft; text: pr.p ? pr.p.naam : ""; font.pixelSize: 13; opacity: 0.95 }
                        Tekst { anchors.horizontalCenter: undefined; anchors.right: parent.right; text: pr.p ? s.getal(pr.p.pct.toFixed(1)) + "%" : ""; font.pixelSize: 13; color: s.cyaan }
                    }
                }
            }
        }

        // -------------------------------------------------- klok, tevens briefingscherm
        Item {
            id: klok
            readonly property real maat: straal / 0.40
            property real straal: s.toon[s.klokNr].r
            property real cx: s.toon[s.klokNr].x
            property real cy: s.toon[s.klokNr].y
            x: cx - maat / 2; y: cy - maat / 2
        }
        ShaderEffect {
            width: klok.maat; height: klok.maat; x: klok.x; y: klok.y
            property real zicht: s.zichtNa(0.2)
            property real maat: klok.maat
            property color kleur: s.wit
            property color accent: s.cyaan
            property real seconde: s.dag % 60
            property real minuut: s.dag % 3600 / 60
            property real uur: s.dag % 43200 / 3600
            fragmentShader: Qt.resolvedUrl("../shaders/klok.qsb")
        }
        Wijzer {
            klok: true; zaad: 1; cx: klok.cx; cy: klok.cy; straal: 225; scale: klok.straal / 225; fase: s.t; kleur: s.wit
            gedaante: s.gedaantes[s.klokNr]; wijze: s.wijzen[s.klokNr]; zwaai: s.zwaaiVan(s.klokNr)
            uit: s.uitVan(s.klokNr, 0); keer: s.evWie === s.klokNr ? s.evKeer : 0; zicht: s.zichtNa(0)
        }
        Rectangle {
            width: klok.straal * 1.36; height: klok.straal * 0.98; radius: height / 2; x: klok.cx - width / 2; y: klok.cy - height / 2
            color: "#060a12"; opacity: 0.9 * s.zichtNa(0.6)
        }
        // losse manen die met sprongen rond de tandwielen reizen
        component Maan: Item {
            id: mn
            property real cx; property real cy; property real baan; property real begin; property real per: 6; property real stap: 50
            property real straal; property real zaad
            readonly property real u: s.t / per
            readonly property real a: (begin + stap * (Math.floor(u) + s.zacht((u % 1) * 2.6))) * Math.PI / 180
            x: cx + Math.sin(a) * baan; y: cy - Math.cos(a) * baan
            Deel { soort: 4; nr: 2; straal: mn.straal; zaad: mn.zaad; dik: 2.4; kleur: s.wit; r3: (s.t * 1.1) % (2 * Math.PI); uit: s.uitVan(-2, 1.5); zicht: s.zichtNa(1.5); vaag: 0.8 }
        }
        Maan { visible: !s.rustig; cx: klok.cx; cy: klok.cy; baan: klok.straal * 1.02 + 25; begin: 10; straal: 25; zaad: 21 }
        Maan { cx: klok.cx; cy: klok.cy; baan: klok.straal * 1.02 + 15; begin: 190; straal: 15; zaad: 22; per: 4.5; stap: -70 }
        // scharniertjes waar twee cirkels in elkaar haken
        Repeater {
            model: s.rustig ? 22 : 42
            Item {
                id: kn
                required property int index
                readonly property var k: s.knopen[index] || [0, 0, 0]
                readonly property real kracht: k[2] * Math.max(0, 1 - s.nadruk * 4) * s.klem((s.over - 0.88) * 8.4) * s.zichtNa(2.2)
                z: s.nadruk > 0 ? 0 : 1; visible: kracht > 0.01; opacity: kracht; x: k[0]; y: k[1]
                Rectangle { anchors.centerIn: parent; width: 30; height: 30; radius: 15; color: "#060a12"; opacity: 0.8 }
                Deel { soort: 4; nr: 1; straal: 14; zaad: 30 + kn.index; dik: 2.2; kleur: s.wit; r3: kn.visible ? (s.t * (kn.index % 2 ? 0.9 : -0.9) + kn.index) % (2 * Math.PI) : 0 }
            }
        }
        Column {
            id: klokInhoud
            x: klok.cx - width / 2; y: klok.cy - height / 2; width: 330
            scale: klok.straal / 215
            opacity: s.zichtNa(0.6)
            Tekst { text: s.klokTekst; font.pixelSize: 86; font.weight: Font.Light }
            Tekst { text: s.datumTekst; font.pixelSize: 19; opacity: 0.9 }
        }

        // -------------------------------------------------- rustig: open programma's rijden op de rand van de klok
        Repeater {
            model: s.rustig ? appModel : null
            Item {
                id: am
                z: s.nadruk > 0 ? 0 : 2          // niet achter de buurcirkel verdwijnen
                required property string appId
                required property bool weg
                required property int index
                readonly property bool nu: !!s.actief && s.actief.nu && s.actief.id === appId
                property real uit: 1
                Behavior on uit { NumberAnimation { duration: 1900; easing.type: Easing.InOutCubic; onRunningChanged: if (!running && am.weg) s.ruimApp(am.appId) } }
                Component.onCompleted: uit = 0
                onWegChanged: uit = weg ? 1 : 0
                property real plek: index * 360 / Math.max(1, appModel.count)
                Behavior on plek { NumberAnimation { duration: 1500; easing.type: Easing.InOutQuad } }
                readonly property real u: s.t / 5
                readonly property real a: (plek + 24 * (Math.floor(u) + s.zacht((u % 1) * 2.4)) + uit * 150) * Math.PI / 180
                readonly property real baan: klok.straal * 1.11 + uit * 620
                x: klok.cx + Math.sin(a) * baan; y: klok.cy - Math.cos(a) * baan
                opacity: (1 - uit) * s.zichtNa(1.8)
                scale: (nu ? 1.3 : 1) * klok.straal / 225
                Behavior on scale { NumberAnimation { duration: 500 } }
                Rectangle { anchors.centerIn: parent; width: 64; height: 64; radius: 32; color: s.wit; opacity: am.nu ? 0.28 : 0.12 }
                Rectangle { anchors.centerIn: parent; width: 52; height: 52; radius: 26; color: "#0a0d14"; border.width: am.nu ? 3 : 2; border.color: am.nu ? s.cyaan : s.wit }
                Kirigami.Icon { anchors.centerIn: parent; width: 30; height: 30; source: s.appIcoon[am.appId] || "application-x-executable" }
            }
        }

        // -------------------------------------------------- rustig: weer, bezigheid en muziek
        Repeater {
            model: s.rustig && s.weer ? Math.max(0, Math.min(3, s.weer.dagen.length - 1)) : 0
            Bol {
                id: dagje
                required property int index
                readonly property var modelData: s_.weer && s_.weer.dagen[index + 1] || ({ dag: "", icoon: "", max: "", min: "", regen: 0 })
                s: s_; wie: index; basis: 120; zaad: 3 + index * 4; fase: s_.t; a1: modelData.regen / 100
                Tekst { text: dagje.modelData.dag; font.pixelSize: 17; color: s_.cyaan }
                Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; width: 42; height: 42; isMask: true; color: s_.letters; source: s_.symbool(dagje.modelData.icoon) }
                Tekst { text: dagje.modelData.max + "° / " + dagje.modelData.min + "°"; font.pixelSize: 20 }
                Tekst { text: dagje.modelData.regen + "% rain"; font.pixelSize: 14; opacity: 0.75 }
            }
        }
        Loader {
            active: s.rustig; anchors.fill: parent
            sourceComponent: Item {
                Bol {
                    s: s_; wie: 3; basis: 160; zaad: 6; fase: s_.t; visible: !!s_.weer; a1: s_.weer ? s_.weer.dagen[0].regen / 100 : 0
                    Tekst { text: "WEATHER"; font.pixelSize: 15; font.letterSpacing: 2.2; color: s_.cyaan }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter; spacing: 8
                        Kirigami.Icon { width: 48; height: 48; isMask: true; color: s_.letters; source: s_.weer ? s_.symbool(s_.weer.icoon) : ""; anchors.verticalCenter: parent.verticalCenter }
                        Tekst { anchors.horizontalCenter: undefined; anchors.verticalCenter: parent.verticalCenter; text: s_.weer ? s_.weer.temp + "°" : ""; font.pixelSize: 50; font.weight: Font.Light }
                    }
                    Tekst { text: s_.weer ? s_.weer.tekst : ""; font.pixelSize: 17 }
                    Tekst { text: s_.weer ? "max " + s_.weer.dagen[0].max + "°  ·  " + s_.weer.dagen[0].regen + "% rain" : ""; font.pixelSize: 13; opacity: 0.75 }
                }
                Bol {
                    id: bezigBol
                    readonly property bool nieuw: s_.t - s_.gestartOp < 6 && !!s_.actief && s_.gestart === s_.actief.id
                    s: s_; wie: 5; basis: 150; zaad: 9; fase: s_.t * (nieuw ? 3 : 1) % 100000
                    a1: s_.actief ? ((s_.nu.getTime() / 1000 - s_.actief.sinds) / 3600) % 1 : 0
                    Tekst { text: bezigBol.nieuw ? "STARTED" : s_.actief && s_.actief.nu ? "WORKING IN" : "LAST USED"; font.pixelSize: 14; font.letterSpacing: 2.2; color: s_.cyaan }
                    Item { width: 1; height: 4 }
                    Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; width: 52; height: 52; source: s_.actief ? s_.actief.icoon : "" }
                    Tekst { width: 160; elide: Text.ElideRight; text: s_.actief ? s_.actief.naam : ""; font.pixelSize: 21; font.weight: Font.Light }
                    Tekst { text: s_.actief ? s_.duur(s_.nu.getTime() / 1000 - s_.actief.sinds) : ""; font.pixelSize: 14; opacity: 0.75 }
                }
                Bol {
                    id: muziekBol
                    property var m: null          // blijft staan terwijl de cirkel wegvliegt
                    Connections { target: s_; function onMuziekChanged() { if (s_.muziek) muziekBol.m = s_.muziek } }
                    s: s_; wie: 6; basis: 155; zaad: 10; fase: s_.t * 2 % 100000
                    a1: m && m.duur > 0 ? s_.klem((m.positie + s_.nu.getTime() / 1000 - m.op) / m.duur) : 0
                    Tekst { text: "MUSIC"; font.pixelSize: 14; font.letterSpacing: 2.2; color: s_.cyaan }
                    Item { width: 1; height: 4 }
                    Kirigami.ShadowedImage {
                        anchors.horizontalCenter: parent.horizontalCenter; width: 66; height: 66; radius: 33; visible: !!muziekBol.m && !!muziekBol.m.hoes
                        source: muziekBol.m ? muziekBol.m.hoes : ""; fillMode: Image.PreserveAspectCrop; rotation: s_.t * 12 % 360
                        border.width: 2; border.color: s_.wit
                    }
                    Tekst { width: 168; elide: Text.ElideRight; text: muziekBol.m ? muziekBol.m.titel : ""; font.pixelSize: 18 }
                    Tekst { width: 150; elide: Text.ElideRight; text: muziekBol.m ? muziekBol.m.artiest : ""; font.pixelSize: 14; opacity: 0.75 }
                }
            }
        }

        // -------------------------------------------------- console: activiteit, weer en programma
        Loader {
            active: !s.rustig; anchors.fill: parent
            sourceComponent: Item {
                Item {
                    id: foc
                    readonly property var p: s_.toon[8]
                    readonly property real er: s_.er[8]
                    readonly property var k: s_.kaart
                    readonly property real basis: 240
                    x: p.x; y: p.y; scale: p.r / basis; width: 0; height: 0; visible: er > 0.01
                    Wijzer {
                        cx: 0; cy: 0; straal: foc.basis; zaad: 13; fase: s_.ffoc % 100000; a1: s_.focA1; a2: s_.focA2; kleur: s_.wit; accent: s_.cyaan
                        gedaante: s_.gedaantes[8]; wijze: s_.wijzen[8]; zwaai: s_.zwaaiVan(8)
                        uit: s_.uitVan(8, 0); keer: s_.evWie === 8 ? s_.evKeer : 0; zicht: s_.zichtNa(0); kern_: foc.er; vaag: foc.er < 1 ? 1 : 0.45
                    }
                    Kirigami.ShadowedImage {
                        anchors.centerIn: parent; width: foc.basis * 1.3; height: width; radius: width / 2
                        source: foc.k.beeld || ""; fillMode: Image.PreserveAspectCrop; visible: !!foc.k.beeld; opacity: 0.9 * foc.er * s_.kaartZicht
                    }
                    Rectangle {
                        anchors.centerIn: parent; width: foc.basis * 1.3; height: width; radius: width / 2; visible: !!foc.k.beeld
                        color: "#060a12"; opacity: 0.77 * foc.er * s_.kaartZicht
                    }
                    Column {
                        anchors.centerIn: parent; width: foc.basis * 1.16; spacing: 5; opacity: foc.er * s_.kaartZicht * s_.zichtNa(0.6)
                        Tekst { text: foc.k.kop || ""; font.pixelSize: 15; font.letterSpacing: 3; color: s_.cyaan }
                        Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; width: 76; height: 76; visible: !!foc.k.icoon; source: foc.k.icoon || ""; fallback: s_.kaartModus === "spel" ? "applications-games" : "application-x-executable" }
                        Tekst { width: parent.width; text: foc.k.groot || ""; font.pixelSize: foc.k.maat || 36; font.weight: Font.Light; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; lineHeight: 0.95 }
                        Tekst { width: parent.width; visible: text !== ""; text: foc.k.r1 || ""; font.pixelSize: 19; elide: Text.ElideRight; opacity: 0.92 }
                        Tekst { width: parent.width; visible: text !== ""; text: foc.k.r2 || ""; font.pixelSize: 16; elide: Text.ElideRight; opacity: 0.75 }
                    }
                }
                Bol {
                    s: s_; wie: 9; basis: 120; zaad: 6; fase: s_.t % 100000; a1: s_.weer ? s_.weer.dagen[0].regen / 100 : 0
                    Tekst { text: "WEATHER"; font.pixelSize: 13; font.letterSpacing: 2.2; color: s_.cyaan }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter; spacing: 6
                        Kirigami.Icon { width: 36; height: 36; isMask: true; color: s_.letters; source: s_.weer ? s_.symbool(s_.weer.icoon) : ""; anchors.verticalCenter: parent.verticalCenter }
                        Tekst { anchors.horizontalCenter: undefined; anchors.verticalCenter: parent.verticalCenter; text: s_.weer ? s_.weer.temp + "°" : ""; font.pixelSize: 36; font.weight: Font.Light }
                    }
                    Tekst { width: 124; elide: Text.ElideRight; text: s_.weer ? s_.weer.tekst : ""; font.pixelSize: 14 }
                    Tekst { text: s_.weer ? s_.weer.dagen[0].regen + "% rain" : ""; font.pixelSize: 13; opacity: 0.75 }
                }
                Bol {
                    s: s_; wie: 11; basis: 160; zaad: 9; fase: s_.t % 100000; a1: s_.actief ? ((s_.nu.getTime() / 1000 - s_.actief.sinds) / 3600) % 1 : 0
                    Tekst { text: s_.actief && s_.actief.nu ? "WORKING IN" : "LAST USED"; font.pixelSize: 14; font.letterSpacing: 2.2; color: s_.cyaan }
                    Item { width: 1; height: 4 }
                    Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; width: 56; height: 56; source: s_.actief ? s_.actief.icoon : "" }
                    Tekst { width: 172; elide: Text.ElideRight; text: s_.actief ? s_.actief.naam : ""; font.pixelSize: 22; font.weight: Font.Light }
                    Tekst { text: s_.actief ? s_.duur(s_.nu.getTime() / 1000 - s_.actief.sinds) : ""; font.pixelSize: 14; opacity: 0.75 }
                }
            }
        }

        // -------------------------------------------------- briefing: komt in het midden naar voren
        Wijzer {
            cx: 960; cy: 500; straal: 330; zaad: 1; fase: s.t; visible: s.nadruk > 0.01
            kleur: s.wit; accent: s.cyaan; uit: 1 - s.nadruk; vaag: 1; zicht: s.zacht(s.nadruk); kern_: s.zacht(s.nadruk)
            a1: s.briefing ? s.klem(s.bt / s.briefingDuur) : 1
        }
        Rectangle { x: 720; y: 335; width: 480; height: 330; radius: 165; color: "#060a12"; opacity: 0.8 * s.zacht(s.nadruk); visible: s.nadruk > 0.01 }
        component Blad: Column {
            property int nr
            readonly property var tijden: { let x = 2.0; for (const b of s.lijst) { if (b[0] === nr) return [x, x + b[1]]; x += b[1] } return [1e9, 1e9 + 1] }
            anchors.horizontalCenter: parent.horizontalCenter
            y: 500 - height / 2 + 14 * (1 - s.zacht((s.bt - tijden[0]) / 0.9))
            width: 480; spacing: 8
            visible: opacity > 0.005
            opacity: s.briefing ? s.zacht((s.bt - tijden[0]) / 0.9) * (1 - s.zacht((s.bt - tijden[1] + 0.8) / 0.8)) : 0
        }
        Blad {
            nr: 0
            Tekst {
                readonly property int u: s.nu.getHours()
                text: (u < 6 ? "Good night" : u < 12 ? "Good morning" : u < 18 ? "Good afternoon" : "Good evening") + (s.d && s.d.naam ? ", " + s.d.naam : "")
                font.pixelSize: 40; font.weight: Font.Light
            }
            Tekst { text: s.klokTekst; font.pixelSize: 96; font.weight: Font.Light; color: s.cyaan }
            Tekst { text: s.nl.toString(s.nu, "dddd d MMMM yyyy"); font.pixelSize: 22 }
        }
        Blad {
            nr: 1
            Tekst { text: s.weer ? "WEATHER IN " + s.weer.plaats.toUpperCase() : "NO WEATHER DATA"; font.pixelSize: 15; font.letterSpacing: 3; color: s.cyaan }
            Row {
                visible: !!s.weer; anchors.horizontalCenter: parent.horizontalCenter; spacing: 14
                Kirigami.Icon { width: 84; height: 84; isMask: true; color: s.letters; source: s.weer ? s.symbool(s.weer.icoon) : "" }
                Tekst { anchors.horizontalCenter: undefined; anchors.verticalCenter: parent.verticalCenter; text: s.weer ? s.weer.temp + "°" : ""; font.pixelSize: 84; font.weight: Font.Light }
            }
            Tekst { visible: !!s.weer; text: s.weer ? s.weer.tekst + ", feels like " + s.weer.voelt + "°" : ""; font.pixelSize: 21 }
            Tekst { visible: !!s.weer; opacity: 0.8; font.pixelSize: 17
                text: s.weer ? "max " + s.weer.dagen[0].max + "°  ·  min " + s.weer.dagen[0].min + "°  ·  " + s.weer.dagen[0].regen + "% chance of rain" : "" }
            Tekst { visible: !!s.weer; opacity: 0.6; font.pixelSize: 15; text: s.weer ? "wind " + s.weer.wind + "  ·  sun " + s.weer.op + " – " + s.weer.onder : "" }
        }
        Blad {
            nr: 4
            Tekst { text: "YOUR COMPUTER"; font.pixelSize: 15; font.letterSpacing: 3; color: s.cyaan }
            Tekst { text: s.d ? s.d.os : ""; font.pixelSize: 34; font.weight: Font.Light }
            Tekst { text: s.d && s.d.mem ? s.getal(s.d.mem.gb) + " of " + s.d.mem.tot + " GB memory in use" : ""; font.pixelSize: 18 }
            Tekst { visible: text !== ""; text: s.d && s.d.schijven[0].vrij > 0 ? s.schijfRuimte(s.d.schijven[0].vrij) : ""; font.pixelSize: 18 }
        }
        Tekst {     // naam en bron van de foto van vandaag (hoort bij de licentie)
            anchors.horizontalCenter: undefined; x: 1896 - width; y: 1002; visible: !!s.dagfoto && !s.dagfotoMis; horizontalAlignment: Text.AlignRight
            width: Math.min(implicitWidth, 760); elide: Text.ElideRight; font.pixelSize: 12; opacity: 0.55 * s.zichtNa(3) * (1 - s.zacht(s.nadruk))
            text: s.dagfoto ? s.dagfoto.titel + "  ·  " + s.dagfoto.bron : ""
        }
    }
}
