pragma ComponentBehavior: Bound
import QtQuick 2.15
import "../_parts" as Buttons
import "../_parts/BoardButtonLooks.js" as BoardLooks

Buttons.MarkableButton {
    id: root
    my_type: "UniversalButton"
    my_subtype: "UniversalButton"
    implicitWidth: originalFace ? originalFace.width : 49.138643
    implicitHeight: originalFace ? originalFace.height : 49.138643
    previewSource: originalFace ? originalFace.dark[0] : "state_0.svg"
    // The old appearance keys are still read from saved scenes.
    property string appearance: "standard"
    property string markingLayout: ""
    readonly property var markingLayouts: ["single", "topBottom", "topBottomCorner"]
    readonly property string effectiveMarkingLayout: markingLayouts.includes(markingLayout) ? markingLayout
        : labelBottomRight || Object.values(labelBottomRightTranslations || {}).some(text => !!text)
          ? "topBottomCorner"
        : labelBottom || Object.values(labelBottomTranslations || {}).some(text => !!text) ? "topBottom" : "single"
    markingArrangement: markingsVisible && markingLayouts.includes(markingLayout) ? markingLayout : ""
    keepEmptyMarkingTranslation: true
    readonly property var originalFace: BoardLooks.plain[appearance]

    releasedFace: Qt.resolvedUrl(originalFace ? originalFace.dark[0] : "state_0.svg")
    pressedFace: Qt.resolvedUrl(originalFace ? originalFace.dark[1] : "state_1.svg")
    markingsVisible: !originalFace
    faceOverlay: appearance === "left_btn_saureset" ? resetLegend : null
    markingCenter: Qt.point(21.6, 21.6)
    pressedOffset: Qt.point(2.4, 1.65)
    markingWidth: 29
    singleTextWidth: 30
    markingHeight: 25
    outlineColor: "#ddb30b"
    outlineWidth: 1.05
    outlinePath: "M 9 6 H 32 Q 36 6 36 10 V 33 Q 36 37 32 37 "
                 + "H 9 Q 5 37 5 33 V 10 Q 5 6 9 6 Z"

    customProperties: Object.assign({}, standardProperties, {appearance: appearance},
                                    markingArrangement ? {markingLayout: markingArrangement} : {})
    propertySchema: {
        const schema = Object.assign({}, standardPropertySchema, {
            appearance: { hidden: true, bindable: false },
            markingLayout: { hidden: true, bindable: false }
        })
        for (const field of ["labelTop", "labelBottom", "labelBottomRight"]) {
            for (const suffix of ["", "FontSize", "OffsetX", "OffsetY"])
                schema[field + suffix] = Object.assign({}, schema[field + suffix], {hidden: true})
        }
        schema.arrowDirection = Object.assign({}, schema.arrowDirection, {hidden: true})
        schema.markingRotation = Object.assign({}, schema.markingRotation, {order: 1})
        return schema
    }

    Component {
        id: resetLegend
        Item {
            Buttons.ResetButtonLegend { pressed: root.currentState === 1 }
        }
    }
}
