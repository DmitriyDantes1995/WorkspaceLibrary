pragma ComponentBehavior: Bound
import QtQuick 2.15
import common_qml 1.0
import "../../../../../common_qml/CockpitTranslations.js" as Translations
import "PanelLooks.js" as Looks

RotaryAnalog {
    id: root
    my_type: "KnurledKnob"
    my_subtype: "KnurledKnob"
    substrateHint: width > 0 && height > 0 && bodyRect ? ({
        shape: "circle", cx: bodyRect[0] + bodyRect[2] / 2, cy: bodyRect[1] + bodyRect[3] / 2,
        r: Math.min(width * bodyRect[2], height * bodyRect[3]) / (2 * Math.min(width, height))
    }) : null
    implicitWidth: look ? look.width : (controlMode === "trim" ? 69.331502 : 57.47716)
    implicitHeight: look ? look.height : implicitWidth
    previewSource: look ? (look.preview || look.scale) : "knob.svg"

    property string appearance: "knurled"
    readonly property var catalogVariantProperties: ["appearance", "controlMode"]
    readonly property string catalogSection: look && look.scale ? "scaled" : "bare"
    property string controlMode: "volume"
    readonly property var look: Looks.entries[appearance]
    readonly property bool hasTravelModes: !look
    readonly property bool trim: controlMode === "trim"
    readonly property real artworkScale: scaleForMode(controlMode)
    readonly property var bodyRect: look ? look.bodyRect
        : [(1 - artworkScale) / 2, (1 - artworkScale) / 2, artworkScale, artworkScale]

    minimumValue: look ? look.minimum : 0
    maximumValue: look ? look.maximum : 65535
    value: minimumValue
    discrete: look ? look.discrete : trim
    minimumAngle: look ? look.start : startAngleForMode(controlMode)
    maximumAngle: look ? look.end : (trim ? 180 : 90)
    wheelStep: look ? look.step : (trim ? 364 : 1)

    customProperties: ({ appearance: root.appearance, controlMode: root.controlMode, value: root.value })
    propertySchema: ({
        appearance: { displayName: qsTr("Appearance"), type: "enum", bindable: false, order: 0,
            values: [{ label: qsTr("Knurled"), value: "knurled", previewSource: Qt.resolvedUrl("knob.svg") }]
                .concat(Object.keys(Looks.entries).map(function(key) {
                    return { label: Looks.entries[key].label, value: key,
                             previewSource: Looks.entries[key].preview ? Qt.resolvedUrl(Looks.entries[key].preview) : "",
                             catalogHidden: Looks.entries[key].catalogHidden === true }
                })) },
        controlMode: { displayName: qsTr("Travel"), type: "enum", bindable: false, order: 1,
            visibleWhen: { property: "hasTravelModes", equals: true },
            previewComponent: travelPreview,
            values: [{ label: qsTr("Centered"), value: "volume" },
                     { label: qsTr("One-sided"), value: "trim" }] },
        value: { displayName: qsTr("Value"), type: "number", bindable: true, access: "readWrite",
            min: root.minimumValue, max: root.maximumValue, step: root.wheelStep, order: 2 }
    })

    function startAngleForMode(mode) {
        return mode === "trim" ? 0 : -90
    }

    function scaleForMode(mode) {
        return mode === "trim" ? 1 : 56.6 / 79.83264
    }

    Component {
        id: travelPreview
        Image {
            property string previewValue: "volume"
            source: Qt.resolvedUrl("knob.svg")
            sourceSize: Qt.size(width, height)
            fillMode: Image.PreserveAspectFit
            rotation: root.startAngleForMode(previewValue)
            scale: root.scaleForMode(previewValue)
        }
    }

    AdaptiveSvgImage {
        anchors.fill: parent
        visible: !!(root.look && root.look.scale)
        source: visible ? Qt.resolvedUrl(root.look.scale) : ""
    }

    AdaptiveSvgImage {
        id: knobBody
        x: root.width * root.bodyRect[0]
        y: root.height * root.bodyRect[1]
        width: root.width * root.bodyRect[2]
        height: root.height * root.bodyRect[3]
        source: Qt.resolvedUrl(root.look ? root.look.source : "knob.svg")
        rotation: root.visualAngle
        fillMode: root.look && root.look.stretch ? Image.Stretch : Image.PreserveAspectFit
    }

    Loader {
        id: knobLegends
        readonly property var arcs: root.look?.arcLegends || []
        anchors.centerIn: knobBody
        width: 360
        height: 360
        scale: Math.min(knobBody.paintedWidth, knobBody.paintedHeight) / width
        rotation: knobBody.rotation
        active: arcs.length > 0
        sourceComponent: Item {
            objectName: "knobArcLegends"

            Repeater {
                model: knobLegends.arcs

                delegate: Item {
                    id: arc
                    required property var modelData
                    readonly property var letters: Array.from(
                        Translations.legend(modelData.key, Qt.uiLanguage))
                    readonly property real step: modelData.direction
                        * Math.max(70 / Math.max(3, letters.length - 1), 18)

                    Repeater {
                        model: arc.letters

                        delegate: Text {
                            required property int index
                            required property string modelData
                            readonly property real angle: arc.modelData.angle
                                + (index - (arc.letters.length - 1) / 2) * arc.step
                            readonly property real radians: angle * Math.PI / 180

                            x: knobLegends.width / 2 + 65 * Math.cos(radians) - width / 2
                            y: knobLegends.height / 2 + 65 * Math.sin(radians) - height / 2
                            rotation: angle + arc.modelData.direction * 90
                            text: modelData
                            textFormat: Text.PlainText
                            color: "#fff7e3"
                            font.family: "Arial"
                            font.bold: true
                            font.pixelSize: 20
                            renderType: Text.CurveRendering
                        }
                    }
                }
            }
        }
    }
}
