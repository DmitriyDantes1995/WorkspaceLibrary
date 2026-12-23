import QtQuick 2.15
import QtQuick.Shapes 1.15
import common_qml 1.0
import "../../../../../common_qml/CockpitTranslations.js" as Translations

MomentaryButton {
    id: root

    required property url releasedFace
    required property url pressedFace
    property int faceFillMode: Image.Stretch
    property Component faceOverlay
    required property string outlinePath
    property real outlineWidth: 0.85
    required property point markingCenter
    required property point pressedOffset
    property real markingWidth: 23
    property real singleTextWidth: 28
    property real markingHeight: 18
    property bool showDivider: false
    property bool markingsVisible: true
    property string markingArrangement: ""
    property bool keepEmptyMarkingTranslation: false

    property string labelTop: ""
    property var labelTopTranslations: ({})
    property real labelTopFontSize: 0
    property real labelTopOffsetX: 0
    property real labelTopOffsetY: 0
    property string labelBottom: ""
    property var labelBottomTranslations: ({})
    property real labelBottomFontSize: 0
    property real labelBottomOffsetX: 0
    property real labelBottomOffsetY: 0
    property string labelBottomRight: ""
    property var labelBottomRightTranslations: ({})
    property real labelBottomRightFontSize: 0
    property real labelBottomRightOffsetX: 0
    property real labelBottomRightOffsetY: 0
    property int arrowDirection: 0
    property int markingRotation: 0
    property bool showOutline: false
    property color outlineColor: "#e7bf42"
    readonly property alias markingSurface: marking
    // The editor previews the draft on the same face without changing the saved translations.
    property var editorMarking: null

    function markingLegend(field) {
        return ({labelTop: topText.legend, labelBottom: bottomText.legend, labelBottomRight: bottomRight.legend})[field] ?? null
    }

    function markingContent(field) {
        return editorMarking?.field === field ? editorMarking.text
                                               : markingText(root[field + "Translations"], root[field])
    }

    function markingText(translations, source) {
        const locale = Qt.uiLanguage.toLowerCase().split(/[-_]/)[0]
        if (keepEmptyMarkingTranslation && translations?.[locale] === "")
            return ""
        return Translations.forLanguage(translations, Qt.uiLanguage, source)
    }

    customProperties: standardProperties
    propertySchema: standardPropertySchema

    readonly property var standardProperties: ({
        value: root.value,
        labelTop: root.labelTop,
        labelTopTranslations: root.labelTopTranslations,
        labelTopFontSize: root.labelTopFontSize,
        labelTopOffsetX: root.labelTopOffsetX,
        labelTopOffsetY: root.labelTopOffsetY,
        labelBottom: root.labelBottom,
        labelBottomTranslations: root.labelBottomTranslations,
        labelBottomFontSize: root.labelBottomFontSize,
        labelBottomOffsetX: root.labelBottomOffsetX,
        labelBottomOffsetY: root.labelBottomOffsetY,
        labelBottomRight: root.labelBottomRight,
        labelBottomRightTranslations: root.labelBottomRightTranslations,
        labelBottomRightFontSize: root.labelBottomRightFontSize,
        labelBottomRightOffsetX: root.labelBottomRightOffsetX,
        labelBottomRightOffsetY: root.labelBottomRightOffsetY,
        showDivider: root.showDivider,
        arrowDirection: root.arrowDirection,
        markingRotation: root.markingRotation,
        showOutline: root.showOutline,
        outlineColor: root.outlineColor.toString()
    })
    readonly property var standardPropertySchema: Object.assign({
        labelTop: { displayName: qsTr("Top text"), type: "string", bindable: false, hidden: !root.markingsVisible, order: 0 },
        labelBottom: { displayName: qsTr("Bottom text"), type: "string", bindable: false, hidden: !root.markingsVisible, order: 1 },
        labelBottomRight: { displayName: qsTr("Bottom right text"), type: "string", bindable: false, hidden: !root.markingsVisible, order: 1.1 },
        labelTopTranslations: { hidden: true, bindable: false },
        labelBottomTranslations: { hidden: true, bindable: false },
        labelBottomRightTranslations: { hidden: true, bindable: false },
        showDivider: { displayName: qsTr("Keypad dividers"), type: "bool", bindable: false, hidden: !root.markingsVisible, order: 1.2 },
        arrowDirection: { displayName: qsTr("Arrow"), type: "enum", bindable: false, hidden: !root.markingsVisible, order: 2, values: [
            { value: 0, label: qsTr("None") },
            { value: 1, label: "↑" },
            { value: 2, label: "→" },
            { value: 3, label: "↓" },
            { value: 4, label: "←" }
        ] },
        markingRotation: { displayName: qsTr("Marking rotation"), type: "enum", bindable: false, hidden: !root.markingsVisible, order: 3, values: [
            { value: 0, label: "0°" },
            { value: 90, label: "90°" },
            { value: -90, label: "−90°" },
            { value: 180, label: "180°" }
        ] },
        showOutline: { displayName: qsTr("Outline"), type: "bool", bindable: false, hidden: !root.markingsVisible, order: 4 },
        outlineColor: { displayName: qsTr("Outline color"), type: "color", bindable: false, hidden: !root.markingsVisible, order: 5, visibleWhen: { property: "showOutline", equals: true } },
        value: { displayName: qsTr("Pressed"), type: "number", bindable: true, access: "readWrite", min: 0, max: 1, step: 1, order: 6 }
    }, textLayoutSchema("labelTop", root.labelTop, 0),
       textLayoutSchema("labelBottom", root.labelBottom, 1),
       textLayoutSchema("labelBottomRight", root.labelBottomRight, 1.1))

    function textLayoutSchema(field, text, order) {
        const hidden = !root.markingsVisible || text.length === 0
        return {
            [field + "FontSize"]: { displayName: "Font size", type: "number", bindable: false,
                hidden: hidden, min: 0, max: 48, step: 1, unit: "px", order: order + 0.01 },
            [field + "OffsetX"]: { displayName: "ΔX", type: "number", bindable: false,
                hidden: hidden, unit: "px", order: order + 0.02 },
            [field + "OffsetY"]: { displayName: "ΔY", type: "number", bindable: false,
                hidden: hidden, unit: "px", order: order + 0.03 }
        }
    }

    Item {
        id: face
        anchors.centerIn: parent
        width: root.implicitWidth
        height: root.implicitHeight
        scale: Math.min(root.width / width, root.height / height)

        AdaptiveSvgImage {
            parent: root.faceFillMode === Image.PreserveAspectFit ? root : face
            anchors.fill: parent
            z: -1
            source: root.currentState === 1 ? root.pressedFace : root.releasedFace
            fillMode: root.faceFillMode
        }

        Loader {
            anchors.fill: parent
            sourceComponent: root.faceOverlay
        }

        Item {
            // The cap and its markings move together. The lamp stays in the housing.
            visible: root.markingsVisible
            x: root.currentState === 1 ? root.pressedOffset.x : 0
            y: root.currentState === 1 ? root.pressedOffset.y : 0

            Shape {
                visible: root.showOutline
                width: face.width
                height: face.height
                antialiasing: true
                ShapePath {
                    strokeColor: root.outlineColor
                    strokeWidth: root.outlineWidth
                    fillColor: "transparent"
                    PathSvg { path: root.outlinePath }
                }
            }

            Item {
                id: marking
                readonly property bool usesLayout: root.markingArrangement !== ""
                readonly property bool splitLowerRow: usesLayout
                    ? root.markingArrangement === "topBottomCorner" : bottomRight.caption.length > 0
                readonly property bool hasUpperRow: usesLayout || topText.caption.length > 0 || arrow.visible
                readonly property bool hasLowerRow: usesLayout ? root.markingArrangement !== "single"
                                                               : bottomText.caption.length > 0 || bottomRight.caption.length > 0
                readonly property bool dividedRows: hasLowerRow
                    && (hasUpperRow || (root.my_type === "UniversalButton" && (root.showDivider || splitLowerRow)))
                readonly property bool singleText: usesLayout ? !hasLowerRow && !arrow.visible
                    : !dividedRows && !arrow.visible && !splitLowerRow && hasUpperRow !== hasLowerRow
                readonly property int topLines: topText.caption.split("\n").length
                readonly property int bottomLines: Math.max(bottomText.caption.split("\n").length,
                                                            bottomRight.caption.split("\n").length)
                readonly property real topRowHeight: height * topLines / (topLines + bottomLines)

                x: root.markingCenter.x - width / 2
                y: root.markingCenter.y - height / 2
                width: singleText ? root.singleTextWidth : root.markingWidth
                height: root.markingHeight
                rotation: root.markingRotation

                function sectorRect(field, layout) {
                    if (layout !== undefined && layout !== root.markingArrangement) {
                        if (layout === "single")
                            return Qt.rect(0, 0, root.singleTextWidth, height)
                        if (field === "labelTop")
                            return Qt.rect(0, 0, root.markingWidth, topRowHeight)
                        const rowWidth = layout === "topBottomCorner" ? root.markingWidth / 2 : root.markingWidth
                        return Qt.rect(field === "labelBottomRight" ? rowWidth : 0,
                                       topRowHeight, rowWidth, height - topRowHeight)
                    }
                    if (dividedRows) {
                        if (field === "labelTop")
                            return Qt.rect(0, 0, width - (arrow.visible ? arrow.width + 3 : 0), topRowHeight)
                        const rowWidth = splitLowerRow ? width / 2 : width
                        return Qt.rect(field === "labelBottomRight" ? rowWidth : 0,
                                       topRowHeight, rowWidth, height - topRowHeight)
                    }
                    const caption = root.markingContent(field)
                    const rowHeight = usesLayout && singleText && caption.includes("\n")
                        ? height : singleText ? 13 : 9
                    const start = (height - rowHeight) / 2
                    if (field === "labelTop")
                        return Qt.rect(0, hasLowerRow ? 0 : start,
                                       width - (arrow.visible ? arrow.width + 3 : 0),
                                       hasLowerRow ? start : rowHeight)
                    if (splitLowerRow)
                        return Qt.rect(field === "labelBottomRight" ? width / 2 : 0, 0, width / 2, height)
                    return Qt.rect(0, start, width, rowHeight)
                }

                function offsetInButtonAxes(x, y) {
                    // Undo the text rotation so X and Y still follow the button face.
                    const angle = -rotation * Math.PI / 180
                    const cosine = Math.cos(angle)
                    const sine = Math.sin(angle)
                    return Qt.point(x * cosine - y * sine, x * sine + y * cosine)
                }

                LegendSlot {
                    id: topText
                    field: "labelTop"
                    legendName: "buttonTopLegend"
                }

                Shape {
                    id: arrow
                    visible: root.arrowDirection !== 0
                    objectName: "buttonLegacyArrow"
                    x: topText.caption.length ? marking.width - width - 2 : (marking.width - width) / 2
                    y: topText.y + (topText.height - height) / 2
                    width: 8
                    height: 8
                    // Direction is relative to the button, independently of the text angle.
                    rotation: (root.arrowDirection - 1) * 90 - root.markingRotation
                    antialiasing: true
                    ShapePath {
                        strokeWidth: -1
                        fillColor: "#f3f0e8"
                        PathSvg { path: "M 4 0.5 L 7.5 4 H 5.1 V 7.5 H 2.9 V 4 H 0.5 Z" }
                    }
                }

                LegendSlot {
                    id: bottomText
                    field: "labelBottom"
                    legendName: "buttonBottomLegend"
                }

                LegendSlot {
                    id: bottomRight
                    field: "labelBottomRight"
                    legendName: "buttonBottomRightLegend"
                }

                Shape {
                    objectName: "buttonHorizontalDivider"
                    anchors.fill: parent
                    visible: root.showDivider && marking.dividedRows
                    antialiasing: true
                    ShapePath {
                        strokeWidth: 1.15
                        strokeColor: "#f3f0e8"
                        fillColor: "transparent"
                        startX: 0
                        startY: marking.topRowHeight
                        PathLine { x: marking.width; y: marking.topRowHeight }
                    }
                }

                Shape {
                    objectName: "buttonVerticalDivider"
                    anchors.fill: parent
                    visible: root.showDivider && marking.splitLowerRow
                    antialiasing: true
                    ShapePath {
                        strokeWidth: 1.15
                        strokeColor: "#f3f0e8"
                        fillColor: "transparent"
                        startX: marking.width / 2
                        startY: bottomText.y
                        PathLine { x: marking.width / 2; y: bottomText.y + bottomText.height }
                    }
                }
            }
        }
    }

    component LegendSlot: Item {
        id: slot
        required property string field
        required property string legendName
        readonly property string caption: root.markingContent(field)
        readonly property alias legend: textItem
        readonly property rect area: marking.sectorRect(field)
        x: area.x
        y: area.y
        width: area.width
        height: area.height
        FaceText {
            id: textItem
            objectName: slot.legendName
            width: parent.width
            height: parent.height
            singleLine: marking.singleText && slot.field !== "labelBottomRight"
            text: slot.caption
            customFontSize: root[slot.field + "FontSize"]
            positionOffset: marking.offsetInButtonAxes(root[slot.field + "OffsetX"], root[slot.field + "OffsetY"])
        }
    }

    component FaceText: Text {
        id: legend
        property bool singleLine: false
        property real customFontSize: 0
        property point positionOffset: Qt.point(0, 0)
        readonly property bool automaticSize: customFontSize <= 0
        readonly property bool multiline: root.markingArrangement !== "" && text.includes("\n")

        visible: text.length > 0
        color: "#f3f0e8"
        font.family: "Arial"
        font.bold: true
        font.pixelSize: automaticSize ? (singleLine ? 12 : 9) : Math.max(1, Math.round(customFontSize))
        minimumPixelSize: multiline ? 1 : 4
        fontSizeMode: automaticSize ? Text.Fit : Text.FixedSize
        textFormat: Text.PlainText
        elide: automaticSize && !multiline ? Text.ElideRight : Text.ElideNone
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        transform: Translate {
            x: legend.positionOffset.x
            y: legend.positionOffset.y
        }
    }
}
