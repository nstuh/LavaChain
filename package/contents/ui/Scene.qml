import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "zwerf.js" as Zwerf
import "overgang.js" as Overgang

Item {
    id: s
    readonly property Item s_: s
    property bool rustig: false
    property int rust: 0
    property string foto: ""
    property int donker: 45
    property bool test: false
    property var d: null
    property bool groet: true
    property bool fahrenheit: false
    property real blobbiness: 0.18
    property real driftSpeed: 1.0
    property real repulsion: 1.25
    property bool customColors: false
    property color waxColor: "#ff3d00"
    property color waterColor: "#140316"
    property color glassTint: "#00d4ff"
    property real glassOpacity: 0.12

    // ---------------------------------------------------------- time and motion
    property real t: 0
    property real tempo: 0
    property bool hapert: false
    property real haper: 0; property real haperTot: 0
    readonly property bool traag: !rustig && (rust === 1 || !!spel)
    readonly property bool pauze: rustig ? rust > 0 || !!spel || hapert : rust > 1 || (hapert && over >= 1)
    readonly property bool loopt: rust < 2 && (!pauze || tempo > 0 || nadruk > 0 || over < 1 || intro < 8)
    property real intro: 0
    property real vorig: 0
    property date nu: new Date()
    property real dag: 0
    property real vlot: 0; property real per: 12; property real seconden: 0; property real zone: 0
    property real briefingId: -1
    property real bt: -1
    readonly property bool briefing: bt >= 0
    property var lijst: []
    readonly property real briefingDuur: { let x = 3.4; for (const b of lijst) x += b[1]; return x }
    property real nadruk: 0

    // ---------------------------------------------------------- PC state
    property var apps: []
    property var actief: null
    property var muziek: null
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

    readonly property var vormen: ({
        spel: { rug: [1, 8, 0], los: [6, 9, 10, 2] }, ai: { rug: [1, 8, 11], los: [6, 0, 2] },
        druk: { rug: [0, 8, 6], los: [1, 2, 4] }, laden: { rug: [3, 8, 6], los: [4, 0, 1] },
        muziek: { rug: [6, 8, 9], los: [0, 1, 2] }, app: { rug: [1, 8, 0], los: [6, 2, 3, 4] } })
    property string modus: ""
    property string wens: ""; property real wensOp: 0; property real modusOp: 0
    property string kaartModus: ""
    property var kaart: ({})
    property real kaartZicht: 1
    property real focA1: 0; property real focA2: 0; property real ffoc: 0
    property real over: 1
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
        if (!ketting || !ketting.blobs || ketting.blobs.length !== aantal) {
            ketting = Zwerf.ketting(rustig, aantal, rug)
        }
        plaats = plaats.map((c, i) => { const r = maat(i); return { x: c.x, y: c.y, r: r, w: r } })
        plaats = Zwerf.schakel(plaats, ketting, 0.001, {
            n: aantal, vak: vrijVak, wil: wil, er: wil.map(x => x ? 1 : 0),
                               speed: driftSpeed, repulsion: repulsion
        })
        const _rug = (ketting && Array.isArray(ketting.rug)) ? ketting.rug : []; const eerst = vorm ? [8].concat((vorm.rug || []).filter(i => i !== 8), (vorm.los || [])) : _rug.slice()
        for (let i = 0; i < aantal; i++) if (eerst.indexOf(i) < 0) eerst.push(i)
            volgorde = eerst
            ombouwen = volgorde.filter(i => i < aantal)
            //            maatTot = t + tussen(28, 45); over = 0
    }

    readonly property var vrijVak: rustig ? [0, 0, 790, 118] : [0, 916, 262, 1080]
    property var geweest: []; property int kant: 1; property real zaadje: 1; property int ringZaad: 0
    property var gedaantes: Array.from({ length: 13 }, () => Math.floor(Math.random() * 9973))
    property var wijzen: Array.from({ length: 13 }, () => Math.floor(Math.random() * 6))
    property var ombouwen: []
    property bool zwAan: false; property real zwOp: 0; property real golfOp: -100; property real golfX: 0
    function nieuw(i) { const n = gedaantes.slice(); n[i] = Math.floor(Math.random() * 9973); gedaantes = n }
    function zwaaiVan(wie) { return 0 }
    function gebeurtenis() { evVolgende = 1e9 }
    property real ombouwOp: -1
    function wensen() {
        if (rustig) return [!!weer, !!weer, !!weer, !!weer, true, !!actief, !!muziek, false, false, false, false, false, false]
            const uit = new Array(13).fill(false), vorm = vormen[modus]
            if (!vorm) { for (let i = 0; i < 7; i++) uit[i] = true; uit[7] = !!ai; return uit }
            for (const i of vorm.rug.concat(vorm.los)) uit[i] = i === 9 ? !!weer : i === 10 ? false : i === 11 ? !!actief : true
                return uit
    }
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
    property int evWie: -1; property int evKeer: 0; property real evStart: -10; property real evVolgende: 1e9
    function uitVan(wie, na) { return 0 }

    readonly property int klokNr: rustig ? 4 : 6
    readonly property int aantal: rustig ? 8 : 13
    property var plaats: Zwerf.start(rustig)
    property var toon: plaats
    property var er: [1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0]
    property var erin: [true, true, true, true, true, true, true, true, false, false, false, false, false]
    property var druk: new Array(13).fill(false)
    readonly property var zij: [[1500,180,108],[1770,275,108],[1620,520,108],[285,800,155],[275,365,185],[1770,770,112],[1500,862,112],[560,915,92]]
    function tussen(a, b) { return a + Math.random() * (b - a) }
    function maat(i) {
        if (rustig) return i < 3 ? tussen(106, 120) : i === 3 ? tussen(146, 170) : i === 4 ? tussen(192, 222) : i === 7 ? tussen(116, 128) : tussen(134, 152)
            const vorm = vormen[modus]
            if (vorm) return i === 8 ? tussen(228, 242) : i === 11 ? tussen(176, 186) : vorm.rug.indexOf(i) >= 0 ? tussen(152, 168) : i === 6 ? tussen(130, 140) : tussen(112, 122)
                if (i === 6) return tussen(168, 200)
                    const rug = i < 2 || i === 7
                    return druk[i] ? (rug ? tussen(180, 194) : tussen(142, 150)) : rug ? tussen(138, 166) : tussen(114, 128)
    }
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
                const doel = wil[i] && (!ketting || !ketting.g || ketting.g[i] > 0.7) && (over > 0.3 || er[i] > 0.05) ? 1 : 0
                if (n[i] !== doel) { if (n === er) n = er.slice(); n[i] = doel > n[i] ? Math.min(1, n[i] + dt / 2.2) : Math.max(0, n[i] - dt / 1.8) }
            }
            if (n !== er) er = n
    }
    property var ketting: null
    property real maatTot: 0
    property var knopen: []
    function zwerf(dt) {
        if (briefing || nadruk > 0) return
            if (!ketting) ketting = Zwerf.ketting(rustig, aantal)
                if (t > maatTot) { maatTot = t + tussen(28, 45); plaats = plaats.map((c, i) => Object.assign({}, c, { w: maat(i) })) }
                const o = { n: aantal, vak: vrijVak, wil: wil, er: er, speed: driftSpeed, repulsion: repulsion }
                let p = plaats
                const n = Math.max(1, Math.ceil(dt / 0.05))
                for (let k = 0; k < n; k++) p = Zwerf.schakel(p, ketting, dt / n, o)
                    plaats = p
                    knopen = []
    }
    function plaatsen() {
        if (over < 1) {
            const n = Overgang.stand(effect, van, plaats, over, volgorde, kant, zaadje)
            for (let i = 0; i < aantal; i++) if (!wil[i] && van[i]) n[i] = van[i]
                toon = n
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
    function zichtNa(sec) { return zacht((intro - sec) / 1.8) }
    function snelheid(b) {
        if (b >= 1e6) return (b / 1e6).toFixed(b >= 1e7 ? 0 : 1) + " MB/s"
            return Math.round(b / 1e3) + " kB/s"
    }
    function getal(x) { return x === null || x === undefined ? "–" : String(x) }
    function schijfRuimte(gb) { return gb >= 1000 ? (gb / 1000).toFixed(1) + " TB free" : gb + " GB free" }
    readonly property string cpuRegel: { const c = d ? d.cpu : null, l = []; if (c && c.temp) l.push(c.temp + " °C"); if (c && c.ghz) l.push(getal(c.ghz) + " GHz"); return l.join("  ·  ") }
    function aan(sec) { const u = Math.floor(sec / 3600); return u >= 24 ? Math.floor(u / 24) + "d " + u % 24 + "h" : u + "h " + String(Math.floor(sec / 60) % 60).padStart(2, "0") + "m" }

    function tik() {
        const n = Date.now(), ruw = n - vorig
        vorig = n
        let ms = ruw
        if (loopt && ruw < 120 && Math.abs(n - vlot) < 200) {
            if (ruw < 1.8 * per + 2) { per += (ruw - per) * 0.02; ms = per } else ms = Math.round(ruw / per) * per
                ms = Math.max(0, ms + (n - vlot - ms) * 0.04)
                vlot += ms
        } else vlot = n
            const dt = Math.min(1.2, ms / 1000), stap = Math.min(dt, 2 * per / 1000)
            if (loopt && intro > 8 && over >= 1 && (traag || tempo > 0.5)) {
                haper = haper * Math.exp(-ruw / 1500) + (ruw > (traag ? 130 : Math.max(2.5 * per, 35)) ? 1 : 0)
                if (false && haper > 3) { haper = 0; hapert = true; haperTot = n + 20000 }
            }
            if (hapert && n > haperTot) hapert = false
                const tdoel = pauze ? 0 : traag && over >= 1 ? 0.33 : 1
                tempo = tempo > tdoel ? Math.max(tdoel, tempo - stap / 1.3) : Math.min(tdoel, tempo + stap / 2.5)
                if (over < 1) over = Math.min(1, over + stap / (Overgang.DUUR[effect] || 3.4))
                    while (ombouwen.length && over > 0.62 - 0.5 * ombouwen.length / aantal) { nieuw(ombouwen[0]); ombouwen = ombouwen.slice(1) }
                    if (kaartModus !== modus && modus !== "") {
                        kaartZicht = Math.max(0, kaartZicht - stap / 0.8)
                        if (kaartZicht === 0) { kaartModus = modus; ververs() }
                    } else kaartZicht = Math.min(1, kaartZicht + stap / 0.8)
                        if (modus === "" && kaartModus !== "" && er[8] < 0.01) kaartModus = ""
                            const db = stap * zacht(tempo)
                            if (pauze) bt = -1
                                if (Math.floor(n / 1000) !== seconden) { seconden = Math.floor(n / 1000); nu = new Date(n); zone = nu.getTimezoneOffset() * 60 }
                                if (loopt || nu.getSeconds() < 2) dag = (vlot / 1000 - zone) % 86400
                                    t += db
                                    if (intro < 60) intro = Math.min(60, intro + (loopt ? stap : dt))
                                        if (bt >= 0 && over >= 1) { bt += dt; if (bt > briefingDuur) bt = -1 }
                                        const nd = briefing && over >= 1 && bt < briefingDuur - 1.2 ? 1 : 0
                                        nadruk = nd > nadruk ? Math.min(1, nadruk + dt / 2.2) : Math.max(0, nadruk - dt / 2.2)
                                        if (db > 0) { weeg(); aanwezig(stap); zwerf(db) }
                                        plaatsen()
                                        if (rustig || !d || !d.cpu) return
                                            const k = 1 - Math.exp(-dt * 3.2)
                                            const naar = (oud, doel) => oud + ((doel || 0) - oud) * k
                                            cpu = naar(cpu, d.cpu.pct / 100)
                                            cput = naar(cput, d.cpu.temp / 100)
                                            if (d.gpu) { gpu = naar(gpu, d.gpu.pct / 100); gput = naar(gput, d.gpu.temp / 100); vram = naar(vram, d.gpu.vram_pct / 100) }
                                            mem = naar(mem, d.mem.pct / 100); swap = naar(swap, d.mem.swap / 100)
                                            down = naar(down, logschaal(d.net.down, 1.25e8)); up = naar(up, logschaal(d.net.up, 1.25e8))
                                            io = naar(io, logschaal(d.io.lees + d.io.schrijf, 3e9))
                                            schijf1 = naar(schijf1, d.schijven.length > 0 ? d.schijven[0].pct / 100 : 0)
                                            schijf2 = naar(schijf2, d.schijven.length > 1 ? d.schijven[1].pct / 100 : 0)
                                            upd = naar(upd, (d.uptime / 86400) % 1)
    }

    readonly property var venster: s.Window.window
    Connections {
        target: s.venster; enabled: s.loopt
        function onAfterAnimating() { if (!(s.traag && s.over >= 1 && Date.now() - s.vorig < 27)) s.tik() }
        function onFrameSwapped() { if (s.loopt) { if (s.traag && s.over >= 1) adem.restart(); else s.venster.update() } }
    }
    Timer { id: adem; interval: 21; onTriggered: if (s.venster) s.venster.update() }
    Timer { interval: 700; running: s.loopt; repeat: true; triggeredOnStart: true; onTriggered: if (s.venster && Date.now() - s.vorig > 500) s.venster.update() }
    Timer { interval: 33; running: s.rust < 2 && !s.loopt; repeat: true; triggeredOnStart: true; onTriggered: s.tik() }

    Component.onCompleted: { vorig = Date.now(); erin = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12].map(i => i < (rustig ? 5 : 7)); er = erin.map(x => x ? 1 : 0); plaats = plaats.map((c, i) => Object.assign({}, c, { r: maat(i) })); zwerf(0.001); toon = plaats }
    onRustChanged: { if (rust === 2) tempo = 0; if (rust > 0) { intro = Math.max(intro, 60); bt = -1; tik() } }

    readonly property var nl: Qt.locale("en_GB")
    readonly property bool twaalf: /a/i.test(Qt.locale().timeFormat(Locale.ShortFormat))
    readonly property string klokTekst: Qt.formatTime(nu, twaalf ? "h:mm AP" : "HH:mm").replace(/ [AP]M$/i, "")
    readonly property string datumTekst: nl.toString(nu, "dddd d MMMM")
    readonly property var weer: d && d.weer ? d.weer : null
    property bool blauw: false
    readonly property color basis: blauw ? "#7c4dff" : "#ff3d00"
    property color wit: stemming === "spel" ? "#ff1744" : stemming === "ai" ? "#00e676" : basis
    property color cyaan: stemming === "spel" ? "#ffab00" : stemming === "ai" ? "#00e5ff" : blauw ? "#40c4ff" : "#ffc400"
    Behavior on wit { ColorAnimation { duration: 2600 } }
    Behavior on cyaan { ColorAnimation { duration: 2600 } }
    readonly property color letters: blauw ? "#f0f4ff" : "#fff8e8"
    readonly property color bezig: blauw ? "#ffb347" : "#5fdcff"
    function warmteKleur(temp, amber, rood) {
        return temp >= rood ? "#ff2a2a" : temp >= amber ? "#ff6d00" : cyaan
    }

    // ========================================================== LAVA LAMP LIQUID BACKGROUND
    ShaderEffect {
        anchors.fill: parent
        property real t: s.t % 100000
        property vector2d res: Qt.vector2d(width, height)
        property color topCol: s.customColors ? Qt.lighter(s.waxColor, 1.35) : s.cyaan
        property color botCol: s.customColors ? s.waxColor : s.wit
        property color bgTop: s.customColors ? Qt.darker(s.waterColor, 1.5) : (s.blauw ? "#09041c" : "#140316")
        property color bgBot: s.customColors ? Qt.lighter(s.waterColor, 1.4) : (s.blauw ? "#1a0b3e" : "#3a0814")

        function pack(i) {
            void s.t
            const p = s.toon[i]
            return p ? Qt.vector4d(p.x, p.y, p.r * 0.92, s.er[i] || 0) : Qt.vector4d(0, 0, 0, 0)
        }
        property vector4d b0: pack(0);  property vector4d b1: pack(1)
        property vector4d b2: pack(2);  property vector4d b3: pack(3)
        property vector4d b4: pack(4);  property vector4d b5: pack(5)
        property vector4d b6: pack(6);  property vector4d b7: pack(7)
        property vector4d b8: pack(8);  property vector4d b9: pack(9)
        property vector4d b10: pack(10); property vector4d b11: pack(11)
        property real blobbiness: s.blobbiness

        fragmentShader: Qt.resolvedUrl("../shaders/lava.qsb")
    }

    // Translucent glass sleeve tint over both wax and water
    Rectangle {
        anchors.fill: parent
        visible: s.customColors && s.glassOpacity > 0.005
        color: Qt.rgba(s.glassTint.r, s.glassTint.g, s.glassTint.b, s.glassOpacity)
    }

    // Placeholder component (visuals are now handled by lava.qsb)
    component LavaBlob: Item {
        property real basis: 150
        property real zaad: 1
        property color topColor: s.cyaan
        property color bottomColor: s.wit
        property real alpha: 1
    }

    // ---------------------------------------------------------- 1920x1080 stage
    Item {
        id: podium
        width: 1920; height: 1080
        anchors.centerIn: parent
        scale: Math.min(parent.width / 1920, parent.height / 1080)

        Item {
            id: console_
            anchors.fill: parent
            visible: !s.rustig

            component W: Item {
                id: wNode
                property int wie
                property real straal: 140
                property real zaad: 1
                property string titel: ""
                property string groot: ""
                property string eenheid: ""
                property string sub: ""
                property string sub2: ""
                property real letter: 46
                property color accent: s.cyaan
                readonly property var pl: { void s.t; return s.toon[wie] || ({ x: 0, y: 0, r: 1 }) }
                readonly property real er: s.er[wie]
                x: { void s.t; return (s.toon[wie] ? s.toon[wie].x : 0) }
                y: { void s.t; return (s.toon[wie] ? s.toon[wie].y : 0) }
                scale: pl.r / straal
                width: 0; height: 0
                visible: er > 0.01

                LavaBlob { basis: wNode.straal; zaad: wNode.zaad; topColor: wNode.accent; bottomColor: s.wit; alpha: wNode.er }

                Column {
                    anchors.centerIn: parent
                    width: wNode.straal * 1.4
                    spacing: 2
                    opacity: wNode.er * s.zichtNa(0.4 + wNode.wie * 0.15)
                    Tekst { text: wNode.titel; font.pixelSize: 13; font.letterSpacing: 2.2; color: wNode.accent; opacity: 0.95 }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        Tekst { anchors.horizontalCenter: undefined; text: wNode.groot; font.pixelSize: wNode.letter; font.weight: Font.Light; color: s.letters }
                        Tekst { anchors.horizontalCenter: undefined; anchors.baseline: parent.children[0].baseline; text: wNode.eenheid; font.pixelSize: wNode.letter * 0.42; color: s.letters; opacity: 0.85 }
                    }
                    Tekst { text: wNode.sub; font.pixelSize: 13; opacity: 0.88; visible: text !== "" }
                    Tekst { text: wNode.sub2; font.pixelSize: 12; opacity: 0.72; visible: text !== "" }
                }
            }

            W {
                wie: 0; zaad: 2; straal: 210; letter: 72
                titel: "PROCESSOR"; groot: Math.round(s.cpu * 100); eenheid: "%"
                sub: s.cpuRegel
                accent: s.warmteKleur(s.cput * 100, 82, 90)
            }
            W {
                wie: 1; zaad: 4; straal: 205; letter: 72
                titel: "GRAPHICS"; groot: s.d && !s.d.gpu ? "–" : Math.round(s.gpu * 100); eenheid: s.d && !s.d.gpu ? "" : "%"
                sub: !s.d ? "" : !s.d.gpu ? "no data" : [s.d.gpu.temp > 0 ? s.d.gpu.temp + " °C" : "", s.d.gpu.watt > 0 ? s.d.gpu.watt + " W" : ""].filter(x => x).join("  ·  ")
                sub2: s.d && s.d.gpu ? s.getal(s.d.gpu.vram) + " / " + s.d.gpu.vram_tot + " GB" : ""
                accent: s.warmteKleur(s.gput * 100, 78, 86)
            }
            W {
                wie: 2; zaad: 3; straal: 135; letter: 46
                titel: "MEMORY"; groot: Math.round(s.mem * 100); eenheid: "%"
                sub: s.d && s.d.mem ? s.getal(s.d.mem.gb) + " / " + s.d.mem.tot + " GB" : ""
                accent: s.mem > 0.92 ? "#ff2a2a" : s.cyaan
            }
            W {
                wie: 3; zaad: 5; straal: 135; letter: 25
                titel: "NETWORK"; groot: s.d && s.d.net ? "↓ " + s.snelheid(s.d.net.down) : "–"
                sub: s.d && s.d.net ? "↑ " + s.snelheid(s.d.net.up) : ""
            }
            W {
                wie: 4; zaad: 6; straal: 135; letter: 25
                titel: "DISKS"; groot: s.d && s.d.io ? s.snelheid(s.d.io.lees + s.d.io.schrijf) : "–"
                sub: s.d && s.d.schijven && s.d.schijven[0] && s.d.schijven[0].vrij > 0 ? s.schijfRuimte(s.d.schijven[0].vrij) : ""
                accent: Math.max(s.schijf1, s.schijf2) > 0.93 ? "#ff2a2a" : s.cyaan
            }
            W {
                wie: 5; zaad: 7; straal: 135; letter: 36
                titel: "UPTIME"; groot: s.d ? s.aan(s.d.uptime) : "–"
                sub: s.d ? (s.d.os.length > 18 ? s.d.os.slice(0, 17) + "…" : s.d.os) : ""
            }
            W {
                wie: 7; zaad: 8; straal: 145; letter: 30
                readonly property string st: s.ai ? s.ai.status : "uit"
                titel: "LOCAL AI"
                groot: s.aiBezig ? "Thinking" : st === "geladen" ? "Ready" : st === "rust" ? "Asleep" : "Off"
                sub: !s.ai ? "" : s.ai.model ? (s.ai.model.length > 19 ? s.ai.model.slice(0, 18) + "…" : s.ai.model) : "Ollama"
                sub2: !s.ai ? "" : s.ai.vram > 0 ? s.getal(s.ai.vram) + " GB video memory" : ""
            }

            // top processes pill
            Rectangle { x: 48; y: 916; width: 214; height: 77; radius: 22; color: Qt.rgba(s.wit.r, s.wit.g, s.wit.b, 0.16); border.width: 1; border.color: Qt.rgba(s.cyaan.r, s.cyaan.g, s.cyaan.b, 0.25); opacity: s.zichtNa(1.2) }
            Column {
                x: 60; y: 924; width: 190; spacing: 3; opacity: s.zichtNa(1.2)
                Repeater {
                    model: 3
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

        // -------------------------------------------------- Clock blob
        Item {
            id: klok
            property real straal: { void s.t; return s.toon[s.klokNr].r }
            property real cx: { void s.t; return s.toon[s.klokNr].x }
            property real cy: { void s.t; return s.toon[s.klokNr].y }
            x: cx; y: cy
            scale: straal / 215
            LavaBlob { basis: 215; zaad: 1; topColor: s.cyaan; bottomColor: s.wit; alpha: s.zichtNa(0.2) }
            Column {
                anchors.centerIn: parent
                width: 330
                opacity: s.zichtNa(0.4)
                Tekst { text: s.klokTekst; font.pixelSize: 88; font.weight: Font.Light; color: s.letters }
                Tekst { text: s.datumTekst; font.pixelSize: 19; opacity: 0.92; color: s.letters }
            }
        }

        // -------------------------------------------------- Calm mode blobs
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
                    property var m: null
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

        // -------------------------------------------------- console activity focus blob
        Loader {
            active: !s.rustig; anchors.fill: parent
            sourceComponent: Item {
                Item {
                    id: foc
                    readonly property var p: { void s_.t; return s_.toon[8] }
                    readonly property real er: s_.er[8]
                    readonly property var k: s_.kaart
                    readonly property real basis: 240
                    x: { void s_.t; return s_.toon[8] ? s_.toon[8].x : 0 }
                    y: { void s_.t; const py = s_.toon[8] ? s_.toon[8].y : 540; const r = s_.toon[8] ? s_.toon[8].r : 240; return (1080 + r + 40) + (py - (1080 + r + 40)) * Math.pow(foc.er, 0.7) }
                    scale: { void s_.t; return (s_.toon[8] ? s_.toon[8].r : 1) / basis }
                    width: 0; height: 0; visible: er > 0.01
                    LavaBlob { basis: foc.basis; zaad: 13; topColor: s_.cyaan; bottomColor: s_.wit; alpha: foc.er }
                    Column {
                        anchors.centerIn: parent; width: foc.basis * 1.25; spacing: 5; opacity: foc.er * s_.kaartZicht * s_.zichtNa(0.4)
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
    }
}
