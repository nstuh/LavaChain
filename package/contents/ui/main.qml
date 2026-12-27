import QtQuick
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager
import org.kde.kwindowsystem
import org.kde.coreaddons as KCoreAddons

WallpaperItem {
    id: root
    accentColor: scene.basis

    Scene {
        id: scene
        anchors.fill: parent
        rustig: root.configuration.Calm
        foto: root.configuration.Photo
        donker: root.configuration.Dim
        blauw: root.configuration.Blue
        groet: root.configuration.Greeting
        blobbiness: root.configuration.Blobbiness
        driftSpeed: root.configuration.DriftSpeed
        repulsion: root.configuration.Repulsion
        customColors: root.configuration.CustomColors
        waxColor: root.configuration.WaxColor
        waterColor: root.configuration.WaterColor
        glassTint: root.configuration.GlassTint
        glassOpacity: root.configuration.GlassOpacity
        d: data_.d
    }
    readonly property bool awake: scene.rust < 2
    KCoreAddons.KUser { id: user }
    Data {
        id: data_
        active: root.awake; wantProcesses: !root.configuration.Calm
        weather: online.weather; photo: online.photo; ai: online.ai; game: root.game
        name: (user.fullName || "").split(" ")[0]
    }
    Online {
        id: online
        active: root.awake
        useWeather: root.configuration.Weather; city: root.configuration.City
        fahrenheit: root.configuration.Units === 2 || (root.configuration.Units === 0 && Qt.locale().measurementSystem === Locale.ImperialUSSystem)
        daily: root.configuration.Photo === "daily"; shift: Math.round(Screen.virtualX / 640 + Screen.virtualY / 360)
        useAi: root.configuration.LocalAi && !root.configuration.Calm
    }

    // The game that is running now; the artwork comes from Steam and only shows once it has loaded
    property var game: null
    property var found: null
    property string steamId: ""
    readonly property string art: root.configuration.GameArt && steamId ? "https://shared.steamstatic.com/store_item_assets/steam/apps/" + steamId + "/" : ""
    Image { id: cover; visible: false; asynchronous: true; source: root.art ? root.art + "library_600x900.jpg" : ""; sourceSize.width: 600; onStatusChanged: root.showGame() }
    Image { id: hero; visible: false; asynchronous: true; source: root.art && !root.configuration.Calm ? root.art + "library_hero.jpg" : ""; sourceSize.width: 1920; onStatusChanged: root.showGame() }
    function showGame() {
        game = found ? { naam: found.naam, sinds: found.sinds, beeld: cover.status === Image.Ready ? String(cover.source) : "", breed: hero.status === Image.Ready ? String(hero.source) : "" } : null
    }

    // Spaarstand: volledig scherm (game) of een gemaximaliseerd venster op dit scherm
    TaskManager.VirtualDesktopInfo { id: vd }
    TaskManager.TasksModel {
        id: taken
        groupMode: TaskManager.TasksModel.GroupDisabled
        virtualDesktop: vd.currentDesktop
        filterByVirtualDesktop: true
    }
    property string appSleutel: ""
    Loader { id: muziek; active: true; source: "Muziek.qml" }
    Binding { target: scene; property: "muziek"; value: muziek.item ? muziek.item.nu : null }
    function kijk() {
        const R = TaskManager.AbstractTasksModel
        const px = Screen.virtualX, py = Screen.virtualY
        let hier = false, game = false, nu = null, play = null
        const lijst = [], gezien = {}
        for (let i = 0; i < taken.count; i++) {
            const x = taken.index(i, 0)
            if (!taken.data(x, R.IsWindow) ) continue
            const klein = taken.data(x, R.IsMinimized)
            const id = String(taken.data(x, R.AppId) || "")
            if (id && !taken.data(x, R.SkipTaskbar)) {
                const a = { id: id, naam: String(taken.data(x, R.AppName) || taken.data(x, 0) || id), icoon: taken.data(x, 1) }
                if (!gezien[id]) { gezien[id] = true; lijst.push(a) }
                if (taken.data(x, R.IsActive)) nu = a
            }
            if (/^steam_app_|^gamescope/.test(id)) {      // ook als het spel nog laadt of een los venster is
                game = true
                if (!play) play = { id: id, naam: String(taken.data(x, 0) || taken.data(x, R.AppName) || "Game") }
            }
            if (klein) continue
            if (KWindowSystem.showingDesktop && !taken.data(x, R.IsFullScreen)) continue   // 'bureaublad tonen' verbergt zonder te minimaliseren
            const vol = taken.data(x, R.IsFullScreen), g = taken.data(x, R.ScreenGeometry)
            const ditScherm = g && g.x === px && g.y === py
            if (vol) game = true
            if (ditScherm && (vol || taken.data(x, R.IsMaximized))) hier = true
        }
        const run = data_.steam
        if (run) play = { id: "steam_app_" + run.id, naam: run.name || (play ? play.naam : "Game") }
        // alleen doorgeven als er iets verandert
        if ((play ? play.id + play.naam : "") !== (found ? found.id + found.naam : "")) {
            found = play ? { id: play.id, naam: play.naam, sinds: found && found.id === play.id ? found.sinds : Date.now() / 1000 } : null
            const nr = play ? /^steam_app_([1-9][0-9]*)$/.exec(play.id) : null
            steamId = nr ? nr[1] : ""
            showGame()
        }
        const sl = lijst.map(a => a.id).sort().join("|")
        if (sl !== appSleutel) { appSleutel = sl; scene.apps = lijst.slice(0, 12) }
        const oud = scene.actief
        if (nu && (!oud || oud.id !== nu.id)) scene.actief = { id: nu.id, naam: nu.naam, icoon: nu.icoon, sinds: Date.now() / 1000, nu: true }
        else if (oud && oud.nu !== !!nu) scene.actief = { id: oud.id, naam: oud.naam, icoon: oud.icoon, sinds: oud.sinds, nu: !!nu }
        scene.rust = hier ? 2 : game ? 1 : 0
    }
    Connections { target: KWindowSystem; function onShowingDesktopChanged() { root.kijk() } }
    Timer { interval: 700; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.kijk() }
}
