import QtQuick
import org.kde.plasma.plasma5support as P5
import "photos.js" as Photos

// Weather, the photo of the day and a local Ollama. Nothing here needs an account or a key.
Item {
    id: o
    property bool active: true
    property string city: ""           // empty = the city of the system time zone
    property bool useWeather: true
    property bool daily: true
    property bool useAi: true
    property bool fahrenheit: Qt.locale().measurementSystem === Locale.ImperialUSSystem
    property int shift: 0              // another photo on every screen
    property var weather: null
    property var photo: null
    property var ai: null

    function get(url, ok, fail) {
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE) return
            let r = null
            try { if (x.status === 200) r = JSON.parse(x.responseText) } catch (e) {}
            if (r) ok(r); else if (fail) fail()
        }
        x.open("GET", url); x.send()
    }

    // ------------------------------------------------ weather (open-meteo.com)
    P5.DataSource { id: clock; engine: "time"; connectedSources: ["Local"]; interval: 0 }
    readonly property string zone: clock.data["Local"] ? String(clock.data["Local"]["Timezone"] || "") : ""
    readonly property string place: city.trim() || (zone.indexOf("/") > 0 && zone.indexOf("Etc/") !== 0 ? zone.split("/").pop().replace(/_/g, " ") : "")
    property var spot: null
    property double weatherAt: 0
    property int tries: 0
    onPlaceChanged: { spot = null; weatherAt = 0; tries = 0; soon.restart() }
    onUseWeatherChanged: { weatherAt = 0; if (useWeather) soon.restart(); else weather = null }
    onFahrenheitChanged: { weatherAt = 0; soon.restart() }
    Timer { id: soon; interval: 800; onTriggered: o.check() }
    readonly property var codes: ({ 0: ["Clear", "weather-clear"], 1: ["Mostly clear", "weather-few-clouds"], 2: ["Partly cloudy", "weather-clouds"], 3: ["Cloudy", "weather-many-clouds"],
        45: ["Fog", "weather-fog"], 48: ["Freezing fog", "weather-fog"], 51: ["Light drizzle", "weather-showers-scattered"], 53: ["Drizzle", "weather-showers-scattered"], 55: ["Heavy drizzle", "weather-showers"],
        56: ["Freezing drizzle", "weather-freezing-rain"], 57: ["Freezing drizzle", "weather-freezing-rain"], 61: ["Light rain", "weather-showers-scattered"], 63: ["Rain", "weather-showers"], 65: ["Heavy rain", "weather-showers"],
        66: ["Freezing rain", "weather-freezing-rain"], 67: ["Freezing rain", "weather-freezing-rain"], 71: ["Light snow", "weather-snow-scattered"], 73: ["Snow", "weather-snow"], 75: ["Heavy snow", "weather-snow"], 77: ["Snow grains", "weather-snow"],
        80: ["Light showers", "weather-showers-scattered"], 81: ["Showers", "weather-showers"], 82: ["Heavy showers", "weather-showers"], 85: ["Snow showers", "weather-snow"], 86: ["Snow showers", "weather-snow"],
        95: ["Thunderstorm", "weather-storm"], 96: ["Thunder and hail", "weather-storm"], 99: ["Thunder and hail", "weather-storm"] })
    function kind(code, day) {
        const k = codes[code] || ["Unknown", "weather-none-available"]
        return [k[0], !day && ["weather-clear", "weather-few-clouds", "weather-clouds"].indexOf(k[1]) >= 0 ? k[1] + "-night" : k[1]]
    }
    function fetchWeather() {
        const asked = place
        if (!asked) return
        weatherAt = Date.now()
        const retry = () => { if (asked === o.place) { o.tries++; o.weatherAt = Date.now() - 1800000 + Math.min(1500000, 60000 * o.tries) } }
        if (!spot) {
            get("https://geocoding-api.open-meteo.com/v1/search?count=1&language=en&format=json&name=" + encodeURIComponent(asked), r => {
                if (asked !== o.place) return
                if (!r.results || !r.results.length) { o.weather = null; return }       // unknown city: just no weather
                const p = r.results[0]
                o.spot = { lat: p.latitude.toFixed(2), lon: p.longitude.toFixed(2), name: p.name }
                o.fetchWeather()
            }, retry)
            return
        }
        const where = spot
        get("https://api.open-meteo.com/v1/forecast?latitude=" + where.lat + "&longitude=" + where.lon + "&timezone=auto&forecast_days=4"
            + "&current=temperature_2m,apparent_temperature,weather_code,wind_speed_10m,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset"
            + (fahrenheit ? "&temperature_unit=fahrenheit&wind_speed_unit=mph" : ""), r => {
            if (where !== o.spot || !o.useWeather) return
            const c = r.current, g = r.daily, now = kind(c.weather_code, c.is_day), en = Qt.locale("en_US")
            o.tries = 0
            o.weather = { plaats: where.name, temp: Math.round(c.temperature_2m), voelt: Math.round(c.apparent_temperature), wind: Math.round(c.wind_speed_10m) + (o.fahrenheit ? " mph" : " km/h"), tekst: now[0], icoon: now[1],
                op: g.sunrise[0].slice(-5), onder: g.sunset[0].slice(-5),
                dagen: g.time.map((x, i) => ({ dag: i === 0 ? "today" : en.toString(new Date(x + "T12:00:00"), "dddd"), icoon: kind(g.weather_code[i], true)[1],
                    max: Math.round(g.temperature_2m_max[i]), min: Math.round(g.temperature_2m_min[i]), regen: g.precipitation_probability_max[i] || 0 })) }
        }, retry)
    }

    // ------------------------------------------------ a new photo every day (ESA/Webb and ESA/Hubble)
    function pickPhoto() {
        if (!daily) { photo = null; return }
        const n = new Date(), day = Math.floor((n.getTime() / 60000 - n.getTimezoneOffset()) / 1440), l = Photos.LIST
        const p = l[(day * 7 + shift * 41) % l.length], site = p[0] === "w" ? "esawebb" : "esahubble"
        const url = "https://cdn." + site + ".org/archives/images/wallpaper5/" + p[1] + ".jpg"
        if (!photo || photo.bestand !== url) photo = { bestand: url, titel: p[2], bron: p[3] }
    }
    onDailyChanged: pickPhoto()
    onShiftChanged: pickPhoto()

    // ------------------------------------------------ Ollama on this computer, if there is one
    property double aiAt: 0; property string seen: ""; property double busyUntil: 0
    onUseAiChanged: { ai = null; aiAt = 0 }
    function fetchAi() {
        aiAt = Date.now()
        get("http://127.0.0.1:11434/api/ps", r => {
            const m = (r.models || [])[0], stamp = m ? m.name + m.expires_at : ""
            if (o.seen && stamp && stamp !== o.seen) o.busyUntil = Date.now() + 9000       // the timer was pushed back: it just answered something
            o.seen = stamp
            o.ai = { status: m ? "geladen" : "rust", model: m ? m.name : "", vram: m ? Math.round(m.size_vram / 107374182.4) / 10 : 0, bezig: Date.now() < o.busyUntil }
        }, () => { o.ai = null })
    }

    function check() {
        if (!active) return
        const n = Date.now()
        if (useWeather && n - weatherAt > 1800000) fetchWeather()
        if (useAi && n - aiAt > (ai ? 4000 : 120000)) fetchAi()
        pickPhoto()
    }
    Timer { interval: 5000; running: o.active; repeat: true; triggeredOnStart: true; onTriggered: o.check() }
}
