import QtQuick 2.15
import common_qml 1.0

ControlState {
    id: root
    my_type: "Su30RetractExtend"
    componentInfo: ({ title: "Носки крыла" })
    my_subtype: "Su30RetractExtend"
    componentPath: "elements/Controls/Su30/Su30RetractExtend/Su30RetractExtend.qml"
    previewSource: "preview.png"
    width: 90; height: 300
    // ModelKab reports AUTO as 2, between the two mechanical end stops.
    maximumValue: 2
    propertySchema: ({value: {displayName:"Position", type:"enum", bindable:true, access:"readWrite",
        values:[{label:"УБР",value:0},{label:"ВЫП",value:1},{label:"АВТ",value:2}]}})
    Item {
        id: visual
        width:90; height:300
        scale:Math.min(root.width/width,root.height/height)
        transformOrigin:Item.TopLeft
        x:(root.width-width*scale)/2; y:(root.height-height*scale)/2
        AdaptiveSvgImage {anchors.fill:parent; source:Qt.resolvedUrl("housing.svg")}
        Repeater {
            model: [
                {name: "retractLegend", key: "su27.lever.retract", y: 29},
                {name: "extendLegend", key: "su27.lever.extend", y: 249}
            ]
            CockpitLegend {
                required property var modelData
                objectName: modelData.name
                legendKey: modelData.key
                x: 8
                y: modelData.y
                width: 66
                height: 18
                font.pixelSize: 15
                color: "#e1eeeb"
            }
        }
        Rectangle {
            objectName:"movingGrip"
            x:17; y:root.currentState === 0 ? 57 : root.currentState === 1 ? 166 : 111.5; width:54; height:76
            color:"#bbcecb"; border.color:"#7f9694"; radius:2
            gradient:Gradient {
                GradientStop {position:0; color:"#d8e7e2"}
                GradientStop {position:0.5; color:"#a5bbb9"}
                GradientStop {position:1; color:"#d1e0da"}
            }
            Repeater {model:9; Rectangle {x:2; y:5+index*8; width:50; height:1; color:"#829b99"}}
            Text {
                anchors.centerIn: parent
                visible: root.currentState === 2
                text: /^en/i.test(Qt.uiLanguage) ? "AUTO" : "АВТ"
                font.pixelSize: 16
                font.bold: true
                color: "#102526"
            }
        }
    }
    MouseArea {
        objectName:"leverInput"
        anchors.fill:parent; enabled:root.acceptsInput; preventStealing:true
        cursorShape:Qt.PointingHandCursor
        property real pressY:0
        property bool dragged:false
        onPressed:function(mouse){pressY=mouse.y;dragged=false}
        onPositionChanged:function(mouse){
            if(pressed && Math.abs(mouse.y-pressY)>8) dragged=true
        }
        onReleased:function(mouse){
            // Drag to the upper, centre (AUTO) or lower detent.
            root.commitFromUser(dragged ? (mouse.y < root.height/3 ? 0 : mouse.y > root.height*2/3 ? 1 : 2)
                                        : (root.currentState === 0 ? 1 : root.currentState === 1 ? 2 : 0))
        }
        onWheel:function(wheel){if(wheel.angleDelta.y)root.commitFromUser(wheel.angleDelta.y>0?0:1)}
    }
}
