import QtQuick 2.15
import common_qml 1.0

Toggle3Position {
    readonly property string catalogSection: "open"
    readonly property int catalogPositions: stateCount
    id: root
    my_type: "Su30RudderTrimToggle"
    componentInfo: ({ title: "Триммер РН", interaction: "Удерживайте левую или правую часть" })
    my_subtype: "Su30RudderTrimToggle"
    implicitWidth: 104
    implicitHeight: 64
    previewSource: "state_1.svg"
    horizontal: true
    returnToCenter: true
    value: 1
    propertySchema: ({
        value: { displayName: "Положение", type: "enum", bindable: true, access: "readWrite",
            values: [{ label: "Влево", value: 0 }, { label: "Нейтраль", value: 1 }, { label: "Вправо", value: 2 }] }
    })
    AdaptiveSvgImage {
        anchors.fill: parent
        source: Qt.resolvedUrl("state_" + root.currentState + ".svg")
        fillMode: Image.PreserveAspectFit
    }
}
