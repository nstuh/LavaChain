import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: form
    property alias cfg_Calm: calm.checked
    property alias cfg_Blue: blue.checked
    property string cfg_Photo
    property alias cfg_Dim: dim.value
    property alias cfg_Weather: weather.checked
    property alias cfg_City: city.text
    property alias cfg_Units: units.currentIndex
    property alias cfg_Greeting: greeting.checked
    property alias cfg_GameArt: art.checked
    property alias cfg_LocalAi: ai.checked

    QQC2.CheckBox { id: calm; Kirigami.FormData.label: "This screen:"; text: "Calm version: clock, weather, music and open apps (off = system console)" }
    QQC2.CheckBox { id: greeting; text: "Greeting when the desktop starts (calm version)"; enabled: calm.checked }
    QQC2.CheckBox { id: blue; Kirigami.FormData.label: "Colour:"; text: "Ice blue instead of gold" }
    QQC2.ComboBox {
        Kirigami.FormData.label: "Photo:"
        textRole: "name"; valueRole: "id"
        model: [{ id: "daily", name: "A new one every day (Webb and Hubble)" }, { id: "kliffen", name: "Cosmic Cliffs (Webb)" }, { id: "tarantula", name: "Tarantula Nebula (Webb)" },
                { id: "pilaren", name: "Pillars of Creation (Hubble)" }, { id: "orion", name: "Orion Nebula (Hubble)" }, { id: "westerlund", name: "Westerlund 2 (Hubble)" }, { id: "sluier", name: "Veil Nebula (Hubble)" }]
        onActivated: form.cfg_Photo = currentValue
        Component.onCompleted: currentIndex = Math.max(0, indexOfValue(form.cfg_Photo))
    }
    QQC2.Slider { id: dim; Kirigami.FormData.label: "Dim photo:"; from: 0; to: 80; stepSize: 5 }
    QQC2.CheckBox { id: weather; Kirigami.FormData.label: "Weather:"; text: "Show the weather (open-meteo.com)" }
    QQC2.TextField { id: city; Kirigami.FormData.label: "City:"; enabled: weather.checked; placeholderText: "empty = city of your time zone" }
    QQC2.ComboBox { id: units; Kirigami.FormData.label: "Units:"; enabled: weather.checked; model: ["Same as the system", "Celsius", "Fahrenheit"] }
    QQC2.CheckBox { id: art; Kirigami.FormData.label: "Games:"; text: "Show the artwork of the Steam game you are playing" }
    QQC2.CheckBox { id: ai; Kirigami.FormData.label: "Local AI:"; text: "Show Ollama when it runs on this computer" }
}
