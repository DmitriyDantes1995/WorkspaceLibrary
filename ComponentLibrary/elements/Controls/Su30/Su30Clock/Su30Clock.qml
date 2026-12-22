import QtQuick 2.15
import common_qml 1.0
import "../../../../common_qml/CockpitTranslations.js" as Translations
import "_parts"

BaseSceneComponent {
    id: root
    my_type: "Su30Clock"
    componentInfo: ({ title: "Часы", interaction: "Нажмите кнопку на часах" })
    my_subtype: "Su30Clock"
    componentPath: "elements/Controls/Su30/Su30Clock/Su30Clock.qml"
    previewSource: "preview.png"
    readonly property string catalogSection: "round"
    readonly property real designWidth: 200
    readonly property real designHeight: 210
    substrateHint: ({shape: "circle", cx: 0.5, cy: 96 / 210, r: 94 / 200})
    width: designWidth; height: designHeight
    preserveAspectRatio: true
    property bool runtimeMode: false
    // Model-owned seconds; no autonomous timer or local stopwatch state.
    property real timeSeconds: 0
    property real flightSeconds: 0
    property real stopwatchSeconds: 0
    property alias flightButton: flightControl.value
    property alias stopwatchButton: stopwatchControl.value
    onTimeSecondsChanged: synchronizeState("timeSeconds", timeSeconds)
    onFlightSecondsChanged: synchronizeState("flightSeconds", flightSeconds)
    onStopwatchSecondsChanged: synchronizeState("stopwatchSeconds", stopwatchSeconds)
    onFlightButtonChanged: synchronizeState("flightButton", flightButton)
    onStopwatchButtonChanged: synchronizeState("stopwatchButton", stopwatchButton)
    customProperties: ({timeSeconds:timeSeconds,flightSeconds:flightSeconds,stopwatchSeconds:stopwatchSeconds,
                        flightButton:flightButton,stopwatchButton:stopwatchButton})
    propertySchema: ({
        timeSeconds:{order:0,displayName:"Текущее время",type:"number",unit:"s",format:"time",min:0,max:86400,step:1,bindable:true},
        flightSeconds:{displayName:"Время полёта",type:"number",unit:"s",format:"time",min:0,max:43200,step:1,bindable:true},
        stopwatchSeconds:{displayName:"Секундомер",type:"number",unit:"s",format:"time",min:0,max:3600,step:1,bindable:true},
        flightButton:{displayName:"Кнопка полётного времени",action:"полёт",type:"enum",bindable:true,access:"readWrite",
            values:[{label:"Released",value:0},{label:"Pressed",value:1}]},
        stopwatchButton:{displayName:"Кнопка секундомера",action:"секундомер",type:"enum",bindable:true,access:"readWrite",
            values:[{label:"Released",value:0},{label:"Pressed",value:1}]}
    })
    function synchronizeState(name, value) {
        if (customProperties[name] !== value) {
            customProperties[name] = value
            customPropertiesChanged()
        }
    }
    function angle(seconds, period) { return (Math.max(0, seconds) % period) * 360 / period }
    Item {
        id: visualRoot
        objectName: "visualRoot"
        width: root.designWidth; height: root.designHeight
        scale: Math.min(root.width / width, root.height / height)
        transformOrigin: Item.TopLeft
        x: (root.width - width * scale) / 2
        y: (root.height - height * scale) / 2
        AdaptiveSvgImage { anchors.fill:parent; source:Qt.resolvedUrl("_parts/face.svg"); fillMode:Image.PreserveAspectFit }
        CockpitLegend {
            x: 72; y: 176; width: 56; height: 12
            legendKey: "su27.clock.time"
            color: "#eee7d2"
            font.pixelSize: 8
        }
        CockpitLegend {
            x: 1; y: 127; width: 48; height: 10
            rotation: 60
            legendKey: "su27.clock.flight"
            color: "#eee7d2"
            font.pixelSize: 6
        }
        CockpitLegend {
            x: 154; y: 127; width: 48; height: 10
            rotation: -60
            legendKey: "su27.clock.stopwatch"
            color: "#eee7d2"
            font.pixelSize: 5
        }
        ClockHand { objectName:"flightHourHand"; x:67; y:124; handLength:12; thickness:2.3; rotation:root.angle(root.flightSeconds,43200) }
        ClockHand { objectName:"flightMinuteHand"; x:67; y:124; handLength:21; thickness:1.4; rotation:root.angle(root.flightSeconds,3600) }
        ClockHand { objectName:"stopwatchMinuteHand"; x:133; y:124; handLength:21; thickness:1.4; rotation:root.angle(root.stopwatchSeconds,3600) }
        ClockHand { objectName:"hourHand"; x:100; y:96; handLength:42; thickness:3; rotation:root.angle(root.timeSeconds,43200) }
        ClockHand { objectName:"minuteHand"; x:100; y:96; handLength:65; thickness:2.3; rotation:root.angle(root.timeSeconds,3600) }
        ClockHand { objectName:"secondHand"; x:100; y:96; handLength:73; thickness:1; handColor:"#e7a15a"; rotation:root.angle(root.timeSeconds,60) }
        ClockHand { objectName:"stopwatchSecondHand"; x:100; y:96; handLength:66; thickness:1.2; tail:14; rotation:root.angle(root.stopwatchSeconds,60) }
        Rectangle { x:98; y:94; width:4; height:4; radius:2; color:"#eee7d2" }
        ClockButton {
            id:flightControl; objectName:"flightButton"; x:34; y:173
            runtimeMode:root.runtimeMode
            onUserPropertyChanged: function(name,value) { root.userPropertyChanged("flightButton",value) }
        }
        ClockButton {
            id:stopwatchControl; objectName:"stopwatchButton"; x:132; y:173
            label: Translations.legend("su27.clock.start", Qt.uiLanguage)
            runtimeMode:root.runtimeMode
            onUserPropertyChanged: function(name,value) { root.userPropertyChanged("stopwatchButton",value) }
        }
    }
}
