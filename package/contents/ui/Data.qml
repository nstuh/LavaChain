import QtQuick
import org.kde.ksysguard.sensors as Sensors
import org.kde.ksysguard.process as Process

// Live system data, straight from Plasma's own sensors (ksystemstats). No scripts, no background service.
Item {
    id: g
    property bool active: true
    property bool wantProcesses: true
    property var d: null
    property var weather: null
    property var photo: null
    property var ai: null
    property var game: null
    property string name: ""

    component S: Sensors.Sensor { updateRateLimit: 1000; enabled: g.active }
    function v(x, or) { const n = Number(x.value); return x.value === undefined || isNaN(n) ? (or === undefined ? 0 : or) : n }

    S { id: cpu; sensorId: "cpu/all/usage" }
    S { id: cores; sensorId: "cpu/all/coreCount" }
    S { id: temp; sensorId: "cpu/all/averageTemperature" }
    S { id: freq; sensorId: "cpu/all/averageFrequency" }
    S { id: used; sensorId: "memory/physical/used" }
    S { id: total; sensorId: "memory/physical/total" }
    S { id: swap; sensorId: "memory/swap/usedPercent" }
    S { id: down; sensorId: "network/all/download" }
    S { id: up; sensorId: "network/all/upload" }
    S { id: read; sensorId: "disk/all/read" }
    S { id: write; sensorId: "disk/all/write" }
    S { id: diskPct; sensorId: "disk/all/usedPercent" }
    S { id: diskFree; sensorId: "disk/all/free" }
    S { id: uptime; sensorId: "os/system/uptime" }
    S { id: os; sensorId: "os/system/prettyName" }

    readonly property int coreCount: Math.max(1, Math.min(256, v(cores, 1)))
    Instantiator { id: core; model: g.coreCount; delegate: S { required property int index; sensorId: "cpu/cpu" + index + "/usage" } }

    // up to four graphics cards; the one with the most memory is shown (so not the small one inside the processor)
    component Gpu: Item {
        property int nr
        property alias use: a; property alias tot: b; property alias mem: c; property alias heat: e; property alias power: f
        S { id: a; sensorId: "gpu/gpu" + nr + "/usage" }
        S { id: b; sensorId: "gpu/gpu" + nr + "/totalVram" }
        S { id: c; sensorId: "gpu/gpu" + nr + "/usedVram" }
        S { id: e; sensorId: "gpu/gpu" + nr + "/temperature" }
        S { id: f; sensorId: "gpu/gpu" + nr + "/power" }
    }
    Repeater { id: gpus; model: 4; Gpu { required property int index; nr: index } }
    function bestGpu() {
        let best = null
        for (let i = 0; i < gpus.count; i++) { const x = gpus.itemAt(i); if (x && x.use.value !== undefined && (!best || v(x.tot) > v(best.tot))) best = x }
        return best
    }

    // busiest programs
    property var procs: []
    property var steam: null           // { id, name } of the Steam game that is running
    Loader {
        id: pm; active: g.active
        sourceComponent: Process.ProcessDataModel { flatList: true; enabledAttributes: ["name", "usage", "command"] }
    }
    function busiest() {
        const m = pm.item; if (!m) return
        const l = [], role = Process.ProcessDataModel.Value; let run = null
        for (let r = 0, n = m.rowCount(); r < n; r++) {
            const name = String(m.data(m.index(r, 0), Qt.DisplayRole)), u = m.data(m.index(r, 1), role)
            if (u > 0 && wantProcesses) l.push({ naam: name, pct: u / coreCount })
            if (!run && name === "reaper") {                 // Steam starts every game through this little program
                const c = String(m.data(m.index(r, 2), role) || ""), id = /SteamLaunch AppId=([1-9][0-9]*)/.exec(c)
                if (id) {
                    const dirs = (c.match(/steamapps\/common\/[^\/]+/g) || []).map(x => x.slice(17)).filter(x => !/^(Proton|SteamLinuxRuntime)/.test(x))
                    run = { id: id[1], name: dirs.length ? dirs[dirs.length - 1] : "" }
                }
            }
        }
        if ((run ? run.id : "") !== (steam ? steam.id : "")) steam = run
        procs = l.sort((a, b) => b.pct - a.pct).slice(0, 3)
    }

    function round1(x) { return Math.round(x * 10) / 10 }
    function build() {
        const gib = 1073741824, k = []
        // the ring has 16 lights, whatever the number of threads
        for (let i = 0; i < 16; i++) {
            const a = Math.floor(i * coreCount / 16), b = Math.max(a + 1, Math.floor((i + 1) * coreCount / 16)); let x = 0
            for (let j = a; j < b; j++) { const o = core.objectAt(j); x += o ? v(o) : 0 }
            k.push(x / (b - a))
        }
        const c = bestGpu(), tot = c ? v(c.tot) : 0
        d = {
            cpu: { pct: v(cpu), kernen: k, temp: temp.value > 0 ? Math.round(v(temp)) : null, ghz: freq.value > 0 ? round1(v(freq) / 1000) : null },
            gpu: c ? { pct: v(c.use), temp: Math.round(v(c.heat)), watt: Math.round(v(c.power)), vram: round1(v(c.mem) / gib), vram_tot: Math.max(1, Math.round(tot / gib)), vram_pct: tot > 0 ? 100 * v(c.mem) / tot : 0 } : null,
            mem: { pct: v(total) > 0 ? 100 * v(used) / v(total) : 0, gb: round1(v(used) / gib), tot: Math.round(v(total) / gib), swap: v(swap) },
            net: { down: v(down), up: v(up) }, io: { lees: v(read), schrijf: v(write) },
            schijven: [{ pct: v(diskPct), vrij: Math.round(v(diskFree) / 1e9) }],
            procs: procs, uptime: v(uptime), os: String(os.value || "Linux"),
            weer: weather, kosmos: photo, ai: ai, spel: game, naam: name
        }
    }
    Timer { interval: 1000; running: g.active; repeat: true; triggeredOnStart: true; onTriggered: g.build() }
    Timer { interval: 3000; running: g.active; repeat: true; onTriggered: g.busiest() }
    onWeatherChanged: build()
    onPhotoChanged: build()
    onGameChanged: build()
}
