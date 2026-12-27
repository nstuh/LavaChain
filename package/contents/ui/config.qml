import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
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
    property alias cfg_Blobbiness: blobbiness.value
    property alias cfg_DriftSpeed: driftSpeed.value
    property alias cfg_Repulsion: repulsion.value
    property alias cfg_CustomColors: customColors.checked
    property string cfg_WaxColor
    property string cfg_WaterColor
    property string cfg_GlassTint
    property alias cfg_GlassOpacity: glassOpacity.value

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
    QQC2.Slider { id: blobbiness; Kirigami.FormData.label: "Blobbiness:"; from: 0.05; to: 0.45; stepSize: 0.01 }
    QQC2.Slider { id: driftSpeed; Kirigami.FormData.label: "Drift speed:"; from: 0.2; to: 2.5; stepSize: 0.1 }
    QQC2.Slider { id: repulsion; Kirigami.FormData.label: "Blob spacing:"; from: 0.8; to: 1.8; stepSize: 0.05 }

    QQC2.CheckBox {
        id: customColors
        Kirigami.FormData.label: "Custom RGB:"
        text: "Override theme colors for wax, water, and glass"
    }
    QQC2.Button {
        Kirigami.FormData.label: "Wax color:"
        enabled: customColors.checked
        contentItem: Row {
            spacing: 8
            Rectangle { width: 18; height: 18; radius: 4; color: form.cfg_WaxColor; border.color: "#888"; border.width: 1; anchors.verticalCenter: parent.verticalCenter }
            QQC2.Label { text: form.cfg_WaxColor; anchors.verticalCenter: parent.verticalCenter }
        }
        onClicked: waxDialog.open()
    }
    QQC2.Button {
        Kirigami.FormData.label: "Water color:"
        enabled: customColors.checked
        contentItem: Row {
            spacing: 8
            Rectangle { width: 18; height: 18; radius: 4; color: form.cfg_WaterColor; border.color: "#888"; border.width: 1; anchors.verticalCenter: parent.verticalCenter }
            QQC2.Label { text: form.cfg_WaterColor; anchors.verticalCenter: parent.verticalCenter }
        }
        onClicked: waterDialog.open()
    }
    QQC2.Button {
        Kirigami.FormData.label: "Glass tint:"
        enabled: customColors.checked
        contentItem: Row {
            spacing: 8
            Rectangle { width: 18; height: 18; radius: 4; color: form.cfg_GlassTint; border.color: "#888"; border.width: 1; anchors.verticalCenter: parent.verticalCenter }
            QQC2.Label { text: form.cfg_GlassTint; anchors.verticalCenter: parent.verticalCenter }
        }
        onClicked: glassDialog.open()
    }
    QQC2.Slider {
        id: glassOpacity
        Kirigami.FormData.label: "Glass tint strength:"
        enabled: customColors.checked
        from: 0.0; to: 0.45; stepSize: 0.01
    }

    ColorDialog {
        id: waxDialog
        title: "Choose Wax Color"
        selectedColor: form.cfg_WaxColor
        onAccepted: form.cfg_WaxColor = selectedColor.toString()
    }
    ColorDialog {
        id: waterDialog
        title: "Choose Water Color"
        selectedColor: form.cfg_WaterColor
        onAccepted: form.cfg_WaterColor = selectedColor.toString()
    }
    ColorDialog {
        id: glassDialog
        title: "Choose Glass Tint Color"
        selectedColor: form.cfg_GlassTint
        onAccepted: form.cfg_GlassTint = selectedColor.toString()
    }
}
