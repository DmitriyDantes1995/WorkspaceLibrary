import QtQuick 2.15
import common_qml 1.0

Toggle3Position {
    readonly property string catalogSection: "open"
    readonly property int catalogPositions: stateCount
    id: root
    my_type: "Su30YellowToggle3"
    componentInfo: ({ title: "Ближний / дальний", interaction: "Нажмите сверху, в центре или снизу" })
    my_subtype: "Su30YellowToggle3"
    implicitWidth: 56
    implicitHeight: 104
    previewSource: "state_1.svg"
    value: 1
    propertySchema: ({
        value: { displayName: "Положение", type: "enum", bindable: true, access: "readWrite",
            values: [{ label: "Дальний", value: 0 }, { label: "Авто", value: 1 }, { label: "Ближний", value: 2 }] }
    })
    AdaptiveSvgImage {
        anchors.fill: parent
        source: Qt.resolvedUrl("state_" + root.currentState + ".svg")
        fillMode: Image.PreserveAspectFit
    }
}
